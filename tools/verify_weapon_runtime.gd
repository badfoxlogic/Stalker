extends SceneTree

const LEG_BONE_NAMES := [
	"root_stalker", "bip01", "bip01_pelvis",
	"bip01_l_thigh", "bip01_l_calf", "bip01_l_foot", "bip01_l_toe0",
	"bip01_r_thigh", "bip01_r_calf", "bip01_r_foot", "bip01_r_toe0",
	"bip01_spine", "bip01_tail"
]
const TORSO_BONE_NAMES := [
	"bip01_spine1", "bip01_spine2", "bip01_neck", "bip01_head",
	"bip01_l_clavicle", "bip01_l_upperarm", "bip01_l_forearm", "bip01_l_hand",
	"bip01_l_finger0", "bip01_l_finger01", "bip01_l_finger02",
	"bip01_l_finger1", "bip01_l_finger11", "bip01_l_finger12",
	"bip01_l_finger2", "bip01_l_finger21", "bip01_l_finger22",
	"bip01_r_clavicle", "bip01_r_upperarm", "bip01_r_forearm", "bip01_r_hand",
	"bip01_r_finger0", "bip01_r_finger01", "bip01_r_finger02",
	"bip01_r_finger1", "bip01_r_finger11", "bip01_r_finger12",
	"bip01_r_finger2", "bip01_r_finger21", "bip01_r_finger22"
]
const HEAD_BONE_NAMES := ["eye_left", "eye_right", "eyelid_1", "jaw_1"]
const RIGHT_FINGER_CHAINS := [
	["bip01_r_finger0", "bip01_r_finger01", "bip01_r_finger02"],
	["bip01_r_finger1", "bip01_r_finger11", "bip01_r_finger12"],
	["bip01_r_finger2", "bip01_r_finger21", "bip01_r_finger22"]
]
const LEFT_FINGER_CHAINS := [
	["bip01_l_finger0", "bip01_l_finger01", "bip01_l_finger02"],
	["bip01_l_finger1", "bip01_l_finger11", "bip01_l_finger12"],
	["bip01_l_finger2", "bip01_l_finger21", "bip01_l_finger22"]
]
const ANIMATION_STATES := [
	"idle", "walk", "run", "sprint", "crouch_idle",
	"crouch_walk", "jump", "jump_start", "jump_land"
]
const MAX_PALM_DISTANCE := 0.035
const MAX_FINGERTIP_DISTANCE := 0.036


## Schedules first-person weapon rendering, animation partition, and skeletal grip verification.
func _initialize() -> void:
	call_deferred("_verify")


## Verifies ADS visibility, shadow rendering, BIP01 animation partitions, weapon grip IK, and firing modes.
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

	var camera := player.get("_camera") as Camera3D
	var skeleton := player.get("_body_skeleton") as Skeleton3D
	var body_mesh := player.get("_body_mesh") as MeshInstance3D
	var shadow_proxy := player.get("_player_shadow_proxy") as MeshInstance3D
	var hands_mesh := player.get("_ads_hands_mesh") as MeshInstance3D
	var crosshair := player.get("_weapon_crosshair") as Control
	var legs_player := player.get("_body_animation_player") as AnimationPlayer
	var torso_player := player.get("_body_torso_animation_player") as AnimationPlayer
	var head_player := player.get("_body_head_animation_player") as AnimationPlayer
	var weapon_attachment := player.get("_weapon_attachment") as Node3D
	var weapon_models: Array = player.get("_weapon_models")
	var weapon_finger_targets: Array = player.get("_weapon_finger_targets")

	if camera == null or skeleton == null or body_mesh == null or shadow_proxy == null or hands_mesh == null:
		_fail("The STALKER body, shadow proxy, camera, or first-person arms mesh is unavailable.")
		return
	if crosshair == null or legs_player == null or torso_player == null or head_player == null:
		_fail("The weapon crosshair or one of the three animation players is unavailable.")
		return
	if weapon_attachment == null or weapon_models.size() != 2 or weapon_finger_targets.size() != 2:
		_fail("The player does not initialize both calibrated rifle models.")
		return

	if skeleton.get_bone_count() != 47:
		_fail("The first-person skeleton does not contain exactly 47 BIP01 bones.")
		return
	if body_mesh.layers != 2:
		_fail("The visible full-body mesh is not assigned to render layer 2.")
		return
	if shadow_proxy.layers != 1 or shadow_proxy.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
		_fail("The ADS body shadow proxy does not cast shadows on the first-person camera layer.")
		return
	if shadow_proxy.mesh != body_mesh.mesh or shadow_proxy.skin != body_mesh.skin or shadow_proxy.skeleton != body_mesh.skeleton:
		_fail("The ADS body shadow proxy does not share the source body geometry and Skin.")
		return
	if hands_mesh.layers != 1 or hands_mesh.visible or hands_mesh.skin != body_mesh.skin or hands_mesh.skeleton != body_mesh.skeleton:
		_fail("The isolated first-person arms mesh does not use the shared BIP01 Skin on render layer 1.")
		return
	if camera.cull_mask != 3 or crosshair.visible:
		_fail("The player does not start in hip-fire view with the world and body layers visible.")
		return

	for state in ANIMATION_STATES:
		if not legs_player.has_animation(state) or not torso_player.has_animation(state) or not head_player.has_animation(state):
			_fail("The three animation partitions are missing state: %s." % state)
			return
		if not _verify_animation_partition(legs_player.get_animation(state), LEG_BONE_NAMES):
			return
		if not _verify_animation_partition(torso_player.get_animation(state), TORSO_BONE_NAMES):
			return
		if not _verify_animation_partition(head_player.get_animation(state), HEAD_BONE_NAMES):
			return

	var constants: Dictionary = player.get_script().get_script_constant_map()
	var aim_speed_multiplier := float(constants["AIM_MOVE_SPEED_MULTIPLIER"])
	if not is_equal_approx(aim_speed_multiplier, 0.62):
		_fail("ADS movement speed is not reduced to the configured aiming pace.")
		return

	for weapon_index in range(weapon_models.size()):
		var weapon := weapon_models[weapon_index] as Node3D
		player.call("_switch_weapon", weapon_index)
		for aim_requested in [false, true]:
			player.set("_aim_requested", aim_requested)
			player.set("_aim_blend", 1.0 if aim_requested else 0.0)
			player.call("_update_aim_visibility")
			player.call("_update_look_skeleton")
			player.call("_update_first_person_camera_pose")
			player.call("_update_weapon_pose")
			skeleton.force_update_all_bone_transforms()
			if camera.cull_mask != (1 if aim_requested else 3) or hands_mesh.visible != aim_requested:
				_fail("The %s render layers do not match the requested aim state." % weapon.name)
				return
			for state in ANIMATION_STATES:
				player.call("_play_body_animation", state, 0.0)
				player.call("_seek_body_animations", 0.12, true)
				player.call("_update_look_skeleton")
				player.call("_update_first_person_camera_pose")
				player.call("_update_weapon_pose")
				skeleton.force_update_all_bone_transforms()
				if not _verify_weapon_contacts(player, skeleton, weapon_attachment, weapon, weapon_index, weapon_finger_targets[weapon_index]):
					return

	player.set("_aim_requested", true)
	player.set("_aim_blend", 1.0)
	player.call("_update_aim_visibility")
	if camera.cull_mask != 1 or not hands_mesh.visible or not crosshair.visible:
		_fail("ADS does not show the isolated hands and centered weapon reticle on render layer 1.")
		return
	if not shadow_proxy.visible:
		_fail("The full-body shadow proxy is hidden during ADS.")
		return

	crosshair.call("set_weapon_profile", 0)
	crosshair.call("set_spread", 0.0)
	crosshair.call("set_weapon_profile", 1)
	crosshair.call("set_weapon_profile", 0)

	player.set("_aim_blend", 1.0)
	player.set("_shot_sequence_reset_timer", 0.0)
	player.set("_shots_in_sequence", 0)
	player.set("_fire_mode", 0)
	var single_spread := float(player.call("_calculate_shot_spread"))

	player.set("_fire_mode", 1)
	var burst_spread := 0.0
	for burst_index in range(3):
		burst_spread = float(player.call("_calculate_shot_spread", burst_index))

	player.set("_fire_mode", 2)
	player.set("_shot_sequence_reset_timer", 0.32)
	player.set("_shots_in_sequence", 0)
	var automatic_spread := 0.0
	var shot_directions: Array[Vector3] = []
	for shot_index in range(10):
		automatic_spread = float(player.call("_calculate_shot_spread"))
		shot_directions.append(player.call("_create_shot_direction", automatic_spread))

	if not (single_spread < burst_spread and burst_spread < automatic_spread):
		_fail("Single fire, three-round burst, and automatic fire do not have increasing spread.")
		return
	for shot_direction in shot_directions:
		if not is_equal_approx(shot_direction.length(), 1.0):
			_fail("The hitscan shot direction is not normalized.")
			return
	var direction_changed := false
	for direction_index in range(1, shot_directions.size()):
		if shot_directions[direction_index].dot(shot_directions[direction_index - 1]) < 0.999999:
			direction_changed = true
			break
	if not direction_changed:
		_fail("Automatic fire does not vary its shot trajectory.")
		return

	player.set("_fire_mode", 1)
	player.call("_schedule_burst_shots", 30)
	if int(player.get("_burst_shots_remaining")) != 2:
		_fail("A full 30-round magazine does not schedule the remaining two burst rounds.")
		return
	player.call("_update_weapon_firing", 0.04)
	if int(player.get("_burst_shots_remaining")) != 2 or absf(float(player.get("_burst_shot_timer")) - 0.06) > 0.001:
		_fail("The scheduled burst interval does not advance without firing before its deadline.")
		return
	player.call("_schedule_burst_shots", 2)
	if int(player.get("_burst_shots_remaining")) != 1:
		_fail("A two-round magazine does not schedule exactly one remaining burst round.")
		return
	player.call("_schedule_burst_shots", 1)
	if int(player.get("_burst_shots_remaining")) != 0 or not is_zero_approx(float(player.get("_burst_shot_timer"))):
		_fail("A one-round magazine incorrectly schedules additional burst rounds.")
		return

	player.set("_fire_mode", 2)
	player.call("_cycle_fire_mode")
	if int(player.get("_fire_mode")) != 0:
		_fail("The fire-mode selector does not cycle from automatic back to single fire.")
		return

	print("Weapon runtime verification passed.")
	print("ADS: BIP01 shadow proxy, isolated skin-weighted hands, and centered crosshair.")
	print("Grip IK: six finger contacts and two palms remain aligned through all locomotion and jump states.")
	print("Movement: ADS speed multiplier %.2f." % aim_speed_multiplier)
	print("Fire modes: single %.3f rad, three-round burst %.3f rad, automatic %.3f rad." % [single_spread, burst_spread, automatic_spread])
	print("Automatic trajectories: %d sampled directions." % shot_directions.size())
	var fire_audio := player.get_node_or_null("WeaponFireAudio") as AudioStreamPlayer
	if fire_audio != null:
		fire_audio.stop()
		fire_audio.stream = null
	battlefield.free()
	await process_frame
	await process_frame
	quit(0)


## Verifies that an animation contains tracks from exactly one imported BIP01 partition.
func _verify_animation_partition(animation: Animation, bone_names: Array) -> bool:
	if animation == null:
		_fail("An animation partition contains a null animation resource.")
		return false
	for track_index in range(animation.get_track_count()):
		var track_path := str(animation.track_get_path(track_index))
		var separator_index := track_path.rfind(":")
		if separator_index < 0:
			_fail("The animation contains an unsupported track path: %s." % track_path)
			return false
		var bone_name := track_path.substr(separator_index + 1)
		if bone_name not in bone_names:
			_fail("The animation contains a bone from another partition: %s." % bone_name)
			return false
	return true


## Verifies palm and fingertip distances against the active rifle's calibrated mesh contacts.
func _verify_weapon_contacts(player: Node, skeleton: Skeleton3D, attachment: Node3D, weapon: Node3D, weapon_index: int, finger_targets: Dictionary) -> bool:
	var skeleton_to_attachment := attachment.global_transform.affine_inverse() * skeleton.global_transform
	var attachment_to_skeleton := skeleton_to_attachment.affine_inverse()
	for side in ["Right", "Left"]:
		var grip: Vector3 = player.get("_weapon_grip_right")[weapon_index] if side == "Right" else player.get("_weapon_grip_left")[weapon_index]
		var target_palm: Vector3 = attachment_to_skeleton * grip
		var current_palm: Vector3 = player.call("_get_hand_palm_center", side)
		var palm_error := current_palm.distance_to(target_palm)
		if not is_finite(palm_error) or palm_error > MAX_PALM_DISTANCE:
			_fail("The %s %s palm misses its grip by %.6f m." % [weapon.name, side, palm_error])
			return false

	for finger_chain in RIGHT_FINGER_CHAINS + LEFT_FINGER_CHAINS:
		var tip_name: String = finger_chain[-1]
		if not finger_targets.has(tip_name):
			_fail("The %s fingertip contact map is missing %s." % [weapon.name, tip_name])
			return false
		var target_world: Vector3 = weapon.global_transform * finger_targets[tip_name]
		var target_skeleton: Vector3 = skeleton.global_transform.affine_inverse() * target_world
		var tip_index := skeleton.find_bone(tip_name)
		if tip_index < 0:
			_fail("The player skeleton is missing fingertip bone %s." % tip_name)
			return false
		var actual_tip := skeleton.get_bone_global_pose(tip_index).origin
		var fingertip_error := actual_tip.distance_to(target_skeleton)
		if not is_finite(fingertip_error) or fingertip_error > MAX_FINGERTIP_DISTANCE:
			var failing_chain: Array = []
			for candidate_chain in RIGHT_FINGER_CHAINS + LEFT_FINGER_CHAINS:
				if candidate_chain[-1] == tip_name:
					failing_chain = candidate_chain
					break
			var proximal := skeleton.get_bone_global_pose(skeleton.find_bone(failing_chain[0])).origin
			var middle := skeleton.get_bone_global_pose(skeleton.find_bone(failing_chain[1])).origin
			var chain_reach := proximal.distance_to(middle) + middle.distance_to(actual_tip)
			var target_reach := proximal.distance_to(target_skeleton)
			_fail("The %s fingertip %s misses its contact by %.6f m (aim=%s, legs=%s, torso=%s, head=%s, reach=%.6f/%.6f)." % [weapon.name, tip_name, fingertip_error, player.get("_aim_requested"), (player.get("_body_animation_player") as AnimationPlayer).current_animation, (player.get("_body_torso_animation_player") as AnimationPlayer).current_animation, (player.get("_body_head_animation_player") as AnimationPlayer).current_animation, target_reach, chain_reach])
			return false
	return true


## Reports one failed weapon-runtime assertion and exits with a nonzero result.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)
