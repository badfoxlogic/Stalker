extends SceneTree

## Loads the imported player model and reports transform handedness, mesh winding, normals, and skin bind data.
func _initialize() -> void:
	call_deferred("_inspect")


## Compares Godot's built-in BoxMesh winding with its generated vertex normals.
func _inspect_reference_box() -> void:
	var box := BoxMesh.new()
	var arrays: Array = box.surface_get_arrays(0)
	var vertices := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
	var normals := arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array
	var indices := arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
	var positive := 0
	var negative := 0
	var count := indices.size() / 3 if indices.size() > 0 else vertices.size() / 3
	for triangle_index in range(count):
		var ia := indices[triangle_index * 3] if indices.size() > 0 else triangle_index * 3
		var ib := indices[triangle_index * 3 + 1] if indices.size() > 0 else triangle_index * 3 + 1
		var ic := indices[triangle_index * 3 + 2] if indices.size() > 0 else triangle_index * 3 + 2
		var geometric_normal := (vertices[ib] - vertices[ia]).cross(vertices[ic] - vertices[ia]).normalized()
		var vertex_normal := (normals[ia] + normals[ib] + normals[ic]).normalized()
		if geometric_normal.dot(vertex_normal) > 0.25:
			positive += 1
		elif geometric_normal.dot(vertex_normal) < -0.25:
			negative += 1
	print("REFERENCE_BOX triangles=%d winding_normal_match=%d winding_normal_reverse=%d" % [count, positive, negative])


## Inspects the source model independently of the player controller and scene transforms.
func _inspect() -> void:
	_inspect_reference_box()
	var packed_scene := load("res://assets/characters/soldier_bamen.glb") as PackedScene
	if packed_scene == null:
		_fail("Unable to load soldier_bamen.glb.")
		return

	var model := packed_scene.instantiate() as Node3D
	root.add_child(model)
	await process_frame
	await process_frame

	print("MODEL_ROOT name=%s position=%s rotation=%s scale=%s determinant=%.6f" % [
		model.name, model.position, model.rotation_degrees, model.scale, model.global_transform.basis.determinant()
	])
	_inspect_nodes(model)
	_inspect_skeleton(model)
	print("MODEL_INSPECTION_COMPLETE")
	quit(0)


## Reports all node and mesh transforms, surface winding, normal alignment, and culling settings.
func _inspect_nodes(node: Node) -> void:
	if node is Node3D:
		var spatial := node as Node3D
		print("NODE path=%s type=%s local_det=%.6f global_det=%.6f local_scale=%s local_rotation=%s" % [
			str(node.get_path()), node.get_class(),
			spatial.transform.basis.determinant(),
			spatial.global_transform.basis.determinant(),
			spatial.scale, spatial.rotation_degrees
		])

	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		var mesh := mesh_instance.mesh
		if mesh == null:
			_fail("MeshInstance3D has no mesh: %s" % node.get_path())
			return
		print("MESH path=%s surfaces=%d skin=%s skeleton_path=%s" % [
			str(node.get_path()), mesh.get_surface_count(), mesh_instance.skin != null, mesh_instance.skeleton
		])
		for surface_index in range(mesh.get_surface_count()):
			var arrays: Array = mesh.surface_get_arrays(surface_index)
			var vertices := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
			var normals := arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array
			var indices := arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
			var material := mesh.surface_get_material(surface_index) as BaseMaterial3D
			var primitive: int = mesh.surface_get_primitive_type(surface_index)
			var vertex_count := vertices.size()
			var triangle_count := indices.size() / 3 if indices.size() > 0 else vertex_count / 3
			var normal_alignment_positive := 0
			var normal_alignment_negative := 0
			var normal_alignment_zero := 0
			var geometric_normal_sum := Vector3.ZERO
			var vertex_normal_sum := Vector3.ZERO
			for triangle_index in range(triangle_count):
				var ia := indices[triangle_index * 3] if indices.size() > 0 else triangle_index * 3
				var ib := indices[triangle_index * 3 + 1] if indices.size() > 0 else triangle_index * 3 + 1
				var ic := indices[triangle_index * 3 + 2] if indices.size() > 0 else triangle_index * 3 + 2
				var geometric_normal := (vertices[ib] - vertices[ia]).cross(vertices[ic] - vertices[ia])
				var vertex_normal := Vector3.ZERO
				if normals.size() == vertex_count:
					vertex_normal = (normals[ia] + normals[ib] + normals[ic]).normalized()
					var alignment := geometric_normal.normalized().dot(vertex_normal)
					if alignment > 0.25:
						normal_alignment_positive += 1
					elif alignment < -0.25:
						normal_alignment_negative += 1
					else:
						normal_alignment_zero += 1
				geometric_normal_sum += geometric_normal
				vertex_normal_sum += vertex_normal
			print("SURFACE index=%d name=%s primitive=%d vertices=%d triangles=%d material=%s cull_mode=%s winding_normal_match=%.2f%% winding_normal_reverse=%.2f%% degenerate=%d" % [
				surface_index,
				mesh.surface_get_name(surface_index),
				primitive,
				vertex_count,
				triangle_count,
				material.resource_name if material != null else "null",
				material.cull_mode if material != null else -1,
				float(normal_alignment_positive) / maxf(float(triangle_count), 1.0) * 100.0,
				float(normal_alignment_negative) / maxf(float(triangle_count), 1.0) * 100.0,
				normal_alignment_zero
			])
			if vertices.size() > 0:
				var bounds := mesh.get_aabb()
				print("SURFACE_BOUNDS min=%s max=%s" % [bounds.position, bounds.end])
			if normals.size() > 0:
				print("SURFACE_NORMALS first=%s average=%s" % [normals[0], vertex_normal_sum.normalized()])
			if material != null:
				print("SURFACE_MATERIAL name=%s cull_mode=%d albedo=%s" % [material.resource_name, material.cull_mode, material.albedo_color])

	for child in node.get_children():
		_inspect_nodes(child)


## Reports every bone rest/global determinant and each bind-pose determinant in the imported Skin.
func _inspect_skeleton(model: Node3D) -> void:
	var skeletons: Array[Skeleton3D] = []
	_collect_skeletons(model, skeletons)
	for skeleton in skeletons:
		print("SKELETON path=%s bones=%d" % [skeleton.get_path(), skeleton.get_bone_count()])
		var negative_rest := 0
		var singular_rest := 0
		for bone_index in range(skeleton.get_bone_count()):
			var rest := skeleton.get_bone_rest(bone_index)
			var global_rest := skeleton.get_bone_global_rest(bone_index)
			var rest_det := rest.basis.determinant()
			var global_det := global_rest.basis.determinant()
			if rest_det < 0.0 or global_det < 0.0:
				negative_rest += 1
			if absf(rest_det) < 0.000001 or absf(global_det) < 0.000001:
				singular_rest += 1
			print("BONE index=%d name=%s parent=%d rest_det=%.6f global_rest_det=%.6f rest_scale=%s global_rest_scale=%s" % [
				bone_index, skeleton.get_bone_name(bone_index), skeleton.get_bone_parent(bone_index),
				rest_det, global_det, rest.basis.get_scale(), global_rest.basis.get_scale()
			])
		print("SKELETON_SUMMARY negative_rest=%d singular_rest=%d" % [negative_rest, singular_rest])

	var mesh_instances: Array[MeshInstance3D] = []
	_collect_meshes(model, mesh_instances)
	for mesh_instance in mesh_instances:
		if mesh_instance.skin == null:
			continue
		var skin := mesh_instance.skin
		print("SKIN mesh=%s binds=%d" % [mesh_instance.get_path(), skin.get_bind_count()])
		var negative_bind := 0
		var singular_bind := 0
		for bind_index in range(skin.get_bind_count()):
			var pose := skin.get_bind_pose(bind_index)
			var determinant := pose.basis.determinant()
			if determinant < 0.0:
				negative_bind += 1
			if absf(determinant) < 0.000001:
				singular_bind += 1
			print("SKIN_BIND index=%d name=%s bone=%d determinant=%.6f scale=%s" % [
				bind_index, skin.get_bind_name(bind_index), skin.get_bind_bone(bind_index), determinant, pose.basis.get_scale()
			])
		print("SKIN_SUMMARY negative_bind=%d singular_bind=%d" % [negative_bind, singular_bind])


## Collects every Skeleton3D in a model hierarchy.
func _collect_skeletons(node: Node, output: Array[Skeleton3D]) -> void:
	if node is Skeleton3D:
		output.append(node as Skeleton3D)
	for child in node.get_children():
		_collect_skeletons(child, output)


## Collects every MeshInstance3D in a model hierarchy.
func _collect_meshes(node: Node, output: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		output.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_meshes(child, output)


## Reports a model import or inspection failure.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)
