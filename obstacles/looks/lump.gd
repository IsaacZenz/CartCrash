class_name Lump
extends Node3D
## A ball that is a bit out of shape, such as a rock.


static func make(radius: float, rough: float, seed_number: int) -> ArrayMesh:
	var noise := FastNoiseLite.new()
	noise.seed = seed_number
	noise.frequency = 0.8
	var ball := SphereMesh.new()
	ball.radial_segments = 24
	ball.rings = 12
	ball.radius = 1.0
	ball.height = 2.0
	var shape := ball.get_mesh_arrays()
	var points: PackedVector3Array = shape[Mesh.ARRAY_VERTEX]
	for i in points.size():
		points[i] *= radius * (1.0 + rough * noise.get_noise_3dv(points[i]))
	shape[Mesh.ARRAY_VERTEX] = points
	var plain := ArrayMesh.new()
	plain.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, shape)
	var tool := SurfaceTool.new()
	tool.create_from(plain, 0)
	tool.generate_normals()
	return tool.commit()


func show_lump(radius: float, rough: float, seed_number: int, color: Color, finish: String) -> void:
	var lump := MeshInstance3D.new()
	lump.mesh = make(radius, rough, seed_number)
	lump.material_override = Finishes.make(finish, color)
	add_child(lump)
