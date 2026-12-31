extends PartLook
## A frozen swordfish, sword first.

const BELLY := Color("cdd6da")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var nose := -size.z * 0.08
	var tail := size.z / 2.0 - 0.12
	root.add_child(blob(Vector3(size.x * 0.85, size.y * 0.75, size.z * 0.55), color, Vector3(0, 0, size.z * 0.17), finish))
	root.add_child(blob(Vector3(size.x * 0.7, size.y * 0.5, size.z * 0.5), BELLY,
		Vector3(0, -0.06, size.z * 0.16), finish))
	root.add_child(bar(Vector3(0, 0.02, nose + 0.05), Vector3(0, 0.02, -size.z / 2.0), 0.05,
		color.darkened(0.3), finish, 0.004))
	root.add_child(bar(Vector3(0, 0, size.z * 0.36), Vector3(0, 0, tail), 0.06, color, finish, 0.03))
	for side: float in [-1.0, 1.0]:
		root.add_child(bar(Vector3(0, 0, tail), Vector3(0, side * size.y * 0.55, size.z / 2.0), 0.035,
			color.darkened(0.2), finish, 0.005))
		root.add_child(bar(Vector3(side * 0.1, -0.05, 0.1), Vector3(side * 0.26, -0.14, 0.3), 0.03,
			color.darkened(0.2), finish, 0.004))
		root.add_child(Meshes.ball(0.035, Color.WHITE, Vector3(side * 0.085, 0.04, nose + 0.06)))
		root.add_child(Meshes.ball(0.018, Color.BLACK, Vector3(side * 0.113, 0.045, nose + 0.05)))
	root.add_child(bar(Vector3(0, 0.1, 0.12), Vector3(0, size.y * 0.65, 0.24), 0.08, color.darkened(0.2), finish, 0.006))
	return root
