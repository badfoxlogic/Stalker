extends Control

enum Condition {
	NORMAL,
	FEVER,
	HYPOTHERMIA,
	POISONED,
	DEAD
}

const PLAYER_BODY_SCENE_PATH := "res://assets/characters/freeskarhero.glb"
const PLAYER_BODY_SCALE := 0.90
const PREVIEW_VIEWPORT_SIZE := Vector2i(320, 320)

const EMBLEM_COLOR_NORMAL := Color(0.78, 0.56, 0.43, 1.0)
const EMBLEM_COLOR_FEVER := Color(1.0, 0.12, 0.08, 1.0)
const EMBLEM_COLOR_HYPOTHERMIA := Color(0.18, 0.54, 1.0, 1.0)
const EMBLEM_COLOR_POISONED := Color(0.34, 1.0, 0.12, 1.0)
const EMBLEM_COLOR_DEAD := Color(0.30, 0.32, 0.32, 1.0)
const COMPASS_DIRECTIONS := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]

var _condition := Condition.NORMAL
var _heading_radians := 0.0
var _hit_flash_strength := 0.0
var _hit_flash_origin := Vector2(0.5, 0.5)
var _hit_flash_texture: GradientTexture2D
var _hit_flash_overlay: TextureRect
var _source_skeleton: Skeleton3D
var _preview_skeleton: Skeleton3D
var _preview_body: Node3D
var _preview_camera: Camera3D
var _source_body: Node3D
var _source_weapons: Array[Node3D] = []
var _preview_weapons: Array[Node3D] = []


## Initializes the condition ring, transparent 3D viewport, and damage overlay.
func _ready() -> void:
	custom_minimum_size = Vector2(148.0, 148.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit_flash_texture = _create_hit_flash_texture()
	_create_preview_viewport()
	_create_hit_flash_overlay()
	set_process(true)
	queue_redraw()


## Creates the isolated orthographic left-facing side-view scene for the player's current skeletal and weapon poses.
func _create_preview_viewport() -> void:
	var viewport_container := SubViewportContainer.new()
	viewport_container.name = "PlayerPreviewContainer"
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.offset_left = 21.0
	viewport_container.offset_top = 21.0
	viewport_container.offset_right = -21.0
	viewport_container.offset_bottom = -21.0
	viewport_container.stretch = true
	viewport_container.show_behind_parent = true
	viewport_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(viewport_container)

	var preview_viewport := SubViewport.new()
	preview_viewport.name = "PlayerPreviewViewport"
	preview_viewport.size = PREVIEW_VIEWPORT_SIZE
	preview_viewport.transparent_bg = true
	preview_viewport.own_world_3d = true
	preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(preview_viewport)

	var preview_world := Node3D.new()
	preview_world.name = "PreviewWorld"
	preview_viewport.add_child(preview_world)

	_preview_camera = Camera3D.new()
	_preview_camera.name = "PreviewCamera"
	_preview_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_preview_camera.size = 2.8
	_preview_camera.near = 0.01
	_preview_camera.far = 12.0
	_preview_camera.position = Vector3(3.1, 1.0, 0.0)
	_preview_camera.current = true
	preview_world.add_child(_preview_camera)
	_preview_camera.look_at(Vector3(0.0, 0.95, 0.0), Vector3.UP)

	var key_light := DirectionalLight3D.new()
	key_light.name = "PreviewKeyLight"
	key_light.rotation_degrees = Vector3(-28.0, -32.0, 0.0)
	key_light.light_energy = 1.25
	preview_world.add_child(key_light)

	var fill_light := DirectionalLight3D.new()
	fill_light.name = "PreviewFillLight"
	fill_light.rotation_degrees = Vector3(-12.0, 145.0, 0.0)
	fill_light.light_energy = 0.48
	preview_world.add_child(fill_light)


## Instantiates the stationary STALKER hero preview and binds it to the live BIP01 skeleton pose.
func set_source_skeleton(source_skeleton: Skeleton3D) -> void:
	if source_skeleton == null:
		push_error("The player pose preview requires the live player skeleton.")
		return

	_source_skeleton = source_skeleton
	var body_scene := load(PLAYER_BODY_SCENE_PATH) as PackedScene
	if body_scene == null:
		push_error("Unable to load the STALKER hero model for the player pose preview.")
		return

	_preview_body = body_scene.instantiate() as Node3D
	if _preview_body == null:
		push_error("The STALKER hero preview scene does not have a Node3D root.")
		return

	_preview_body.name = "PlayerPosePreview"
	_preview_body.position = Vector3.ZERO
	_preview_body.rotation.y = 0.0
	_preview_body.scale = Vector3.ONE * PLAYER_BODY_SCALE
	_preview_body.process_mode = Node.PROCESS_MODE_DISABLED

	var preview_viewport := get_node_or_null("PlayerPreviewContainer/PlayerPreviewViewport") as SubViewport
	if preview_viewport == null:
		push_error("The player pose preview viewport is unavailable.")
		return

	preview_viewport.get_node("PreviewWorld").add_child(_preview_body)
	_preview_skeleton = _preview_body.get_node_or_null("StalkerArmature/Skeleton3D") as Skeleton3D
	if _preview_skeleton == null:
		push_error("The STALKER hero preview does not contain its expected Skeleton3D node.")
		return

	var preview_animation_player := _preview_body.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if preview_animation_player == null:
		push_error("The STALKER hero preview does not contain its AnimationPlayer.")
		return
	preview_animation_player.stop()
	preview_animation_player.active = false

	if _preview_skeleton.get_bone_count() != 47 or _source_skeleton.get_bone_count() != 47:
		push_error("The STALKER hero preview and live skeletons must each contain 47 BIP01 bones.")
		return

	for bone_index in range(47):
		var source_bone_name := _source_skeleton.get_bone_name(bone_index)
		var preview_bone_name := _preview_skeleton.get_bone_name(bone_index)
		if source_bone_name != preview_bone_name:
			push_error("The STALKER hero preview bone %d is %s instead of %s." % [bone_index, preview_bone_name, source_bone_name])
			return

	var preview_mesh := _preview_body.get_node_or_null("StalkerArmature/Skeleton3D/StalkerBodyMesh") as MeshInstance3D
	if preview_mesh == null:
		push_error("The STALKER hero preview does not contain its skinned body mesh.")
		return
	_apply_character_surface_culling(preview_mesh)
	sync_pose()


## Applies back-face culling to every imported player surface in the compass preview.
func _apply_character_surface_culling(mesh_instance: MeshInstance3D) -> void:
	if mesh_instance == null or mesh_instance.mesh == null:
		push_error("The STALKER hero preview requires a valid mesh for surface culling.")
		return

	for surface_index in range(mesh_instance.mesh.get_surface_count()):
		var source_material := mesh_instance.mesh.surface_get_material(surface_index) as BaseMaterial3D
		if source_material == null:
			push_error("The STALKER hero preview surface %d requires a BaseMaterial3D material." % surface_index)
			return

		var surface_material := source_material.duplicate() as BaseMaterial3D
		if surface_material == null:
			push_error("Unable to duplicate the STALKER hero preview material for surface %d." % surface_index)
			return
		surface_material.cull_mode = BaseMaterial3D.CULL_BACK
		mesh_instance.set_surface_override_material(surface_index, surface_material)


## Creates preview copies of the player's weapon models and binds them to the live player transform.
func set_weapon_sources(source_body: Node3D, source_weapons: Array[Node3D]) -> void:
	if source_body == null or _preview_body == null:
		push_error("The player weapon preview requires both the live body and preview body.")
		return

	_source_body = source_body
	_source_weapons.clear()
	_preview_weapons.clear()

	for source_weapon in source_weapons:
		if source_weapon == null:
			push_error("The player weapon preview received an empty weapon model.")
			return

		var preview_weapon := source_weapon.duplicate() as Node3D
		if preview_weapon == null:
			push_error("Unable to duplicate the player weapon for its HUD preview: %s" % source_weapon.name)
			return

		preview_weapon.name = "Preview_%s" % source_weapon.name
		_preview_body.add_child(preview_weapon)
		_source_weapons.append(source_weapon)
		_preview_weapons.append(preview_weapon)

	sync_pose()


## Copies every local bone transform from the live player so the preview reproduces animation, weapon pose, and IK exactly.
func sync_pose() -> void:
	if _source_skeleton == null or _preview_skeleton == null:
		return

	for bone_index in range(_source_skeleton.get_bone_count()):
		_preview_skeleton.set_bone_pose_position(
			bone_index,
			_source_skeleton.get_bone_pose_position(bone_index)
		)
		_preview_skeleton.set_bone_pose_rotation(
			bone_index,
			_source_skeleton.get_bone_pose_rotation(bone_index)
		)
		_preview_skeleton.set_bone_pose_scale(
			bone_index,
			_source_skeleton.get_bone_pose_scale(bone_index)
		)

	_preview_skeleton.force_update_all_bone_transforms()
	_sync_weapon_pose()


## Matches each preview rifle transform and visibility to its corresponding live weapon model.
func _sync_weapon_pose() -> void:
	if _source_body == null or _preview_body == null:
		return
	if _source_weapons.size() != _preview_weapons.size():
		push_error("The player HUD weapon preview does not match the live weapon model count.")
		return

	var source_body_inverse := _source_body.global_transform.affine_inverse()
	for weapon_index in range(_source_weapons.size()):
		var source_weapon := _source_weapons[weapon_index]
		var preview_weapon := _preview_weapons[weapon_index]
		preview_weapon.transform = source_body_inverse * source_weapon.global_transform
		preview_weapon.visible = source_weapon.visible


## Sets the world heading represented by the top of the compass dial.
func set_heading(heading_radians: float) -> void:
	if not is_finite(heading_radians):
		push_error("The player compass heading must be finite.")
		return

	_heading_radians = fposmod(heading_radians, TAU)
	queue_redraw()


## Returns the player's compass heading in degrees from north, increasing clockwise.
func get_heading_degrees() -> float:
	return rad_to_deg(_heading_radians)


## Sets the condition color displayed around the live player pose.
func set_condition(condition: int) -> void:
	if condition < Condition.NORMAL or condition > Condition.DEAD:
		push_error("Unknown character condition: %d" % condition)
		return

	_condition = condition
	queue_redraw()


## Starts a localized red-white damage flash at the normalized hit position.
func trigger_hit(origin: Vector2 = Vector2(0.5, 0.5)) -> void:
	_hit_flash_origin = origin.clamp(Vector2.ZERO, Vector2.ONE)
	_hit_flash_strength = 1.0
	_update_hit_flash_overlay()
	queue_redraw()


## Fades the damage overlay and updates its normalized position as the HUD changes size.
func _process(delta: float) -> void:
	sync_pose()
	if _hit_flash_strength > 0.0:
		_hit_flash_strength = move_toward(_hit_flash_strength, 0.0, delta * 2.8)
		_update_hit_flash_overlay()


## Draws the rotating compass ring around the transparent live player preview.
func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.43
	var condition_color := _get_condition_color()
	var outer_glow_color := condition_color
	outer_glow_color.a = 0.14
	var inner_ring_color := condition_color
	inner_ring_color.a = 0.24

	draw_arc(center, radius - 8.0, 0.0, TAU, 96, Color(0.018, 0.025, 0.023, 0.94), 17.0, true)
	draw_arc(center, radius + 1.5, 0.0, TAU, 96, outer_glow_color, 7.0, true)
	draw_arc(center, radius, 0.0, TAU, 96, condition_color, 2.5, true)
	draw_arc(center, radius - 16.5, 0.0, TAU, 96, inner_ring_color, 1.0, true)

	var font := ThemeDB.fallback_font
	for direction_index in range(COMPASS_DIRECTIONS.size()):
		var bearing := float(direction_index) * PI / 4.0
		var screen_angle := bearing - _heading_radians - PI * 0.5
		var direction := Vector2(cos(screen_angle), sin(screen_angle))
		var is_cardinal := direction_index % 2 == 0
		var tick_start := radius - (16.0 if is_cardinal else 12.0)
		var tick_end := radius - 4.0
		var tick_color := condition_color if direction_index == 0 else Color(0.78, 0.80, 0.71, 0.78)
		draw_line(center + direction * tick_start, center + direction * tick_end, tick_color, 1.4 if is_cardinal else 0.9, true)

		var label_position := center + direction * (radius - 10.0)
		var label_color := condition_color if direction_index == 0 else Color(0.88, 0.89, 0.83, 0.96)
		draw_string(
			font,
			label_position + Vector2(-7.0, 3.0),
			COMPASS_DIRECTIONS[direction_index],
			HORIZONTAL_ALIGNMENT_CENTER,
			14.0,
			9 if is_cardinal else 7,
			label_color
		)


## Returns the ring color associated with the active character condition.
func _get_condition_color() -> Color:
	match _condition:
		Condition.FEVER:
			return EMBLEM_COLOR_FEVER
		Condition.HYPOTHERMIA:
			return EMBLEM_COLOR_HYPOTHERMIA
		Condition.POISONED:
			return EMBLEM_COLOR_POISONED
		Condition.DEAD:
			return EMBLEM_COLOR_DEAD
		_:
			return EMBLEM_COLOR_NORMAL


## Creates the radial white-center and red-edge texture used for damage feedback.
func _create_hit_flash_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.16, 0.58, 1.0])
	gradient.colors = PackedColorArray([
		Color(1.0, 0.98, 0.92, 1.0),
		Color(1.0, 0.12, 0.08, 0.96),
		Color(1.0, 0.015, 0.01, 0.34),
		Color(1.0, 0.0, 0.0, 0.0)
	])

	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 128
	texture.height = 128
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	return texture


## Creates the transparent texture overlay that displays localized damage feedback above the 3D preview.
func _create_hit_flash_overlay() -> void:
	_hit_flash_overlay = TextureRect.new()
	_hit_flash_overlay.name = "DamageFlashOverlay"
	_hit_flash_overlay.texture = _hit_flash_texture
	_hit_flash_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hit_flash_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	_hit_flash_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit_flash_overlay.modulate.a = 0.0
	add_child(_hit_flash_overlay)
	_update_hit_flash_overlay()


## Positions the damage texture at the normalized hit point and applies its current fade strength.
func _update_hit_flash_overlay() -> void:
	if _hit_flash_overlay == null:
		return

	var radius := minf(size.x, size.y) * 0.43
	var flash_size := Vector2.ONE * (radius * 1.22)
	var flash_position := Vector2(_hit_flash_origin.x * size.x, _hit_flash_origin.y * size.y)
	_hit_flash_overlay.position = flash_position - flash_size * 0.5
	_hit_flash_overlay.size = flash_size
	_hit_flash_overlay.modulate.a = _hit_flash_strength
