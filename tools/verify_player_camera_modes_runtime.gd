extends SceneTree

## Schedules the player camera-mode, orbit direction, and third-person zoom verification.
func _initialize() -> void:
	call_deferred("_verify")


## Exercises camera-mode cycling, mouse orbit ownership, spherical zoom, and first-person player look.
func _verify() -> void:
	var battlefield_scene := load("res://scenes/battlefield.tscn") as PackedScene
	if battlefield_scene == null:
		_fail("The battlefield scene is unavailable.")
		return

	var battlefield := battlefield_scene.instantiate()
	root.add_child(battlefield)
	await process_frame
	await physics_frame
	await process_frame

	var player := battlefield.get_node_or_null("Player") as CharacterBody3D
	if player == null:
		_fail("The battlefield player is unavailable.")
		return

	var camera := player.get("_camera") as Camera3D
	var body := player.get("_player_body") as Node3D
	var skeleton := player.get("_body_skeleton") as Skeleton3D
	var head_attachment := player.get("_head_camera_attachment") as BoneAttachment3D
	var spring_arm := player.get("_third_person_spring_arm") as SpringArm3D
	var weapon_attachment := player.get("_weapon_attachment") as Node3D
	var shadow_proxy := player.get("_player_shadow_proxy") as MeshInstance3D
	var crosshair := player.get("_weapon_crosshair") as Control
	var compass := player.get("_status_emblem") as Control
	if camera == null or body == null or skeleton == null or head_attachment == null or spring_arm == null or weapon_attachment == null or shadow_proxy == null or crosshair == null or compass == null:
		_fail("The player camera rig is incomplete.")
		return
	if int(player.get("_camera_mode")) != 0 or camera.get_parent() != head_attachment:
		_fail("The player must start in first-person mode with the camera attached to BIP01 head.")
		return
	var player_forward := -player.global_transform.basis.z.normalized()
	var body_forward := -body.global_transform.basis.z.normalized()
	if body_forward.dot(player_forward) < 0.999:
		_fail("The STALKER body forward axis does not match the player movement forward axis.")
		return
	var head_index := skeleton.find_bone("bip01_head")
	if head_index < 0:
		_fail("The player skeleton is missing BIP01 head.")
		return
	var head_transform := skeleton.global_transform * skeleton.get_bone_global_pose(head_index)
	var face_point: Vector3 = player.get_script().get_script_constant_map()["HEAD_FACE_SURFACE_POINT"]
	var face_surface_position := head_transform * face_point
	var face_forward := -head_transform.basis.orthonormalized().z.normalized()
	if face_point.z >= 0.0 or face_forward.dot(player_forward) < 0.99:
		_fail("The face surface anchor or facial forward axis is on the back of the head.")
		return

	var initial_distance: float = player.get("_third_person_camera_distance")
	if not is_equal_approx(initial_distance, spring_arm.spring_length):
		_fail("The initial third-person distance does not match the spring arm length.")
		return

	var f5_event := InputEventKey.new()
	f5_event.keycode = KEY_F5
	f5_event.pressed = true
	Input.parse_input_event(f5_event)
	await process_frame
	await physics_frame

	if int(player.get("_camera_mode")) != 1 or camera.get_parent() != spring_arm:
		_fail("F5 did not switch from first person to rear third person.")
		return
	if camera.cull_mask != 3:
		_fail("Rear third person does not render the complete player body.")
		return
	if (player.get("_ads_hands_mesh") as MeshInstance3D).visible or shadow_proxy.visible or not weapon_attachment.visible or crosshair.visible:
		_fail("Rear third person must show the rifle while hiding first-person arms, ADS shadow, and crosshair.")
		return
	if _camera_offset_dot(player, camera, spring_arm) >= 0.0:
		_fail("Rear third-person camera is not behind the player.")
		return
	if _camera_facing_dot(camera, spring_arm) < 0.98:
		_fail("Rear third-person camera is not facing the player.")
		return
	if (camera.global_position - face_surface_position).dot(face_forward) >= 0.0:
		_fail("Rear third-person camera is on the facial side of the head instead of the back side.")
		return
	if absf(camera.global_position.distance_to(spring_arm.global_position) - initial_distance) > 0.1:
		_fail("Rear third-person camera is not at the configured orbit distance.")
		return

	var player_yaw_before_orbit := player.rotation.y
	var player_position_before_orbit := player.global_position
	var camera_position_before_orbit := camera.global_position
	var orbit_yaw_before := float(player.get("_third_person_orbit_yaw"))
	var orbit_pitch_before := float(player.get("_third_person_orbit_pitch"))
	player.call("_apply_mouse_look", Vector2(140.0, -70.0))
	await process_frame
	await physics_frame
	if absf(wrapf(player.rotation.y - player_yaw_before_orbit, -PI, PI)) > 0.0001:
		_fail("Third-person mouse movement changed the player yaw instead of the camera orbit.")
		return
	if player.global_position.distance_to(player_position_before_orbit) > 0.0001:
		_fail("Third-person mouse movement changed the player position.")
		return
	if not is_equal_approx(float(player.get("_third_person_orbit_yaw")), orbit_yaw_before + 0.28):
		_fail("Third-person horizontal mouse movement did not rotate the orbit yaw.")
		return
	if not is_equal_approx(float(player.get("_third_person_orbit_pitch")), orbit_pitch_before - 0.14):
		_fail("Third-person vertical mouse movement did not rotate the orbit pitch.")
		return
	if camera.global_position.distance_to(camera_position_before_orbit) <= 0.1:
		_fail("Third-person mouse movement did not move the camera around the player.")
		return
	if not is_equal_approx(spring_arm.rotation.y, float(player.get("_third_person_orbit_yaw"))) or not is_equal_approx(spring_arm.rotation.x, float(player.get("_third_person_orbit_pitch"))):
		_fail("The spring arm transform does not match the saved spherical orbit angles.")
		return

	var wheel_up := InputEventMouseButton.new()
	wheel_up.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel_up.pressed = true
	Input.parse_input_event(wheel_up)
	await process_frame
	await physics_frame

	var zoomed_distance: float = player.get("_third_person_camera_distance")
	if not is_equal_approx(zoomed_distance, initial_distance - 0.25):
		_fail("The mouse wheel did not move the third-person camera closer by one zoom step.")
		return
	if not is_equal_approx(spring_arm.spring_length, zoomed_distance):
		_fail("The third-person spring arm length does not match the saved zoom distance.")
		return
	if absf(camera.global_position.distance_to(spring_arm.global_position) - zoomed_distance) > 0.1:
		_fail("The rear third-person camera did not reach the requested zoom distance.")
		return

	f5_event = InputEventKey.new()
	f5_event.keycode = KEY_F5
	f5_event.pressed = true
	Input.parse_input_event(f5_event)
	await process_frame
	await physics_frame
	await process_frame

	if int(player.get("_camera_mode")) != 2 or camera.get_parent() != spring_arm:
		_fail("The second F5 press did not switch to front third person.")
		return
	if _camera_offset_dot(player, camera, spring_arm) <= 0.0:
		_fail("Front third-person camera is not in front of the player.")
		return
	if _camera_facing_dot(camera, spring_arm) < 0.98:
		_fail("Front third-person camera is not facing the player.")
		return
	if (camera.global_position - face_surface_position).dot(face_forward) <= 0.0:
		_fail("Front third-person camera is not on the facial side of the head.")
		return
	if absf(camera.global_position.distance_to(spring_arm.global_position) - zoomed_distance) > 0.1:
		_fail("Front third-person camera did not preserve the configured orbit distance.")
		return
	if not is_equal_approx(spring_arm.spring_length, zoomed_distance):
		_fail("The third-person zoom distance was not preserved when changing orbit direction.")
		return

	player.call("_adjust_third_person_camera_distance", -8.0)
	if not is_equal_approx(float(player.get("_third_person_camera_distance")), 0.65) or not is_equal_approx(spring_arm.spring_length, 0.65):
		_fail("The third-person camera cannot zoom to the configured 0.65-metre inspection distance.")
		return
	player.call("_adjust_third_person_camera_distance", zoomed_distance - 0.65)

	var wheel_down := InputEventMouseButton.new()
	wheel_down.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel_down.pressed = true
	Input.parse_input_event(wheel_down)
	await process_frame
	await physics_frame

	var restored_distance: float = player.get("_third_person_camera_distance")
	if not is_equal_approx(restored_distance, initial_distance):
		_fail("The mouse wheel did not zoom the front third-person camera back to its initial distance.")
		return

	f5_event = InputEventKey.new()
	f5_event.keycode = KEY_F5
	f5_event.pressed = true
	Input.parse_input_event(f5_event)
	await process_frame
	await physics_frame

	if int(player.get("_camera_mode")) != 0 or camera.get_parent() != head_attachment:
		_fail("The third F5 press did not return to first person.")
		return
	if not weapon_attachment.visible:
		_fail("The first-person weapon attachment is still hidden after returning to first person.")
		return

	var player_yaw_before_first_person_look := player.rotation.y
	var orbit_yaw_before_first_person_look := float(player.get("_third_person_orbit_yaw"))
	player.call("_apply_mouse_look", Vector2(100.0, -50.0))
	if absf(wrapf(player.rotation.y - player_yaw_before_first_person_look, -PI, PI)) < 0.19:
		_fail("First-person horizontal mouse movement did not rotate the player.")
		return
	if not is_equal_approx(float(player.get("_third_person_orbit_yaw")), orbit_yaw_before_first_person_look):
		_fail("First-person mouse movement changed the saved third-person orbit yaw.")
		return

	await process_frame
	await process_frame
	if absf(float(compass.call("get_heading_degrees")) - rad_to_deg(fposmod(-player.rotation.y, TAU))) > 0.001:
		_fail("The compass heading does not follow the player yaw during the game process.")
		return
	player.rotation.y = 0.0
	await process_frame
	await process_frame
	if not is_zero_approx(float(compass.call("get_heading_degrees"))):
		_fail("The compass north heading does not map to zero degrees during the game process.")
		return

	Input.parse_input_event(wheel_up)
	await process_frame
	await physics_frame
	var first_person_distance: float = player.get("_third_person_camera_distance")
	if not is_equal_approx(first_person_distance, restored_distance):
		_fail("The mouse wheel changed the saved zoom distance in first-person mode.")
		return

	f5_event = InputEventKey.new()
	f5_event.keycode = KEY_F5
	f5_event.pressed = true
	Input.parse_input_event(f5_event)
	await process_frame
	await physics_frame

	if int(player.get("_camera_mode")) != 1 or not is_equal_approx(spring_arm.spring_length, restored_distance):
		_fail("Returning to third person did not restore the previously saved camera distance.")
		return

	print("Player camera mode and spherical orbit runtime verification passed.")
	print("Third-person mouse: camera yaw and pitch orbit the stationary player; first-person mouse rotates the player.")
	print("Third-person zoom: %.2f m -> %.2f m -> 0.65 m inspection distance -> %.2f m." % [initial_distance, zoomed_distance, restored_distance])
	print("Compass heading follows the player's world yaw.")
	quit(0)


## Returns the camera offset along the player's forward axis from the orbit pivot.
func _camera_offset_dot(player: CharacterBody3D, camera: Camera3D, spring_arm: SpringArm3D) -> float:
	var player_forward := -player.global_transform.basis.z.normalized()
	return (camera.global_position - spring_arm.global_position).dot(player_forward)


## Returns the alignment between the camera forward direction and the spring-arm pivot.
func _camera_facing_dot(camera: Camera3D, spring_arm: SpringArm3D) -> float:
	var camera_forward := -camera.global_transform.basis.z.normalized()
	var pivot_direction := (spring_arm.global_position - camera.global_position).normalized()
	return camera_forward.dot(pivot_direction)


## Reports a failed camera contract and terminates the verification process.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)
