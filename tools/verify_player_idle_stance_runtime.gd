extends SceneTree

const SAMPLE_COUNT := 151
const SAMPLE_INTERVAL := 1.0 / 60.0
const IDLE_POSITION_TOLERANCE := 0.00001
const IDLE_ROTATION_TOLERANCE := 0.001
const IDLE_BONES := ["bip01_pelvis", "bip01_l_thigh", "bip01_l_calf", "bip01_l_foot", "bip01_r_thigh", "bip01_r_calf", "bip01_r_foot"]

func _initialize() -> void:
	call_deferred("_verify")


func _verify() -> void:
	var battlefield := (load("res://scenes/battlefield.tscn") as PackedScene).instantiate()
	root.add_child(battlefield)
	await process_frame
	await process_frame
	var player := battlefield.get_node("Player") as CharacterBody3D
	var skeleton := player.get("_body_skeleton") as Skeleton3D
	var legs_player := player.get("_body_animation_player") as AnimationPlayer
	var torso_player := player.get("_body_torso_animation_player") as AnimationPlayer
	var head_player := player.get("_body_head_animation_player") as AnimationPlayer

	player.set("velocity", Vector3.ZERO)
	player.set("_is_jumping", false)
	player.set("_is_crouching", false)
	player.set("_is_sprinting", false)
	player.call("_play_body_animation", "idle")
	player.call("_seek_body_animations", 0.2, true)

	var bone_indices: Dictionary = {}
	var initial_positions: Dictionary = {}
	var initial_rotations: Dictionary = {}
	for bone_name in IDLE_BONES:
		var bone_index := skeleton.find_bone(bone_name)
		if bone_index < 0:
			_fail("Idle stability bone is missing: %s" % bone_name)
			return
		bone_indices[bone_name] = bone_index
		var pose := skeleton.get_bone_global_pose(bone_index)
		initial_positions[bone_name] = pose.origin
		initial_rotations[bone_name] = pose.basis.get_rotation_quaternion()

	var max_position_drift := 0.0
	var max_rotation_drift := 0.0
	var max_position_bone := ""
	var max_rotation_bone := ""
	for sample_index in range(SAMPLE_COUNT):
		await process_frame
		skeleton.force_update_all_bone_transforms()
		for bone_name in IDLE_BONES:
			var pose := skeleton.get_bone_global_pose(bone_indices[bone_name])
			var position_drift := pose.origin.distance_to(initial_positions[bone_name])
			var rotation := pose.basis.get_rotation_quaternion()
			var rotation_dot := absf(rotation.dot(initial_rotations[bone_name]))
			var rotation_drift := rad_to_deg(2.0 * acos(clampf(rotation_dot, -1.0, 1.0)))
			if position_drift > max_position_drift:
				max_position_drift = position_drift
				max_position_bone = bone_name
			if rotation_drift > max_rotation_drift:
				max_rotation_drift = rotation_drift
				max_rotation_bone = bone_name

	print("IDLE_SAMPLES=", SAMPLE_COUNT, " DURATION=", (SAMPLE_COUNT - 1) * SAMPLE_INTERVAL)
	print("MAX_POSITION_DRIFT=", max_position_drift, " BONE=", max_position_bone)
	print("MAX_ROTATION_DRIFT_DEGREES=", max_rotation_drift, " BONE=", max_rotation_bone)
	if max_position_drift > IDLE_POSITION_TOLERANCE or max_rotation_drift > IDLE_ROTATION_TOLERANCE:
		_fail("The STALKER hero lower-body idle pose drifts beyond the configured tolerance.")
		return
	print("STALKER hero idle stance verification passed.")
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
