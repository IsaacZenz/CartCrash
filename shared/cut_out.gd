class_name CutOut
## Cuts any flat shape out of a plate. `flat` has the points around its edge.


static func make(flat: PackedVector2Array, thick: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	var front := thick / 2.0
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
