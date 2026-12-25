## Controls visual alert, gunfire awareness, trench patrol, and pursuit for a damageable soldier.
extends Node

enum State {
	IDLE,
	PATROL,
	PURSUIT,
	ENGAGE,
	NEUTRALIZED
}

const VISION_RANGE := 28.0
const GUNFIRE_HEARING_RANGE := 55.0
const VISION_HALF_ANGLE := deg_to_rad(75.0)
const ENGAGE_DISTANCE := 10.0
const PURSUIT_SPEED := 1.35
const PATROL_ARRIVAL_DISTANCE := 0.15
const TRENCH_MIN_X := -1.25
const TRENCH_MAX_X := 1.25

var state := State.IDLE
var _actor: Node3D
var _player_target: CharacterBody3D
var _animation_player: AnimationPlayer
var _patrol_points: Array[Vector3] = []
var _patrol_speed := 0.0
var _patrol_target_index := 1
var _alerted := false
var _last_known_player_position := Vector3.ZERO
var _current_animation := ""


## Configures a fixed two-point trench patrol or an idle guard before the AI node enters the scene tree.
func configure(patrol_points: Array[Vector3], patrol_speed: float) -> void:
	if not patrol_points.is_empty() and patrol_points.size() != 2:
		push_error("Soldier AI patrol routes require exactly two waypoints.")
		return
	if patrol_points.is_empty() and patrol_speed != 0.0:
		push_error("An idle soldier must use a patrol speed of zero.")
		return
	if patrol_points.size() == 2 and patrol_speed <= 0.0:
		push_error("A patrol route requires a positive patrol speed.")
		return

	_patrol_points = patrol_points.duplicate()
	_patrol_speed = patrol_speed
	state = State.PATROL if _patrol_points.size() == 2 else State.IDLE


## Resolves the soldier actor and validates its locomotion and one-shot firing animations.
func _ready() -> void:
	_actor = get_parent() as Node3D
	if _actor == null:
		push_error("Soldier AI requires a Node3D actor parent.")
		return
	if not _actor.has_method("is_neutralized"):
		push_error("Soldier AI actor does not expose its neutralized state.")
		return

	_animation_player = _actor.get_node_or_null("SoldierBody/AnimationPlayer") as AnimationPlayer
	if _animation_player == null:
		push_error("Soldier AI actor does not contain its soldier AnimationPlayer.")
		return

	for animation_name in ["idle", "walk", "aim_idle", "aim_run"]:
		if not _animation_player.has_animation(animation_name):
			push_error("Soldier AI requires its locomotion animation: %s." % animation_name)
			return
		_animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR

	if not _animation_player.has_animation("shoot"):
		push_error("Soldier AI requires its authored firing animation.")
		return
	if _animation_player.get_animation("shoot").loop_mode != Animation.LOOP_NONE:
		push_error("The soldier firing animation must use one-shot playback.")
		return

	if _patrol_points.size() == 2:
		_actor.rotation.y = PI
		_set_animation("walk", 0.72)
	else:
		_actor.rotation.y = PI
		_set_animation("idle", 1.0)


## Connects the soldier to the player and subscribes it to the player's weapon-fire alert event.
func set_player_target(player: CharacterBody3D) -> void:
	if player == null:
		push_error("Soldier AI requires a valid player target.")
		return
	if _player_target != null:
		push_error("Soldier AI player target can only be assigned once.")
		return
	if not player.has_signal("weapon_fire_feedback_requested"):
		push_error("Soldier AI player target does not expose weapon-fire feedback.")
		return

	_player_target = player
	_last_known_player_position = player.global_position
	_player_target.weapon_fire_feedback_requested.connect(_on_player_fire_feedback_requested)


## Updates patrol, visual detection, auditory alert, pursuit, and engagement states.
func _process(delta: float) -> void:
	_update_ai(delta)


## Advances the soldier state machine by the supplied frame duration.
func _update_ai(delta: float) -> void:
	if _actor == null or _player_target == null:
		return
	if bool(_actor.call("is_neutralized")):
		state = State.NEUTRALIZED
		return
	if float(_player_target.get("_health")) <= 0.0:
		state = State.IDLE
		_set_animation("idle", 1.0)
		return

	var can_see_player := _can_see_player()
	if can_see_player:
		_alerted = true
		_last_known_player_position = _player_target.global_position

	if not _alerted:
		if _patrol_points.size() == 2:
			state = State.PATROL
			_advance_patrol(delta)
		else:
			state = State.IDLE
			_set_animation("idle", 1.0)
		return

	var pursuit_target := _get_trench_target_position(_last_known_player_position)
	var target_distance := _horizontal_distance(_actor.position, pursuit_target)
	if target_distance <= ENGAGE_DISTANCE:
		state = State.ENGAGE
		var player_direction := _last_known_player_position - _actor.position
		_face_direction(player_direction)
		_set_animation("aim_idle", 1.0)
	else:
		state = State.PURSUIT
		_pursue_last_known_position(pursuit_target, delta)


## Advances the soldier between its two authored trench patrol endpoints.
func _advance_patrol(delta: float) -> void:
	var destination := _patrol_points[_patrol_target_index]
	var direction := destination - _actor.position
	direction.y = 0.0
	if direction.length() <= PATROL_ARRIVAL_DISTANCE:
		_patrol_target_index = 1 - _patrol_target_index
		destination = _patrol_points[_patrol_target_index]
		direction = destination - _actor.position
		direction.y = 0.0

	if direction.length_squared() > 0.000001:
		_actor.position += direction.normalized() * minf(_patrol_speed * delta, direction.length())
		_face_direction(direction)
	_set_animation("walk", 0.72)


## Moves the alerted soldier toward the player's last known trench position without crossing the trench walls.
func _pursue_last_known_position(destination: Vector3, delta: float) -> void:
	var direction := destination - _actor.position
	direction.y = 0.0
	var distance := direction.length()
	if distance <= ENGAGE_DISTANCE:
		return

	var travel_distance := minf(PURSUIT_SPEED * delta, distance - ENGAGE_DISTANCE)
	_actor.position += direction.normalized() * travel_distance
	_actor.position.x = clampf(_actor.position.x, TRENCH_MIN_X, TRENCH_MAX_X)
	_face_direction(direction)
	_set_animation("aim_run", 0.9)


## Restricts a world-space player position to the fixed-width trench movement lane.
func _get_trench_target_position(world_position: Vector3) -> Vector3:
	return Vector3(
		clampf(world_position.x, TRENCH_MIN_X, TRENCH_MAX_X),
		_actor.position.y,
		world_position.z
	)


## Returns whether the player is within the soldier's forward view and unobstructed by battlefield geometry.
func _can_see_player() -> bool:
	var eye_position := _actor.global_position + Vector3.UP * 1.45
	var player_position := _player_target.global_position + Vector3.UP * 1.0
	var direction := player_position - eye_position
	var distance := direction.length()
	if distance > VISION_RANGE or distance <= 0.001:
		return false

	var forward := -_actor.global_transform.basis.z.normalized()
	if forward.dot(direction / distance) < cos(VISION_HALF_ANGLE):
		return false

	var query := PhysicsRayQueryParameters3D.create(eye_position, player_position)
	query.collide_with_areas = false
	var hit := _actor.get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.get("collider") == _player_target


## Stores the player's current position when a weapon report reaches the soldier within hearing range.
func _on_player_fire_feedback_requested(_weapon_index: int) -> void:
	if _actor.global_position.distance_to(_player_target.global_position) > GUNFIRE_HEARING_RANGE:
		return
	_alerted = true
	_last_known_player_position = _player_target.global_position


## Rotates the soldier actor so its body faces the supplied world-space direction.
func _face_direction(direction: Vector3) -> void:
	var horizontal_direction := Vector2(direction.x, direction.z)
	if horizontal_direction.length_squared() <= 0.000001:
		return
	_actor.rotation.y = atan2(-horizontal_direction.x, -horizontal_direction.y)


## Changes the soldier animation only when its requested state differs from the active clip.
func _set_animation(animation_name: String, speed_scale: float) -> void:
	if _current_animation != animation_name:
		_animation_player.play(animation_name)
		_current_animation = animation_name
	_animation_player.speed_scale = speed_scale


## Returns the horizontal XZ distance between two positions.
func _horizontal_distance(first: Vector3, second: Vector3) -> float:
	return Vector2(second.x - first.x, second.z - first.z).length()
