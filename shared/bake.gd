class_name Bake
## Melts a model made of many small pieces into one mesh, so it can be drawn hundreds of times.
## Pieces with the same color and finish end up together.


static func mesh(model: Node3D) -> ArrayMesh:
	var tools := {}
	var paints := {}
	_collect(model, Transform3D.IDENTITY, tools, paints)
	var baked := ArrayMesh.new()
	for key: Array in tools:
		tools[key].set_material(paints[key])
		tools[key].commit(baked)
	model.free()
	return baked


static func _collect(node: Node3D, from: Transform3D, tools: Dictionary, paints: Dictionary) -> void:
	var place := from * node.transform
	var piece := node as MeshInstance3D
	if piece and piece.mesh:
		var paint: StandardMaterial3D = piece.material_override
		var key := [paint.albedo_color, paint.albedo_texture, paint.emission_enabled]
		if not tools.has(key):
			tools[key] = SurfaceTool.new()
			tools[key].begin(Mesh.PRIMITIVE_TRIANGLES)
			paints[key] = paint
		for surface in piece.mesh.get_surface_count():
			tools[key].append_from(piece.mesh, surface, place)
	for child in node.get_children():
		if child is Node3D:
			_collect(child, place, tools, paints)
