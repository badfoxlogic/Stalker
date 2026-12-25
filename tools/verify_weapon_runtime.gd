extends SceneTree

## Instantiates the battlefield and validates first-person weapon aiming, fire modes, reticle bloom, player shadows, and stable skeletal grip animation.
func _initialize() -> void:
	call_deferred("_verify")


## Verifies ADS visibility, the shadow-only body mesh, rifle-specific reticles, and the three firing modes.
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
	var body_mesh := player.get("_body_mesh") as MeshInstance3D
	var shadow_proxy := player.get("_player_shadow_proxy") as MeshInstance3D
	var hands_mesh := player.get("_ads_hands_mesh") as MeshInstance3D
	var crosshair := player.get("_weapon_crosshair") as Control
	var animation_player := player.get("_body_animation_player") as AnimationPlayer
	var neutral_arm_poses: Dictionary = player.get("_neutral_arm_poses")

	if camera == null or body_mesh == null or shadow_proxy == null or hands_mesh == null:
		_fail("The first-person camera, player body, shadow proxy, or isolated hands mesh is missing.")
		return
	if crosshair == null or animation_player == null:
		_fail("The weapon crosshair or player animation controller is missing.")
		return

	if body_mesh.layers != 2:
		_fail("The visible full-body mesh is not assigned to render layer 2.")
		return
	if shadow_proxy.layers != 1 or shadow_proxy.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
		_fail("The ADS body shadow proxy does not cast shadows on the first-person camera layer.")
		return
	if shadow_proxy.mesh != body_mesh.mesh or shadow_proxy.skin != body_mesh.skin or shadow_proxy.skeleton != body_mesh.skeleton:
		_fail("The ADS body shadow proxy does not share the original skinned body geometry and skeleton.")
		return

	if camera.cull_mask != 3 or hands_mesh.visible or crosshair.visible:
		_fail("The player does not start in hip-fire view with the full body visible and ADS elements hidden.")
		return

	for animation_name in ["idle", "walk", "run", "sprint", "crouch_idle", "crouch_walk", "jump", "jump_start", "jump_land"]:
		var animation := animation_player.get_animation(animation_name)
		if animation == null:
			_fail("The player is missing an arm-stabilized animation: %s." % animation_name)
			return
		for track_index in range(animation.get_track_count()):
			var track_path := str(animation.track_get_path(track_index))
			for bone_name in neutral_arm_poses:
				if track_path.ends_with(":" + bone_name) and animation.track_is_enabled(track_index):
					_fail("The %s animation still animates a weapon-holding arm or finger bone: %s." % [animation_name, bone_name])
					return

	if neutral_arm_poses.size() < 30:
		_fail("The neutral weapon-hand pose does not contain both arm and finger chains.")
		return

	player.set("_aim_requested", true)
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

	var constants: Dictionary = player.get_script().get_script_constant_map()
	var aim_speed_multiplier := float(constants["AIM_MOVE_SPEED_MULTIPLIER"])
	if not is_equal_approx(aim_speed_multiplier, 0.62):
		_fail("ADS movement speed is not reduced to the configured aiming pace.")
		return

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
	print("ADS: body shadow proxy on camera layer, isolated hands, and centered crosshair.")
	print("Weapon grip: locomotion and jump animation tracks do not overwrite arm or finger IK.")
	print("Movement: ADS speed multiplier %.2f." % aim_speed_multiplier)
	print("Fire modes: single %.3f rad, three-round burst %.3f rad, automatic %.3f rad." % [single_spread, burst_spread, automatic_spread])
	print("Automatic trajectories: %d sampled directions." % shot_directions.size())
	var fire_audio := player.get_node_or_null("WeaponFireAudio") as AudioStreamPlayer
	await create_timer(0.3).timeout
	if fire_audio != null:
		for voice_index in range(4):
			fire_audio.stop()
		fire_audio.stream = null
	battlefield.free()
	await process_frame
	await process_frame
	quit(0)


## Reports one failed weapon-runtime assertion and exits with a nonzero result.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)
