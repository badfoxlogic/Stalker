extends SceneTree

## Instantiates the Pripyat city scene and validates its skyline, forest, Ferris wheel, and first-person player.
func _initialize() -> void:
	call_deferred("_verify")


## Verifies the main city composition, batched forest geometry, player controller, and scene environment.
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
	var forest := city.get_tree().get_nodes_in_group("pripyat_forest")
	if buildings.size() < 12:
		_fail("The Pripyat city scene does not contain the expected residential and civic buildings.")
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

	if not environment.environment.fog_enabled:
		_fail("The city atmosphere does not enable distance fog.")
		return

	print("Pripyat city runtime verification passed.")
	print("Architecture: %d civic, residential, and foreground building shells." % buildings.size())
	print("Forest: %d batched trunks and %d branch segments." % [
		trunks.multimesh.instance_count,
		branches.multimesh.instance_count
	])
	print("Landmark: Ferris wheel with %d frame and cabin components." % ferris_wheel.get_child_count())
	print("Player: rooftop camera position %s, forward %s." % [camera.global_position, -camera.global_transform.basis.z.normalized()])
	print("Atmosphere: overcast sky and distance fog enabled.")
	quit()


## Reports one failed city-scene assertion and exits with a nonzero result.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)
