extends SceneTree

const PLAYER_BODY_SCENE_PATH := "res://assets/characters/freeskarhero.glb"
const EXPECTED_IDLE_DURATION := 2.083333
const SAMPLE_STEP := 1.0 / 60.0
const MAX_CAMERA_ANCHOR_ERROR := 0.003
const MAX_IDLE_PELVIS_DRIFT := 0.003


## Schedules a complete imported idle-cycle and first-person camera-anchor verification.
func _initialize() -> void:
	call_deferred("_verify")


## Samples every frame of the imported STALKER idle clip and validates the live face-relative camera transform.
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
		_fail("The battlefield did not create its player.")
		return

	var body := player.get_node_or_null("PlayerBody") as Node3D
	var skeleton := player.get("_body_skeleton") as Skeleton3D
	var legs_player := player.get("_body_animation_player") as AnimationPlayer
	var torso_player := player.get("_body_torso_animation_player") as AnimationPlayer
	var head_player := player.get("_body_head_animation_player") as AnimationPlayer
	var camera := player.get_node_or_null("PlayerBody/StalkerArmature/Skeleton3D/FirstPersonHeadAttachment/FirstPersonCamera") as Camera3D
	var head_attachment := player.get("_head_camera_attachment") as BoneAttachment3D
	if body == null or skeleton == null or legs_player == null or torso_player == null or head_player == null or camera == null or head_attachment == null:
		_fail("The STALKER hero body, animation layers, or head-attached camera is unavailable.")
		return

	if camera.get_parent() != head_attachment or head_attachment.get_parent() != skeleton or head_attachment.bone_name != "bip01_head":
		_fail("The first-person camera is not attached to the live BIP01 head bone.")
		return

	var idle_animation := legs_player.get_animation("idle") as Animation
	if idle_animation == null or not is_equal_approx(idle_animation.length, EXPECTED_IDLE_DURATION):
		_fail("The imported STALKER idle alias does not retain its 2.083333-second source duration.")
		return
	if idle_animation.get_track_count() != 0:
		_fail("The stationary leg idle alias contains transform tracks.")
		return

	var reference_body_scene := load(PLAYER_BODY_SCENE_PATH) as PackedScene
	if reference_body_scene == null:
		_fail("Unable to load the source STALKER hero model for animation isolation verification.")
		return
	var reference_body := reference_body_scene.instantiate() as Node3D
	root.add_child(reference_body)
	var reference_animation_player := reference_body.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if reference_animation_player == null:
		_fail("The imported source hero model has no AnimationPlayer.")
		return
	if legs_player.get_animation_library("") == reference_animation_player.get_animation_library(""):
		_fail("The player animation library is shared with the imported source hero model.")
		return
	reference_body.queue_free()

	var head_index := skeleton.find_bone("bip01_head")
	var pelvis_index := skeleton.find_bone("bip01_pelvis")
	if head_index < 0 or pelvis_index < 0:
		_fail("The BIP01 skeleton is missing its head or pelvis anchor.")
		return
	var face_surface_point: Vector3 = player.get_script().get_script_constant_map()["HEAD_FACE_SURFACE_POINT"]
	var face_camera_clearance: float = player.get_script().get_script_constant_map()["HEAD_FACE_CAMERA_CLEARANCE"]

	player.call("_play_body_animation", "idle", 0.0)
	var sample_count := roundi(idle_animation.length / SAMPLE_STEP)
	var reference_pelvis_origin := Vector3.ZERO
	var maximum_pelvis_drift := 0.0
	var maximum_head_drift := 0.0
	var reference_head_origin := Vector3.ZERO
	var maximum_camera_anchor_error := 0.0
	var minimum_camera_clearance := INF
	var maximum_camera_clearance := -INF

	for sample_index in range(sample_count + 1):
		var sample_time := minf(float(sample_index) * SAMPLE_STEP, idle_animation.length)
		player.call("_seek_body_animations", sample_time, true)
		player.call("_update_look_skeleton")
		player.call("_update_first_person_camera_pose")
		skeleton.force_update_all_bone_transforms()

		var head_transform := skeleton.global_transform * skeleton.get_bone_global_pose(head_index)
		var pelvis_transform := skeleton.global_transform * skeleton.get_bone_global_pose(pelvis_index)
		var head_basis := head_transform.basis.orthonormalized()
		var face_surface_position := head_transform * face_surface_point
		var expected_camera_position := face_surface_position - head_basis.z * face_camera_clearance
		var anchor_error := camera.global_position.distance_to(expected_camera_position)
		var signed_clearance := (camera.global_position - face_surface_position).dot(-head_basis.z)

		if sample_index == 0:
			reference_head_origin = head_transform.origin
			reference_pelvis_origin = pelvis_transform.origin
		else:
			maximum_head_drift = maxf(maximum_head_drift, head_transform.origin.distance_to(reference_head_origin))
			maximum_pelvis_drift = maxf(maximum_pelvis_drift, pelvis_transform.origin.distance_to(reference_pelvis_origin))

		maximum_camera_anchor_error = maxf(maximum_camera_anchor_error, anchor_error)
		minimum_camera_clearance = minf(minimum_camera_clearance, signed_clearance)
		maximum_camera_clearance = maxf(maximum_camera_clearance, signed_clearance)

		if anchor_error > MAX_CAMERA_ANCHOR_ERROR:
			_fail("The camera leaves the face surface at idle time %.3f s (error %.6f m)." % [sample_time, anchor_error])
			return
		if absf(signed_clearance - face_camera_clearance) > MAX_CAMERA_ANCHOR_ERROR:
			_fail("The camera face clearance changes at idle time %.3f s." % sample_time)
			return

	if maximum_pelvis_drift > MAX_IDLE_PELVIS_DRIFT:
		_fail("The idle cycle moves the BIP01 pelvis by %.6f m." % maximum_pelvis_drift)
		return

	print("STALKER hero idle camera verification passed.")
	print("Idle duration: %.6f seconds; samples: %d" % [idle_animation.length, sample_count + 1])
	print("Maximum pelvis drift: %.6f m" % maximum_pelvis_drift)
	print("Maximum head drift: %.6f m" % maximum_head_drift)
	print("Maximum camera-to-face anchor error: %.6f m" % maximum_camera_anchor_error)
	print("Face clearance: %.3f m (sampled range %.3f–%.3f m)" % [face_camera_clearance, minimum_camera_clearance, maximum_camera_clearance])
	print("Player animation library: isolated from the imported source model.")
	quit(0)


## Reports a failed animation or camera contract and terminates the verification process.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)
