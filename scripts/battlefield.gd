extends Node3D

const PLAYER_SPAWN_POSITION := Vector3(0.0, -1.74, 12.0)
const TRENCH_FLOOR_SURFACE_Y := -1.75
const PLAYER_BODY_SCALE := 0.90
const SOLDIER_RIG_UNITS_PER_METER := 100.0
const SOLDIER_RIGHT_PALM_CENTER := Vector3(0.0, 4.8, -0.15)
const SOLDIER_AK74M_RIGHT_GRIP_IN_SOCKET := Vector3(0.0, -0.085, -0.19)
const SOLDIER_AK74M_MUZZLE := Vector3(0.0, 0.0, -0.471)
const TRENCH_PATROL_POINTS: Array[Vector3] = [
	Vector3(1.1, -1.74, -34.0),
	Vector3(1.1, -1.74, -18.0)
]

var _elapsed_time := 0.0
var _drones: Array[Node3D] = []
var _drone_origins: Array[Vector3] = []


## Builds the battlefield, textured trench, animated soldiers, player, and first-person HUD.
func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_trench()
	_build_battlefield_horizon()
	_build_distant_tank()
	_build_drones()
	_build_soldier_actors()
	_spawn_player()
	_build_hud()
	GraphicsSettings.apply_quality()


## Advances the battlefield drone flight paths while soldier movement runs through its AI controllers.
func _process(delta: float) -> void:
	_elapsed_time += delta
	for index in range(_drones.size()):
		var drone := _drones[index]
		var origin := _drone_origins[index]
		drone.position.x = origin.x + sin(_elapsed_time * 0.34 + float(index)) * 3.2
		drone.position.y = origin.y + sin(_elapsed_time * 0.7 + float(index)) * 0.35
		drone.rotation.y += delta * 0.18


## Creates the sky, ambient lighting, fog, and shadow-casting directional light.
func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	world_environment.add_to_group("quality_environment")

	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.58, 0.61, 0.54)
	environment.ambient_light_energy = 0.95
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.36, 0.39, 0.36)
	environment.fog_density = 0.012

	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.17, 0.20, 0.19)
	sky_material.sky_horizon_color = Color(0.53, 0.52, 0.44)
	sky_material.ground_bottom_color = Color(0.13, 0.14, 0.12)
	sky_material.ground_horizon_color = Color(0.38, 0.37, 0.31)
	sky_material.sun_angle_max = 18.0
	sky.sky_material = sky_material
	environment.sky = sky
	world_environment.environment = environment
	add_child(world_environment)

	var sunlight := DirectionalLight3D.new()
	sunlight.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
	sunlight.light_color = Color(0.82, 0.78, 0.67)
	sunlight.light_energy = 1.05
	sunlight.shadow_enabled = true
	sunlight.add_to_group("quality_shadows")
	add_child(sunlight)


## Builds terrain and the trench floor with tiled soil textures and matching collision.
func _build_ground() -> void:
	var ground_material := _make_textured_material(
		Color(0.105, 0.105, 0.078),
		Color(0.34, 0.30, 0.22),
		Vector3.ONE * 0.65,
		0.038,
		5,
		21,
		0.98
	)
	var trench_floor_material := _make_textured_material(
		Color(0.075, 0.073, 0.058),
		Color(0.24, 0.22, 0.16),
		Vector3.ONE * 0.9,
		0.065,
		5,
		37,
		0.99
	)

	_add_static_box(self, Vector3(105.0, 0.6, 220.0), Vector3(-57.5, -0.3, 0.0), ground_material)
	_add_static_box(self, Vector3(105.0, 0.6, 220.0), Vector3(57.5, -0.3, 0.0), ground_material)
	_add_static_box(self, Vector3(10.0, 0.6, 70.0), Vector3(0.0, -0.3, -75.0), ground_material)
	_add_static_box(self, Vector3(10.0, 0.6, 70.0), Vector3(0.0, -0.3, 75.0), ground_material)
	_add_static_box(self, Vector3(4.0, 0.5, 82.0), Vector3(0.0, -2.0, 0.0), trench_floor_material)


## Creates textured trench walls, timber supports, sandbags, and floor boards flush with the floor.
func _build_trench() -> void:
	var earth_material := _make_textured_material(
		Color(0.105, 0.082, 0.058),
		Color(0.34, 0.25, 0.16),
		Vector3.ONE * 0.8,
		0.052,
		5,
		53,
		0.99
	)
	var timber_material := _make_textured_material(
		Color(0.055, 0.043, 0.032),
		Color(0.24, 0.17, 0.105),
		Vector3(0.28, 0.7, 2.8),
		0.028,
		4,
		71,
		0.88
	)
	var sandbag_material := _make_textured_material(
		Color(0.17, 0.16, 0.12),
		Color(0.39, 0.36, 0.27),
		Vector3.ONE * 1.2,
		0.085,
		4,
		89,
		0.96
	)

	_add_static_box(self, Vector3(0.9, 2.5, 82.0), Vector3(-2.45, -0.5, 0.0), earth_material)
	_add_static_box(self, Vector3(0.9, 2.5, 82.0), Vector3(2.45, -0.5, 0.0), earth_material)

	for index in range(18):
		var z_position := -34.0 + float(index) * 4.0
		_add_box(self, Vector3(0.09, 1.8, 3.4), Vector3(-1.98, -0.72, z_position), timber_material)
		_add_box(self, Vector3(0.09, 1.8, 3.4), Vector3(1.98, -0.72, z_position), timber_material)

	for index in range(20):
		var z_position := -37.0 + float(index) * 3.8
		_add_box(self, Vector3(0.86, 0.38, 2.0), Vector3(-2.42, 0.66, z_position), sandbag_material, Vector3(0.0, 0.0, 2.0))
		_add_box(self, Vector3(0.86, 0.38, 2.0), Vector3(2.42, 0.66, z_position), sandbag_material, Vector3(0.0, 0.0, -2.0))

	for index in range(24):
		var z_position := -34.0 + float(index) * 2.9
		var board_size := Vector3(3.65, 0.10, 1.10)
		var board_center_y := TRENCH_FLOOR_SURFACE_Y - board_size.y * 0.5
		var board := _add_box(
			self,
			board_size,
			Vector3(0.0, board_center_y, z_position),
			timber_material
		)
		board.name = "FloorBoard_%02d" % index
		board.add_to_group("textured_floor_boards")


## Adds distant earth berms, craters, and smoke columns to the open field.
func _build_battlefield_horizon() -> void:
	var earth_material := _make_textured_material(
		Color(0.10, 0.085, 0.065),
		Color(0.29, 0.24, 0.17),
		Vector3.ONE * 0.7,
		0.045,
		5,
		103,
		0.99
	)
	var crater_material := _make_material(Color(0.075, 0.078, 0.068))
	var smoke_material := StandardMaterial3D.new()
	smoke_material.albedo_color = Color(0.22, 0.235, 0.22, 0.38)
	smoke_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_add_box(self, Vector3(18.0, 1.4, 3.0), Vector3(-18.0, 0.65, -72.0), earth_material, Vector3(0.0, -8.0, 0.0))
	_add_box(self, Vector3(24.0, 1.7, 3.4), Vector3(28.0, 0.78, -84.0), earth_material, Vector3(0.0, 11.0, 0.0))

	for crater_position in [
		Vector3(-11.0, 0.035, -54.0),
		Vector3(19.0, 0.035, -67.0),
		Vector3(-31.0, 0.035, -88.0),
		Vector3(37.0, 0.035, -49.0)
	]:
		var crater := MeshInstance3D.new()
		var crater_mesh := CylinderMesh.new()
		crater_mesh.top_radius = 2.4
		crater_mesh.bottom_radius = 2.4
		crater_mesh.height = 0.06
		crater.mesh = crater_mesh
		crater.material_override = crater_material
		crater.position = crater_position
		add_child(crater)

	for smoke_origin in [
		Vector3(-26.0, 2.5, -75.0),
		Vector3(22.0, 3.0, -92.0),
		Vector3(38.0, 2.0, -63.0)
	]:
		for layer in range(3):
			var smoke := MeshInstance3D.new()
			smoke.mesh = SphereMesh.new()
			smoke.material_override = smoke_material
			smoke.position = smoke_origin + Vector3(0.0, float(layer) * 2.1, 0.0)
			smoke.scale = Vector3(2.4 + float(layer) * 0.8, 3.0, 2.2 + float(layer) * 0.7)
			add_child(smoke)


## Creates a distant low-poly tank silhouette on the battlefield.
func _build_distant_tank() -> void:
	var tank := Node3D.new()
	tank.position = Vector3(10.0, 0.0, -56.0)
	add_child(tank)

	var hull_material := _make_material(Color(0.16, 0.19, 0.13), 0.84)
	var track_material := _make_material(Color(0.055, 0.06, 0.052), 0.9)
	var metal_material := _make_material(Color(0.12, 0.14, 0.105), 0.68)

	_add_box(tank, Vector3(4.6, 1.1, 6.8), Vector3(0.0, 1.1, 0.0), hull_material)
	_add_box(tank, Vector3(0.9, 0.9, 7.2), Vector3(-2.45, 0.58, 0.0), track_material)
	_add_box(tank, Vector3(0.9, 0.9, 7.2), Vector3(2.45, 0.58, 0.0), track_material)
	_add_cylinder(tank, 1.05, 0.72, Vector3(0.0, 2.0, 0.25), hull_material)
	_add_box(tank, Vector3(2.25, 0.45, 2.2), Vector3(0.0, 2.35, 0.15), hull_material)
	_add_cylinder(tank, 0.12, 4.4, Vector3(0.0, 2.34, -2.7), metal_material, Vector3(90.0, 0.0, 0.0))

	for side in [-1.0, 1.0]:
		for wheel_index in range(5):
			var wheel_z := -2.5 + float(wheel_index) * 1.25
			_add_cylinder(tank, 0.39, 0.18, Vector3(side * 2.93, 0.55, wheel_z), track_material, Vector3(0.0, 0.0, 90.0))


## Creates simple moving UAV silhouettes above the distant battlefield.
func _build_drones() -> void:
	_create_drone(Vector3(-4.5, 6.8, -23.0))
	_create_drone(Vector3(14.0, 10.0, -44.0))


## Creates one low-poly UAV from lightweight primitive meshes.
func _create_drone(origin: Vector3) -> void:
	var drone := Node3D.new()
	drone.position = origin
	add_child(drone)

	var body_material := _make_material(Color(0.045, 0.052, 0.047), 0.72)
	var rotor_material := _make_material(Color(0.075, 0.08, 0.07), 0.58)

	_add_box(drone, Vector3(0.72, 0.20, 0.38), Vector3.ZERO, body_material)
	_add_box(drone, Vector3(2.3, 0.055, 0.12), Vector3.ZERO, body_material)
	_add_box(drone, Vector3(0.12, 0.055, 1.15), Vector3.ZERO, body_material)

	for side_x in [-1.0, 1.0]:
		for side_z in [-1.0, 1.0]:
			_add_cylinder(drone, 0.22, 0.045, Vector3(side_x * 0.86, 0.12, side_z * 0.42), rotor_material)

	_drones.append(drone)
	_drone_origins.append(origin)


## Creates the trench guard and the two-waypoint patrol soldier with dedicated AI controllers.
func _build_soldier_actors() -> void:
	var soldier_group := Node3D.new()
	soldier_group.name = "SoldierActors"
	add_child(soldier_group)

	_create_soldier_actor(
		soldier_group,
		"TrenchGuard",
		Vector3(-1.1, PLAYER_SPAWN_POSITION.y, -12.0),
		[],
		0.0
	)
	_create_soldier_actor(
		soldier_group,
		"TrenchPatrol",
		TRENCH_PATROL_POINTS[0],
		TRENCH_PATROL_POINTS,
		0.9
	)


## Instantiates a damageable soldier with its mounted rifle and configured awareness and movement controller.
func _create_soldier_actor(parent: Node3D, actor_name: String, actor_position: Vector3, patrol_points: Array[Vector3], patrol_speed: float) -> Node3D:
	var body_scene := load("res://assets/characters/soldier_bamen.glb") as PackedScene
	if body_scene == null:
		push_error("Unable to load the soldier actor body model.")
		return null

	var actor := Node3D.new()
	actor.name = actor_name
	actor.position = actor_position
	actor.add_to_group("skeletal_soldier_actors")

	var target_script := load("res://scripts/soldier_target.gd") as Script
	if target_script == null:
		push_error("Unable to load the soldier damage and hitbox controller.")
		return null
	actor.set_script(target_script)

	var soldier_body := body_scene.instantiate() as Node3D
	if soldier_body == null:
		push_error("The soldier actor model does not have a Node3D root.")
		actor.queue_free()
		return null

	soldier_body.name = "SoldierBody"
	soldier_body.rotation.y = PI
	soldier_body.scale = Vector3.ONE * PLAYER_BODY_SCALE
	if not _attach_soldier_rifle(soldier_body):
		soldier_body.free()
		actor.queue_free()
		return null
	actor.add_child(soldier_body)
	parent.add_child(actor)

	var animation_player := soldier_body.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if animation_player == null:
		push_error("The soldier actor model does not contain its AnimationPlayer.")
		return actor

	var ai_script := load("res://scripts/soldier_ai.gd") as Script
	if ai_script == null:
		push_error("Unable to load the soldier awareness and movement controller.")
		return actor
	var soldier_ai := Node.new()
	soldier_ai.name = "SoldierAI"
	soldier_ai.set_script(ai_script)
	soldier_ai.call("configure", patrol_points, patrol_speed)
	actor.add_child(soldier_ai)
	return actor


## Mounts the AK-74M on the soldier's right-hand bone and exposes its muzzle attachment.
func _attach_soldier_rifle(soldier_body: Node3D) -> bool:
	var skeleton := soldier_body.get_node_or_null("BamenMilitarySoldier/BamenMilitarySoldierRig/Skeleton3D") as Skeleton3D
	if skeleton == null:
		push_error("The soldier body does not contain its imported Skeleton3D.")
		return false

	var right_hand := skeleton.get_node_or_null("mixamorig_RightHand") as BoneAttachment3D
	if right_hand == null or right_hand.bone_name != "mixamorig_RightHand":
		push_error("The soldier rig does not contain its right-hand bone attachment.")
		return false

	var weapon_socket := right_hand.get_node_or_null("WeaponSocket") as Node3D
	if weapon_socket == null or not weapon_socket.get_children().is_empty():
		push_error("The soldier right hand does not contain an empty WeaponSocket.")
		return false

	var weapon_scene := load("res://assets/weapons/ak74m_fjh_geometry.glb") as PackedScene
	var weapon_material := load("res://assets/weapons/ak74m_material.tres") as StandardMaterial3D
	if weapon_scene == null:
		push_error("Unable to load the soldier AK-74M model.")
		return false
	if weapon_material == null:
		push_error("Unable to load the soldier AK-74M PBR material.")
		return false

	var rifle := weapon_scene.instantiate() as Node3D
	if rifle == null:
		push_error("The soldier AK-74M model does not have a Node3D root.")
		return false

	var weapon_meshes := rifle.find_children("*", "MeshInstance3D", true, false)
	if weapon_meshes.size() != 36:
		push_error("The soldier AK-74M model requires 36 mesh nodes, received %d." % weapon_meshes.size())
		rifle.free()
		return false

	for mesh_node in weapon_meshes:
		var mesh_instance := mesh_node as MeshInstance3D
		mesh_instance.material_override = weapon_material

	weapon_socket.position = SOLDIER_RIGHT_PALM_CENTER - SOLDIER_AK74M_RIGHT_GRIP_IN_SOCKET * SOLDIER_RIG_UNITS_PER_METER
	weapon_socket.rotation = Vector3(0.0, PI, 0.0)
	weapon_socket.scale = Vector3.ONE * SOLDIER_RIG_UNITS_PER_METER

	rifle.name = "AK74M"
	weapon_socket.add_child(rifle)

	var muzzle := Marker3D.new()
	muzzle.name = "Muzzle"
	muzzle.position = SOLDIER_AK74M_MUZZLE
	rifle.add_child(muzzle)
	return true


## Creates the player at the trench floor and assigns it as the awareness target for every soldier.
func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(load("res://scripts/player_controller.gd"))
	player.position = PLAYER_SPAWN_POSITION
	add_child(player)

	var soldiers := get_tree().get_nodes_in_group("damageable_soldiers")
	if soldiers.is_empty():
		push_error("The battlefield does not contain any AI-controlled soldiers.")
		return
	for soldier in soldiers:
		var soldier_ai := soldier.get_node_or_null("SoldierAI") as Node
		if soldier_ai == null:
			push_error("The battlefield soldier does not contain its AI controller: %s" % soldier.name)
			continue
		soldier_ai.call("set_player_target", player)


## Creates the first-person crosshair and displays localized movement, aiming, jump, and pause shortcuts.
func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)

	var crosshair := ColorRect.new()
	crosshair.name = "Crosshair"
	crosshair.color = Color(0.86, 0.88, 0.80, 0.78)
	crosshair.size = Vector2(3.0, 3.0)
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-1.5, -1.5)
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(crosshair)

	var hint := Label.new()
	if GameSettings.get_locale() == "en":
		hint.text = "W A S D — MOVE    CTRL — CROUCH    LEFT SHIFT — SPRINT    RMB — AIM    SPACE — JUMP    ESC — PAUSE / MENU"
	else:
		hint.text = "W A S D — ДВИЖЕНИЕ    CTRL — ПРИСЕСТЬ    ЛЕВЫЙ SHIFT — БЕГ    ПКМ — ПРИЦЕЛ    ПРОБЕЛ — ПРЫЖОК    ESC — ПАУЗА / МЕНЮ"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.76, 0.78, 0.70, 0.8))
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -42.0
	hint.offset_bottom = -12.0
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(hint)


## Creates a static box mesh and a matching box collision shape.
func _add_static_box(parent: Node3D, size: Vector3, position: Vector3, material: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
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


## Creates a textured box mesh with the supplied transform and material.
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


## Creates a cylinder mesh with the supplied transform and material.
func _add_cylinder(parent: Node3D, radius: float, height: float, position: Vector3, material: Material, rotation_degrees: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.rotation_degrees = rotation_degrees
	parent.add_child(instance)
	return instance


## Creates a seamless noise texture and a PBR material with a generated surface normal map.
func _make_textured_material(
	dark_color: Color,
	light_color: Color,
	texture_scale: Vector3,
	frequency: float,
	octaves: int,
	seed: int,
	roughness: float
) -> StandardMaterial3D:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = frequency
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = octaves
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
	normal_noise.frequency = frequency * 1.6
	var normal_texture := NoiseTexture2D.new()
	normal_texture.width = 512
	normal_texture.height = 512
	normal_texture.seamless = true
	normal_texture.noise = normal_noise
	normal_texture.as_normal_map = true
	normal_texture.bump_strength = 0.42

	var material := StandardMaterial3D.new()
	material.albedo_color = Color.WHITE
	material.albedo_texture = albedo_texture
	material.uv1_triplanar = true
	material.uv1_triplanar_sharpness = 4.0
	material.uv1_scale = texture_scale
	material.normal_enabled = true
	material.normal_texture = normal_texture
	material.normal_scale = 0.32
	material.roughness = roughness
	return material


## Creates a flat material for distant silhouettes and small battlefield details.
func _make_material(color: Color, roughness: float = 0.94) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
