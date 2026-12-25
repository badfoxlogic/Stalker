extends SceneTree

const LOOK_BONES: Array[String] = [
	"bip01_spine",
	"bip01_spine1",
	"bip01_spine2",
	"bip01_neck",
	"bip01_head"
]
const LOOK_ANIMATIONS: Array[String] = [
	"idle",
	"walk",
	"run",
	"crouch_walk"
]
const LOOK_PITCHES := [0.0, deg_to_rad(-45.0), deg_to_rad(45.0), 0.0]
const SAMPLE_COUNT := 120
const MAX_POSE_DRIFT := deg_to_rad(0.1)

var _battlefield: Node3D


## Schedules repeated-pitch skeletal stability verification after battlefield initialization.
func _initialize() -> void:
	call_deferred("_verify")


## Verifies that held vertical look angles do not accumulate rotation across the anatomical look chain.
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
		_fail("The player look verification requires its body skeleton and AnimationPlayer.")
		return

	var look_bone_indices: Array[int] = []
	for bone_name in LOOK_BONES:
		var bone_index := skeleton.find_bone(bone_name)
		if bone_index < 0:
			_fail("The player skeleton is missing its look bone: %s." % bone_name)
			return
		look_bone_indices.append(bone_index)

	var maximum_pose_drift := 0.0
	for animation_name in LOOK_ANIMATIONS:
		if not animation_player.has_animation(animation_name):
			_fail("The player animation library is missing its look test clip: %s." % animation_name)
			return

		player.call("_play_body_animation", animation_name, 0.0)
		player.call("_seek_body_animations", 0.35, true)
		player.set("_recoil_pitch", 0.0)
		player.set("_camera_pitch", 0.0)
		player.call("_update_look_skeleton")
		skeleton.force_update_all_bone_transforms()

		var neutral_reference_bases: Array[Basis] = []
		for bone_index in look_bone_indices:
			neutral_reference_bases.append(skeleton.get_bone_global_pose(bone_index).basis.orthonormalized())

		for pitch in LOOK_PITCHES:
			player.set("_camera_pitch", pitch)
			player.call("_update_look_skeleton")
			skeleton.force_update_all_bone_transforms()

			var reference_bases: Array[Basis] = []
			for bone_index in look_bone_indices:
				reference_bases.append(skeleton.get_bone_global_pose(bone_index).basis.orthonormalized())

			for sample_index in range(SAMPLE_COUNT):
				player.call("_update_look_skeleton")
				skeleton.force_update_all_bone_transforms()
				for bone_array_index in range(look_bone_indices.size()):
					var bone_index := look_bone_indices[bone_array_index]
					var current_basis := skeleton.get_bone_global_pose(bone_index).basis.orthonormalized()
					var drift := Quaternion(reference_bases[bone_array_index]).angle_to(Quaternion(current_basis))
					maximum_pose_drift = maxf(maximum_pose_drift, drift)
					if drift > MAX_POSE_DRIFT:
						_fail(
							"Look pose drifted in %s at pitch %.1f degrees after sample %d: %.4f degrees." % [
								animation_name,
								rad_to_deg(pitch),
								sample_index + 1,
								rad_to_deg(drift)
							]
						)
						return

			player.set("_camera_pitch", 0.0)
			player.call("_update_look_skeleton")
			skeleton.force_update_all_bone_transforms()
			for bone_array_index in range(look_bone_indices.size()):
				var bone_index := look_bone_indices[bone_array_index]
				var neutral_basis := skeleton.get_bone_global_pose(bone_index).basis.orthonormalized()
				var neutral_drift := Quaternion(neutral_reference_bases[bone_array_index]).angle_to(Quaternion(neutral_basis))
				maximum_pose_drift = maxf(maximum_pose_drift, neutral_drift)
				if neutral_drift > MAX_POSE_DRIFT:
					_fail("Returning to neutral after a look pitch leaves accumulated rotation in %s." % LOOK_BONES[bone_array_index])
					return

	print("Player look stability verification passed.")
	print("Animations: idle, walk, run, and crouch_walk.")
	print("Pitch samples: neutral, 45 degrees down, 45 degrees up, and neutral return.")
	print("Repeated updates per pitch: %d." % SAMPLE_COUNT)
	print("Maximum skeletal pose drift: %.5f degrees." % rad_to_deg(maximum_pose_drift))
	_battlefield.free()
	_battlefield = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await process_frame
	quit(0)


## Reports a failed look-pose contract and releases the instantiated battlefield.
func _fail(message: String) -> void:
	push_error(message)
	if _battlefield != null and is_instance_valid(_battlefield):
		_battlefield.free()
		_battlefield = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	call_deferred("quit", 1)
