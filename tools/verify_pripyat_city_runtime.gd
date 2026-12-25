extends SceneTree

## Instantiates the Pripyat city scene and validates its skyline, PBR materials, weather, and first-person player.
func _initialize() -> void:
	call_deferred("_verify")


## Verifies the city composition, imported PBR texture sets, puddles, weather particles, and player camera.
func _verify() -> void:
	var city_scene := load("res://scenes/pripyat_city.tscn") as PackedScene
	if city_scene == null:
		_fail("Unable to load the Pripyat city scene.")
		return

	var city := city_scene.instantiate()
	root.add_child(city)
	await process_frame
	await process_frame

	var player := city.get_node_or_null("Player") as CharacterBody3D
	var ferris_wheel := city.get_node_or_null("PripyatFerrisWheel") as Node3D
	var environment := city.get_node_or_null("PripyatEnvironment") as WorldEnvironment
	var observation_platform := city.get_node_or_null("RooftopObservationPlatform") as StaticBody3D
	if player == null or ferris_wheel == null or environment == null or observation_platform == null:
		_fail("The Pripyat city scene is missing the player, Ferris wheel, or environment.")
		return

	var buildings := city.get_tree().get_nodes_in_group("pripyat_buildings")
	var facade_batches := city.get_tree().get_nodes_in_group("pripyat_facade_architecture")
	var facade_window_count := int(city.get("_facade_window_count"))
	var side_window_count := int(city.get("_side_window_count"))
	var broken_window_count := int(city.get("_broken_window_count"))
	var balcony_count := int(city.get("_balcony_count"))
	var facade_instance_count := int(city.get("_facade_instance_count"))
	var air_conditioner_count := int(city.get("_air_conditioner_count"))
	var roof_equipment := city.get_tree().get_nodes_in_group("pripyat_roof_equipment")
	var rooftop_water_tanks := city.get_tree().get_nodes_in_group("pripyat_rooftop_water_tanks")
	var rooftop_antennas := city.get_tree().get_nodes_in_group("pripyat_rooftop_antennas")
	var forest := city.get_tree().get_nodes_in_group("pripyat_forest")
	if buildings.size() < 12:
		_fail("The Pripyat city scene does not contain the expected residential and civic buildings.")
		return
	if facade_batches.size() < 80 or facade_instance_count < 5000:
		_fail("The modular facade detail is missing its batched window, balcony, or drainage geometry.")
		return
	if facade_window_count < 600 or side_window_count < 400 or broken_window_count < 50:
		_fail("The city facades do not contain enough front, side, and damaged windows.")
		return
	if balcony_count < 60:
		_fail("The residential apartment facades do not contain their balcony sections.")
		return
	if air_conditioner_count < 50:
		_fail("The residential apartment facades do not contain enough external air-conditioning units.")
		return
	if roof_equipment.size() != buildings.size() or rooftop_water_tanks.size() < 5 or rooftop_antennas.size() != buildings.size():
		_fail("The roof equipment groups are missing ventilation, water tanks, or antenna masts.")
		return
	if forest.size() != 2:
		_fail("The leafless forest is not built from its two batched mesh groups.")
		return

	var trunks := forest[0] as MultiMeshInstance3D
	var branches := forest[1] as MultiMeshInstance3D
	if trunks.multimesh == null or trunks.multimesh.instance_count < 150:
		_fail("The forest does not contain enough batched tree trunks.")
		return
	if branches.multimesh == null or branches.multimesh.instance_count < trunks.multimesh.instance_count * 3:
		_fail("The forest branches are missing or incomplete.")
		return

	if ferris_wheel.get_child_count() < 100:
		_fail("The Ferris wheel does not contain its frame, radial braces, and passenger cabins.")
		return
	if absf(player.position.x) > 0.01 or absf(player.position.z - 48.0) > 0.01 or player.position.y < 9.7 or player.position.y > 10.01:
		_fail("The player spawn point is not located on the foreground rooftop.")
		return

	var camera := player.get("_camera") as Camera3D
	if camera == null:
		_fail("The first-person player camera was not initialized.")
		return

	var concrete_material := city.get("_concrete_material") as StandardMaterial3D
	var plaster_material := city.get("_light_concrete_material") as StandardMaterial3D
	var asphalt_material := city.get("_asphalt_material") as StandardMaterial3D
	var bark_material := city.get("_bark_material") as StandardMaterial3D
	var forest_ground_material := city.get("_forest_ground_material") as StandardMaterial3D
	var leaf_litter_material := city.get("_leaf_litter_material") as StandardMaterial3D
	var forest_floor := city.get_node_or_null("PripyatForestFloor") as MeshInstance3D
	var leaf_litter := city.get_tree().get_nodes_in_group("pripyat_leaf_litter")
	if concrete_material == null or plaster_material == null or asphalt_material == null:
		_fail("One or more imported building and roadway PBR materials were not created.")
		return
	if bark_material == null or forest_ground_material == null or leaf_litter_material == null or forest_floor == null:
		_fail("One or more imported bark and forest-floor PBR materials were not created.")
		return
	if leaf_litter.size() != 1:
		_fail("The forest does not contain its batched dry-leaf litter layer.")
		return
	var leaf_litter_mesh := leaf_litter[0] as MultiMeshInstance3D
	if leaf_litter_mesh.multimesh == null or leaf_litter_mesh.multimesh.instance_count < 100:
		_fail("The forest dry-leaf litter layer does not contain enough batched ground patches.")
		return
	if forest_floor.material_override != forest_ground_material or leaf_litter_mesh.material_override != leaf_litter_material:
		_fail("The forest-floor textures are not connected to their scene geometry.")
		return
	if trunks.material_override != bark_material:
		_fail("The tree trunk meshes do not use their bark PBR material.")
		return

	for material in [concrete_material, plaster_material, asphalt_material, bark_material, forest_ground_material, leaf_litter_material]:
		if material.albedo_texture == null or material.normal_texture == null:
			_fail("A city PBR material is missing its albedo or normal map.")
			return
		if material.roughness_texture == null or material.ao_texture == null:
			_fail("A city PBR material is missing its roughness or ambient-occlusion map.")
			return
		if not material.uv1_triplanar:
			_fail("A city PBR material does not use triplanar mapping for its concrete geometry.")
			return

	var puddles := city.get_tree().get_nodes_in_group("pripyat_puddles")
	if puddles.size() < 12:
		_fail("The damaged roadway does not contain its reflective puddle surfaces.")
		return
	var weather_effects := city.get_tree().get_nodes_in_group("pripyat_weather_effects")
	if weather_effects.size() < 6:
		_fail("The city is missing its local fog, smoke, or rain emitters.")
		return

	var rain := player.get_node_or_null("FirstPersonRain") as CPUParticles3D
	var smoke_emitters: Array = city.get("_smoke_emitters")
	var fog_panels: Array = city.get("_fog_panels")
	if rain == null:
		_fail("The first-person rain particle field is not active.")
		return
	if smoke_emitters.size() < 2 or fog_panels.size() != 3:
		_fail("The distant smoke columns or animated atmospheric fog sheets are incomplete.")
		return
	var graphics_settings := root.get_node_or_null("GraphicsSettings")
	if graphics_settings == null:
		_fail("The graphics settings autoload is unavailable.")
		return
	var original_quality: String = graphics_settings.current_quality
	graphics_settings.current_quality = "Очень низкий"
	graphics_settings.apply_quality()
	await process_frame
	if environment.environment.glow_enabled or environment.environment.fog_enabled:
		_fail("The Very Low graphics profile does not disable bloom and distance fog.")
		return
	if rain.emitting:
		_fail("The Very Low graphics profile does not disable rain particles.")
		return
	for smoke_emitter in smoke_emitters:
		if (smoke_emitter as CPUParticles3D).emitting:
			_fail("The Very Low graphics profile does not disable smoke particles.")
			return
	for fog_panel in fog_panels:
		if (fog_panel as VisualInstance3D).visible:
			_fail("The Very Low graphics profile does not hide the atmospheric fog sheets.")
			return

	graphics_settings.current_quality = "Низкий"
	graphics_settings.apply_quality()
	await process_frame
	if not environment.environment.fog_enabled or environment.environment.glow_enabled:
		_fail("The Low graphics profile does not retain distance fog while disabling bloom.")
		return
	if rain.emitting:
		_fail("The Low graphics profile does not disable the full rain particle field.")
		return
	for smoke_emitter in smoke_emitters:
		if not (smoke_emitter as CPUParticles3D).emitting or (smoke_emitter as CPUParticles3D).amount != 16:
			_fail("The Low graphics profile does not apply its reduced smoke particle budget.")
			return

	graphics_settings.current_quality = "Высокий"
	graphics_settings.apply_quality()
	await process_frame
	if not environment.environment.fog_enabled or not environment.environment.glow_enabled:
		_fail("The High graphics profile does not enable distance fog and subtle bloom.")
		return
	if not rain.emitting or rain.amount != 240:
		_fail("The High graphics profile does not enable the full rain particle budget.")
		return
	for smoke_emitter in smoke_emitters:
		if not (smoke_emitter as CPUParticles3D).emitting or (smoke_emitter as CPUParticles3D).amount != 68:
			_fail("The High graphics profile does not enable the full smoke particle budget.")
			return
	for fog_panel in fog_panels:
		if not (fog_panel as VisualInstance3D).visible:
			_fail("The High graphics profile does not display the atmospheric fog sheets.")
			return
	graphics_settings.current_quality = original_quality
	graphics_settings.apply_quality()
	await process_frame

	print("Pripyat city runtime verification passed.")
	print("Architecture: %d civic, residential, and foreground building shells." % buildings.size())
	print("Facades: %d front windows, %d side windows, %d damaged panes, and %d balconies." % [
		facade_window_count,
		side_window_count,
		broken_window_count,
		balcony_count
	])
	print("Facade batching: %d MultiMesh groups and %d individual geometry instances." % [
		facade_batches.size(),
		facade_instance_count
	])
	print("Building services: %d AC units, %d roof equipment sets, %d water tanks, and %d antennas." % [
		air_conditioner_count,
		roof_equipment.size(),
		rooftop_water_tanks.size(),
		rooftop_antennas.size()
	])
	print("Forest: %d batched trunks and %d branch segments." % [
		trunks.multimesh.instance_count,
		branches.multimesh.instance_count
	])
	print("PBR: six CC0 texture sets (3 x 2K architecture, 3 x 1K forest) with albedo, OpenGL normal, roughness, and AO maps.")
	print("Forest floor: %d batched dry-leaf patches and bark-mapped tree meshes." % leaf_litter_mesh.multimesh.instance_count)
	print("Road: %d irregular reflective puddle meshes." % puddles.size())
	print("Weather: %d rain particles, %d fog sheets, and %d smoke emitters." % [
		rain.amount,
		fog_panels.size(),
		smoke_emitters.size()
	])
	print("Landmark: Ferris wheel with %d frame and cabin components." % ferris_wheel.get_child_count())
	print("Atmosphere: filmic tonemapping, glow, and distance fog enabled.")
	print("Player: rooftop camera position %s, forward %s." % [camera.global_position, -camera.global_transform.basis.z.normalized()])
	quit()


## Reports one failed city-scene assertion and exits with a nonzero result.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)
