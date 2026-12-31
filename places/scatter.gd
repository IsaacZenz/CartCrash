class_name Scatter
## Draws many copies of one mesh cheaply.


static func make(mesh: Mesh, places: Array) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = mesh
	many.instance_count = places.size()
	for i in places.size():
		many.set_instance_transform(i, places[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = many
	return node


## Adds a flat picture that is lit the same from both sides. Corners go around from the
## bottom left of the picture.
static func add_card(tool: SurfaceTool, corners: Array, normal: Vector3) -> void:
	var uvs := [Vector2(0, 0.98), Vector2(1, 0.98), Vector2(1, 0), Vector2(0, 0)]
	for corner in [0, 1, 2, 0, 2, 3, 0, 2, 1, 0, 3, 2]:
		tool.set_normal(normal)
		tool.set_uv(uvs[corner])
		tool.add_vertex(corners[corner])


## For leaves and grass: a picture with see-through parts.
static func cut_out(picture: String, tint := Color.WHITE) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = load("res://textures/%s.png" % picture)
	material.albedo_color = tint
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	material.alpha_scissor_threshold = 0.35
	material.roughness = 0.9
	material.metallic_specular = 0.2
	return material
