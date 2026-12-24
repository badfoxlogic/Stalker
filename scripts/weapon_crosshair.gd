extends Control

var _gap := 6.0
var _line_length := 8.0
var _line_width := 1.8
var _spread := 0.0
var _crosshair_color := Color(0.91, 0.94, 0.84, 0.96)


## Selects the reticle geometry and color for the active rifle.
func set_weapon_profile(weapon_index: int) -> void:
	if weapon_index == 0:
		_gap = 6.5
		_line_length = 8.0
		_line_width = 1.8
		_crosshair_color = Color(0.91, 0.94, 0.84, 0.96)
	elif weapon_index == 1:
		_gap = 5.5
		_line_length = 9.0
		_line_width = 1.6
		_crosshair_color = Color(0.86, 0.94, 0.82, 0.96)
	else:
		push_error("Unknown weapon crosshair profile: %d" % weapon_index)
		return
	queue_redraw()


## Sets the current shot bloom in screen pixels.
func set_spread(spread_pixels: float) -> void:
	_spread = maxf(spread_pixels, 0.0)
	queue_redraw()


## Draws four independent corner brackets around the center aiming point.
func _draw() -> void:
	var center := size * 0.5
	var gap := _gap + _spread
	var outer := gap + _line_length
	var corners := [
		[Vector2(center.x - outer, center.y - gap), Vector2(center.x - gap, center.y - gap)],
		[Vector2(center.x - gap, center.y - outer), Vector2(center.x - gap, center.y - gap)],
		[Vector2(center.x + gap, center.y - gap), Vector2(center.x + outer, center.y - gap)],
		[Vector2(center.x + gap, center.y - outer), Vector2(center.x + gap, center.y - gap)],
		[Vector2(center.x - outer, center.y + gap), Vector2(center.x - gap, center.y + gap)],
		[Vector2(center.x - gap, center.y + gap), Vector2(center.x - gap, center.y + outer)],
		[Vector2(center.x + gap, center.y + gap), Vector2(center.x + outer, center.y + gap)],
		[Vector2(center.x + gap, center.y + gap), Vector2(center.x + gap, center.y + outer)]
	]
	for corner in corners:
		draw_line(corner[0], corner[1], Color(0.015, 0.02, 0.015, 0.88), _line_width + 2.0, true)
		draw_line(corner[0], corner[1], _crosshair_color, _line_width, true)
