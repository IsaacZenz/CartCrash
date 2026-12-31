extends PartLook
## A heavy steel safe with a dial and a handle.

const BRASS := Color("cfa648")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var front := -size.z / 2.0
	root.add_child(Meshes.box(size - Vector3(0, 0.05, 0.04), color, Vector3(0, 0.025, 0.02), finish, 0.03))
	root.add_child(Meshes.box(Vector3(size.x * 0.8, size.y * 0.76, 0.05), color.lightened(0.1),
		Vector3(0, 0.025, front + 0.015), finish, 0.015))
	root.add_child(Meshes.box(Vector3(size.x * 0.7, size.y * 0.66, 0.05), color,
		Vector3(0, 0.025, front + 0.01), finish, 0.01))
	var dial := Vector3(-0.08, 0.1, front - 0.03)
	root.add_child(lay_down(Meshes.cylinder(0.075, 0.03, BRASS, dial, -1.0, "gold")))
	root.add_child(lay_down(Meshes.cylinder(0.04, 0.06, Color("1e1f20"), dial, -1.0, "plain")))
	var hub := Vector3(0.12, -0.08, front - 0.04)
	for i in 3:
		var way := Vector3.UP.rotated(Vector3.BACK, TAU * i / 3.0)
		root.add_child(bar(hub, hub + way * 0.1, 0.013, BRASS, "gold"))
		root.add_child(Meshes.ball(0.022, BRASS, hub + way * 0.1, "gold"))
	for y: float in [-0.2, 0.25]:
		root.add_child(Meshes.cylinder(0.025, 0.12, BRASS, Vector3(size.x * 0.43, y, front), -1.0, "gold"))
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var foot := Vector3(x * size.x * 0.38, -size.y / 2.0 + 0.025, z * size.z * 0.36)
			root.add_child(Meshes.cylinder(0.045, 0.05, color.darkened(0.5), foot, -1.0, finish))
	return root
