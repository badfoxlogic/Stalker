extends SceneTree

const EXPECTED_BODY_TRIANGLES := 11104
const EXPECTED_FLOOR_BOARD_COUNT := 24


## Schedules the player body, input, environment, and soldier actor verification after tree initialization.
func _initialize() -> void:
	call_deferred("_verify")


## Instantiates the battlefield and validates relaxed soldier poses, isolated HUD preview, face-anchored head stabilization, ADS visibility, torso-driven weapon pose, articulated hand contacts, movement, survival HUD, jumping, and terrain materials.
func _verify() -> void:
	var battlefield_scene := load("res://scenes/battlefield.tscn") as PackedScene
	if battlefield_scene == null:
		_fail("Unable to load the battlefield scene.")
		return

	var battlefield := battlefield_scene.instantiate()
	root.add_child(battlefield)
	await process_frame
	await process_frame

	var player := battlefield.get_node_or_null("Player") as CharacterBody3D
	if player == null:
		_fail("The battlefield did not create its player character.")
		return

	for attempt in range(12):
		if player.is_on_floor():
			break
		await physics_frame
		await process_frame

	var body := player.get_node_or_null("PlayerBody") as Node3D
	var skeleton := player.get("_body_skeleton") as Skeleton3D
	var body_animation_player := player.get("_body_animation_player") as AnimationPlayer
	if body == null or skeleton == null or body_animation_player == null:
		_fail("The rigged player body, skeleton, or animation player is missing.")
		return

	if skeleton.get_bone_count() != 78:
		_fail("Expected 78 player body bones, received %d." % skeleton.get_bone_count())
		return
	if body_animation_player.current_animation != "idle":
		_fail("The player does not start in the relaxed idle stance.")
		return

	var body_mesh := body.get_node_or_null("BamenMilitarySoldier/BamenMilitarySoldierRig/Skeleton3D/BamenMilitarySoldierMesh") as MeshInstance3D
	if body_mesh == null or body_mesh.mesh == null:
		_fail("The skinned soldier body mesh is missing.")
		return

	if body_mesh.mesh.get_surface_count() != 11:
		_fail("Expected 11 soldier body material surfaces, received %d." % body_mesh.mesh.get_surface_count())
		return

	var body_triangles := _count_triangles(body_mesh.mesh)
	if body_triangles != EXPECTED_BODY_TRIANGLES:
		_fail("Expected %d soldier body triangles, received %d." % [EXPECTED_BODY_TRIANGLES, body_triangles])
		return

	if not is_equal_approx(body.scale.x, 0.90) or not is_equal_approx(body.rotation.y, PI):
		_fail("The player body scale or forward orientation is incorrect.")
		return
	var character_forward := -player.global_transform.basis.z.normalized()
	var model_forward := (body.global_transform.basis * Vector3.BACK).normalized()
	if model_forward.dot(character_forward) < 0.999:
		_fail("The soldier's anatomical front does not face the player's movement direction.")
		return

	for bone_name in [
		"mixamorig_Spine",
		"mixamorig_Spine1",
		"mixamorig_Spine2",
		"mixamorig_Neck",
		"mixamorig_Head",
		"mixamorig_LeftShoulder",
		"mixamorig_LeftArm",
		"mixamorig_RightShoulder",
		"mixamorig_RightArm"
	]:
		var bone_index := skeleton.find_bone(bone_name)
		if bone_index < 0 or not skeleton.get_bone_pose_scale(bone_index).is_equal_approx(Vector3.ONE):
			_fail("The anatomical body bone has a collapsed scale: %s." % bone_name)
			return

	if body_mesh.layers != 2:
		_fail("The complete player body mesh is not assigned to the third-person render layer.")
		return

	for animation_name in [
		"idle",
		"walk",
		"run",
		"sprint",
		"crouch_idle",
		"crouch_walk",
		"jump"
	]:
		if not body_animation_player.has_animation(animation_name):
			_fail("The player body is missing animation: %s." % animation_name)
			return
		if body_animation_player.get_animation(animation_name).loop_mode != Animation.LOOP_LINEAR:
			_fail("The player body animation does not loop: %s." % animation_name)
			return

	for animation_name in ["jump_start", "jump_land"]:
		if not body_animation_player.has_animation(animation_name):
			_fail("The player body is missing animation: %s." % animation_name)
			return
		if body_animation_player.get_animation(animation_name).loop_mode != Animation.LOOP_NONE:
			_fail("The player body transition animation loops unexpectedly: %s." % animation_name)
			return

	if _find_primitive_view_mesh(player) != "":
		_fail("The player still contains a procedural box or capsule view mesh: %s." % _find_primitive_view_mesh(player))
		return

	var camera := player.get_node_or_null("PlayerBody/BamenMilitarySoldier/BamenMilitarySoldierRig/Skeleton3D/FirstPersonHeadAttachment/FirstPersonCamera") as Camera3D
	var head_attachment := player.get("_head_camera_attachment") as BoneAttachment3D
	if camera == null or head_attachment == null:
		_fail("The first-person camera or its head-bone attachment is missing.")
		return

	if camera.top_level or camera.get_parent() != head_attachment or head_attachment.get_parent() != skeleton:
		_fail("The first-person camera is not parented to the player's real head-bone attachment.")
		return
	if head_attachment.bone_name != "mixamorig_Head" or camera.cull_mask != 3:
		_fail("The camera attachment does not target mixamorig_Head or render the world and player body layers.")
		return
	var ads_hands_mesh := player.get("_ads_hands_mesh") as MeshInstance3D
	if ads_hands_mesh == null or ads_hands_mesh.mesh == null or ads_hands_mesh.mesh.get_surface_count() != 1:
		_fail("The first-person hand mesh is not built from a separate skinned mesh surface.")
		return
	if ads_hands_mesh.layers != 1 or ads_hands_mesh.visible or ads_hands_mesh.mesh.surface_get_name(0) != "Soldier_Skin":
		_fail("The first-person hand mesh does not isolate the Soldier_Skin surface on render layer 1.")
		return
	if ads_hands_mesh.skin != body_mesh.skin or ads_hands_mesh.skeleton != body_mesh.skeleton:
		_fail("The first-person hand mesh does not use the player's original skin and skeleton bindings.")
		return

	player.call("_update_look_skeleton")
	player.call("_update_first_person_camera_pose")
	var script_constants: Dictionary = player.get_script().get_script_constant_map()
	var face_surface_point: Vector3 = script_constants["HEAD_FACE_SURFACE_POINT"]
	var face_camera_clearance: float = script_constants["HEAD_FACE_CAMERA_CLEARANCE"]
	var head_transform := skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_Head"))
	var head_basis := head_transform.basis.orthonormalized()
	var expected_camera_position := head_transform * face_surface_point + head_basis.z * face_camera_clearance
	if camera.global_position.distance_to(expected_camera_position) > 0.003:
		_fail("The first-person camera is not positioned outside the facial surface anchor.")
		return
	var camera_forward := -camera.global_transform.basis.z.normalized()
	if camera_forward.dot(character_forward) < 0.999:
		_fail("The first-person camera does not look along the player's anatomical forward direction.")
		return
	var camera_rest_position_player: Vector3 = player.to_local(camera.global_position)
	if camera_rest_position_player.y < 1.65 or camera_rest_position_player.y > 1.78 or camera_rest_position_player.z > -0.08:
		_fail("The first-person camera eye position is not on the front surface of the face.")
		return

	var spine_index := skeleton.find_bone("mixamorig_Spine2")
	if spine_index < 0:
		_fail("The player skeleton does not contain its upper torso bone.")
		return

	var spine_transform := skeleton.global_transform * skeleton.get_bone_global_pose(spine_index)
	var camera_position := player.to_local(camera.global_position)
	var spine_position := player.to_local(spine_transform.origin)
	var torso_forward_clearance := (camera_position - spine_position).dot(Vector3.FORWARD)
	if torso_forward_clearance < 0.12 or camera_position.y < spine_position.y + 0.20:
		_fail("The first-person camera intersects the upper torso volume.")
		return

	if player.find_child("FirstPersonArms", true, false) != null:
		_fail("The player still instantiates a separate first-person arm rig.")
		return

	for bone_name in [
		"mixamorig_LeftShoulder",
		"mixamorig_LeftArm",
		"mixamorig_LeftForeArm",
		"mixamorig_LeftHand",
		"mixamorig_RightShoulder",
		"mixamorig_RightArm",
		"mixamorig_RightForeArm",
		"mixamorig_RightHand",
		"mixamorig_LeftUpLeg",
		"mixamorig_LeftLeg",
		"mixamorig_LeftFoot",
		"mixamorig_RightUpLeg",
		"mixamorig_RightLeg",
		"mixamorig_RightFoot"
	]:
		var bone_index := skeleton.find_bone(bone_name)
		if bone_index < 0:
			_fail("The soldier anatomy is missing skeletal joint %s." % bone_name)
			return

	var weapon_models: Array = player.get("_weapon_models")
	var weapon_finger_targets: Array = player.get("_weapon_finger_targets")
	if weapon_models.size() != 2 or weapon_finger_targets.size() != 2:
		_fail("The complete soldier rig is not connected to both weapon models and their fingertip contact maps.")
		return

	player.call("_update_weapon_pose")
	var left_shoulder_index := skeleton.find_bone("mixamorig_LeftArm")
	var left_elbow_index := skeleton.find_bone("mixamorig_LeftForeArm")
	var left_wrist_index := skeleton.find_bone("mixamorig_LeftHand")
	var right_shoulder_index := skeleton.find_bone("mixamorig_RightArm")
	var right_elbow_index := skeleton.find_bone("mixamorig_RightForeArm")
	var right_wrist_index := skeleton.find_bone("mixamorig_RightHand")
	var left_shoulder_position: Vector3 = player.to_local(skeleton.global_transform * skeleton.get_bone_global_pose(left_shoulder_index).origin)
	var left_elbow_position: Vector3 = player.to_local(skeleton.global_transform * skeleton.get_bone_global_pose(left_elbow_index).origin)
	var left_wrist_position: Vector3 = player.to_local(skeleton.global_transform * skeleton.get_bone_global_pose(left_wrist_index).origin)
	var right_shoulder_position: Vector3 = player.to_local(skeleton.global_transform * skeleton.get_bone_global_pose(right_shoulder_index).origin)
	var right_elbow_position: Vector3 = player.to_local(skeleton.global_transform * skeleton.get_bone_global_pose(right_elbow_index).origin)
	var right_wrist_position: Vector3 = player.to_local(skeleton.global_transform * skeleton.get_bone_global_pose(right_wrist_index).origin)
	var player_forward: Vector3 = -player.global_transform.basis.z.normalized()
	if (left_wrist_position - left_shoulder_position).dot(player_forward) < 0.10 or (right_wrist_position - right_shoulder_position).dot(player_forward) < 0.10:
		_fail("The soldier's weapon-holding arms do not extend in front of the anatomical shoulder line.")
		return
	if left_elbow_position.x >= 0.0 or right_elbow_position.x <= 0.0:
		_fail("The soldier's elbows cross the body's centerline instead of bending outward.")
		return
	for hand_bone_name in ["mixamorig_LeftHand", "mixamorig_RightHand"]:
		var hand_bone_index := skeleton.find_bone(hand_bone_name)
		var hand_rotation := skeleton.get_bone_pose_rotation(hand_bone_index)
		if hand_rotation.angle_to(Quaternion.IDENTITY) > deg_to_rad(30.0):
			_fail("The relaxed player pose twists the %s wrist away from its neutral orientation." % hand_bone_name)
			return
	var finger_contact_error := _verify_palm_contacts(player, skeleton, 0.01)
	if finger_contact_error != "":
		_fail(finger_contact_error)
		return
	finger_contact_error = _verify_finger_contacts(player, skeleton, 0.012)
	if finger_contact_error != "":
		_fail(finger_contact_error)
		return

	var weapon_base_scales: Array = player.get("_weapon_base_scales")
	if weapon_base_scales.size() != 2:
		_fail("The soldier weapon alignment does not store both authored weapon scales.")
		return
	for weapon_index in range(weapon_models.size()):
		var weapon := weapon_models[weapon_index] as Node3D
		var weapon_scale := weapon.global_transform.basis.get_scale()
		if absf(weapon_scale.x - weapon_base_scales[weapon_index]) > 0.0001 or absf(weapon_scale.y - weapon_base_scales[weapon_index]) > 0.0001 or absf(weapon_scale.z - weapon_base_scales[weapon_index]) > 0.0001:
			_fail("The soldier hand alignment changes the authored scale of weapon %s." % weapon.name)
			return


	var weapon_attachment := player.get("_weapon_attachment") as Node3D
	if weapon_attachment == null or weapon_attachment.name != "WeaponPoseAttachment":
		_fail("The weapon pose attachment is missing from the player.")
		return
	var ak74 := weapon_attachment.get_node_or_null("AK74M") as Node3D
	var ak12 := weapon_attachment.get_node_or_null("AK12") as Node3D
	if ak74 == null or ak12 == null:
		_fail("Both first-person rifles must be present under the separate weapon pose attachment.")
		return

	var ak74_bounds := _get_hierarchy_world_bounds(ak74)
	var ak12_bounds := _get_hierarchy_world_bounds(ak12)
	var ak74_weapon_bounds := _get_hierarchy_bounds_in_space(ak74, weapon_attachment)
	var ak12_weapon_bounds := _get_hierarchy_bounds_in_space(ak12, weapon_attachment)
	var ak74_camera_bounds := _get_hierarchy_bounds_in_space(ak74, camera)
	var ak12_camera_bounds := _get_hierarchy_bounds_in_space(ak12, camera)
	if ak74_camera_bounds.position.z > -0.20:
		_fail("The AK-74M does not extend far enough into the camera's forward view.")
		return
	if ak12_camera_bounds.position.z > -0.20:
		_fail("The AK-12 does not extend far enough into the camera's forward view.")
		return
	var weapon_grip_right_local: Array = player.get("_weapon_grip_right_local")
	var weapon_grip_left_local: Array = player.get("_weapon_grip_left_local")
	var weapon_grip_right: Array = player.get("_weapon_grip_right")
	var weapon_grip_left: Array = player.get("_weapon_grip_left")
	var ak74_right_contact := _nearest_vertex_distance(ak74, weapon_grip_right_local[0])
	var ak74_left_contact := _nearest_vertex_distance(ak74, weapon_grip_left_local[0])
	var ak12_right_contact := _nearest_vertex_distance(ak12, weapon_grip_right_local[1])
	var ak12_left_contact := _nearest_vertex_distance(ak12, weapon_grip_left_local[1])
	if ak74_right_contact > 0.025 or ak74_left_contact > 0.025:
		_fail("The resolved AK-74M grip anchors are too far from the pistol grip or handguard surfaces.")
		return
	if ak12_right_contact * ak12.scale.x > 0.025 or ak12_left_contact * ak12.scale.x > 0.025:
		_fail("The resolved AK-12 grip anchors are too far from the pistol grip or handguard surfaces.")
		return
	if ak74_weapon_bounds.size.z < 0.90 or ak74_weapon_bounds.size.z > 1.00:
		_fail("The AK-74M does not retain its real-world length: %.3f m." % ak74_weapon_bounds.size.z)
		return
	if ak12_weapon_bounds.size.z < 0.90 or ak12_weapon_bounds.size.z > 1.00:
		_fail("The AK-12 does not retain its real-world length: %.3f m." % ak12_weapon_bounds.size.z)
		return

	var ak12_barrel_forward: Vector3 = ak12.quaternion * Vector3.UP
	var ak12_magazine_direction: Vector3 = ak12.quaternion * Vector3.BACK
	if ak12_barrel_forward.dot(Vector3.FORWARD) < 0.99:
		_fail("The AK-12 barrel is not aligned with the camera forward axis.")
		return
	if ak12_magazine_direction.dot(Vector3.DOWN) < 0.99:
		_fail("The AK-12 magazine is not oriented down from the receiver.")
		return

	var soldier_group := battlefield.get_node_or_null("SoldierActors") as Node3D
	if soldier_group == null or soldier_group.get_child_count() != 2:
		_fail("The battlefield does not contain both skeletal soldier actors.")
		return
	for actor in soldier_group.get_children():
		var actor_body := actor.get_node_or_null("SoldierBody") as Node3D
		var actor_skeleton := actor_body.get_node_or_null("BamenMilitarySoldier/BamenMilitarySoldierRig/Skeleton3D") as Skeleton3D if actor_body != null else null
		var actor_animation_player := actor_body.get_node_or_null("AnimationPlayer") as AnimationPlayer if actor_body != null else null
		if actor_skeleton == null or actor_skeleton.get_bone_count() != 78 or actor_animation_player == null:
			_fail("A battlefield soldier is missing its complete skeletal body or animation player.")
			return
		if actor_animation_player.current_animation not in ["idle", "walk", "aim_idle", "aim_run"]:
			_fail("A battlefield soldier is not playing a supported AI locomotion animation.")
			return

	var patrol_actor := soldier_group.get_node_or_null("TrenchPatrol") as Node3D
	var patrol_body := patrol_actor.get_node_or_null("SoldierBody") as Node3D if patrol_actor != null else null
	var patrol_ai := patrol_actor.get_node_or_null("SoldierAI") as Node if patrol_actor != null else null
	if patrol_actor == null or patrol_body == null or patrol_ai == null:
		_fail("The battlefield patrol soldier is missing its body or AI controller.")
		return
	patrol_ai.set_process(false)
	var patrol_forward := (patrol_body.global_transform.basis * Vector3.BACK).normalized()
	if patrol_forward.dot(Vector3.BACK) < 0.999:
		_fail("The trench patrol does not face its positive-Z waypoint.")
		return
	var patrol_points: Array = patrol_ai.get("_patrol_points")
	if patrol_points.size() != 2:
		_fail("The trench patrol does not have its two authored route endpoints.")
		return
	patrol_actor.global_position = patrol_points[1]
	patrol_ai.set("_patrol_target_index", 1)
	patrol_ai.call("_update_ai", 0.1)
	patrol_forward = (patrol_body.global_transform.basis * Vector3.BACK).normalized()
	if patrol_forward.dot(Vector3.FORWARD) < 0.999:
		_fail("The trench patrol does not face its negative-Z waypoint after reaching the route endpoint.")
		return

	var floor_boards := get_nodes_in_group("textured_floor_boards")
	if floor_boards.size() != EXPECTED_FLOOR_BOARD_COUNT:
		_fail("Expected %d textured trench floor boards, received %d." % [EXPECTED_FLOOR_BOARD_COUNT, floor_boards.size()])
		return
	for board in floor_boards:
		var board_mesh := board as MeshInstance3D
		var board_material := board_mesh.material_override as StandardMaterial3D if board_mesh != null else null
		var board_geometry := board_mesh.mesh as BoxMesh if board_mesh != null else null
		if board_material == null or board_geometry == null:
			_fail("A trench floor board is missing its textured material or box geometry.")
			return
		if not (board_material.albedo_texture is NoiseTexture2D) or not board_material.normal_enabled:
			_fail("A trench floor board is missing its generated albedo or normal texture.")
			return
		if not (board_material.normal_texture is NoiseTexture2D):
			_fail("A trench floor board is missing its generated normal map.")
			return
		var board_surface_y: float = board.position.y + board_geometry.size.y * 0.5
		if absf(board_surface_y - (-1.75)) > 0.0001:
			_fail("A trench floor board is not flush with the collision floor.")
			return

	player.set("velocity", Vector3(1.0, 0.0, 0.0))
	player.call("_update_player_animation")
	if body_animation_player.current_animation != "walk":
		_fail("Player horizontal movement does not select the relaxed walking animation.")
		return

	var head_index_for_walk := skeleton.find_bone("mixamorig_Head")
	var head_before_walk := skeleton.global_transform * skeleton.get_bone_global_pose(head_index_for_walk)
	var head_basis_before_walk := head_before_walk.basis.orthonormalized()
	var camera_anchor_before_walk := head_before_walk.affine_inverse() * camera.global_position
	body_animation_player.advance(0.25)
	player.call("_process", 1.0 / 60.0)
	var head_after_walk := skeleton.global_transform * skeleton.get_bone_global_pose(head_index_for_walk)
	var head_basis_after_walk := head_after_walk.basis.orthonormalized()
	var camera_anchor_after_walk := head_after_walk.affine_inverse() * camera.global_position
	if head_after_walk.origin.distance_to(head_before_walk.origin) < 0.005:
		_fail("The animated head does not move with the player's walking cycle.")
		return
	if Quaternion(head_basis_before_walk).angle_to(Quaternion(head_basis_after_walk)) > deg_to_rad(0.25):
		_fail("The player's head orientation is not stabilized against the walking animation.")
		return
	if camera_anchor_after_walk.distance_to(camera_anchor_before_walk) > 0.003:
		_fail("The first-person camera does not remain attached to the facial surface point.")
		return
	if Quaternion(camera.global_transform.basis.orthonormalized()).angle_to(Quaternion(player.global_transform.basis.orthonormalized())) > deg_to_rad(0.05):
		_fail("The first-person camera orientation differs from the player-root look direction.")
		return

	player.set("_is_sprinting", true)
	player.set("velocity", Vector3(4.0, 0.0, 0.0))
	player.call("_update_player_animation")
	if body_animation_player.current_animation != "sprint":
		_fail("Left Shift sprint movement does not select the relaxed sprinting animation.")
		return

	player.set("_is_sprinting", false)
	player.set("_is_crouching", true)
	player.set("_crouch_blend", 1.0)
	player.set("velocity", Vector3(1.0, 0.0, 0.0))
	player.call("_update_player_animation")
	if body_animation_player.current_animation != "crouch_walk":
		_fail("Left Ctrl crouch movement does not select the crouched walking animation.")
		return

	player.set("velocity", Vector3.ZERO)
	player.call("_update_player_animation")
	if body_animation_player.current_animation != "crouch_idle":
		_fail("Crouch idle does not select the crouched idle animation.")
		return
	body_animation_player.advance(0.25)
	player.call("_update_look_skeleton")
	player.call("_update_first_person_camera_pose")
	var crouch_camera_position := player.to_local(camera.global_position)
	var crouch_head_transform := skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_Head"))
	var crouch_camera_expected := crouch_head_transform * face_surface_point + crouch_head_transform.basis.orthonormalized().z * face_camera_clearance
	if camera_rest_position_player.y - crouch_camera_position.y < 0.35:
		_fail("The face-anchored camera does not lower with the head during crouching.")
		return
	if camera.global_position.distance_to(crouch_camera_expected) > 0.003:
		_fail("The crouched camera does not remain outside the facial surface.")
		return

	player.set("_is_crouching", false)
	player.set("_crouch_blend", 0.0)
	player.call("_update_player_animation")
	if body_animation_player.current_animation != "idle":
		_fail("Player idle movement does not select the aimed idle animation.")
		return

	var game_settings := root.get_node("GameSettings")
	if game_settings.get_keyboard_binding_display("player_crouch") not in ["Ctrl", "Control"]:
		_fail("Left Ctrl is not registered as the default crouch key.")
		return
	if game_settings.get_keyboard_binding_display("player_sprint") != "Shift":
		_fail("Left Shift is not registered as the default sprint key.")
		return

	Input.action_press("player_crouch")
	player.call("_physics_process", 1.0 / 60.0)
	if not player.get("_is_crouching") or (player.get("_collision_capsule") as CapsuleShape3D).height >= 1.8:
		_fail("Holding Left Ctrl does not lower the player capsule into the crouched state.")
		return
	Input.action_release("player_crouch")

	Input.action_press("player_sprint")
	player.call("_physics_process", 1.0 / 60.0)
	if not player.get("_is_sprinting"):
		_fail("Holding Left Shift does not activate sprint movement.")
		return
	Input.action_release("player_sprint")

	player.set("velocity", Vector3.ZERO)
	Input.action_press("player_move_forward")
	player.call("_physics_process", 1.0 / 60.0)
	var speed_after_acceleration := Vector2(player.velocity.x, player.velocity.z).length()
	if Vector3(player.velocity.x, 0.0, player.velocity.z).normalized().dot(-player.global_transform.basis.z.normalized()) < 0.999:
		_fail("Forward movement does not follow the soldier's anatomical front direction.")
		return
	Input.action_release("player_move_forward")
	player.call("_physics_process", 1.0 / 60.0)
	var speed_after_release := Vector2(player.velocity.x, player.velocity.z).length()
	var walk_speed := float(player.get_script().get_script_constant_map()["WALK_SPEED"])
	if speed_after_acceleration <= 0.0 or speed_after_acceleration >= walk_speed or speed_after_release <= 0.0 or speed_after_release >= speed_after_acceleration:
		_fail("Ground movement does not accelerate and decelerate gradually.")
		return

	var status_bars: Dictionary = player.get("_status_bars")
	var status_values: Dictionary = player.get("_status_values")
	var status_emblem := player.get("_status_emblem") as Control
	if status_bars.size() != 3 or status_values.size() != 3 or status_emblem == null:
		_fail("The survival HUD does not contain health, fatigue, hunger, and the character pose preview.")
		return
	var preview_body := status_emblem.get("_preview_body") as Node3D
	var preview_skeleton := status_emblem.get("_preview_skeleton") as Skeleton3D
	var preview_camera := status_emblem.get("_preview_camera") as Camera3D
	var preview_viewport := status_emblem.get_node_or_null("PlayerPreviewContainer/PlayerPreviewViewport") as SubViewport
	if preview_body == null or preview_skeleton == null or preview_camera == null or preview_viewport == null or preview_skeleton.get_bone_count() != skeleton.get_bone_count():
		_fail("The upper-right HUD does not contain a complete 3D copy of the player's skeletal rig.")
		return
	if not preview_viewport.own_world_3d or preview_viewport.world_3d == player.get_world_3d():
		_fail("The HUD player preview shares the battlefield World3D and can appear in the trench.")
		return
	if preview_body.position.distance_to(Vector3.ZERO) > 0.0001 or absf(preview_body.rotation.y - PI) > 0.0001 or preview_body.scale.distance_to(Vector3.ONE * 0.90) > 0.0001:
		_fail("The 3D player preview root is not stationary at its fixed side-view transform.")
		return
	var preview_mesh := preview_body.get_node("BamenMilitarySoldier/BamenMilitarySoldierRig/Skeleton3D/BamenMilitarySoldierMesh") as MeshInstance3D
	if preview_mesh == null or preview_camera.size < preview_mesh.get_aabb().size.y * preview_body.scale.y + 0.5:
		_fail("The 3D player preview camera does not leave enough vertical room for the full soldier model.")
		return
	var preview_forward: Vector3 = (preview_body.global_transform.basis * Vector3.FORWARD).normalized()
	if preview_camera.global_transform.basis.x.dot(preview_forward) >= -0.95:
		_fail("The player pose preview does not face left in its side-view camera.")
		return
	var preview_weapons: Array = status_emblem.get("_preview_weapons")
	if preview_weapons.size() != weapon_models.size() or status_emblem.get("_source_body") != body:
		_fail("The HUD preview does not contain a weapon copy for each live player rifle.")
		return
	status_emblem.call("sync_pose")
	if not (preview_weapons[0] as Node3D).visible or (preview_weapons[1] as Node3D).visible:
		_fail("The HUD preview does not display the active AK-74M exclusively.")
		return
	for weapon_index in range(weapon_models.size()):
		var source_weapon := weapon_models[weapon_index] as Node3D
		var preview_weapon := preview_weapons[weapon_index] as Node3D
		var expected_preview_transform := body.global_transform.affine_inverse() * source_weapon.global_transform
		if preview_weapon.get_parent() != preview_body or not preview_weapon.transform.is_equal_approx(expected_preview_transform):
			_fail("The HUD preview weapon %s is not aligned with the live character pose." % source_weapon.name)
			return
	player.call("_switch_weapon", 1)
	status_emblem.call("sync_pose")
	if (preview_weapons[0] as Node3D).visible or not (preview_weapons[1] as Node3D).visible:
		_fail("The HUD preview does not switch to the active AK-12 model.")
		return
	player.call("_switch_weapon", 0)
	status_emblem.call("sync_pose")
	var preview_pose_error := _verify_preview_pose(skeleton, preview_skeleton)
	if preview_pose_error != "":
		_fail(preview_pose_error)
		return
	for status_key in ["health", "fatigue", "hunger"]:
		if not status_bars.has(status_key) or not status_values.has(status_key):
			_fail("The survival HUD is missing its %s meter." % status_key)
			return

	player.call("set_survival_status", 72.0, 44.0, 61.0)
	if absf((status_bars["health"] as ProgressBar).value - 72.0) > 0.001 or absf((status_bars["fatigue"] as ProgressBar).value - 44.0) > 0.001 or absf((status_bars["hunger"] as ProgressBar).value - 61.0) > 0.001:
		_fail("The survival meters do not display their current health, fatigue, and hunger values.")
		return

	var expected_condition_colors: Array[Color] = [
		Color(0.78, 0.56, 0.43, 1.0),
		Color(1.0, 0.12, 0.08, 1.0),
		Color(0.18, 0.54, 1.0, 1.0),
		Color(0.34, 1.0, 0.12, 1.0),
		Color(0.30, 0.32, 0.32, 1.0)
	]
	for condition in range(5):
		player.call("set_character_condition", condition)
		var actual_condition_color: Color = status_emblem.call("_get_condition_color")
		if int(status_emblem.get("_condition")) != condition or not actual_condition_color.is_equal_approx(expected_condition_colors[condition]):
			_fail("The character condition emblem has an incorrect state or color for condition %d." % condition)
			return

	player.call("set_character_condition", 1)
	player.call("apply_damage", 20.0, Vector2(0.25, 0.70))
	if absf(float(player.get("_health")) - 52.0) > 0.001 or absf(float(status_emblem.get("_hit_flash_strength")) - 1.0) > 0.001:
		_fail("Damage does not reduce health and start the localized radial hit flash.")
		return

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player.set("_discard_next_mouse_motion", true)
	var initial_mouse_motion := InputEventMouseMotion.new()
	initial_mouse_motion.relative = Vector2(180.0, 180.0)
	player.call("_unhandled_input", initial_mouse_motion)
	if absf(player.get("_camera_pitch")) > 0.0001 or absf(player.rotation.y) > 0.0001 or player.get("_discard_next_mouse_motion"):
		_fail("The first mouse motion after cursor capture changes the initial camera orientation.")
		return

	var look_bone_names: Array[String] = [
		"mixamorig_Spine",
		"mixamorig_Spine1",
		"mixamorig_Spine2",
		"mixamorig_Neck",
		"mixamorig_Head"
	]
	var look_rest_rotations: Dictionary = {}
	for bone_name in look_bone_names:
		look_rest_rotations[bone_name] = skeleton.get_bone_pose_rotation(skeleton.find_bone(bone_name))
	var weapon_basis_before_pitch := ak74.global_transform.basis.orthonormalized()

	player.call("_apply_mouse_look", Vector2(0.0, 120.0))
	player.call("_process", 1.0 / 60.0)
	var look_down_forward: Vector3 = -camera.global_transform.basis.z
	if player.get("_camera_pitch") >= 0.0 or look_down_forward.y >= -0.15:
		_fail("Looking down does not pitch the head and camera downward.")
		return
	var current_head_transform := skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_Head"))
	var head_forward_down := current_head_transform.basis.orthonormalized().z.normalized()
	if head_forward_down.dot(camera.global_transform.basis.z.normalized()) > -0.98:
		_fail("Looking down rotates the preview soldier's head opposite to the camera gaze.")
		return
	var head_transform_after_look_down := skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_Head"))
	var camera_down_position := head_transform_after_look_down * face_surface_point + head_transform_after_look_down.basis.orthonormalized().z * face_camera_clearance
	if camera.global_position.distance_to(camera_down_position) > 0.003:
		_fail("Looking down moves the camera away from the facial surface anchor.")
		return
	var weapon_basis_after_look_down := ak74.global_transform.basis.orthonormalized()
	var hip_weapon_pitch_down := Quaternion(weapon_basis_before_pitch).angle_to(Quaternion(weapon_basis_after_look_down))
	if hip_weapon_pitch_down < deg_to_rad(4.0) or hip_weapon_pitch_down > deg_to_rad(12.0):
		_fail("Hip-fire weapon orientation does not follow the anatomical upper-torso bend while looking down.")
		return

	var look_down_palm_error := _verify_palm_contacts(player, skeleton, 0.01)
	if look_down_palm_error != "":
		_fail("Looking down breaks the soldier hand contacts with the weapon: %s" % look_down_palm_error)
		return
	var left_shoulder_after_look_down := player.to_local(skeleton.global_transform * skeleton.get_bone_global_pose(left_shoulder_index).origin)
	var left_elbow_after_look_down := player.to_local(skeleton.global_transform * skeleton.get_bone_global_pose(left_elbow_index).origin)
	var left_wrist_after_look_down := player.to_local(skeleton.global_transform * skeleton.get_bone_global_pose(left_wrist_index).origin)
	var right_shoulder_after_look_down := player.to_local(skeleton.global_transform * skeleton.get_bone_global_pose(right_shoulder_index).origin)
	var right_elbow_after_look_down := player.to_local(skeleton.global_transform * skeleton.get_bone_global_pose(right_elbow_index).origin)
	var right_wrist_after_look_down := player.to_local(skeleton.global_transform * skeleton.get_bone_global_pose(right_wrist_index).origin)
	if left_elbow_after_look_down.x >= 0.0 or right_elbow_after_look_down.x <= 0.0:
		_fail("Looking down moves an elbow across the body's anatomical centerline.")
		return
	if (left_wrist_after_look_down - left_shoulder_after_look_down).dot(player_forward) < 0.10 or (right_wrist_after_look_down - right_shoulder_after_look_down).dot(player_forward) < 0.10:
		_fail("Looking down moves a weapon-holding wrist behind the anatomical shoulder line.")
		return
	for bone_name in look_bone_names:
		var bone_index := skeleton.find_bone(bone_name)
		var current_rotation := skeleton.get_bone_pose_rotation(bone_index)
		if look_rest_rotations[bone_name].angle_to(current_rotation) < 0.005:
			_fail("Looking down does not rotate the anatomical look chain bone: %s." % bone_name)
			return

	player.call("_apply_mouse_look", Vector2(0.0, -240.0))
	player.call("_process", 1.0 / 60.0)
	var look_up_forward: Vector3 = -camera.global_transform.basis.z
	if player.get("_camera_pitch") <= 0.0 or look_up_forward.y <= 0.15:
		_fail("Looking up does not extend the spine, neck, and head toward the sky.")
		return
	var head_transform_after_look_up := skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("mixamorig_Head"))
	var head_forward_up := head_transform_after_look_up.basis.orthonormalized().z.normalized()
	if head_forward_up.dot(camera.global_transform.basis.z.normalized()) > -0.98:
		_fail("Looking up rotates the preview soldier's head opposite to the camera gaze.")
		return
	var camera_up_position := head_transform_after_look_up * face_surface_point + head_transform_after_look_up.basis.orthonormalized().z * face_camera_clearance
	if camera.global_position.distance_to(camera_up_position) > 0.003:
		_fail("Looking up moves the camera away from the facial surface anchor.")
		return
	var weapon_basis_after_look_up := ak74.global_transform.basis.orthonormalized()
	var hip_weapon_pitch_range := Quaternion(weapon_basis_after_look_down).angle_to(Quaternion(weapon_basis_after_look_up))
	if hip_weapon_pitch_range < deg_to_rad(12.0) or hip_weapon_pitch_range > deg_to_rad(22.0):
		_fail("Hip-fire weapon orientation does not follow the full anatomical torso pitch range.")
		return

	if _verify_palm_contacts(player, skeleton, 0.01) != "":
		_fail("Looking up breaks the soldier hand contacts with the weapon.")
		return

	player.call("_apply_mouse_look", Vector2(0.0, 120.0))
	player.call("_process", 1.0 / 60.0)
	if absf(player.get("_camera_pitch")) > 0.0001 or absf((-camera.global_transform.basis.z).y) > 0.001:
		_fail("Returning the mouse to neutral does not restore the anatomical head pose.")
		return

	var aim_press := InputEventMouseButton.new()
	aim_press.button_index = MOUSE_BUTTON_RIGHT
	aim_press.pressed = true
	player.call("_unhandled_input", aim_press)
	player.call("_process", 1.0)
	if not player.get("_aim_requested") or absf(camera.fov - 45.0) > 0.001:
		_fail("The first right mouse click does not enable the aimed camera state.")
		return
	if camera.cull_mask != 1 or not ads_hands_mesh.visible:
		_fail("Aiming does not hide the player body and show only the first-person hands and weapon.")
		return
	var ads_weapon_attachment := player.get("_weapon_attachment") as Node3D
	if ads_weapon_attachment == null or Quaternion(ads_weapon_attachment.global_transform.basis.orthonormalized()).angle_to(Quaternion(camera.global_transform.basis.orthonormalized())) > deg_to_rad(0.1):
		_fail("The ADS weapon attachment does not align with the exact camera look direction.")
		return
	player.call("_apply_mouse_look", Vector2(0.0, 45.0))
	player.call("_process", 1.0 / 60.0)
	if Quaternion(ads_weapon_attachment.global_transform.basis.orthonormalized()).angle_to(Quaternion(camera.global_transform.basis.orthonormalized())) > deg_to_rad(0.1):
		_fail("The weapon does not follow vertical camera motion while ADS is active.")
		return
	player.call("_apply_mouse_look", Vector2(0.0, -45.0))
	player.call("_process", 1.0 / 60.0)
	if _verify_palm_contacts(player, skeleton, 0.01) != "":
		_fail("The AK-74M does not remain aligned to both anatomical hands while aiming.")
		return
	finger_contact_error = _verify_finger_contacts(player, skeleton, 0.012)
	if finger_contact_error != "":
		_fail("AK-74M ADS finger contact: " + finger_contact_error)
		return

	var aim_release := InputEventMouseButton.new()
	aim_release.button_index = MOUSE_BUTTON_RIGHT
	aim_release.pressed = false
	player.call("_unhandled_input", aim_release)
	player.call("_process", 1.0)
	if not player.get("_aim_requested") or absf(camera.fov - 45.0) > 0.001:
		_fail("Releasing the right mouse button disables the latched aiming state.")
		return

	player.call("_unhandled_input", aim_press)
	player.call("_process", 1.0)
	if player.get("_aim_requested") or absf(camera.fov - 78.0) > 0.001 or camera.cull_mask != 3 or ads_hands_mesh.visible:
		_fail("The second right mouse click does not restore the full body view.")
		return

	var switch_to_ak12 := InputEventKey.new()
	switch_to_ak12.keycode = KEY_2
	switch_to_ak12.pressed = true
	player.call("_unhandled_input", switch_to_ak12)
	if player.get("_active_weapon_index") != 1 or ak74.visible or not ak12.visible:
		_fail("The AK-12 cannot be selected from the first-person weapon controls.")
		return

	var ak12_geometry := ak12.get_node("Geometry") as Node3D
	var expected_ak12_right: Vector3 = ak12.transform * weapon_grip_right_local[1]
	var expected_ak12_left: Vector3 = ak12.transform * weapon_grip_left_local[1]
	if weapon_grip_right[1].distance_to(expected_ak12_right) > 0.0001 or weapon_grip_left[1].distance_to(expected_ak12_left) > 0.0001:
		_fail("The AK-12 palm contacts do not follow its own receiver and handguard geometry.")
		return

	var ak12_grip_error := _verify_palm_contacts(player, skeleton, 0.01)
	if ak12_grip_error != "":
		_fail("The soldier hands do not hold the AK-12 at their anatomical palm anchors: " + ak12_grip_error)
		return

	finger_contact_error = _verify_finger_contacts(player, skeleton, 0.012)
	if finger_contact_error != "":
		_fail("AK-12 finger contact: " + finger_contact_error)
		return

	player.call("_unhandled_input", aim_press)
	player.call("_process", 1.0)
	if not player.get("_aim_requested") or absf(camera.fov - 45.0) > 0.001 or camera.cull_mask != 1 or not ads_hands_mesh.visible:
		_fail("The right mouse click does not enable AK-12 aiming mode and first-person hand visibility.")
		return
	if _verify_palm_contacts(player, skeleton, 0.01) != "":
		_fail("The soldier hands lose contact with the AK-12 while aiming.")
		return
	finger_contact_error = _verify_finger_contacts(player, skeleton, 0.012)
	if finger_contact_error != "":
		_fail("AK-12 ADS finger contact: " + finger_contact_error)
		return

	player.call("_unhandled_input", aim_release)
	player.call("_process", 1.0)
	if not player.get("_aim_requested") or absf(camera.fov - 45.0) > 0.001:
		_fail("Releasing the right mouse button disables AK-12 aiming mode.")
		return
	player.call("_unhandled_input", aim_press)
	player.call("_process", 1.0)
	if player.get("_aim_requested") or absf(camera.fov - 78.0) > 0.001 or camera.cull_mask != 3 or ads_hands_mesh.visible:
		_fail("The second right mouse click does not disable AK-12 aiming mode.")
		return

	var switch_to_ak74 := InputEventKey.new()
	switch_to_ak74.keycode = KEY_1
	switch_to_ak74.pressed = true
	player.call("_unhandled_input", switch_to_ak74)
	await process_frame
	if player.get("_active_weapon_index") != 0 or not ak74.visible or ak12.visible:
		_fail("The AK-74M cannot be selected from the first-person weapon controls.")
		return

	var ak74_grip_error := _verify_palm_contacts(player, skeleton, 0.01)
	if ak74_grip_error != "":
		_fail("The soldier hands do not return to the AK-74M grip anchors: " + ak74_grip_error)
		return
	finger_contact_error = _verify_finger_contacts(player, skeleton, 0.012)
	if finger_contact_error != "":
		_fail("AK-74M finger contact after switching back: " + finger_contact_error)
		return



	var jump_event := InputEventKey.new()
	jump_event.keycode = KEY_SPACE
	jump_event.physical_keycode = KEY_SPACE
	jump_event.pressed = true
	player.call("_unhandled_input", jump_event)
	if not player.get("_jump_requested"):
		_fail("The Space key does not queue a jump request.")
		return
	if not player.is_on_floor():
		_fail("The player did not settle on the trench floor before the jump test.")
		return

	player.call("_physics_process", 1.0 / 60.0)
	if not player.get("_is_jumping") or player.velocity.y <= 0.0:
		_fail("The Space key does not start an upward player jump.")
		return

	body_animation_player.advance(0.35)
	player.call("_update_player_animation")
	if body_animation_player.current_animation != "jump":
		_fail("The airborne player does not transition from jump_start to the looping jump animation.")
		return
	status_emblem.call("sync_pose")
	preview_pose_error = _verify_preview_pose(skeleton, preview_skeleton)
	if preview_pose_error != "":
		_fail(preview_pose_error)
		return
	if preview_body.position.distance_to(Vector3.ZERO) > 0.0001 or absf(preview_body.rotation.y - PI) > 0.0001:
		_fail("The 3D preview translates or rotates its root during the jump animation.")
		return

	print("Full player body, hands, environment, and input verification passed.")
	print("Player body: 78 bones, 11,104 triangles, 11 material surfaces")
	print("Player skeletal locomotion: relaxed idle, walk, sprint, crouch_idle, crouch_walk")
	print("Movement: smoothed acceleration/deceleration, Left Ctrl crouch, Left Shift sprint")
	print("Player jump sequence: blended jump_start, jump, jump_land")
	print("Soldier model: 78 skeletal bones, 11,104 skinned triangles, 11 material surfaces")
	print("Arms and legs: shoulder, upper arm, forearm, wrist, hips, knees, and ankles use the same soldier skeleton")
	print("Hands: relaxed idle wrist orientation with ten articulated finger chains solved against weapon mesh contacts")
	print("Hand alignment: both anatomical palm centers remain within 10 mm of their rifle grip contacts")
	print("Head camera: BoneAttachment3D on mixamorig_Head, facial surface clearance %.3f m" % face_camera_clearance)
	print("Head and torso pose: distributed anatomical mouse pitch across spine, neck, and head while stabilizing the facial camera anchor")
	print("Weapon pose: hip fire follows the upper torso; ADS follows the camera look direction")
	print("Camera visibility: hip fire renders the full body; ADS renders the world, isolated skinned hands, and active weapon")
	print("Survival HUD: health, fatigue, hunger, live side-view 3D player and active rifle preview, five condition colors, localized hit flash")
	print("Weapon lengths: AK-74M %.3f m, AK-12 %.3f m" % [ak74_weapon_bounds.size.z, ak12_weapon_bounds.size.z])
	print("AK-74M grip-to-surface: right %.3f m, left %.3f m" % [ak74_right_contact, ak74_left_contact])
	print("AK-12 grip-to-surface: right %.3f m, left %.3f m" % [ak12_right_contact * ak12.scale.x, ak12_left_contact * ak12.scale.x])
	print("ADS: right mouse click toggles FOV %.1f/%.1f, body visibility, isolated hands, and camera-aligned weapon pose" % [78.0, 45.0])
	print("Jump: Space, vertical launch speed %.1f m/s" % player.get_script().get_script_constant_map().get("JUMP_VELOCITY", 0.0))
	print("Battlefield soldiers: 2 animated skeletal actors")
	print("Trench boards: %d textured boards flush with the ground collision" % floor_boards.size())
	print("Weapon selection: 1 = AK-74M, 2 = AK-12")
	quit(0)


## Merges imported weapon mesh bounds in world space, excluding runtime muzzle effects.
func _get_hierarchy_world_bounds(node: Node3D) -> AABB:
	var result := AABB()
	var first := true
	for mesh_instance in _collect_mesh_instances(node):
		var bounds: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
		if first:
			result = bounds
			first = false
		else:
			result = result.merge(bounds)
	return result


## Merges imported weapon mesh bounds in a reference coordinate space, excluding runtime muzzle effects.
func _get_hierarchy_bounds_in_space(node: Node3D, reference: Node3D) -> AABB:
	var result := AABB()
	var initialized := false
	var reference_inverse := reference.global_transform.affine_inverse()
	for mesh_instance in _collect_mesh_instances(node):
		var mesh_transform := reference_inverse * mesh_instance.global_transform
		var bounds: AABB = mesh_transform * mesh_instance.get_aabb()
		if initialized:
			result = result.merge(bounds)
		else:
			result = bounds
			initialized = true
	return result


## Finds the shortest distance from a weapon grip point to any imported mesh vertex.
func _nearest_vertex_distance(node: Node3D, target: Vector3) -> float:
	var nearest_distance := INF
	var root_inverse := node.global_transform.affine_inverse()
	for mesh_instance in _collect_mesh_instances(node):
		var mesh_transform := root_inverse * mesh_instance.global_transform
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			var arrays := mesh_instance.mesh.surface_get_arrays(surface_index)
			var vertices := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
			for vertex in vertices:
				var point: Vector3 = mesh_transform * vertex
				nearest_distance = minf(nearest_distance, point.distance_to(target))
	return nearest_distance


## Counts indexed and unindexed triangles across every surface of a mesh.
func _count_triangles(mesh: Mesh) -> int:
	var triangle_count := 0
	for surface_index in range(mesh.get_surface_count()):
		var arrays := mesh.surface_get_arrays(surface_index)
		var indices := arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
		if not indices.is_empty():
			triangle_count += indices.size() / 3
		else:
			var vertices := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
			triangle_count += vertices.size() / 3
	return triangle_count


## Collects imported geometry meshes while excluding the runtime muzzle effect hierarchy.
func _collect_mesh_instances(node: Node) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	if node.name == "MuzzleFlash":
		return result
	if node is MeshInstance3D:
		result.append(node as MeshInstance3D)
	for child in node.get_children():
		result.append_array(_collect_mesh_instances(child))
	return result


## Finds primitive box or capsule meshes used as player view-model anatomy.
func _find_primitive_view_mesh(node: Node) -> String:
	if node is MeshInstance3D:
		var mesh := (node as MeshInstance3D).mesh
		if mesh is BoxMesh or mesh is CapsuleMesh:
			return str(node.get_path())

	for child in node.get_children():
		var found_path := _find_primitive_view_mesh(child)
		if found_path != "":
			return found_path

	return ""


## Verifies both soldier palm centers against the active rifle's grip anchors in weapon attachment space.
func _verify_palm_contacts(player: CharacterBody3D, skeleton: Skeleton3D, tolerance: float) -> String:
	var active_weapon_index := int(player.get("_active_weapon_index"))
	var weapon_grip_right: Array = player.get("_weapon_grip_right")
	var weapon_grip_left: Array = player.get("_weapon_grip_left")
	if active_weapon_index < 0 or active_weapon_index >= weapon_grip_right.size() or active_weapon_index >= weapon_grip_left.size():
		return "The active weapon does not have both palm grip anchors."

	var weapon_attachment := player.get("_weapon_attachment") as Node3D
	if weapon_attachment == null:
		return "The player does not have a separate weapon pose attachment."

	var skeleton_to_weapon := weapon_attachment.global_transform.affine_inverse() * skeleton.global_transform
	for side in ["Right", "Left"]:
		var palm_skeleton: Vector3 = player.call("_get_hand_palm_center", side)
		var palm_weapon: Vector3 = skeleton_to_weapon * palm_skeleton
		var grip_weapon: Vector3 = weapon_grip_right[active_weapon_index] if side == "Right" else weapon_grip_left[active_weapon_index]
		var error := palm_weapon.distance_to(grip_weapon)
		if error > tolerance:
			return "%s palm misses the rifle grip by %.5f m." % [side, error]

	return ""


## Verifies all ten animated soldier fingertips against their active weapon surface contacts.
func _verify_finger_contacts(player: CharacterBody3D, skeleton: Skeleton3D, tolerance: float) -> String:
	var finger_targets: Dictionary = player.get("_finger_contact_targets")
	var weapon_models: Array = player.get("_weapon_models")
	var weapon_contact_maps: Array = player.get("_weapon_finger_targets")
	var active_weapon_index := int(player.get("_active_weapon_index"))
	if active_weapon_index < 0 or active_weapon_index >= weapon_models.size() or active_weapon_index >= weapon_contact_maps.size():
		return "The active weapon does not have a resolved fingertip contact map."

	var weapon := weapon_models[active_weapon_index] as Node3D
	var weapon_contact_map: Dictionary = weapon_contact_maps[active_weapon_index]
	var weapon_scale := weapon.global_transform.basis.get_scale().x
	var maximum_tip_error := 0.0
	var maximum_clearance_error := 0.0
	var right_contacts: Array[Vector3] = []
	var left_contacts: Array[Vector3] = []
	var finger_chains: Array = [
		["mixamorig_RightHandThumb1", "mixamorig_RightHandThumb2", "mixamorig_RightHandThumb3", "mixamorig_RightHandThumb4", "mixamorig_RightHandThumb4_end"],
		["mixamorig_RightHandIndex1", "mixamorig_RightHandIndex2", "mixamorig_RightHandIndex3", "mixamorig_RightHandIndex4", "mixamorig_RightHandIndex4_end"],
		["mixamorig_RightHandMiddle1", "mixamorig_RightHandMiddle2", "mixamorig_RightHandMiddle3", "mixamorig_RightHandMiddle4", "mixamorig_RightHandMiddle4_end"],
		["mixamorig_RightHandRing1", "mixamorig_RightHandRing2", "mixamorig_RightHandRing3", "mixamorig_RightHandRing4", "mixamorig_RightHandRing4_end"],
		["mixamorig_RightHandPinky1", "mixamorig_RightHandPinky2", "mixamorig_RightHandPinky3", "mixamorig_RightHandPinky4", "mixamorig_RightHandPinky4_end"],
		["mixamorig_LeftHandThumb1", "mixamorig_LeftHandThumb2", "mixamorig_LeftHandThumb3", "mixamorig_LeftHandThumb4", "mixamorig_LeftHandThumb4_end"],
		["mixamorig_LeftHandIndex1", "mixamorig_LeftHandIndex2", "mixamorig_LeftHandIndex3", "mixamorig_LeftHandIndex4", "mixamorig_LeftHandIndex4_end"],
		["mixamorig_LeftHandMiddle1", "mixamorig_LeftHandMiddle2", "mixamorig_LeftHandMiddle3", "mixamorig_LeftHandMiddle4", "mixamorig_LeftHandMiddle4_end"],
		["mixamorig_LeftHandRing1", "mixamorig_LeftHandRing2", "mixamorig_LeftHandRing3", "mixamorig_LeftHandRing4", "mixamorig_LeftHandRing4_end"],
		["mixamorig_LeftHandPinky1", "mixamorig_LeftHandPinky2", "mixamorig_LeftHandPinky3", "mixamorig_LeftHandPinky4", "mixamorig_LeftHandPinky4_end"]
	]

	for finger_chain in finger_chains:
		for joint_offset in range(finger_chain.size() - 1):
			var joint_name: String = finger_chain[joint_offset]
			var joint_index := skeleton.find_bone(joint_name)
			if joint_index < 0:
				return "The soldier finger rig is missing joint %s." % joint_name
			var joint_basis := skeleton.get_bone_global_pose(joint_index).basis
			if not joint_basis.is_finite() or absf(joint_basis.determinant() - 1.0) > 0.01:
				return "Finger joint %s has a non-orthonormal transform." % joint_name

		var tip_bone_name: String = finger_chain[-1]
		if not finger_targets.has(tip_bone_name) or not weapon_contact_map.has(tip_bone_name):
			return "The contact map is missing fingertip target %s." % tip_bone_name

		var tip_bone_index := skeleton.find_bone(tip_bone_name)
		if tip_bone_index < 0:
			return "The soldier skeleton is missing fingertip bone %s." % tip_bone_name

		var actual_tip := skeleton.get_bone_global_pose(tip_bone_index).origin
		var target_tip: Vector3 = finger_targets[tip_bone_name]
		var contact_error := actual_tip.distance_to(target_tip)
		maximum_tip_error = maxf(maximum_tip_error, contact_error)
		if contact_error > tolerance:
			return "Fingertip %s misses its surface contact by %.5f m (actual %s, target %s)." % [tip_bone_name, contact_error, actual_tip, target_tip]

		var target_weapon: Vector3 = weapon_contact_map[tip_bone_name]
		var hand_side := "Right" if tip_bone_name.begins_with("mixamorig_Right") else "Left"
		var surface_mesh_name := "Object_4"
		if active_weapon_index == 0:
			surface_mesh_name = "Handle_lowT__0" if hand_side == "Right" else "Forend_lowT__0"

		var surface: Dictionary = player.call(
			"_find_closest_mesh_surface_point",
			weapon,
			weapon,
			surface_mesh_name,
			target_weapon
		)
		if surface.is_empty():
			return "The weapon mesh %s has no surface for fingertip %s." % [surface_mesh_name, tip_bone_name]

		var surface_clearance: float = surface.distance * weapon_scale
		var clearance_error := absf(surface_clearance - 0.003)
		maximum_clearance_error = maxf(maximum_clearance_error, clearance_error)
		if clearance_error > 0.0015:
			return "Fingertip %s has a surface clearance of %.4f m instead of 0.003 m." % [tip_bone_name, surface_clearance]

		var weapon_attachment_contact: Vector3 = weapon.transform * target_weapon
		if hand_side == "Right":
			right_contacts.append(weapon_attachment_contact)
		else:
			left_contacts.append(weapon_attachment_contact)

	if finger_targets.size() != 10 or weapon_contact_map.size() != 10:
		return "Both hands must contain ten distinct fingertip targets."

	for contacts in [right_contacts, left_contacts]:
		for first_index in range(contacts.size()):
			for second_index in range(first_index + 1, contacts.size()):
				if contacts[first_index].distance_to(contacts[second_index]) < 0.002:
					return "Two fingers are assigned to the same weapon contact region."

	print(
		"Soldier finger contacts %s: 10 unique surface targets, maximum tip error %.3f mm, clearance error %.3f mm" % [
			weapon.name,
			maximum_tip_error * 1000.0,
			maximum_clearance_error * 1000.0
		]
	)
	return ""


## Compares every local bone transform between the live soldier and its stationary HUD preview.
func _verify_preview_pose(source_skeleton: Skeleton3D, preview_skeleton: Skeleton3D) -> String:
	if source_skeleton.get_bone_count() != preview_skeleton.get_bone_count():
		return "The 3D player preview has a different bone count from the live player."

	for bone_index in range(source_skeleton.get_bone_count()):
		var source_position := source_skeleton.get_bone_pose_position(bone_index)
		var preview_position := preview_skeleton.get_bone_pose_position(bone_index)
		if source_position.distance_to(preview_position) > 0.0001:
			return "The 3D player preview position differs at bone %s." % source_skeleton.get_bone_name(bone_index)

		var source_rotation := source_skeleton.get_bone_pose_rotation(bone_index)
		var preview_rotation := preview_skeleton.get_bone_pose_rotation(bone_index)
		if source_rotation.angle_to(preview_rotation) > deg_to_rad(0.1):
			return "The 3D player preview rotation differs at bone %s: source %s, preview %s, angle %.4f deg." % [source_skeleton.get_bone_name(bone_index), source_rotation, preview_rotation, rad_to_deg(source_rotation.angle_to(preview_rotation))]

		var source_scale := source_skeleton.get_bone_pose_scale(bone_index)
		var preview_scale := preview_skeleton.get_bone_pose_scale(bone_index)
		if source_scale.distance_to(preview_scale) > 0.0001:
			return "The 3D player preview scale differs at bone %s." % source_skeleton.get_bone_name(bone_index)

	return ""


## Reports a verification error and ends the headless test with a failure exit code.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)
