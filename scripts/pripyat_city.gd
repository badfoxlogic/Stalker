extends Node3D

const PLAYER_SPAWN_POSITION := Vector3(0.0, 25.22, 45.45)
const CITY_GROUND_SIZE := Vector3(2400.0, 1.0, 2400.0)
const CITY_BUILDING_GROUP := "pripyat_buildings"

var _random := RandomNumberGenerator.new()
var _concrete_material: StandardMaterial3D
var _light_concrete_material: StandardMaterial3D
var _stained_concrete_material: StandardMaterial3D
var _dark_concrete_material: StandardMaterial3D
var _window_material: StandardMaterial3D
var _broken_window_material: StandardMaterial3D
var _roof_material: StandardMaterial3D
var _rust_material: StandardMaterial3D
var _metal_material: StandardMaterial3D
var _board_material: StandardMaterial3D
var _asphalt_material: StandardMaterial3D
var _bark_material: StandardMaterial3D
var _forest_ground_material: StandardMaterial3D
var _leaf_litter_material: StandardMaterial3D
var _puddle_material: StandardMaterial3D
var _water_stain_material: StandardMaterial3D
var _fog_noise_texture: NoiseTexture2D
var _fog_panels: Array[MeshInstance3D] = []
var _smoke_emitters: Array[CPUParticles3D] = []
var _puddle_count := 0
var _facade_window_count := 0
var _side_window_count := 0
var _broken_window_count := 0
var _balcony_count := 0
var _air_conditioner_count := 0
var _facade_instance_count := 0
var _tree_trunk_transforms: Array[Transform3D] = []
var _tree_branch_transforms: Array[Transform3D] = []
var _leaf_litter_transforms: Array[Transform3D] = []
var _facade_wall_large_mesh: Mesh
var _facade_wall_small_mesh: Mesh
var _facade_window_large_mesh: Mesh
var _facade_window_small_mesh: Mesh
var _facade_cornice_mesh: Mesh
var _facade_base_mesh: Mesh
var _facade_module_wall_count := 0
var _facade_module_window_count := 0


## Builds the Pripyat city panorama, abandoned buildings, Ferris wheel, leafless forest, and first-person player.
func _ready() -> void:
	_random.seed = 20301230
	_create_materials()
	_build_environment()
	_build_ground()
	_build_forest_floor()
	_build_foreground_rooftops()
	_build_central_city()
	_build_distant_apartments()
	_build_ferris_wheel()
	_build_leafless_forest()
	_build_leaf_litter()
	_build_urban_debris()
	_build_puddles()
	_build_weather_effects()
	_spawn_player()
	_attach_rain_to_player()
	_build_hud()
	GraphicsSettings.current_quality = "Средний"
	GraphicsSettings.apply_quality()


## Loads the CC0 concrete and asphalt PBR maps and creates the glass, wet-surface, and oxidized-metal materials.
func _create_materials() -> void:
	_concrete_material = _load_pbr_material("concrete", Color(0.76, 0.78, 0.75), 0.72, 0.44)
	_light_concrete_material = _load_pbr_material("concrete_wall_001", Color(0.91, 0.90, 0.85), 0.58, 0.38)
	_stained_concrete_material = _load_pbr_material("concrete", Color(0.61, 0.64, 0.60), 0.88, 0.56)
	_asphalt_material = _load_pbr_material("asphalt_floor", Color(0.63, 0.66, 0.63), 1.35, 0.62)
	_bark_material = _load_pbr_material("bark_brown_02", Color(0.66, 0.63, 0.58), 1.65, 0.48)
	_forest_ground_material = _load_pbr_material("forest_ground_05", Color(0.72, 0.73, 0.68), 1.35, 0.34)
	_leaf_litter_material = _load_pbr_material("dry_decay_leaves", Color(0.78, 0.72, 0.59), 1.15, 0.28)
	_dark_concrete_material = _concrete_material.duplicate() as StandardMaterial3D
	_dark_concrete_material.albedo_color = Color(0.43, 0.46, 0.43)
	_window_material = _make_material(Color(0.035, 0.052, 0.058), 0.18)
	_window_material.metallic = 0.12

	_broken_window_material = _make_material(Color(0.012, 0.016, 0.015), 0.98)
	_roof_material = _asphalt_material.duplicate() as StandardMaterial3D
	_roof_material.albedo_color = Color(0.34, 0.38, 0.36)
	_roof_material.roughness = 0.92
	_rust_material = _make_material(Color(0.19, 0.12, 0.075), 0.88)
	_metal_material = _make_material(Color(0.105, 0.12, 0.115), 0.76)
	_board_material = _make_material(Color(0.22, 0.17, 0.11), 0.96)
	_puddle_material = _make_material(Color(0.045, 0.060, 0.062), 0.11)
	_puddle_material.metallic = 0.18

	_puddle_material.clearcoat_enabled = true
	_puddle_material.clearcoat = 0.72
	_puddle_material.clearcoat_roughness = 0.08
	_water_stain_material = _make_material(Color(0.11, 0.13, 0.12), 0.99)
	_load_facade_modules()


## Loads the reusable plaster wall and glazed window meshes from the imported Poly Haven modular facade kit.
func _load_facade_modules() -> void:
	const FACADE_SCENE_PATH := "res://assets/environment/facades/modular_urban_apartments_facade/modular_urban_apartments_facade_1k.gltf"
	var facade_scene := load(FACADE_SCENE_PATH) as PackedScene
	if facade_scene == null:
		push_error("The modular urban apartments facade scene is unavailable: %s" % FACADE_SCENE_PATH)
		return

	var facade_root := facade_scene.instantiate()
	_facade_wall_large_mesh = _find_facade_module(facade_root, "wall_window_centered_large_01")
	_facade_wall_small_mesh = _find_facade_module(facade_root, "wall_window_centered_small_01")
	_facade_window_large_mesh = _find_facade_module(facade_root, "window_centered_large_01")
	_facade_window_small_mesh = _find_facade_module(facade_root, "window_centered_small_01")
	_facade_cornice_mesh = _find_facade_module(facade_root, "cornice_standard_standard_01")
	_facade_base_mesh = _find_facade_module(facade_root, "base_standard_01")
	facade_root.free()

	if _facade_wall_large_mesh == null or _facade_wall_small_mesh == null or _facade_window_large_mesh == null or _facade_window_small_mesh == null or _facade_cornice_mesh == null or _facade_base_mesh == null:
		push_error("The modular facade kit requires both wall-window modules and their matching glazing meshes.")
		return

	var facade_plaster_material := _light_concrete_material.duplicate() as StandardMaterial3D
	facade_plaster_material.albedo_color = Color(0.78, 0.84, 0.86)
	var large_wall_array := _facade_wall_large_mesh as ArrayMesh
	var small_wall_array := _facade_wall_small_mesh as ArrayMesh
	if large_wall_array == null or small_wall_array == null:
		push_error("The imported plaster facade modules must use ArrayMesh resources.")
		return
	large_wall_array.surface_set_material(0, facade_plaster_material)
	small_wall_array.surface_set_material(0, facade_plaster_material)

	var facade_trim_material := _stained_concrete_material.duplicate() as StandardMaterial3D
	facade_trim_material.albedo_color = Color(0.72, 0.75, 0.73)
	var cornice_array := _facade_cornice_mesh as ArrayMesh
	var base_array := _facade_base_mesh as ArrayMesh
	if cornice_array == null or base_array == null:
		push_error("The imported facade cornice and base modules must use ArrayMesh resources.")
		return
	cornice_array.surface_set_material(0, facade_trim_material)
	base_array.surface_set_material(0, facade_trim_material)


## Finds a named imported MeshInstance3D and returns its shared mesh resource.
func _find_facade_module(parent: Node, module_name: String) -> Mesh:
	if parent.name == module_name:
		var module := parent as MeshInstance3D
		if module != null:
			return module.mesh
	for child in parent.get_children():
		var mesh := _find_facade_module(child, module_name)
		if mesh != null:
			return mesh
	return null


## Establishes an overcast sky, low-contrast sunlight, ambient fill, and atmospheric distance fog.
func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	world_environment.name = "PripyatEnvironment"
	world_environment.add_to_group("quality_environment")
	world_environment.add_to_group("quality_glow")

	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.58
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.background_energy_multiplier = 0.70
	environment.glow_enabled = true
	environment.glow_intensity = 0.18
	environment.glow_strength = 0.35
	environment.glow_bloom = 0.055
	environment.glow_hdr_threshold = 1.35
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 0.88
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.54, 0.58, 0.62)
	environment.fog_density = 0.0027
	environment.fog_sky_affect = 0.62
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 0.96
	environment.adjustment_contrast = 1.20
	environment.adjustment_saturation = 0.82

	var sky := Sky.new()
	var sky_material := PanoramaSkyMaterial.new()
	var sky_texture := load("res://assets/environment/pripyat/kloofendal_overcast_puresky_2k.hdr") as Texture2D
	if sky_texture == null:
		push_error("The Pripyat overcast HDRI sky texture is unavailable.")
		return
	sky_material.panorama = sky_texture
	sky_material.energy_multiplier = 1.0
	sky.sky_material = sky_material
	environment.sky = sky
	world_environment.environment = environment
	add_child(world_environment)

	var sunlight := DirectionalLight3D.new()
	sunlight.name = "CloudFilteredSunlight"
	sunlight.rotation_degrees = Vector3(-34.0, -24.0, 0.0)
	sunlight.light_color = Color(0.88, 0.86, 0.81)
	sunlight.light_energy = 0.76
	sunlight.shadow_enabled = true
	sunlight.directional_shadow_max_distance = 88.0
	sunlight.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sunlight.shadow_bias = 0.055
	sunlight.shadow_normal_bias = 0.72
	sunlight.add_to_group("quality_shadows")
	add_child(sunlight)


## Creates the broad neglected ground plane, cracked access roads, and concrete viewing-block foundation.
func _build_ground() -> void:
	var ground_material := _forest_ground_material.duplicate() as StandardMaterial3D
	ground_material.albedo_color = Color(0.68, 0.71, 0.65)
	var road_material := _asphalt_material
	var faded_marking_material := _make_material(Color(0.34, 0.34, 0.29), 0.98)

	_add_static_box(self, CITY_GROUND_SIZE, Vector3(0.0, -0.55, -850.0), ground_material, "CityGround")
	_add_box(self, Vector3(17.0, 0.08, 118.0), Vector3(1.0, -0.035, -31.0), road_material)
	_add_box(self, Vector3(17.0, 0.09, 0.18), Vector3(1.0, 0.025, -31.0), faded_marking_material)
	_add_box(self, Vector3(0.16, 0.09, 12.0), Vector3(-7.1, 0.025, -31.0), faded_marking_material)
	_add_box(self, Vector3(0.16, 0.09, 12.0), Vector3(9.1, 0.025, -31.0), faded_marking_material)

	for index in range(18):
		var crack_x := _random.randf_range(-7.0, 8.0)
		var crack_z := _random.randf_range(-87.0, 15.0)
		var crack_length := _random.randf_range(0.8, 3.8)
		var crack := _add_box(self, Vector3(0.035, 0.018, crack_length), Vector3(crack_x, 0.015, crack_z), _dark_concrete_material)
		crack.rotation.y = _random.randf_range(-0.8, 0.8)


## Builds the close foreground buildings and a roof deck that serves as the opening observation point.
func _build_foreground_rooftops() -> void:
	_create_building(
		"ForegroundRoofBlock",
		Vector3(0.0, 4.9, 30.0),
		Vector3(34.0, 9.8, 21.0),
		4,
		13,
		_light_concrete_material,
		true
	)

	_create_building(
		"ForegroundRightBlock",
		Vector3(27.0, 3.9, 29.0),
		Vector3(17.0, 7.8, 18.0),
		3,
		7,
		_concrete_material,
		false
	)

	_add_roof_parapet(self, Vector3(34.0, 9.8, 21.0), Vector3(0.0, 4.9, 30.0), 0.42)
	_add_roof_parapet(self, Vector3(17.0, 7.8, 18.0), Vector3(27.0, 3.9, 29.0), 0.34)
	_add_roof_installations(Vector3(-9.0, 9.84, 27.0), 7)
	_add_roof_installations(Vector3(5.0, 9.84, 34.0), 5)
	_build_observation_platform()


## Creates an open 25-metre observation deck with four steel support columns and a walkable collision surface.
func _build_observation_platform() -> void:
	const PLATFORM_CENTER := Vector3(0.0, 25.0, 48.0)
	const DECK_TOP := 25.22

	var platform := StaticBody3D.new()
	platform.name = "RooftopObservationPlatform"
	platform.add_to_group("pripyat_observation_platform")
	platform.position = PLATFORM_CENTER

	var deck := MeshInstance3D.new()
	deck.name = "ObservationDeck"
	var deck_mesh := BoxMesh.new()
	deck_mesh.size = Vector3(9.0, 0.44, 6.0)
	deck.mesh = deck_mesh
	deck.material_override = _roof_material
	platform.add_child(deck)

	var collision := CollisionShape3D.new()
	var collision_shape := BoxShape3D.new()
	collision_shape.size = deck_mesh.size
	collision.shape = collision_shape
	platform.add_child(collision)
	add_child(platform)

	for x_position in [-3.8, 3.8]:
		for z_position in [-2.4, 2.4]:
			_add_rod(
				self,
				Vector3(x_position, 0.0, PLATFORM_CENTER.z + z_position),
				Vector3(x_position, DECK_TOP - 0.18, PLATFORM_CENTER.z + z_position),
				0.14,
				_rust_material
			)



## Places the central white concrete civic building, long public hall, stairwell wings, and smaller service blocks.
func _build_central_city() -> void:
	_create_building(
		"CentralCivicBuilding",
		Vector3(1.0, 6.7, -6.0),
		Vector3(24.0, 13.4, 12.0),
		5,
		12,
		_light_concrete_material,
		true
	)

	_create_building(
		"RaisedRearHall",
		Vector3(-7.2, 9.2, -8.4),
		Vector3(15.0, 18.4, 8.0),
		6,
		7,
		_concrete_material,
		false
	)

	_create_building(
		"LongPublicHall",
		Vector3(22.0, 5.8, -7.2),
		Vector3(19.0, 11.6, 13.0),
		4,
		14,
		_stained_concrete_material,
		false
	)

	_create_building(
		"LeftServiceBlock",
		Vector3(-26.0, 4.1, -6.0),
		Vector3(14.0, 8.2, 12.0),
		3,
		8,
		_concrete_material,
		false
	)

	_create_building(
		"RightServiceBlock",
		Vector3(42.0, 3.3, -14.0),
		Vector3(13.0, 6.6, 11.0),
		2,
		7,
		_stained_concrete_material,
		false
	)

	_build_external_fire_escape(Vector3(-7.0, 0.0, -3.9), 17.0)
	_build_external_fire_escape(Vector3(7.2, 0.0, -3.9), 17.0)
	_add_roof_installations(Vector3(0.0, 13.48, -7.0), 9)
	_add_roof_installations(Vector3(22.0, 11.68, -8.0), 8)


## Creates the distant residential towers and broad apartment slabs visible beyond the forest.
func _build_distant_apartments() -> void:
	_create_building("ApartmentTowerWest", Vector3(-24.0, 17.5, -54.0), Vector3(13.0, 35.0, 12.0), 12, 6, _light_concrete_material, false)
	_create_building("ApartmentTowerCenter", Vector3(-3.0, 19.0, -65.0), Vector3(15.0, 38.0, 13.0), 13, 7, _concrete_material, false)
	_create_building("ApartmentTowerEast", Vector3(29.0, 16.0, -57.0), Vector3(14.0, 32.0, 12.0), 11, 7, _stained_concrete_material, false)
	_create_building("ApartmentTowerFarWest", Vector3(-53.0, 14.5, -91.0), Vector3(12.0, 29.0, 11.0), 10, 6, _stained_concrete_material, false)
	_create_building("ApartmentTowerFarEast", Vector3(53.0, 15.5, -98.0), Vector3(14.0, 31.0, 12.0), 11, 7, _light_concrete_material, false)

	_create_building("WestResidentialSlab", Vector3(-43.0, 7.0, -48.0), Vector3(28.0, 14.0, 10.0), 5, 16, _concrete_material, false)
	_create_building("EastResidentialSlab", Vector3(48.0, 8.0, -40.0), Vector3(27.0, 16.0, 11.0), 6, 15, _stained_concrete_material, false)


## Creates one weathered apartment or civic block with a solid collision body, damaged window grid, and rooftop details.
func _create_building(
	building_name: String,
	building_position: Vector3,
	building_size: Vector3,
	floor_count: int,
	window_columns: int,
	facade_material: Material,
	add_roof_details: bool
) -> StaticBody3D:
	var building := StaticBody3D.new()
	building.name = building_name
	building.position = building_position
	building.add_to_group(CITY_BUILDING_GROUP)

	var facade := MeshInstance3D.new()
	facade.name = "ConcreteShell"
	var facade_mesh := BoxMesh.new()
	facade_mesh.size = building_size
	facade.mesh = facade_mesh
	facade.material_override = facade_material
	building.add_child(facade)

	var collision := CollisionShape3D.new()
	var collision_shape := BoxShape3D.new()
	collision_shape.size = building_size
	collision.shape = collision_shape
	building.add_child(collision)

	_build_building_facade(building, building_size, floor_count, window_columns)
	_build_side_windows(building, building_size, floor_count)
	_build_roof_details(building, building_size, add_roof_details)
	add_child(building)
	return building


## Builds a modular concrete-panel facade with framed windows, recessed glazing, balconies, drainage, and exterior equipment.
func _build_building_facade(building: Node3D, building_size: Vector3, floor_count: int, window_columns: int) -> void:
	var width := building_size.x
	var height := building_size.y
	var depth := building_size.z
	var side_margin := 0.72
	var top_margin := 0.72
	var bottom_margin := 0.95
	var usable_width := width - side_margin * 2.0
	var column_step := usable_width / float(window_columns)
	var floor_step := (height - top_margin - bottom_margin) / float(floor_count)
	var window_width := column_step * 0.55
	var window_height := floor_step * 0.58
	var front_z := depth * 0.5 + 0.055
	var is_residential := building.name.contains("Apartment") or building.name.contains("Residential")

	var wall_large_transforms: Array[Transform3D] = []
	var wall_small_transforms: Array[Transform3D] = []
	var window_large_transforms: Array[Transform3D] = []
	var window_small_transforms: Array[Transform3D] = []
	var cornice_transforms: Array[Transform3D] = []
	var base_transforms: Array[Transform3D] = []
	var broken_glazing_transforms: Array[Transform3D] = []
	var concrete_detail_transforms: Array[Transform3D] = []
	var metal_detail_transforms: Array[Transform3D] = []
	var stain_transforms: Array[Transform3D] = []
	var boarded_window_transforms: Array[Transform3D] = []

	for floor_index in range(floor_count):
		var window_y := -height * 0.5 + bottom_margin + float(floor_index) * floor_step + floor_step * 0.53
		for column_index in range(window_columns):
			var window_x := -width * 0.5 + side_margin + float(column_index) * column_step + column_step * 0.5
			var pane_width := window_width * _random.randf_range(0.88, 1.0)
			var pane_height := window_height * _random.randf_range(0.88, 1.0)
			var is_broken := _random.randf() < 0.13
			var use_small_window := _random.randf() < 0.22
			var module_transform := _facade_panel_transform(column_step, floor_step, window_x, window_y, front_z)
			var module_scale_x := column_step / 3.0
			var module_scale_y := floor_step / 3.0
			var module_origin_x := window_x + module_scale_x * 1.5
			cornice_transforms.append(Transform3D(
				Basis().scaled(Vector3(module_scale_x, 1.0, module_scale_x)),
				Vector3(module_origin_x, window_y + module_scale_y * 1.5, front_z + 0.04)
			))
			if floor_index == 0:
				base_transforms.append(Transform3D(
					Basis().scaled(Vector3(module_scale_x, 1.0, module_scale_x)),
					Vector3(module_origin_x, -height * 0.5 + bottom_margin - 0.75, front_z + 0.04)
				))
			if use_small_window:
				wall_small_transforms.append(module_transform)
				if not is_broken:
					window_small_transforms.append(module_transform)
			else:
				wall_large_transforms.append(module_transform)
				if not is_broken:
					window_large_transforms.append(module_transform)

			if is_broken:
				broken_glazing_transforms.append(_box_instance_transform(
					Vector3(pane_width, pane_height, 0.06),
					Vector3(window_x, window_y, front_z + 0.08)
				))
				_broken_window_count += 1

			_facade_window_count += 1
			var half_pane_width := pane_width * 0.5
			var half_pane_height := pane_height * 0.5

			if is_broken and _random.randf() < 0.52:
				for board_index in range(2):
					var board_width := pane_width * _random.randf_range(0.72, 0.92)
					var board_angle := -14.0 if board_index == 0 else 14.0
					boarded_window_transforms.append(_box_instance_transform(
						Vector3(board_width, 0.075, 0.055),
						Vector3(window_x, window_y + _random.randf_range(-0.08, 0.08), front_z + 0.11),
						Vector3(0.0, 0.0, board_angle)
					))

			if _random.randf() < 0.28:
				var streak_count := _random.randi_range(1, 3)
				for streak_index in range(streak_count):
					var streak_width := _random.randf_range(0.025, 0.075)
					var streak_height := _random.randf_range(0.22, floor_step * 0.82)
					var streak_offset := _random.randf_range(-pane_width * 0.5, pane_width * 0.5)
					stain_transforms.append(_box_instance_transform(
						Vector3(streak_width, streak_height, 0.028),
						Vector3(
							window_x + streak_offset,
							window_y - pane_height * 0.5 - streak_height * 0.5 - 0.07,
							front_z + 0.065
						)
					))

			var has_balcony := is_residential and floor_index > 0 and floor_index < floor_count - 1 and (column_index + floor_index * 2) % 4 == 0
			if has_balcony:
				var balcony_width := pane_width * 1.55
				var balcony_depth := 0.92
				var balcony_y := window_y - half_pane_height - 0.34
				var balcony_z := front_z + 0.43
				concrete_detail_transforms.append(_box_instance_transform(
					Vector3(balcony_width, 0.15, balcony_depth),
					Vector3(window_x, balcony_y, balcony_z)
				))
				concrete_detail_transforms.append(_box_instance_transform(
					Vector3(balcony_width, 0.08, 0.10),
					Vector3(window_x, balcony_y + 0.10, balcony_z + balcony_depth * 0.5 - 0.035)
				))

				var rail_height := 0.82
				var rail_center_y := balcony_y + 0.15 + rail_height * 0.5
				var rail_front_z := balcony_z + balcony_depth * 0.5 - 0.06
				var rail_width := balcony_width - 0.10
				metal_detail_transforms.append(_box_instance_transform(
					Vector3(rail_width, 0.045, 0.045),
					Vector3(window_x, rail_center_y + rail_height * 0.5 - 0.04, rail_front_z)
				))
				for post_index in range(4):
					var post_x := window_x - rail_width * 0.5 + float(post_index) * rail_width / 3.0
					metal_detail_transforms.append(_box_instance_transform(
						Vector3(0.045, rail_height, 0.045),
						Vector3(post_x, rail_center_y, rail_front_z)
					))
				for side in [-1.0, 1.0]:
					var side_x: float = window_x + side * rail_width * 0.5
					metal_detail_transforms.append(_box_instance_transform(
						Vector3(0.045, 0.045, balcony_depth * 0.82),
						Vector3(side_x, rail_center_y + rail_height * 0.5 - 0.04, balcony_z)
					))
					metal_detail_transforms.append(_box_instance_transform(
						Vector3(0.045, rail_height, 0.045),
						Vector3(side_x, rail_center_y, balcony_z - balcony_depth * 0.35)
					))
				_balcony_count += 1

			if is_residential and (floor_index + column_index) % 6 == 0:
				_air_conditioner_count += 1
				var air_conditioner_y := window_y - half_pane_height - 0.36
				var air_conditioner_z := front_z + 0.24
				concrete_detail_transforms.append(_box_instance_transform(
					Vector3(0.64, 0.36, 0.38),
					Vector3(window_x, air_conditioner_y, air_conditioner_z)
				))
				for grill_index in range(4):
					metal_detail_transforms.append(_box_instance_transform(
						Vector3(0.42, 0.018, 0.018),
						Vector3(window_x, air_conditioner_y - 0.11 + float(grill_index) * 0.075, air_conditioner_z + 0.205)
					))

		if floor_index < floor_count - 1:
			var floor_band_y := -height * 0.5 + bottom_margin + float(floor_index + 1) * floor_step
			concrete_detail_transforms.append(_box_instance_transform(
				Vector3(width + 0.12, 0.075, 0.20),
				Vector3(0.0, floor_band_y, front_z - 0.005)
			))

	for column_index in range(1, window_columns):
		var panel_seam_x := -width * 0.5 + side_margin + float(column_index) * column_step
		stain_transforms.append(_box_instance_transform(
			Vector3(0.018, height - 1.2, 0.028),
			Vector3(panel_seam_x, 0.0, front_z + 0.018)
		))

	for side in [-1.0, 1.0]:
		var drain_x: float = side * (width * 0.5 - 0.16)
		metal_detail_transforms.append(_box_instance_transform(
			Vector3(0.075, height - 0.4, 0.075),
			Vector3(drain_x, 0.0, front_z + 0.13)
		))
		for floor_index in range(floor_count):
			var bracket_y := -height * 0.5 + float(floor_index) * floor_step
			metal_detail_transforms.append(_box_instance_transform(
				Vector3(0.20, 0.045, 0.045),
				Vector3(drain_x, bracket_y, front_z + 0.18)
			))

	_facade_module_wall_count += wall_large_transforms.size() + wall_small_transforms.size()
	_facade_module_window_count += window_large_transforms.size() + window_small_transforms.size()
	_add_facade_mesh_multimesh(building, "FacadeWallModulesLarge", _facade_wall_large_mesh, wall_large_transforms, "pripyat_facade_wall_modules")
	_add_facade_mesh_multimesh(building, "FacadeWallModulesSmall", _facade_wall_small_mesh, wall_small_transforms, "pripyat_facade_wall_modules")
	_add_facade_mesh_multimesh(building, "FacadeWindowModulesLarge", _facade_window_large_mesh, window_large_transforms, "pripyat_facade_window_modules")
	_add_facade_mesh_multimesh(building, "FacadeWindowModulesSmall", _facade_window_small_mesh, window_small_transforms, "pripyat_facade_window_modules")
	_add_facade_mesh_multimesh(building, "FacadeFloorCornices", _facade_cornice_mesh, cornice_transforms, "pripyat_facade_trim_modules")
	_add_facade_mesh_multimesh(building, "FacadeBasePlinth", _facade_base_mesh, base_transforms, "pripyat_facade_trim_modules")
	_add_facade_multimesh(building, "BrokenWindowGlazing", broken_glazing_transforms, _broken_window_material)
	_add_facade_multimesh(building, "ConcreteWindowFramesAndBalconies", concrete_detail_transforms, _stained_concrete_material)
	_add_facade_multimesh(building, "MetalBalconyRailsAndDrainage", metal_detail_transforms, _metal_material)
	_add_facade_multimesh(building, "FacadeWaterStainsAndPanelSeams", stain_transforms, _water_stain_material)
	_add_facade_multimesh(building, "BoardedBrokenWindows", boarded_window_transforms, _board_material)

	var roof_band := _add_box(
		building,
		Vector3(width + 0.32, 0.20, 0.20),
		Vector3(0.0, height * 0.5 - 0.30, front_z - 0.005),
		_light_concrete_material
	)
	roof_band.name = "FacadeRoofBand"


## Builds framed side-elevation windows, concrete floor bands, and vertical panel joints with batched geometry.
func _build_side_windows(building: Node3D, building_size: Vector3, floor_count: int) -> void:
	var height := building_size.y
	var depth := building_size.z
	var side_width := building_size.x
	var floor_step := height / float(floor_count + 0.5)
	var side_window_count := maxi(2, int(floor(depth / 2.6)))
	var regular_panes: Array[Transform3D] = []
	var broken_panes: Array[Transform3D] = []
	var frame_transforms: Array[Transform3D] = []
	var seam_transforms: Array[Transform3D] = []

	for side in [-1.0, 1.0]:
		var facade_x: float = side * (side_width * 0.5 + 0.045)
		for floor_index in range(floor_count):
			var window_y := -height * 0.5 + 0.85 + float(floor_index) * floor_step
			for column_index in range(side_window_count):
				var window_z := -depth * 0.5 + 0.8 + float(column_index) * (depth - 1.6) / float(side_window_count - 1)
				var pane_width := 0.92
				var pane_height := floor_step * _random.randf_range(0.52, 0.62)
				var is_broken := _random.randf() < 0.12
				var pane_transform := _box_instance_transform(
					Vector3(0.075, pane_height, pane_width),
					Vector3(facade_x, window_y, window_z)
				)
				if is_broken:
					broken_panes.append(pane_transform)
				else:
					regular_panes.append(pane_transform)

				var frame_x: float = facade_x + side * 0.035
				var frame_width := 0.075
				var frame_height := pane_height + frame_width * 1.6
				var frame_depth := pane_width + frame_width * 1.6
				frame_transforms.append(_box_instance_transform(
					Vector3(0.17, frame_width, frame_depth),
					Vector3(frame_x, window_y + pane_height * 0.5 + frame_width * 0.5, window_z)
				))
				frame_transforms.append(_box_instance_transform(
					Vector3(0.22, frame_width * 1.2, frame_depth + 0.05),
					Vector3(frame_x + side * 0.02, window_y - pane_height * 0.5 - frame_width * 0.55, window_z)
				))
				for window_side in [-1.0, 1.0]:
					frame_transforms.append(_box_instance_transform(
						Vector3(0.17, frame_height, frame_width),
						Vector3(frame_x, window_y, window_z + window_side * (pane_width * 0.5 + frame_width * 0.5))
					))
				_side_window_count += 1

			if floor_index < floor_count - 1:
				var floor_band_y := -height * 0.5 + 0.85 + float(floor_index + 1) * floor_step
				frame_transforms.append(_box_instance_transform(
					Vector3(0.19, 0.075, depth + 0.16),
					Vector3(facade_x, floor_band_y, 0.0)
				))

		for joint_index in range(1, side_window_count):
			var joint_z := -depth * 0.5 + 0.8 + float(joint_index) * (depth - 1.6) / float(side_window_count - 1)
			seam_transforms.append(_box_instance_transform(
				Vector3(0.025, height - 1.2, 0.018),
				Vector3(facade_x + side * 0.012, 0.0, joint_z)
			))

	_add_facade_multimesh(building, "SideWindowGlazing", regular_panes, _window_material)
	_add_facade_multimesh(building, "SideBrokenWindowGlazing", broken_panes, _broken_window_material)
	_add_facade_multimesh(building, "SideConcreteFramesAndFloorBands", frame_transforms, _stained_concrete_material)
	_add_facade_multimesh(building, "SideFacadePanelJoints", seam_transforms, _water_stain_material)


## Adds rooftop stair enclosures, ventilation housings, water tanks, antenna masts, and service pipework.
func _build_roof_details(building: Node3D, building_size: Vector3, enabled: bool) -> void:
	var half_width := building_size.x * 0.5
	var half_depth := building_size.z * 0.5
	var roof_y := building_size.y * 0.5
	var equipment := Node3D.new()
	equipment.name = "RoofEquipment"
	equipment.add_to_group("pripyat_roof_equipment")
	building.add_child(equipment)

	if enabled:
		var stairwell_size := Vector3(minf(4.6, half_width * 0.55), 2.4, minf(4.0, half_depth * 0.55))
		_add_box(equipment, stairwell_size, Vector3(-half_width * 0.36, roof_y + stairwell_size.y * 0.5, -half_depth * 0.22), _light_concrete_material)
		_add_box(equipment, Vector3(2.4, 0.9, 1.6), Vector3(half_width * 0.22, roof_y + 0.45, half_depth * 0.2), _dark_concrete_material)
	else:
		_add_box(equipment, Vector3(minf(3.4, half_width * 0.42), 1.45, minf(3.0, half_depth * 0.5)), Vector3(-half_width * 0.28, roof_y + 0.725, -half_depth * 0.20), _light_concrete_material)

	var vent_count := 4 if enabled else 2
	for index in range(vent_count):
		var x_position := -half_width * 0.28 + float(index) * half_width * 0.19
		var vent_height := _random.randf_range(0.45, 1.1)
		var vent_position := Vector3(x_position, roof_y + vent_height * 0.5, half_depth * 0.28)
		_add_box(equipment, Vector3(0.55, vent_height, 0.55), vent_position, _dark_concrete_material)
		_add_box(equipment, Vector3(0.68, 0.08, 0.68), vent_position + Vector3(0.0, vent_height * 0.5, 0.0), _metal_material)

		for louver_index in range(3):
			_add_box(
				equipment,
				Vector3(0.42, 0.035, 0.035),
				vent_position + Vector3(0.0, -0.12 + float(louver_index) * 0.12, 0.29),
				_metal_material
			)

	if building_size.y >= 24.0:
		var tank_position := Vector3(-half_width * 0.22, roof_y + 0.95, -half_depth * 0.20)
		var water_tank := _add_cylinder(equipment, 1.15, 1.75, tank_position, _stained_concrete_material)
		water_tank.name = "RooftopWaterTank"
		water_tank.add_to_group("pripyat_rooftop_water_tanks")
		_add_cylinder(equipment, 1.18, 0.12, tank_position + Vector3(0.0, 0.92, 0.0), _metal_material)
		_add_cylinder(equipment, 0.10, 1.2, tank_position + Vector3(1.1, -0.35, 0.0), _rust_material)
		_add_rod(equipment, tank_position + Vector3(-0.8, -0.78, 0.0), tank_position + Vector3(-0.8, -1.8, 0.0), 0.055, _metal_material)
		_add_rod(equipment, tank_position + Vector3(0.8, -0.78, 0.0), tank_position + Vector3(0.8, -1.8, 0.0), 0.055, _metal_material)

	var antenna_base := Vector3(half_width * 0.28, roof_y, -half_depth * 0.28)
	var antenna_top := antenna_base + Vector3(0.0, _random.randf_range(2.2, 3.8), 0.0)
	var antenna_mast := _add_rod(equipment, antenna_base, antenna_top, 0.045, _rust_material)
	antenna_mast.name = "RooftopTelevisionAntenna"
	antenna_mast.add_to_group("pripyat_rooftop_antennas")
	for crossbar_height in [0.42, 0.78, 1.15]:
		var bar_y: float = antenna_base.y + float(crossbar_height)
		_add_rod(
			equipment,
			Vector3(antenna_base.x - 0.48, bar_y, antenna_base.z),
			Vector3(antenna_base.x + 0.48, bar_y, antenna_base.z),
			0.026,
			_metal_material
		)

	_add_rod(
		equipment,
		antenna_base + Vector3(-0.05, 0.5, 0.0),
		antenna_top,
		0.022,
		_metal_material
	)
	_add_rod(
		equipment,
		antenna_base + Vector3(0.05, 0.5, 0.0),
		antenna_top,
		0.022,
		_metal_material
	)


## Adds a raised concrete parapet around a roof with a deliberately uneven and weathered edge.
func _add_roof_parapet(parent: Node3D, building_size: Vector3, building_position: Vector3, height: float) -> void:
	var y_position := building_position.y + building_size.y * 0.5 + height * 0.5
	var front_parapet := _add_box(parent, Vector3(building_size.x, height, 0.28), Vector3(building_position.x, y_position, building_position.z + building_size.z * 0.5), _concrete_material)
	var rear_parapet := _add_box(parent, Vector3(building_size.x, height, 0.28), Vector3(building_position.x, y_position, building_position.z - building_size.z * 0.5), _concrete_material)
	var right_parapet := _add_box(parent, Vector3(0.28, height, building_size.z), Vector3(building_position.x + building_size.x * 0.5, y_position, building_position.z), _concrete_material)
	var left_parapet := _add_box(parent, Vector3(0.28, height, building_size.z), Vector3(building_position.x - building_size.x * 0.5, y_position, building_position.z), _concrete_material)
	for parapet in [front_parapet, rear_parapet, right_parapet, left_parapet]:
		parapet.add_to_group("pripyat_roof_parapets")


## Scatters low roof vents, weathered air ducts, and abandoned maintenance housings over a rooftop.
func _add_roof_installations(origin: Vector3, count: int) -> void:
	for index in range(count):
		var local_x := _random.randf_range(-5.8, 5.8)
		var local_z := _random.randf_range(-4.0, 4.0)
		var width := _random.randf_range(0.55, 1.3)
		var height := _random.randf_range(0.28, 0.8)
		var vent := _add_box(
			self,
			Vector3(width, height, width * _random.randf_range(0.7, 1.4)),
			origin + Vector3(local_x, height * 0.5, local_z),
			_dark_concrete_material
		)
		vent.name = "RooftopVent_%02d" % index


## Builds external metal fire escapes with intermediate landings, diagonal flights, and rusted hand rails.
func _build_external_fire_escape(origin: Vector3, height: float) -> void:
	var escape := Node3D.new()
	escape.name = "ExternalFireEscape"
	escape.position = origin
	add_child(escape)

	var floor_count := maxi(3, int(floor(height / 3.0)))
	var floor_step := height / float(floor_count)
	for floor_index in range(floor_count):
		var landing_y := float(floor_index) * floor_step + 1.1
		var landing_x := -1.1 if floor_index % 2 == 0 else 1.1
		_add_box(escape, Vector3(2.7, 0.12, 1.55), Vector3(landing_x, landing_y, 0.0), _metal_material)

		for side in [-1.0, 1.0]:
			_add_rod(escape, Vector3(landing_x + side * 1.25, landing_y, -0.68), Vector3(landing_x + side * 1.25, landing_y + 0.82, -0.68), 0.045, _rust_material)

		if floor_index < floor_count - 1:
			var next_x := 1.1 if floor_index % 2 == 0 else -1.1
			_add_rod(
				escape,
				Vector3(landing_x - 0.9, landing_y + 0.05, -0.5),
				Vector3(next_x + 0.9, landing_y + floor_step, 0.5),
				0.11,
				_rust_material
			)


## Creates the large abandoned Ferris wheel, radial braces, support legs, central axle, and yellow passenger cabins.
func _build_ferris_wheel() -> void:
	var wheel := Node3D.new()
	wheel.name = "PripyatFerrisWheel"
	wheel.position = Vector3(-62.0, 0.0, -46.0)
	wheel.add_to_group("pripyat_ferris_wheel")
	add_child(wheel)

	var center := Vector3(0.0, 15.5, 0.0)
	var radius := 14.0
	var inner_radius := 12.8
	var segment_count := 48
	var outer_points: Array[Vector3] = []
	var inner_points: Array[Vector3] = []

	for index in range(segment_count):
		var angle := TAU * float(index) / float(segment_count)
		outer_points.append(center + Vector3(cos(angle) * radius, sin(angle) * radius, 0.0))
		inner_points.append(center + Vector3(cos(angle) * inner_radius, sin(angle) * inner_radius, 0.0))

	for index in range(segment_count):
		var next_index := (index + 1) % segment_count
		_add_rod(wheel, outer_points[index], outer_points[next_index], 0.16, _rust_material)
		_add_rod(wheel, inner_points[index], inner_points[next_index], 0.11, _metal_material)

	for spoke_index in range(28):
		var angle := TAU * float(spoke_index) / 28.0
		var outer_point := center + Vector3(cos(angle) * radius, sin(angle) * radius, 0.0)
		var inner_point := center + Vector3(cos(angle) * 1.05, sin(angle) * 1.05, 0.0)
		_add_rod(wheel, inner_point, outer_point, 0.085, _metal_material)

	_add_rod(wheel, Vector3(-5.2, 0.4, 0.0), center, 0.56, _rust_material)
	_add_rod(wheel, Vector3(5.2, 0.4, 0.0), center, 0.56, _rust_material)
	_add_rod(wheel, Vector3(-5.2, 0.4, 0.0), Vector3(5.2, 0.4, 0.0), 0.44, _rust_material)
	_add_cylinder(wheel, 0.66, 1.15, center, _dark_concrete_material, Vector3(90.0, 0.0, 0.0))

	var cabin_material := _make_material(Color(0.67, 0.61, 0.29), 0.82)
	for cabin_index in range(24):
		var angle := TAU * float(cabin_index) / 24.0
		var cabin_position := center + Vector3(cos(angle) * (radius + 0.42), sin(angle) * (radius + 0.42), 0.0)
		_add_box(wheel, Vector3(0.92, 1.05, 0.72), cabin_position, cabin_material)
		_add_rod(
			wheel,
			cabin_position + Vector3(0.0, 0.45, 0.0),
			cabin_position + Vector3(0.0, 0.95, 0.0),
			0.045,
			_rust_material
		)

	_add_box(wheel, Vector3(1.2, 0.15, 1.0), Vector3(0.0, 0.55, 0.0), _dark_concrete_material)


## Applies a seamless forest-floor PBR surface beneath the leafless woodland and distant tree line.
func _build_forest_floor() -> void:
	var forest_floor := MeshInstance3D.new()
	forest_floor.name = "PripyatForestFloor"
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(220.0, 140.0)
	forest_floor.mesh = floor_mesh
	forest_floor.material_override = _forest_ground_material
	forest_floor.position = Vector3(0.0, -0.024, -55.0)
	forest_floor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	forest_floor.add_to_group("pripyat_forest_ground")
	add_child(forest_floor)


## Builds batched dry-leaf ground patches across the undergrowth without creating per-patch scene nodes.
func _build_leaf_litter() -> void:
	for index in range(190):
		var leaf_x := _random.randf_range(-105.0, 105.0)
		var leaf_z := _random.randf_range(-132.0, 20.0)
		if absf(leaf_x) < 35.0 and leaf_z > -20.0 and leaf_z < 15.0:
			continue
		if absf(leaf_x) < 45.0 and leaf_z < -35.0 and leaf_z > -90.0:
			continue

		var patch_width := _random.randf_range(2.2, 5.4)
		var patch_depth := _random.randf_range(1.8, 4.6)
		_leaf_litter_transforms.append(_box_instance_transform(
			Vector3(patch_width, 1.0, patch_depth),
			Vector3(leaf_x, -0.008, leaf_z),
			Vector3(0.0, _random.randf_range(0.0, 180.0), 0.0)
		))

	var leaf_mesh := PlaneMesh.new()
	leaf_mesh.size = Vector2.ONE

	var leaf_multimesh := MultiMesh.new()
	leaf_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	leaf_multimesh.mesh = leaf_mesh
	leaf_multimesh.instance_count = _leaf_litter_transforms.size()
	for index in range(_leaf_litter_transforms.size()):
		leaf_multimesh.set_instance_transform(index, _leaf_litter_transforms[index])

	var leaf_instance := MultiMeshInstance3D.new()
	leaf_instance.name = "DryLeafLitter"
	leaf_instance.multimesh = leaf_multimesh
	leaf_instance.material_override = _leaf_litter_material
	leaf_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	leaf_instance.add_to_group("pripyat_leaf_litter")
	add_child(leaf_instance)


## Builds tapered leafless trees with radial primary limbs and secondary twigs in two batched forest meshes.
func _build_leafless_forest() -> void:
	for index in range(650):
		var tree_x := _random.randf_range(-105.0, 105.0)
		var tree_z := _random.randf_range(-132.0, -55.0)
		if absf(tree_x) < 58.0 and tree_z > -100.0:
			continue
		if absf(tree_x + 62.0) < 24.0 and tree_z > -160.0 and tree_z < -10.0:
			continue

		var height := _random.randf_range(8.0, 16.0)
		var base := Vector3(tree_x, 0.0, tree_z)
		var lean := Vector3(_random.randf_range(-0.8, 0.8), 0.0, _random.randf_range(-0.55, 0.55))
		var top := base + lean + Vector3(0.0, height, 0.0)
		var trunk_radius := _random.randf_range(0.12, 0.22)
		_tree_trunk_transforms.append(_rod_transform(base, top, trunk_radius))

		var branch_count := _random.randi_range(7, 10)
		var branch_phase := _random.randf_range(0.0, TAU)
		for branch_index in range(branch_count):
			var branch_angle := branch_phase + TAU * float(branch_index) / float(branch_count) + _random.randf_range(-0.20, 0.20)
			var radial_direction := Vector3(cos(branch_angle), 0.0, sin(branch_angle))
			var branch_height := height * _random.randf_range(0.34, 0.91)
			var branch_origin := base + lean * (branch_height / height) + Vector3(0.0, branch_height, 0.0)
			var branch_length := lerpf(4.1, 1.8, branch_height / height) * _random.randf_range(0.78, 1.18)
			var branch_direction := (
				radial_direction * _random.randf_range(0.82, 1.08)
				+ Vector3.UP * _random.randf_range(0.28, 0.62)
			).normalized() * branch_length
			var branch_end := branch_origin + branch_direction
			_tree_branch_transforms.append(_rod_transform(branch_origin, branch_end, trunk_radius * _random.randf_range(0.28, 0.40)))

			var twig_origin := branch_origin + branch_direction * _random.randf_range(0.42, 0.76)
			var tangent_direction := Vector3(-radial_direction.z, 0.0, radial_direction.x)
			var twig_direction := (
				radial_direction * _random.randf_range(0.26, 0.48)
				+ tangent_direction * _random.randf_range(-0.62, 0.62)
				+ Vector3.UP * _random.randf_range(0.38, 0.76)
			).normalized() * _random.randf_range(1.1, 2.0)
			_tree_branch_transforms.append(_rod_transform(twig_origin, twig_origin + twig_direction, trunk_radius * _random.randf_range(0.12, 0.21)))

	var trunk_multi_mesh := MultiMesh.new()
	trunk_multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
	trunk_multi_mesh.mesh = _create_tapered_cylinder_mesh(1.0, 0.42, 1.0, 7)
	trunk_multi_mesh.instance_count = _tree_trunk_transforms.size()
	for index in range(_tree_trunk_transforms.size()):
		trunk_multi_mesh.set_instance_transform(index, _tree_trunk_transforms[index])

	var trunk_instance := MultiMeshInstance3D.new()
	trunk_instance.name = "LeaflessTreeTrunks"
	trunk_instance.multimesh = trunk_multi_mesh
	trunk_instance.material_override = _bark_material
	trunk_instance.add_to_group("pripyat_forest")
	add_child(trunk_instance)

	var branch_multi_mesh := MultiMesh.new()
	branch_multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
	branch_multi_mesh.mesh = _create_tapered_cylinder_mesh(1.0, 0.28, 1.0, 5)
	branch_multi_mesh.instance_count = _tree_branch_transforms.size()
	for index in range(_tree_branch_transforms.size()):
		branch_multi_mesh.set_instance_transform(index, _tree_branch_transforms[index])

	var branch_instance := MultiMeshInstance3D.new()
	branch_instance.name = "LeaflessTreeBranches"
	branch_instance.multimesh = branch_multi_mesh
	var branch_material := _bark_material.duplicate() as StandardMaterial3D
	branch_material.albedo_color = Color(0.56, 0.58, 0.56)
	branch_material.normal_scale = 0.32
	branch_instance.material_override = branch_material
	branch_instance.add_to_group("pripyat_forest")
	add_child(branch_instance)


## Scatters broken concrete chunks, fallen poles, rusted barriers, and abandoned street furniture.
func _build_urban_debris() -> void:
	for index in range(95):
		var x_position := _random.randf_range(-54.0, 54.0)
		var z_position := _random.randf_range(-29.0, 18.0)
		if absf(x_position) < 17.0 and z_position > -18.0 and z_position < 11.0:
			continue

		var rubble_size := Vector3(
			_random.randf_range(0.25, 1.2),
			_random.randf_range(0.16, 0.6),
			_random.randf_range(0.3, 1.4)
		)
		var rubble := _add_box(
			self,
			rubble_size,
			Vector3(x_position, rubble_size.y * 0.5, z_position),
			_stained_concrete_material,
			Vector3(_random.randf_range(-20.0, 20.0), _random.randf_range(0.0, 180.0), _random.randf_range(-15.0, 15.0))
		)
		rubble.name = "ConcreteRubble_%03d" % index

	for pole_index in range(8):
		var pole_x := -42.0 + float(pole_index) * 12.0
		_add_rod(self, Vector3(pole_x, 0.15, 12.0), Vector3(pole_x + 1.8, 0.15, 15.0), 0.10, _rust_material)


## Builds irregular reflective puddles over the damaged asphalt roadway.
func _build_puddles() -> void:
	for index in range(18):
		var puddle_x := _random.randf_range(-7.2, 9.0)
		var puddle_z := _random.randf_range(-83.0, 22.0)
		var radius_x := _random.randf_range(0.45, 1.9)
		var radius_z := _random.randf_range(0.28, 1.15)
		var puddle := MeshInstance3D.new()
		puddle.name = "RoadPuddle_%02d" % index
		puddle.mesh = _create_puddle_mesh(radius_x, radius_z)
		puddle.material_override = _puddle_material
		puddle.position = Vector3(puddle_x, 0.018, puddle_z)
		puddle.rotation.y = _random.randf_range(-PI, PI)
		puddle.add_to_group("pripyat_puddles")
		add_child(puddle)
		_puddle_count += 1


## Creates a triangulated irregular puddle surface with a continuous upward-facing normal.
func _create_puddle_mesh(radius_x: float, radius_z: float) -> ArrayMesh:
	const SEGMENT_COUNT := 20
	var vertices := PackedVector3Array([Vector3.ZERO])
	var normals := PackedVector3Array([Vector3.UP])
	var uvs := PackedVector2Array([Vector2(0.5, 0.5)])
	var indices := PackedInt32Array()

	for index in range(SEGMENT_COUNT):
		var angle := TAU * float(index) / float(SEGMENT_COUNT)
		var edge_variation := _random.randf_range(0.76, 1.18)
		var vertex := Vector3(
			cos(angle) * radius_x * edge_variation,
			0.0,
			sin(angle) * radius_z * edge_variation
		)
		vertices.append(vertex)
		normals.append(Vector3.UP)
		uvs.append(Vector2(vertex.x / (radius_x * 2.5) + 0.5, vertex.z / (radius_z * 2.5) + 0.5))

	for index in range(SEGMENT_COUNT):
		var current_index := index + 1
		var next_index := ((index + 1) % SEGMENT_COUNT) + 1
		indices.append_array(PackedInt32Array([0, next_index, current_index]))

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices

	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Creates animated low-lying fog sheets and distant smoke columns using compatibility-friendly transparent geometry.
func _build_weather_effects() -> void:
	var fog_noise := FastNoiseLite.new()
	fog_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	fog_noise.frequency = 0.018
	fog_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	fog_noise.fractal_octaves = 4
	fog_noise.fractal_gain = 0.55
	fog_noise.seed = 203031

	_fog_noise_texture = NoiseTexture2D.new()
	_fog_noise_texture.width = 512
	_fog_noise_texture.height = 256
	_fog_noise_texture.seamless = true
	_fog_noise_texture.noise = fog_noise

	var fog_shader := Shader.new()
	fog_shader.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform sampler2D fog_noise : repeat_enable, filter_linear_mipmap;
uniform vec4 fog_tint : source_color = vec4(0.61, 0.65, 0.64, 0.19);
uniform float drift_speed = 0.003;

void fragment() {
	vec2 drift_uv = UV + vec2(TIME * drift_speed, TIME * drift_speed * 0.17);
	float noise_value = texture(fog_noise, drift_uv).r;
	vec2 edge_distance = abs(UV * 2.0 - 1.0);
	float horizontal_fade = 1.0 - smoothstep(0.78, 1.0, edge_distance.x);
	float vertical_fade = 1.0 - smoothstep(0.54, 1.0, edge_distance.y);
	float density = smoothstep(0.22, 0.76, noise_value);
	ALBEDO = fog_tint.rgb;
	ALPHA = density * horizontal_fade * vertical_fade * fog_tint.a;
}
"""
	var fog_material := ShaderMaterial.new()
	fog_material.shader = fog_shader
	fog_material.set_shader_parameter("fog_noise", _fog_noise_texture)

	for index in range(3):
		var fog_panel := MeshInstance3D.new()
		fog_panel.name = "GroundMist_%02d" % index
		var fog_mesh := PlaneMesh.new()
		fog_mesh.size = Vector2(92.0 - float(index) * 7.0, 16.0)
		fog_panel.mesh = fog_mesh
		fog_panel.material_override = fog_material
		fog_panel.rotation_degrees.x = 90.0
		fog_panel.position = Vector3(0.0, 5.0 + float(index) * 0.55, -27.0 - float(index) * 23.0)
		fog_panel.add_to_group("pripyat_weather_effects")
		fog_panel.add_to_group("quality_fog_panels")
		_fog_panels.append(fog_panel)
		add_child(fog_panel)

	_create_smoke_emitter(Vector3(25.0, 12.0, -12.0), 68, 6.2)
	_create_smoke_emitter(Vector3(-34.0, 2.8, -60.0), 48, 7.0)


## Creates one slow rising smoke plume with soft grey particles and a fading size profile.
func _create_smoke_emitter(origin: Vector3, particle_count: int, particle_lifetime: float) -> void:
	var emitter := CPUParticles3D.new()
	emitter.name = "AbandonedCitySmoke"
	emitter.amount = particle_count
	emitter.lifetime = particle_lifetime
	emitter.preprocess = particle_lifetime * 0.8
	emitter.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emitter.emission_box_extents = Vector3(0.28, 0.10, 0.28)
	emitter.direction = Vector3(0.0, 1.0, 0.0)
	emitter.spread = 17.0
	emitter.gravity = Vector3(0.0, 0.10, 0.0)
	emitter.initial_velocity_min = 0.28
	emitter.initial_velocity_max = 0.82
	emitter.linear_accel_min = 0.015
	emitter.linear_accel_max = 0.10
	emitter.scale_amount_min = 0.30
	emitter.scale_amount_max = 1.75
	emitter.randomness = 0.72
	emitter.local_coords = false
	emitter.visibility_aabb = AABB(Vector3(-9.0, -1.0, -9.0), Vector3(18.0, 18.0, 18.0))
	emitter.position = origin
	emitter.add_to_group("pripyat_weather_effects")
	emitter.add_to_group("quality_smoke_particles")

	var smoke_mesh := SphereMesh.new()
	smoke_mesh.radius = 0.44
	smoke_mesh.height = 0.88
	smoke_mesh.radial_segments = 8
	smoke_mesh.rings = 4
	emitter.mesh = smoke_mesh

	var smoke_material := StandardMaterial3D.new()
	smoke_material.albedo_color = Color(0.38, 0.41, 0.40, 0.17)
	smoke_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smoke_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	smoke_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	emitter.material_override = smoke_material
	emitter.emitting = true
	_smoke_emitters.append(emitter)
	add_child(emitter)


## Attaches a low-count rain particle field to the first-person player so the weather stays centered on the camera.
func _attach_rain_to_player() -> void:
	var player := get_node_or_null("Player") as CharacterBody3D
	if player == null:
		push_error("The Pripyat rain field requires the first-person player.")
		return

	var rain := CPUParticles3D.new()
	rain.name = "FirstPersonRain"
	rain.amount = 240
	rain.lifetime = 0.78
	rain.preprocess = 0.55
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(13.0, 7.0, 13.0)
	rain.direction = Vector3(0.025, -1.0, 0.018)
	rain.spread = 2.5
	rain.gravity = Vector3(0.0, -0.9, 0.0)
	rain.initial_velocity_min = 15.0
	rain.initial_velocity_max = 19.0
	rain.scale_amount_min = 0.82
	rain.scale_amount_max = 1.25
	rain.randomness = 0.75
	rain.local_coords = true
	rain.visibility_aabb = AABB(Vector3(-15.0, -9.0, -15.0), Vector3(30.0, 18.0, 30.0))
	rain.position = Vector3(0.0, 5.5, 0.0)
	rain.add_to_group("pripyat_weather_effects")
	rain.add_to_group("quality_rain_particles")

	var rain_mesh := BoxMesh.new()
	rain_mesh.size = Vector3(0.012, 0.16, 0.012)
	rain.mesh = rain_mesh

	var rain_material := StandardMaterial3D.new()
	rain_material.albedo_color = Color(0.72, 0.81, 0.84, 0.46)
	rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	rain.material_override = rain_material
	rain.emitting = true
	player.add_child(rain)


## Creates the first-person player on the foreground roof and attaches the existing survival and weapon systems.
func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(load("res://scripts/player_controller.gd"))
	player.position = PLAYER_SPAWN_POSITION
	player.set("_camera_pitch", deg_to_rad(-10.0))
	add_child(player)
	player.call("configure_city_panorama_preview")


## Creates the scene-specific movement hint and the centered hip-fire reticle.
func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "PripyatCityHUD"
	canvas.layer = 5
	add_child(canvas)

	var crosshair := ColorRect.new()
	crosshair.name = "HipFireCrosshair"
	crosshair.color = Color(0.86, 0.88, 0.80, 0.78)
	crosshair.size = Vector2(3.0, 3.0)
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-1.5, -1.5)
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(crosshair)

	var hint := Label.new()
	if GameSettings.get_locale() == "en":
		hint.text = "W A S D — MOVE    CTRL — CROUCH    SHIFT — SPRINT    RMB — AIM    LMB — FIRE    V — FIRE MODE    R — RELOAD    ESC — PAUSE"
	else:
		hint.text = "W A S D — ДВИЖЕНИЕ    CTRL — ПРИСЕСТЬ    SHIFT — БЕГ    ПКМ — ПРИЦЕЛ    ЛКМ — ОГОНЬ    V — РЕЖИМ ОГНЯ    R — ПЕРЕЗАРЯДКА    ESC — ПАУЗА"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.77, 0.78, 0.75, 0.82))
	hint.add_theme_color_override("font_outline_color", Color(0.025, 0.03, 0.03, 0.95))
	hint.add_theme_constant_override("outline_size", 3)
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -42.0
	hint.offset_bottom = -12.0
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(hint)


## Creates a scaled local box transform with optional Euler rotation for batched facade geometry.
func _box_instance_transform(size: Vector3, position: Vector3, rotation_degrees: Vector3 = Vector3.ZERO) -> Transform3D:
	var rotation := Basis.from_euler(Vector3(
		deg_to_rad(rotation_degrees.x),
		deg_to_rad(rotation_degrees.y),
		deg_to_rad(rotation_degrees.z)
	))
	return Transform3D(rotation.scaled(size), position)


## Aligns one imported 3-by-3-metre facade module to a building window cell.
func _facade_panel_transform(cell_width: float, cell_height: float, center_x: float, center_y: float, facade_z: float) -> Transform3D:
	var scale_x := cell_width / 3.0
	var scale_y := cell_height / 3.0
	var module_scale := Vector3(scale_x, scale_y, scale_x)
	var module_origin := Vector3(
		center_x + scale_x * 1.5,
		center_y - scale_y * 1.5,
		facade_z
	)
	return Transform3D(Basis().scaled(module_scale), module_origin)


## Adds imported plaster or glazing mesh geometry as one material-preserving facade MultiMesh.
func _add_facade_mesh_multimesh(
	parent: Node3D,
	node_name: String,
	module_mesh: Mesh,
	transforms: Array[Transform3D],
	module_group: String
) -> void:
	if transforms.is_empty():
		return
	if module_mesh == null:
		push_error("The facade module mesh is unavailable for: %s" % node_name)
		return

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = module_mesh
	multimesh.instance_count = transforms.size()
	for index in range(transforms.size()):
		multimesh.set_instance_transform(index, transforms[index])

	var instance := MultiMeshInstance3D.new()
	instance.name = node_name
	instance.multimesh = multimesh
	instance.add_to_group("pripyat_facade_architecture")
	instance.add_to_group(module_group)
	parent.add_child(instance)
	_facade_instance_count += multimesh.instance_count


## Adds a single material-batched facade mesh containing the supplied local box transforms.
func _add_facade_multimesh(parent: Node3D, node_name: String, transforms: Array[Transform3D], material: Material) -> void:
	if transforms.is_empty():
		return

	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3.ONE

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = box_mesh
	multimesh.instance_count = transforms.size()
	for index in range(transforms.size()):
		multimesh.set_instance_transform(index, transforms[index])

	var instance := MultiMeshInstance3D.new()
	instance.name = node_name
	instance.multimesh = multimesh
	instance.material_override = material
	instance.add_to_group("pripyat_facade_architecture")
	parent.add_child(instance)
	_facade_instance_count += multimesh.instance_count


## Creates a concrete box mesh with an independent collision body and an optional building name.
func _add_static_box(parent: Node3D, size: Vector3, position: Vector3, material: Material, node_name: String) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	parent.add_child(body)
	return body


## Creates a local box mesh with the supplied size, transform, and material.
func _add_box(parent: Node3D, size: Vector3, position: Vector3, material: Material, rotation_degrees: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.rotation_degrees = rotation_degrees
	parent.add_child(instance)
	return instance


## Creates a unit-cylinder rod between two endpoints with the supplied radius and material.
func _add_rod(parent: Node3D, start: Vector3, finish: Vector3, radius: float, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = _create_cylinder_mesh(1.0, 1.0, 6)
	instance.material_override = material
	instance.transform = _rod_transform(start, finish, radius)
	parent.add_child(instance)
	return instance


## Creates a cylinder mesh with the specified radius, height, and radial segment count.
func _add_cylinder(parent: Node3D, radius: float, height: float, position: Vector3, material: Material, rotation_degrees: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = _create_cylinder_mesh(radius, height, 12)
	instance.material_override = material
	instance.position = position
	instance.rotation_degrees = rotation_degrees
	parent.add_child(instance)
	return instance


## Creates a cylinder mesh with the specified radius, height, and radial segment count.
func _create_cylinder_mesh(radius: float, height: float, radial_segments: int) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = radial_segments
	return mesh


## Creates a cylinder mesh with a tapered top for tree trunks and branch segments.
func _create_tapered_cylinder_mesh(bottom_radius: float, top_radius: float, height: float, radial_segments: int) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = radial_segments
	return mesh


## Returns a transform that aligns a unit-height cylinder between the supplied world-space endpoints.
func _rod_transform(start: Vector3, finish: Vector3, radius: float) -> Transform3D:
	var direction := finish - start
	var length := direction.length()
	var orientation := Quaternion(Vector3.UP, direction.normalized())
	var basis := Basis(orientation).scaled(Vector3(radius, length, radius))
	return Transform3D(basis, (start + finish) * 0.5)


## Loads albedo, OpenGL normal, roughness, and ambient-occlusion maps for a seamless triplanar concrete or asphalt material.
func _load_pbr_material(asset_name: String, tint: Color, uv_scale: float, normal_scale: float) -> StandardMaterial3D:
	var texture_root := "res://assets/environment/pripyat/%s_" % asset_name
	var albedo_texture := load(texture_root + "albedo.jpg") as Texture2D
	var normal_texture := load(texture_root + "normal.jpg") as Texture2D
	var roughness_texture := load(texture_root + "roughness.jpg") as Texture2D
	var ao_texture := load(texture_root + "ao.jpg") as Texture2D
	if albedo_texture == null or normal_texture == null or roughness_texture == null or ao_texture == null:
		push_error("The PBR texture set is incomplete for asset: %s" % asset_name)
		return _make_material(tint, 0.96)

	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.albedo_texture = albedo_texture
	material.uv1_triplanar = true
	material.uv1_triplanar_sharpness = 4.0
	material.uv1_scale = Vector3.ONE * uv_scale
	material.normal_enabled = true
	material.normal_texture = normal_texture
	material.normal_scale = normal_scale
	material.roughness = 0.96
	material.roughness_texture = roughness_texture
	material.ao_enabled = true
	material.ao_texture = ao_texture
	material.ao_light_affect = 0.64
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return material


## Creates a weathered concrete PBR material with seamless generated albedo and surface normal textures.
func _make_concrete_material(dark_color: Color, light_color: Color, seed: int) -> StandardMaterial3D:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.055
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 5
	noise.fractal_gain = 0.52
	noise.seed = seed

	var color_ramp := Gradient.new()
	color_ramp.set_color(0, dark_color)
	color_ramp.set_color(1, light_color)

	var albedo_texture := NoiseTexture2D.new()
	albedo_texture.width = 512
	albedo_texture.height = 512
	albedo_texture.seamless = true
	albedo_texture.noise = noise
	albedo_texture.color_ramp = color_ramp

	var normal_noise := noise.duplicate() as FastNoiseLite
	normal_noise.frequency = 0.11
	var normal_texture := NoiseTexture2D.new()
	normal_texture.width = 512
	normal_texture.height = 512
	normal_texture.seamless = true
	normal_texture.noise = normal_noise
	normal_texture.as_normal_map = true
	normal_texture.bump_strength = 0.28

	var material := StandardMaterial3D.new()
	material.albedo_color = Color.WHITE
	material.albedo_texture = albedo_texture
	material.uv1_triplanar = true
	material.uv1_triplanar_sharpness = 4.0
	material.uv1_scale = Vector3.ONE * 0.82
	material.normal_enabled = true
	material.normal_texture = normal_texture
	material.normal_scale = 0.38
	material.roughness = 0.96
	return material


## Creates a standard material with the supplied color and roughness.
func _make_material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
