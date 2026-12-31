extends PartLook
## A flat steel channel: a plate with raised edges, bolted at both ends.

const LIP := 0.025


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var thin := size.y * 0.5
	root.add_child(Meshes.box(Vector3(size.x, thin, size.z), color, Vector3.DOWN * size.y * 0.25, finish))
	for side: float in [-1.0, 1.0]:
		var edge := Vector3(side * (size.x - LIP) / 2.0, 0, 0)
		root.add_child(Meshes.box(Vector3(LIP, size.y, size.z), color.darkened(0.25), edge, finish, 0.004))
	for i in 5:
		var rib := Vector3(0, 0, size.z * 0.16 * (i - 2))
		root.add_child(Meshes.box(Vector3(size.x - LIP * 2.0, thin, 0.03), color.darkened(0.15), rib, finish, 0.004))
	for end: float in [-1.0, 1.0]:
		for x: float in [-0.25, 0.25]:
			var at := Vector3(x * size.x, size.y * 0.1, end * (size.z / 2.0 - 0.07))
			root.add_child(Meshes.ball(0.016, color.darkened(0.5), at, finish))
	return root
