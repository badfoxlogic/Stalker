extends Node3D

const MAX_HEALTH := 100.0
const HITBOX_COLLISION_LAYER := 2
const HEAD_DAMAGE_MULTIPLIER := 3.0

var _health := MAX_HEALTH
var _is_neutralized := false
var _hitboxes: Array[Area3D] = []
var _health_label: Label3D
var _health_label_timer := 0.0
var _animation_player: AnimationPlayer


## Initializes the soldier's damage state, skeletal animation reference, and physical hit zones.
func _ready() -> void:
	add_to_group("damageable_soldiers")
	_animation_player = get_node_or_null("SoldierBody/AnimationPlayer") as AnimationPlayer
	_create_hitbox("HeadHitbox", _create_sphere_shape(0.15), Vector3(0.0, 1.56, 0.0), &"head")
	_create_hitbox("TorsoHitbox", _create_capsule_shape(0.235, 0.84), Vector3(0.0, 1.02, 0.0), &"torso")
	_create_hitbox("PelvisHitbox", _create_capsule_shape(0.22, 0.56), Vector3(0.0, 0.50, 0.0), &"pelvis")
	_create_health_label()


## Creates a spherical head hitbox shape with the supplied radius.
func _create_sphere_shape(radius: float) -> SphereShape3D:
	var shape := SphereShape3D.new()
	shape.radius = radius
	return shape


## Creates a capsule hitbox shape with the supplied radius and full height.
func _create_capsule_shape(radius: float, height: float) -> CapsuleShape3D:
	var shape := CapsuleShape3D.new()
	shape.radius = radius
	shape.height = height
	return shape


## Adds a ray-queryable hit zone to the soldier with an explicit damage multiplier category.
func _create_hitbox(hitbox_name: String, shape: Shape3D, local_position: Vector3, hit_zone: StringName) -> void:
	var hitbox := Area3D.new()
	hitbox.name = hitbox_name
	hitbox.collision_layer = HITBOX_COLLISION_LAYER
	hitbox.collision_mask = 0
	hitbox.monitoring = false
	hitbox.monitorable = true
	hitbox.set_meta("hit_zone", hit_zone)

	var collision := CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	collision.shape = shape
	collision.position = local_position
	hitbox.add_child(collision)
	add_child(hitbox)
	_hitboxes.append(hitbox)


## Creates a billboard label that displays damage feedback above the soldier.
func _create_health_label() -> void:
	_health_label = Label3D.new()
	_health_label.name = "DamageFeedback"
	_health_label.position = Vector3(0.0, 2.08, 0.0)
	_health_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_health_label.font_size = 36
	_health_label.pixel_size = 0.008
	_health_label.outline_size = 8
	_health_label.modulate = Color(1.0, 0.82, 0.62, 1.0)
	_health_label.visible = false
	add_child(_health_label)


## Applies weapon damage to the selected body zone and returns the health points removed.
func apply_damage(amount: float, hit_position: Vector3, hit_zone: StringName) -> float:
	if amount <= 0.0 or _is_neutralized:
		return 0.0

	var damage_multiplier := HEAD_DAMAGE_MULTIPLIER if hit_zone == &"head" else 1.0
	var applied_damage := minf(_health, amount * damage_multiplier)
	_health = maxf(_health - applied_damage, 0.0)
	_show_damage_feedback(applied_damage, hit_position, hit_zone)

	if _health <= 0.0:
		_neutralize()

	return applied_damage


## Displays the damage amount, remaining health, and hit zone at the world-space impact point.
func _show_damage_feedback(applied_damage: float, hit_position: Vector3, hit_zone: StringName) -> void:
	if _health_label == null:
		return

	var locale := GameSettings.get_locale()
	var zone_text := "ГОЛОВА" if locale != "en" and hit_zone == &"head" else "HEAD" if hit_zone == &"head" else "КОРПУС" if locale != "en" else "BODY"
	_health_label.text = "-%d   %d / %d\n%s" % [roundi(applied_damage), roundi(_health), roundi(MAX_HEALTH), zone_text]
	_health_label.position = to_local(hit_position) + Vector3(0.0, 0.24, 0.0)
	_health_label.modulate = Color(1.0, 0.82, 0.62, 1.0)
	_health_label.visible = true
	_health_label_timer = 1.5


## Disables the soldier's hit zones and holds its current skeletal pose after health reaches zero.
func _neutralize() -> void:
	_is_neutralized = true
	for hitbox in _hitboxes:
		hitbox.collision_layer = 0
		hitbox.monitorable = false

	if _animation_player != null:
		_animation_player.speed_scale = 0.0

	if _health_label != null:
		_health_label.text = "НЕЙТРАЛИЗОВАН" if GameSettings.get_locale() != "en" else "NEUTRALIZED"
		_health_label.position = Vector3(0.0, 2.08, 0.0)
		_health_label.modulate = Color(0.88, 0.22, 0.16, 1.0)
		_health_label.visible = true
	_health_label_timer = 0.0


## Fades temporary damage feedback while retaining the neutralized state label.
func _process(delta: float) -> void:
	if _is_neutralized or _health_label_timer <= 0.0 or _health_label == null:
		return

	_health_label_timer = maxf(_health_label_timer - delta, 0.0)
	var alpha := clampf(_health_label_timer / 0.3, 0.0, 1.0)
	_health_label.modulate.a = alpha
	if _health_label_timer <= 0.0:
		_health_label.visible = false


## Returns the soldier's remaining health points.
func get_health() -> float:
	return _health


## Returns the soldier's maximum health points.
func get_max_health() -> float:
	return MAX_HEALTH


## Reports whether the soldier has reached zero health and can no longer receive damage.
func is_neutralized() -> bool:
	return _is_neutralized
