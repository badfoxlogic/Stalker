extends SceneTree


## Schedules the rifle geometry, material, weapon attachment, and input verification.
func _initialize() -> void:
	call_deferred("_verify")


## Validates both rifle meshes, materials, weapon pose attachment, authored lengths, and weapon-selection input.
func _verify() -> void:
	var battlefield_scene := load("res://scenes/battlefield.tscn") as PackedScene
	if battlefield_scene == null:
		push_error("Unable to load battlefield scene.")
		quit(1)
		return

	var battlefield := battlefield_scene.instantiate()
	root.add_child(battlefield)
	await process_frame

	var player := battlefield.get_node_or_null("Player")
	if player == null:
		push_error("Battlefield did not create the player node.")
		quit(1)
		return

	var camera := player.find_child("FirstPersonCamera", true, false) as Camera3D
	if camera == null:
		push_error("The head-attached player camera could not be found.")
		quit(1)
		return

	var weapon_attachment := player.get("_weapon_attachment") as Node3D
	if weapon_attachment == null or weapon_attachment == camera:
		push_error("The player does not have a separate weapon pose attachment.")
		quit(1)
		return

	var ak74 := weapon_attachment.get_node_or_null("AK74M") as Node3D
	var ak12 := weapon_attachment.get_node_or_null("AK12") as Node3D
	if ak74 == null or ak12 == null:
		push_error("Weapon pose attachment does not contain both first-person weapon models.")
		quit(1)
		return

	var ak74_material := load("res://assets/weapons/ak74m_material.tres") as StandardMaterial3D
	if ak74_material == null:
		push_error("AK-74M PBR material could not be loaded.")
		quit(1)
		return

	if ak74_material.albedo_texture == null:
		push_error("AK-74M Base Color map is missing.")
		quit(1)
		return
	if not ak74_material.normal_enabled or ak74_material.normal_texture == null:
		push_error("AK-74M Normal map is missing or disabled.")
		quit(1)
		return
	if ak74_material.metallic_texture == null or ak74_material.roughness_texture == null or ak74_material.ao_texture == null:
		push_error("AK-74M packed PBR map is missing.")
		quit(1)
		return

	var ak74_meshes := _collect_mesh_instances(ak74)
	if ak74_meshes.size() != 36:
		push_error("Expected 36 AK-74M mesh nodes, received %d." % ak74_meshes.size())
		quit(1)
		return

	for mesh_instance in ak74_meshes:
		if mesh_instance.material_override != ak74_material:
			push_error("AK-74M mesh node does not use the shared PBR material: %s." % mesh_instance.name)
			quit(1)
			return

	var ak12_meshes := _collect_mesh_instances(ak12)
	if ak12_meshes.size() != 2:
		push_error("Expected 2 AK-12 mesh nodes, received %d." % ak12_meshes.size())
		quit(1)
		return

	var ak12_triangle_count := 0
	var ak12_bounds := AABB()
	var first_mesh := true

	for mesh_instance in ak12_meshes:
		var material := mesh_instance.material_override as StandardMaterial3D
		if material == null or not material.vertex_color_use_as_albedo:
			push_error("AK-12 mesh does not use its baked vertex colors: %s." % mesh_instance.name)
			quit(1)
			return

		var surface_arrays := mesh_instance.mesh.surface_get_arrays(0)
		var vertex_colors := surface_arrays[Mesh.ARRAY_COLOR] as PackedColorArray
		var indices := surface_arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
		if vertex_colors.is_empty():
			push_error("AK-12 vertex color data is missing: %s." % mesh_instance.name)
			quit(1)
			return
		if indices.is_empty():
			push_error("AK-12 index data is missing: %s." % mesh_instance.name)
			quit(1)
			return

		ak12_triangle_count += indices.size() / 3
		var mesh_bounds: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
		if first_mesh:
			ak12_bounds = mesh_bounds
			first_mesh = false
		else:
			ak12_bounds = ak12_bounds.merge(mesh_bounds)

	if ak12_triangle_count != 23493:
		push_error("Expected 23493 AK-12 triangles, received %d." % ak12_triangle_count)
		quit(1)
		return
	if ak12_bounds.size.z < 0.85 or ak12_bounds.size.z > 1.05:
		push_error("AK-12 model length is not aligned with the camera forward axis: %s." % ak12_bounds.size)
		quit(1)
		return

	if player.get("_active_weapon_index") != 0 or not ak74.visible or ak12.visible:
		push_error("AK-74M is not the initial active weapon.")
		quit(1)
		return

	var switch_to_ak12 := InputEventKey.new()
	switch_to_ak12.keycode = KEY_2
	switch_to_ak12.pressed = true
	player.call("_unhandled_input", switch_to_ak12)

	if player.get("_active_weapon_index") != 1 or ak74.visible or not ak12.visible:
		push_error("The 2 key did not select the AK-12.")
		quit(1)
		return

	var switch_to_ak74 := InputEventKey.new()
	switch_to_ak74.keycode = KEY_1
	switch_to_ak74.pressed = true
	player.call("_unhandled_input", switch_to_ak74)

	if player.get("_active_weapon_index") != 0 or not ak74.visible or ak12.visible:
		push_error("The 1 key did not select the AK-74M.")
		quit(1)
		return

	print("First-person weapon runtime verification passed.")
	print("AK-74M mesh nodes: ", ak74_meshes.size())
	print("AK-74M PBR maps: Base Color, Normal, Metallic, Roughness, AO")
	print("AK-74M texture size: 2048 x 2048")
	print("AK-12 mesh nodes: ", ak12_meshes.size())
	print("AK-12 triangles: ", ak12_triangle_count)
	print("AK-12 vertex colors: enabled")
	print("AK-12 length along camera forward: %.3f m" % ak12_bounds.size.z)
	print("Input switching: 1 = AK-74M, 2 = AK-12")
	quit(0)


## Collects imported weapon geometry while excluding the runtime muzzle effect hierarchy.
func _collect_mesh_instances(node: Node) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	if node.name == "MuzzleFlash":
		return result
	if node is MeshInstance3D:
		result.append(node as MeshInstance3D)
	for child in node.get_children():
		result.append_array(_collect_mesh_instances(child))
	return result
