extends PartLook
## A torn piece of sheet metal with a jagged top.

## Points around the edge, as shares of the size.
const EDGE: Array[Vector2] = [
	Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.46, 0.05), Vector2(0.3, 0.5), Vector2(0.17, 0.12),
	Vector2(0.0, 0.42), Vector2(-0.14, 0.08), Vector2(-0.33, 0.33), Vector2(-0.42, -0.08),
]


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var plate := MeshInstance3D.new()
	var flat := PackedVector2Array()
	for point in EDGE:
		flat.append(point * Vector2(size.x, size.y))
	plate.mesh = CutOut.make(flat, size.z)
	plate.material_override = Finishes.make(finish, color)
	root.add_child(plate)
	for x in [-0.36, 0.0, 0.36]:
		var at := Vector3(x * size.x, -0.42 * size.y, 0)
		root.add_child(lay_down(Meshes.cylinder(0.018, size.z * 1.5, color.darkened(0.4), at, -1.0, finish)))
	return root
