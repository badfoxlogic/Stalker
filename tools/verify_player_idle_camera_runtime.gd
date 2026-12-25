extends SceneTree

const SAMPLE_STEP := 1.0 / 60.0
const MAX_CAMERA_ANCHOR_ERROR := 0.003
const MAX_IDLE_HEAD_DRIFT := 0.003
const PLAYER_BODY_SCENE_PATH := "res://assets/characters/soldier_bamen.glb"

## Schedules deterministic idle-cycle and facial camera-anchor verification after scene initialization.
func _initialize() -> void:
	call_deferred("_verify")

## Samples the complete 2.5-second idle cycle and validates stable head transforms and facial camera clearance.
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
	var animation_player := player.get("_body_animation_player") as AnimationPlayer
	var camera := player.get_node_or_null("PlayerBody/BamenMilitarySoldier/BamenMilitarySoldierRig/Skeleton3D/FirstPersonHeadAttachment/FirstPersonCamera") as Camera3D
	var head_attachment := player.get("_head_camera_attachment") as BoneAttachment3D
	if body == null or skeleton == null or animation_player == null or camera == null or head_attachment == null:
		_fail("The player body, skeleton, idle animation, or head-attached camera is unavailable.")
		return

	if camera.get_parent() != head_attachment or head_attachment.get_parent() != skeleton or head_attachment.bone_name != "mixamorig_Head":
		_fail("The first-person camera is not attached to the live mixamorig_Head bone.")
		return

	var idle_animation := animation_player.get_animation("idle")
	if not is_equal_approx(idle_animation.length, 2.5):
		_fail("The idle animation duration is not exactly 2.5 seconds.")
		return

	var head_index := skeleton.find_bone("mixamorig_Head")
	var hips_index := skeleton.find_bone("mixamorig_Hips")
	var face_surface_point: Vector3 = player.get_script().get_script_constant_map()["HEAD_FACE_SURFACE_POINT"]
	var face_camera_clearance: float = player.get_script().get_script_constant_map()["HEAD_FACE_CAMERA_CLEARANCE"]
	var stabilized_bones: Array[String] = ["mixamorig_Hips", "mixamorig_Spine", "mixamorig_Spine1", "mixamorig_Spine2", "mixamorig_Neck", "mixamorig_Head"]

	for track_index in range(idle_animation.get_track_count()):
		var track_type := idle_animation.track_get_type(track_index)
		if track_type != Animation.TYPE_POSITION_3D and track_type != Animation.TYPE_ROTATION_3D:
			continue
		var track_path := str(idle_animation.track_get_path(track_index))
		for bone_name in stabilized_bones:
			if track_path.ends_with(":" + bone_name) and idle_animation.track_is_enabled(track_index):
				_fail("The player's idle animation still drives a stabilized bone track: %s." % track_path)
				return

	var reference_body_scene := load(PLAYER_BODY_SCENE_PATH) as PackedScene
	if reference_body_scene == null:
		_fail("Unable to load the source soldier model for animation isolation verification.")
		return
	var reference_body := reference_body_scene.instantiate() as Node3D
	if reference_body == null:
		_fail("The source soldier model root is not Node3D.")
		return
	root.add_child(reference_body)
	var reference_animation_player := reference_body.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if reference_animation_player == null:
		_fail("The source soldier model has no AnimationPlayer.")
		return
	if animation_player.get_animation_library("") == reference_animation_player.get_animation_library(""):
		_fail("The player animation library is shared with the source soldier model.")
		return
	reference_body.queue_free()

	animation_player.play("idle")
	var sample_count := roundi(idle_animation.length / SAMPLE_STEP)
	var reference_head_origin := Vector3.ZERO
	var reference_hips_origin := Vector3.ZERO
	var maximum_head_drift := 0.0
	var maximum_hips_drift := 0.0
	var maximum_camera_anchor_error := 0.0
	var minimum_camera_clearance := INF
	var maximum_camera_clearance := -INF

	for sample_index in range(sample_count + 1):
		var sample_time := minf(float(sample_index) * SAMPLE_STEP, idle_animation.length)
		animation_player.seek(sample_time, true)
		player.call("_update_look_skeleton")
		player.call("_update_first_person_camera_pose")
		skeleton.force_update_all_bone_transforms()

		var head_transform := skeleton.global_transform * skeleton.get_bone_global_pose(head_index)
		var hips_transform := skeleton.global_transform * skeleton.get_bone_global_pose(hips_index)
		var head_basis := head_transform.basis.orthonormalized()
		var face_surface_position := head_transform * face_surface_point
		var expected_camera_position := face_surface_position + head_basis.z * face_camera_clearance
		var anchor_error := camera.global_position.distance_to(expected_camera_position)
		var signed_clearance := (camera.global_position - face_surface_position).dot(head_basis.z)

		if sample_index == 0:
			reference_head_origin = head_transform.origin
			reference_hips_origin = hips_transform.origin
		else:
			maximum_head_drift = maxf(maximum_head_drift, head_transform.origin.distance_to(reference_head_origin))
			maximum_hips_drift = maxf(maximum_hips_drift, hips_transform.origin.distance_to(reference_hips_origin))

		maximum_camera_anchor_error = maxf(maximum_camera_anchor_error, anchor_error)
		minimum_camera_clearance = minf(minimum_camera_clearance, signed_clearance)
		maximum_camera_clearance = maxf(maximum_camera_clearance, signed_clearance)

		if anchor_error > MAX_CAMERA_ANCHOR_ERROR:
			_fail("The camera leaves the facial surface at idle time %.3f s (error %.6f m)." % [sample_time, anchor_error])
			return
		if absf(signed_clearance - face_camera_clearance) > MAX_CAMERA_ANCHOR_ERROR:
			_fail("The camera facial clearance changes at idle time %.3f s." % sample_time)
			return

	if maximum_head_drift > MAX_IDLE_HEAD_DRIFT:
		_fail("The idle cycle moves the head by %.6f m." % maximum_head_drift)
		return
	if maximum_hips_drift > MAX_IDLE_HEAD_DRIFT:
		_fail("The idle cycle moves the hips by %.6f m." % maximum_hips_drift)
		return

	print("Player idle camera verification passed.")
	print("Idle duration: %.2f seconds; samples: %d" % [idle_animation.length, sample_count + 1])
	print("Maximum idle head drift: %.6f m" % maximum_head_drift)
	print("Maximum idle hips drift: %.6f m" % maximum_hips_drift)
	print("Maximum camera-to-face anchor error: %.6f m" % maximum_camera_anchor_error)
	print("Facial surface clearance: %.3f m" % face_camera_clearance)
	print("Player animation library: isolated from the imported soldier model.")
	quit(0)

## Reports a failed animation or camera contract and terminates the verification process.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)
