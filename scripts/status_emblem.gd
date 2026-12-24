extends Control

enum Condition {
	NORMAL,
	FEVER,
	HYPOTHERMIA,
	POISONED,
	DEAD
}

const EMBLEM_COLOR_NORMAL := Color(0.78, 0.56, 0.43, 1.0)
const EMBLEM_COLOR_FEVER := Color(1.0, 0.12, 0.08, 1.0)
const EMBLEM_COLOR_HYPOTHERMIA := Color(0.18, 0.54, 1.0, 1.0)
const EMBLEM_COLOR_POISONED := Color(0.34, 1.0, 0.12, 1.0)
const EMBLEM_COLOR_DEAD := Color(0.30, 0.32, 0.32, 1.0)

var _condition := Condition.NORMAL
var _hit_flash_strength := 0.0
var _hit_flash_origin := Vector2(0.5, 0.5)
var _hit_flash_texture: GradientTexture2D


## Initializes the status emblem, radial damage flash, and redraw processing.
func _ready() -> void:
	custom_minimum_size = Vector2(144.0, 144.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit_flash_texture = _create_hit_flash_texture()
	set_process(true)


## Sets the condition color displayed around the soldier outline.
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
	queue_redraw()


## Fades the localized damage flash and redraws the status emblem.
func _process(delta: float) -> void:
	if _hit_flash_strength <= 0.0:
		return

	_hit_flash_strength = move_toward(_hit_flash_strength, 0.0, delta * 2.8)
	queue_redraw()


## Draws the condition ring, soldier silhouette, and localized damage flash.
func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.43
	var condition_color := _get_condition_color()
	var outer_glow_color := condition_color
	outer_glow_color.a = 0.14
	var inner_ring_color := condition_color
	inner_ring_color.a = 0.24

	draw_circle(center, radius, Color(0.018, 0.025, 0.023, 0.92))
	draw_arc(center, radius + 5.0, 0.0, TAU, 96, outer_glow_color, 7.0, true)
	draw_arc(center, radius, 0.0, TAU, 96, condition_color, 3.0, true)
	draw_arc(center, radius - 6.0, 0.0, TAU, 96, inner_ring_color, 1.0, true)

	if _hit_flash_strength > 0.0:
		var flash_position := Vector2(_hit_flash_origin.x * size.x, _hit_flash_origin.y * size.y)
		var flash_size := Vector2.ONE * (radius * 1.22)
		draw_texture_rect(
			_hit_flash_texture,
			Rect2(flash_position - flash_size * 0.5, flash_size),
			false,
			Color(1.0, 1.0, 1.0, _hit_flash_strength)
		)

	_draw_soldier_outline(center, condition_color)


## Returns the ring and silhouette color associated with the active character condition.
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


## Draws a weapon-free soldier outline inside the condition ring.
func _draw_soldier_outline(center: Vector2, condition_color: Color) -> void:
	var scale_factor := minf(size.x, size.y) / 144.0
	var line_color := condition_color.lightened(0.12)
	var line_width := 2.6 * scale_factor
	var head_center := center + Vector2(0.0, -33.0 * scale_factor)

	draw_circle(head_center, 8.0 * scale_factor, Color(0.018, 0.025, 0.023, 0.96))
	draw_arc(head_center, 8.0 * scale_factor, 0.0, TAU, 32, line_color, line_width, true)

	draw_polyline(
		PackedVector2Array([
			center + Vector2(-10.0, -22.0) * scale_factor,
			center + Vector2(-18.0, -17.0) * scale_factor,
			center + Vector2(-23.0, -6.0) * scale_factor,
			center + Vector2(-17.0, 5.0) * scale_factor
		]),
		line_color,
		line_width,
		true
	)
	draw_polyline(
		PackedVector2Array([
			center + Vector2(10.0, -22.0) * scale_factor,
			center + Vector2(18.0, -17.0) * scale_factor,
			center + Vector2(23.0, -6.0) * scale_factor,
			center + Vector2(17.0, 5.0) * scale_factor
		]),
		line_color,
		line_width,
		true
	)
	draw_polyline(
		PackedVector2Array([
			center + Vector2(-10.0, -22.0) * scale_factor,
			center + Vector2(-17.0, -13.0) * scale_factor,
			center + Vector2(-13.0, 14.0) * scale_factor,
			center + Vector2(-7.0, 20.0) * scale_factor,
			center + Vector2(7.0, 20.0) * scale_factor,
			center + Vector2(13.0, 14.0) * scale_factor,
			center + Vector2(17.0, -13.0) * scale_factor,
			center + Vector2(10.0, -22.0) * scale_factor
		]),
		line_color,
		line_width,
		true
	)
	draw_polyline(
		PackedVector2Array([
			center + Vector2(-7.0, 20.0) * scale_factor,
			center + Vector2(-10.0, 39.0) * scale_factor,
			center + Vector2(-11.0, 49.0) * scale_factor
		]),
		line_color,
		line_width,
		true
	)
	draw_polyline(
		PackedVector2Array([
			center + Vector2(7.0, 20.0) * scale_factor,
			center + Vector2(10.0, 39.0) * scale_factor,
			center + Vector2(11.0, 49.0) * scale_factor
		]),
		line_color,
		line_width,
		true
	)
	draw_line(
		center + Vector2(-14.0, 50.0) * scale_factor,
		center + Vector2(-7.0, 50.0) * scale_factor,
		line_color,
		line_width,
		true
	)
	draw_line(
		center + Vector2(7.0, 50.0) * scale_factor,
		center + Vector2(14.0, 50.0) * scale_factor,
		line_color,
		line_width,
		true
	)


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
