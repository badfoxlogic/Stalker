extends SceneTree

var _weapon_fire_feedback_events: Array[int] = []

const BATTLEFIELD_SCENE_PATH := "res://scenes/battlefield.tscn"
const WEAPON_FIRE_AUDIO_PATH := "res://assets/audio/ak_rifle_shot.wav"
const MUZZLE_FLASH_DURATION := 0.055


## Schedules weapon audio and muzzle-flash verification after the battlefield has entered the scene tree.
func _initialize() -> void:
	call_deferred("_verify")


## Validates the WAV stream, both muzzle anchors, per-weapon flash activation, and timed light shutdown.
func _verify() -> void:
	var battlefield_scene := load(BATTLEFIELD_SCENE_PATH) as PackedScene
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

	var audio_player := player.get_node_or_null("WeaponFireAudio") as AudioStreamPlayer
	if audio_player == null or audio_player.stream == null:
		_fail("The player's weapon fire audio player or stream is missing.")
		return
	var audio_stream := audio_player.stream as AudioStreamWAV
	if audio_stream == null:
		_fail("The weapon fire stream is not an AudioStreamWAV resource.")
		return
	if audio_stream.mix_rate != 44100 or audio_stream.stereo or audio_stream.format != AudioStreamWAV.FORMAT_16_BITS:
		_fail("The weapon fire WAV does not use mono 44.1 kHz 16-bit PCM.")
		return
	if audio_stream.data.size() != 21168 or not is_equal_approx(audio_stream.get_length(), 0.24):
		_fail("The weapon fire WAV has an unexpected sample payload or duration.")
		return
	if not is_equal_approx(audio_player.volume_db, -7.0) or audio_player.max_polyphony != 4:
		_fail("The weapon fire audio player does not use its specified mix level or overlapping-shot capacity.")
		return
	player.weapon_fire_feedback_requested.connect(_on_weapon_fire_feedback_requested)
	audio_player.stream = null

	var weapon_models: Array = player.get("_weapon_models")
	var muzzle_flashes: Array = player.get("_weapon_muzzle_flashes")
	var muzzle_lights: Array = player.get("_weapon_muzzle_lights")
	var flash_remaining: Array = player.get("_weapon_muzzle_flash_remaining")
	if weapon_models.size() != 2 or muzzle_flashes.size() != 2 or muzzle_lights.size() != 2 or flash_remaining.size() != 2:
		_fail("The AK-74M and AK-12 do not each have a complete muzzle flash setup.")
		return

	var ak74 := weapon_models[0] as Node3D
	var ak12 := weapon_models[1] as Node3D
	var ak74_flash := muzzle_flashes[0] as Node3D
	var ak12_flash := muzzle_flashes[1] as Node3D
	var ak74_light := muzzle_lights[0] as OmniLight3D
	var ak12_light := muzzle_lights[1] as OmniLight3D
	if ak74 == null or ak12 == null or ak74_flash == null or ak12_flash == null or ak74_light == null or ak12_light == null:
		_fail("One or more weapon muzzle effect nodes have an incompatible type.")
		return
	if ak74_flash.get_parent() != ak74 or ak12_flash.get_parent() != ak12:
		_fail("The muzzle flash nodes are not attached to their corresponding weapon models.")
		return
	if ak74_flash.visible or ak12_flash.visible or ak74_light.visible or ak12_light.visible:
		_fail("A muzzle flash or its light is visible before the first shot.")
		return

	var ak74_constants: Dictionary = player.get_script().get_script_constant_map()
	var ak74_muzzle_position: Vector3 = ak74_constants["AK74M_MUZZLE_POSITION"]
	if ak74_flash.position.distance_to(ak74_muzzle_position) > 0.001:
		_fail("The AK-74M muzzle flash is not located at its imported muzzle anchor.")
		return
	var ak74_flash_forward := (ak74_flash.global_transform.basis * Vector3.UP).normalized()
	var ak74_barrel_forward := (ak74.global_transform.basis * Vector3.FORWARD).normalized()
	if ak74_flash_forward.dot(ak74_barrel_forward) < 0.999:
		_fail("The AK-74M muzzle cone does not point along the barrel axis.")
		return

	var ak12_geometry := ak12.get_node_or_null("Geometry") as Node3D
	var ak12_body_mesh := ak12_geometry.get_node_or_null("Object_4") as MeshInstance3D if ak12_geometry != null else null
	if ak12_body_mesh == null or ak12_body_mesh.mesh == null:
		_fail("The AK-12 barrel geometry is unavailable for its muzzle anchor.")
		return
	var ak12_bounds := ak12_body_mesh.mesh.get_aabb()
	var expected_ak12_muzzle_position := ak12_geometry.position + Vector3(
		ak12_bounds.get_center().x,
		ak12_bounds.end.y,
		ak12_bounds.get_center().z
	)
	if ak12_flash.position.distance_to(expected_ak12_muzzle_position) > 0.001:
		_fail("The AK-12 muzzle flash is not located at the end of the imported barrel geometry.")
		return
	var ak12_flash_forward := (ak12_flash.global_transform.basis * Vector3.UP).normalized()
	var ak12_barrel_forward := (ak12.global_transform.basis * Vector3.UP).normalized()
	if ak12_flash_forward.dot(ak12_barrel_forward) < 0.999:
		_fail("The AK-12 muzzle cone does not point along the imported barrel axis.")
		return

	var initial_ak74_ammo := int(player.get("_weapon_magazine_ammo")[0])
	player.call("_fire_weapon_round")
	if int(player.get("_weapon_magazine_ammo")[0]) != initial_ak74_ammo - 1:
		_fail("The AK-74M fire action does not consume one magazine round.")
		return
	if _weapon_fire_feedback_events != [0] or not ak74_flash.visible or not ak74_light.visible:
		_fail("The AK-74M shot does not request its audio event, muzzle flash, and muzzle light.")
		return
	audio_player.stop()
	if not is_equal_approx(float(flash_remaining[0]), MUZZLE_FLASH_DURATION):
		_fail("The AK-74M muzzle flash does not use its configured 55 ms duration.")
		return

	player.call("_update_muzzle_flash", MUZZLE_FLASH_DURATION * 0.5)
	if not ak74_flash.visible or not ak74_light.visible or ak74_light.light_energy >= 3.2:
		_fail("The AK-74M muzzle light does not fade while its flash timer advances.")
		return
	player.call("_update_muzzle_flash", MUZZLE_FLASH_DURATION)
	if ak74_flash.visible or ak74_light.visible or float(flash_remaining[0]) != 0.0:
		_fail("The AK-74M muzzle flash and light do not turn off when the timer expires.")
		return

	player.call("_switch_weapon", 1)
	var initial_ak12_ammo := int(player.get("_weapon_magazine_ammo")[1])
	player.call("_fire_weapon_round")
	if int(player.get("_weapon_magazine_ammo")[1]) != initial_ak12_ammo - 1:
		_fail("The AK-12 fire action does not consume one magazine round.")
		return
	if _weapon_fire_feedback_events != [0, 1] or not ak12_flash.visible or not ak12_light.visible:
		_fail("The AK-12 shot does not request its audio event, muzzle flash, and muzzle light.")
		return
	if not is_equal_approx(audio_player.pitch_scale, 1.035):
		_fail("The AK-12 fire report does not use its assigned playback pitch.")
		return

	player.call("_update_muzzle_flash", MUZZLE_FLASH_DURATION)
	if ak12_flash.visible or ak12_light.visible:
		_fail("The AK-12 muzzle flash and light do not turn off when the timer expires.")
		return

	print("Weapon fire feedback verification passed.")
	print("Audio: mono 44.1 kHz 16-bit PCM, %.2f seconds." % audio_stream.get_length())
	print("AK-74M: muzzle anchor from the imported view-model metadata.")
	print("AK-12: muzzle anchor from the imported barrel mesh bounds.")
	print("Audio requests: AK-74M and AK-12 each emit one weapon-specific shot event.")
	print("Both weapons: emissive muzzle cone, 55 ms light pulse, and automatic effect shutdown.")
	audio_player.stop()
	audio_player.stream = null
	battlefield.free()
	audio_stream = null
	audio_player = null
	battlefield = null
	await process_frame
	await process_frame
	call_deferred("quit", 0)


## Records the selected weapon index for each generated weapon fire feedback event.
func _on_weapon_fire_feedback_requested(weapon_index: int) -> void:
	_weapon_fire_feedback_events.append(weapon_index)


## Reports a failed weapon feedback contract and terminates the verification process.
func _fail(message: String) -> void:
	push_error(message)
	call_deferred("quit", 1)
