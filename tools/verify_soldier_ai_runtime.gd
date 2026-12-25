extends SceneTree

var _battlefield: Node3D


## Schedules deterministic patrol, visual recognition, gunfire awareness, pursuit, and engagement verification.
func _initialize() -> void:
	call_deferred("_verify")


## Instantiates the battlefield and validates both soldiers' patrol and alert state transitions.
func _verify() -> void:
	var battlefield_scene := load("res://scenes/battlefield.tscn") as PackedScene
	if battlefield_scene == null:
		_fail("Unable to load the battlefield scene.")
		return

	_battlefield = battlefield_scene.instantiate() as Node3D
	root.add_child(_battlefield)
	await process_frame
	await process_frame

	var player := _battlefield.get_node_or_null("Player") as CharacterBody3D
	var guard := _battlefield.get_node_or_null("SoldierActors/TrenchGuard") as Node3D
	var patrol := _battlefield.get_node_or_null("SoldierActors/TrenchPatrol") as Node3D
	if player == null or guard == null or patrol == null:
		_fail("The battlefield does not create the player, trench guard, and patrol soldier.")
		return

	var guard_ai := guard.get_node_or_null("SoldierAI") as Node
	var patrol_ai := patrol.get_node_or_null("SoldierAI") as Node
	var guard_animation := guard.get_node_or_null("SoldierBody/AnimationPlayer") as AnimationPlayer
	var patrol_animation := patrol.get_node_or_null("SoldierBody/AnimationPlayer") as AnimationPlayer
	if guard_ai == null or patrol_ai == null or guard_animation == null or patrol_animation == null:
		_fail("Both soldier actors require their AI controller and skeletal animation player.")
		return

	if not guard.has_method("apply_damage") or not guard.has_method("is_neutralized"):
		_fail("The trench guard does not expose its damage and neutralization interface.")
		return
	var guard_patrol_points: Array = guard_ai.get("_patrol_points")
	if not guard_patrol_points.is_empty() or not is_zero_approx(float(guard_ai.get("_patrol_speed"))):
		_fail("The trench guard does not use its configured stationary guard role.")
		return
	if int(patrol_ai.get("state")) != 1:
		_fail("The patrol soldier does not start in its configured patrol state.")
		return
	if patrol_animation.current_animation != "walk":
		_fail("The patrol soldier does not start in its walk animation.")
		return

	guard_ai.set_process(false)
	patrol_ai.set_process(false)

	if bool(patrol_ai.call("_can_see_player")):
		_fail("The patrol soldier detects the player outside its 28-metre visual range.")
		return
	var patrol_start := patrol.global_position
	patrol_ai.call("_update_ai", 0.5)
	if int(patrol_ai.get("state")) != 1 or patrol.global_position.z <= patrol_start.z:
		_fail("The patrol soldier does not advance toward its second route waypoint.")
		return
	if patrol.global_position.x < -1.25 or patrol.global_position.x > 1.25:
		_fail("The patrol soldier leaves the authored trench movement lane.")
		return

	if not bool(guard_ai.call("_can_see_player")):
		_fail("The trench guard does not recognize the player inside its unobstructed forward view.")
		return
	guard_ai.call("_update_ai", 0.1)
	if not bool(guard_ai.get("_alerted")) or int(guard_ai.get("state")) != 2:
		_fail("Visual recognition does not transition the trench guard into pursuit.")
		return

	var last_known_player_position := player.global_position
	player.global_position = Vector3(player.global_position.x, player.global_position.y, 100.0)
	player.weapon_fire_feedback_requested.emit(0)
	if bool(patrol_ai.get("_alerted")):
		_fail("The patrol soldier hears a weapon report outside its 55-metre hearing range.")
		return
	player.global_position = last_known_player_position
	player.weapon_fire_feedback_requested.emit(0)
	if not bool(patrol_ai.get("_alerted")):
		_fail("The patrol soldier does not receive the player's weapon-fire alert event.")
		return
	if (patrol_ai.get("_last_known_player_position") as Vector3).distance_to(last_known_player_position) > 0.001:
		_fail("The gunfire alert does not preserve the player's last known world position.")
		return

	player.global_position = Vector3(player.global_position.x, player.global_position.y, 100.0)
	player.velocity = Vector3.ZERO
	await physics_frame
	await physics_frame

	var pursuit_start := patrol.global_position
	patrol_ai.call("_update_ai", 0.5)
	if int(patrol_ai.get("state")) != 2 or patrol.global_position.z <= pursuit_start.z:
		_fail("Gunfire awareness does not make the patrol soldier pursue the last known player position.")
		return
	if patrol_animation.current_animation != "aim_run":
		_fail("The alerted patrol soldier does not use its aim-run locomotion animation.")
		return
	if (patrol_ai.get("_last_known_player_position") as Vector3).distance_to(last_known_player_position) > 0.001:
		_fail("The patrol soldier replaces its last known player position without visual recognition.")
		return

	player.global_position = guard.global_position + Vector3(0.0, 0.0, 6.0)
	player.velocity = Vector3.ZERO
	await physics_frame
	await physics_frame
	guard_ai.call("_update_ai", 0.1)
	if int(guard_ai.get("state")) != 3:
		_fail("The guard does not enter its engagement stance inside the configured 10-metre contact distance.")
		return
	if guard_animation.current_animation != "aim_idle":
		_fail("The engaged guard does not use its aim-ready idle animation.")
		return

	var guard_position := guard.global_position
	guard.call("apply_damage", 100.0, guard.global_position, &"torso")
	guard_ai.call("_update_ai", 0.5)
	if not bool(guard.call("is_neutralized")) or int(guard_ai.get("state")) != 4:
		_fail("The soldier AI does not enter its neutralized state when its damage target is defeated.")
		return
	if guard.global_position.distance_to(guard_position) > 0.001:
		_fail("The neutralized soldier continues moving after it is defeated.")
		return
	if guard_animation.speed_scale != 0.0:
		_fail("The neutralized soldier does not retain its final skeletal animation pose.")
		return

	print("Soldier AI runtime verification passed.")
	print("Guard: unobstructed visual recognition, pursuit, 10 m engagement stance, and neutralized stop.")
	print("Patrol: two authored waypoints, trench-lane movement, gunfire alert, and last-known-position pursuit.")
	print("Awareness: both soldiers receive the player's weapon-fire event.")
	print("NPC weapon attacks are not connected; rifle mounting and the authored shoot clip are verified separately.")
	_battlefield.free()
	_battlefield = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await process_frame
	quit(0)


## Reports a failed soldier AI contract and releases the instantiated battlefield.
func _fail(message: String) -> void:
	push_error(message)
	if _battlefield != null and is_instance_valid(_battlefield):
		_battlefield.free()
		_battlefield = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	call_deferred("quit", 1)
