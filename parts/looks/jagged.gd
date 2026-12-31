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
	plate.mesh = _cut_out(size)
	plate.material_override = Finishes.make(finish, color)
	root.add_child(plate)
	for x in [-0.36, 0.0, 0.36]:
		var at := Vector3(x * size.x, -0.42 * size.y, 0)
		root.add_child(lay_down(Meshes.cylinder(0.018, size.z * 1.5, color.darkened(0.4), at, -1.0, finish)))
	return root


static func _cut_out(size: Vector3) -> ArrayMesh:
	var flat := PackedVector2Array()
	for point in EDGE:
		flat.append(point * Vector2(size.x, size.y))
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	var front := size.z / 2.0
	var inside := Geometry2D.triangulate_polygon(flat)
	for i in range(0, inside.size(), 3):
		_add_triangle(tool, [flat[inside[i]], flat[inside[i + 1]], flat[inside[i + 2]]], front, true)
		_add_triangle(tool, [flat[inside[i]], flat[inside[i + 1]], flat[inside[i + 2]]], -front, false)
	for i in flat.size():
		var a := flat[i]
		var b := flat[(i + 1) % flat.size()]
		for corner: Vector3 in [
			Vector3(a.x, a.y, front), Vector3(a.x, a.y, -front), Vector3(b.x, b.y, -front),
			Vector3(a.x, a.y, front), Vector3(b.x, b.y, -front), Vector3(b.x, b.y, front)]:
			tool.add_vertex(corner)
	tool.generate_normals()
	return tool.commit()


## Triangles are only visible from the side where their corners run clockwise.
static func _add_triangle(tool: SurfaceTool, corners: Array, z: float, faces_front: bool) -> void:
	var is_clockwise: bool = (corners[1] - corners[0]).cross(corners[2] - corners[0]) < 0.0
	if is_clockwise != faces_front:
		corners.reverse()
	for corner: Vector2 in corners:
		tool.add_vertex(Vector3(corner.x, corner.y, z))
