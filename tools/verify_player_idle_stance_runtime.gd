extends SceneTree

const LOWER_BODY_BONES: Array[String] = [
	"mixamorig_LeftUpLeg",
	"mixamorig_LeftLeg",
	"mixamorig_LeftFoot",
	"mixamorig_LeftToeBase",
	"mixamorig_RightUpLeg",
	"mixamorig_RightLeg",
	"mixamorig_RightFoot",
	"mixamorig_RightToeBase"
]
const WALK_BONES: Array[String] = [
	"mixamorig_LeftUpLeg",
	"mixamorig_LeftLeg",
	"mixamorig_RightUpLeg",
	"mixamorig_RightLeg"
]
const IDLE_SAMPLE_COUNT := 150
const MAX_IDLE_ROTATION_DRIFT := deg_to_rad(0.05)
const MAX_IDLE_POSITION_DRIFT := 0.00001
const MIN_WALK_ROTATION := deg_to_rad(1.0)

var _battlefield: Node3D


## Schedules deterministic idle leg stability and walking animation verification.
func _initialize() -> void:
	call_deferred("_verify")


## Verifies static lower-body transforms throughout idle and active leg motion during walking.
func _verify() -> void:
	var battlefield_scene := load("res://scenes/battlefield.tscn") as PackedScene
	if battlefield_scene == null:
		_fail("Unable to load the battlefield scene.")
		return

	_battlefield = battlefield_scene.instantiate() as Node3D
	if _battlefield == null:
		_fail("The battlefield scene does not have a Node3D root.")
		return
	root.add_child(_battlefield)
	await process_frame
	await process_frame

	var player := _battlefield.get_node_or_null("Player") as CharacterBody3D
	if player == null:
		_fail("The battlefield does not create its player.")
		return
	var skeleton := player.get("_body_skeleton") as Skeleton3D
	var animation_player := player.get("_body_animation_player") as AnimationPlayer
	if skeleton == null or animation_player == null:
		_fail("The idle stance verification requires the player skeleton and AnimationPlayer.")
		return

	var idle_animation := animation_player.get_animation("idle")
	if idle_animation == null or not is_equal_approx(idle_animation.length, 2.5):
		_fail("The player idle animation does not have its required 2.5-second duration.")
		return

	var idle_rotation_tracks: Dictionary = {}
	for bone_name in LOWER_BODY_BONES:
		var bone_index := skeleton.find_bone(bone_name)
		if bone_index < 0:
			_fail("The player skeleton is missing its lower-body bone: %s." % bone_name)
			return
		idle_rotation_tracks[bone_name] = 0

	for track_index in range(idle_animation.get_track_count()):
		var track_type := idle_animation.track_get_type(track_index)
		if track_type != Animation.TYPE_POSITION_3D and track_type != Animation.TYPE_ROTATION_3D:
			continue
		var track_path := str(idle_animation.track_get_path(track_index))
		for bone_name in LOWER_BODY_BONES:
			if not track_path.ends_with(":" + bone_name):
				continue
			if idle_animation.track_is_enabled(track_index):
				_fail("The idle animation still drives the lower-body track: %s." % track_path)
				return
			if track_type == Animation.TYPE_ROTATION_3D:
				idle_rotation_tracks[bone_name] = int(idle_rotation_tracks[bone_name]) + 1

	for bone_name in LOWER_BODY_BONES:
		if int(idle_rotation_tracks[bone_name]) != 1:
			_fail("The idle clip must contain exactly one disabled rotation track for %s." % bone_name)
			return

	animation_player.play("idle", 0.0)
	var reference_rotations: Dictionary = {}
	var reference_positions: Dictionary = {}
	var maximum_rotation_drift := 0.0
	var maximum_position_drift := 0.0
	for sample_index in range(IDLE_SAMPLE_COUNT + 1):
		var sample_time := idle_animation.length * float(sample_index) / float(IDLE_SAMPLE_COUNT)
		animation_player.seek(sample_time, true)
		player.call("_update_look_skeleton")
		skeleton.force_update_all_bone_transforms()
		for bone_name in LOWER_BODY_BONES:
			var bone_index := skeleton.find_bone(bone_name)
			var current_rotation := skeleton.get_bone_pose_rotation(bone_index)
			var current_position := skeleton.get_bone_global_pose(bone_index).origin
			if sample_index == 0:
				reference_rotations[bone_name] = current_rotation
				reference_positions[bone_name] = current_position
				continue

			var rotation_drift := (reference_rotations[bone_name] as Quaternion).angle_to(current_rotation)
			var position_drift: float = (reference_positions[bone_name] as Vector3).distance_to(current_position) * 0.009
			maximum_rotation_drift = maxf(maximum_rotation_drift, rotation_drift)
			maximum_position_drift = maxf(maximum_position_drift, position_drift)
			if rotation_drift > MAX_IDLE_ROTATION_DRIFT:
				_fail(
					"Idle rotates %s by %.5f degrees at %.3f seconds." % [
						bone_name,
						rad_to_deg(rotation_drift),
						sample_time
					]
				)
				return
			if position_drift > MAX_IDLE_POSITION_DRIFT:
				_fail(
					"Idle moves %s by %.6f metres at %.3f seconds." % [
						bone_name,
						position_drift,
						sample_time
					]
				)
				return

	var walk_animation := animation_player.get_animation("walk")
	if walk_animation == null:
		_fail("The player animation library does not contain its walk clip.")
		return

	for bone_name in WALK_BONES:
		var rotation_track_found := false
		for track_index in range(walk_animation.get_track_count()):
			if walk_animation.track_get_type(track_index) != Animation.TYPE_ROTATION_3D:
				continue
			if not str(walk_animation.track_get_path(track_index)).ends_with(":" + bone_name):
				continue
			if not walk_animation.track_is_enabled(track_index):
				_fail("The walk animation lower-body track is disabled: %s." % bone_name)
				return
			rotation_track_found = true
			break
		if not rotation_track_found:
			_fail("The walk animation has no enabled rotation track for %s." % bone_name)
			return

	animation_player.play("walk", 0.0)
	animation_player.seek(0.0, true)
	skeleton.force_update_all_bone_transforms()
	var walk_reference_rotations: Dictionary = {}
	for bone_name in WALK_BONES:
		walk_reference_rotations[bone_name] = skeleton.get_bone_pose_rotation(skeleton.find_bone(bone_name))

	animation_player.seek(0.25, true)
	skeleton.force_update_all_bone_transforms()
	var maximum_walk_rotation := 0.0
	for bone_name in WALK_BONES:
		var current_rotation := skeleton.get_bone_pose_rotation(skeleton.find_bone(bone_name))
		var rotation_delta := (walk_reference_rotations[bone_name] as Quaternion).angle_to(current_rotation)
		maximum_walk_rotation = maxf(maximum_walk_rotation, rotation_delta)
		if rotation_delta < MIN_WALK_ROTATION:
			_fail("The walk animation does not move its lower-body joint: %s." % bone_name)
			return

	print("Player idle stance verification passed.")
	print("Idle: 151 samples across 2.5 seconds; all eight thigh, knee, foot, and toe rotation tracks are disabled.")
	print("Idle maximum leg rotation drift: %.5f degrees." % rad_to_deg(maximum_rotation_drift))
	print("Idle maximum leg position drift: %.7f metres." % maximum_position_drift)
	print("Walk: all four thigh and knee rotation tracks remain enabled.")
	print("Walk maximum lower-body rotation between samples: %.3f degrees." % rad_to_deg(maximum_walk_rotation))
	_battlefield.free()
	_battlefield = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await process_frame
	quit(0)


## Reports a failed idle stance contract and releases the instantiated battlefield.
func _fail(message: String) -> void:
	push_error(message)
	if _battlefield != null and is_instance_valid(_battlefield):
		_battlefield.free()
		_battlefield = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	call_deferred("quit", 1)
