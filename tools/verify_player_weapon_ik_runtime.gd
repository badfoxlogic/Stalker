extends SceneTree

const MAX_PALM_DISTANCE := 0.035
const MAX_FINGERTIP_DISTANCE := 0.035
const MINIMUM_ELBOW_OUTWARD_DISTANCE := 0.01
const WEAPON_NAMES := ["AK74M", "AK12"]
const ARM_SIDES := ["Right", "Left"]


## Schedules deterministic weapon grip and fingertip verification after the battlefield initializes.
func _initialize() -> void:
	call_deferred("_verify")


## Measures palm, fingertip, and outward elbow-pole alignment for both rifles in hip-fire and ADS poses.
func _verify() -> void:
	var battlefield_scene := load("res://scenes/battlefield.tscn") as PackedScene
	if battlefield_scene == null:
		_fail("The battlefield scene is unavailable.")
		return
	var battlefield := battlefield_scene.instantiate()
	root.add_child(battlefield)
	await process_frame
	await process_frame

	var player := battlefield.get_node("Player") as CharacterBody3D
	var skeleton := player.get("_body_skeleton") as Skeleton3D
	var camera := player.get("_camera") as Camera3D
	var attachment := player.get("_weapon_attachment") as Node3D
	var weapons: Array = player.get("_weapon_models")
	var finger_targets: Array = player.get("_weapon_finger_targets")
	if skeleton == null or camera == null or attachment == null or weapons.size() != 2 or finger_targets.size() != 2:
		_fail("The STALKER player does not have two calibrated weapon models.")
		return

	var max_palm_error := 0.0
	var max_fingertip_error := 0.0
	var min_elbow_outward_distance := INF
	for weapon_index in range(weapons.size()):
		var weapon := weapons[weapon_index] as Node3D
		if weapon.name != WEAPON_NAMES[weapon_index]:
			_fail("Weapon slot %d contains %s instead of %s." % [weapon_index, weapon.name, WEAPON_NAMES[weapon_index]])
			return

		player.call("_switch_weapon", weapon_index)
		for aim_requested in [false, true]:
			player.set("_aim_requested", aim_requested)
			player.set("_aim_blend", 1.0 if aim_requested else 0.0)
			player.call("_update_aim_visibility")
			player.call("_update_look_skeleton")
			player.call("_update_first_person_camera_pose")
			player.call("_update_weapon_pose")
			skeleton.force_update_all_bone_transforms()

			var weapon_transform := weapon.global_transform
			var skeleton_inverse := skeleton.global_transform.affine_inverse()
			var expected_fingers: Dictionary = finger_targets[weapon_index]
			for side in ARM_SIDES:
				var grip_index := weapon_index
				var grip_local: Vector3 = player.get("_weapon_grip_right")[grip_index] if side == "Right" else player.get("_weapon_grip_left")[grip_index]
				var attachment_to_skeleton := (attachment.global_transform.affine_inverse() * skeleton.global_transform).affine_inverse()
				var target_palm: Vector3 = attachment_to_skeleton * grip_local
				var current_palm: Vector3 = player.call("_get_hand_palm_center", side)
				var palm_error := current_palm.distance_to(target_palm)
				max_palm_error = maxf(max_palm_error, palm_error)
				print("PALM_IK weapon=", weapon.name, " ADS=", aim_requested, " side=", side, " error=", palm_error)
				if not is_finite(palm_error) or palm_error > MAX_PALM_DISTANCE:
					_fail("The %s %s palm misses its grip by %.6f m." % [weapon.name, side, palm_error])
					return

			for side in ARM_SIDES:
				var side_prefix := "r" if side == "Right" else "l"
				var shoulder_index := skeleton.find_bone("bip01_%s_upperarm" % side_prefix)
				var elbow_index := skeleton.find_bone("bip01_%s_forearm" % side_prefix)
				var hand_index := skeleton.find_bone("bip01_%s_hand" % side_prefix)
				if shoulder_index < 0 or elbow_index < 0 or hand_index < 0:
					_fail("The %s arm is missing a bone required for elbow-pole verification." % side)
					return

				var skeleton_to_world := skeleton.global_transform
				var shoulder_position: Vector3 = skeleton_to_world * skeleton.get_bone_global_pose(shoulder_index).origin
				var elbow_position: Vector3 = skeleton_to_world * skeleton.get_bone_global_pose(elbow_index).origin
				var hand_position: Vector3 = skeleton_to_world * skeleton.get_bone_global_pose(hand_index).origin
				var arm_axis := (hand_position - shoulder_position).normalized()
				if arm_axis.length_squared() <= 0.000001:
					_fail("The %s arm has a zero-length shoulder-to-hand axis." % side)
					return

				var elbow_offset := elbow_position - shoulder_position
				var elbow_perpendicular := elbow_offset - arm_axis * elbow_offset.dot(arm_axis)
				var player_local_elbow := player.global_transform.basis.orthonormalized().inverse() * elbow_perpendicular
				var side_sign := 1.0 if side == "Right" else -1.0
				var outward_distance := side_sign * player_local_elbow.x
				min_elbow_outward_distance = minf(min_elbow_outward_distance, outward_distance)
				print("ELBOW_POLE weapon=", weapon.name, " ADS=", aim_requested, " side=", side, " outward=", outward_distance)
				if not is_finite(outward_distance) or outward_distance < MINIMUM_ELBOW_OUTWARD_DISTANCE:
					_fail("The %s %s elbow folds inward by %.6f m." % [weapon.name, side, outward_distance])
					return

			for finger_chain in player.get_script().get_script_constant_map()["RIGHT_FINGER_CHAINS"] + player.get_script().get_script_constant_map()["LEFT_FINGER_CHAINS"]:
				var tip_name: String = finger_chain[-1]
				if not expected_fingers.has(tip_name):
					_fail("The %s fingertip contact map is missing %s." % [weapon.name, tip_name])
					return
				var target_world: Vector3 = weapon_transform * expected_fingers[tip_name]
				var target_skeleton: Vector3 = skeleton_inverse * target_world
				var tip_index := skeleton.find_bone(tip_name)
				var current_tip := skeleton.get_bone_global_pose(tip_index).origin
				var fingertip_error := current_tip.distance_to(target_skeleton)
				max_fingertip_error = maxf(max_fingertip_error, fingertip_error)
				print("FINGER_IK weapon=", weapon.name, " ADS=", aim_requested, " bone=", tip_name, " error=", fingertip_error)
				if not is_finite(fingertip_error) or fingertip_error > MAX_FINGERTIP_DISTANCE:
					_fail("The %s fingertip %s misses its contact by %.6f m." % [weapon.name, tip_name, fingertip_error])
					return

			var hands_mesh := player.get("_ads_hands_mesh") as MeshInstance3D
			if hands_mesh.visible != aim_requested or camera.cull_mask != (1 if aim_requested else 3):
				_fail("The %s ADS render-layer contract is incorrect." % weapon.name)
				return

	print("STALKER weapon IK verification passed.")
	print("Weapons: AK-74M and AK-12; poses: hip-fire and ADS.")
	print("Maximum palm error: %.6f m" % max_palm_error)
	print("Maximum fingertip error: %.6f m" % max_fingertip_error)
	print("Minimum outward elbow-pole distance: %.6f m" % min_elbow_outward_distance)
	quit(0)


## Reports a failed weapon contact contract and terminates the verification process.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)
