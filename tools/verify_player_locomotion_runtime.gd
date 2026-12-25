extends SceneTree

const LEG_BONES := ["bip01_l_thigh", "bip01_r_thigh", "bip01_l_calf", "bip01_r_calf"]
const TORSO_BONES := ["bip01_spine1", "bip01_spine2", "bip01_l_upperarm", "bip01_r_upperarm"]
const MINIMUM_LOCOMOTION_ROTATION := 5.0
const MINIMUM_POSE_ROTATION := 10.0


## Schedules deterministic source-motion verification after the battlefield initializes.
func _initialize() -> void:
	call_deferred("_verify")


## Verifies that the imported walk, run, crouch, and jump clips contain distinct skeletal motion.
func _verify() -> void:
	var battlefield_scene := load("res://scenes/battlefield.tscn") as PackedScene
	if battlefield_scene == null:
		_fail("The battlefield scene is unavailable.")
		return
	var battlefield := battlefield_scene.instantiate()
	root.add_child(battlefield)
	await process_frame
	await process_frame

	var player := battlefield.get_node("Player")
	var skeleton := player.get("_body_skeleton") as Skeleton3D
	var legs := player.get("_body_animation_player") as AnimationPlayer
	var torso := player.get("_body_torso_animation_player") as AnimationPlayer
	var head := player.get("_body_head_animation_player") as AnimationPlayer
	if skeleton == null or legs == null or torso == null or head == null:
		_fail("The STALKER hero animation layers are unavailable.")
		return

	var idle_pose := _sample_pose(player, skeleton, "idle", 0.2, LEG_BONES)
	if legs.get_animation("idle").get_track_count() != 0:
		_fail("The stationary idle leg state retains skeletal transform tracks.")
		return

	var movement_clips := ["walk", "run", "crouch_walk", "jump", "jump_land"]
	for state in movement_clips:
		var animation := legs.get_animation(state) as Animation
		if animation == null or animation.length <= 0.01:
			_fail("The leg animation %s has no playable duration." % state)
			return
		var start_pose := _sample_pose(player, skeleton, state, 0.0, LEG_BONES)
		var middle_pose := _sample_pose(player, skeleton, state, animation.length * 0.5, LEG_BONES)
		var motion := _measure_rotation_change(start_pose, middle_pose)
		print("LEG_MOTION state=", state, " duration=", animation.length, " rotation=", motion)
		if motion < MINIMUM_LOCOMOTION_ROTATION:
			_fail("The imported %s clip does not animate the lower-body skeleton." % state)
			return

	var crouch_pose := _sample_pose(player, skeleton, "crouch_idle", 0.0, LEG_BONES)
	var crouch_pose_delta := _measure_rotation_change(idle_pose, crouch_pose)
	print("CROUCH_IDLE_POSE_DELTA=", crouch_pose_delta)
	if crouch_pose_delta < MINIMUM_POSE_ROTATION:
		_fail("The imported crouch idle pose does not differ from the standing pose.")
		return

	var jump_start := legs.get_animation("jump_start") as Animation
	if jump_start == null or jump_start.length > 0.002:
		_fail("The imported jump start clip does not retain its one-frame source duration.")
		return
	var jump_start_pose := _sample_pose(player, skeleton, "jump_start", 0.0, LEG_BONES)
	var jump_start_delta := _measure_rotation_change(idle_pose, jump_start_pose)
	print("JUMP_START duration=", jump_start.length, " pose_delta=", jump_start_delta)
	if jump_start_delta < MINIMUM_POSE_ROTATION:
		_fail("The imported one-frame jump start pose does not differ from standing idle.")
		return

	var torso_idle := _sample_pose(player, skeleton, "idle", 0.2, TORSO_BONES, torso)
	for state in ["walk", "run", "crouch_walk", "reload", "attack"]:
		var animation := torso.get_animation(state) as Animation
		if animation == null or animation.length <= 0.01:
			_fail("The torso animation %s has no playable duration." % state)
			return
		var start_pose := _sample_pose(player, skeleton, state, 0.0, TORSO_BONES, torso)
		var middle_pose := _sample_pose(player, skeleton, state, animation.length * 0.5, TORSO_BONES, torso)
		var motion := _measure_rotation_change(start_pose, middle_pose)
		print("TORSO_MOTION state=", state, " duration=", animation.length, " rotation=", motion)
		if motion < 1.0:
			_fail("The imported torso %s clip does not animate the upper-body skeleton." % state)
			return

	var head_animation := head.get_animation("idle") as Animation
	if head_animation == null or head_animation.get_track_count() != 6:
		_fail("The head animation partition does not contain the four source facial bones.")
		return

	print("STALKER locomotion and jump source-motion verification passed.")
	print("Standing idle, crouch pose, walk, run, crouch walk, jump start, jump loop, landing, reload, and attack were sampled.")
	quit(0)


## Applies one imported animation state at an exact timestamp and records its selected bone transforms.
func _sample_pose(player: Node, skeleton: Skeleton3D, state: StringName, time: float, bone_names: Array, animation_player: AnimationPlayer = null) -> Dictionary:
	player.call("_play_body_animation", state, 0.0)
	if animation_player == null:
		player.call("_seek_body_animations", time, true)
	else:
		animation_player.play(state, 0.0)
		animation_player.seek(time, true)
	skeleton.force_update_all_bone_transforms()
	var result: Dictionary = {}
	for bone_name in bone_names:
		var bone_index := skeleton.find_bone(bone_name)
		result[bone_name] = skeleton.get_bone_global_pose(bone_index)
	return result


## Returns the largest rotation difference across a captured set of skeletal bones.
func _measure_rotation_change(first_pose: Dictionary, second_pose: Dictionary) -> float:
	var maximum_rotation := 0.0
	for bone_name in first_pose:
		var first: Transform3D = first_pose[bone_name]
		var second: Transform3D = second_pose[bone_name]
		var rotation := rad_to_deg(first.basis.get_rotation_quaternion().angle_to(second.basis.get_rotation_quaternion()))
		maximum_rotation = maxf(maximum_rotation, rotation)
	return maximum_rotation


## Reports a failed source-motion contract and terminates the verification process.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)
