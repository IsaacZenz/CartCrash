extends PartLook
## A round bank vault door in a square frame, with a wheel to open it.

const BRASS := Color("c9a24c")
const BOLTS := 10


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x * 0.43
	var front := -size.z / 2.0
	root.add_child(Meshes.box(Vector3(size.x, size.y, size.z * 0.5), color.darkened(0.3),
		Vector3(0, 0, size.z * 0.22), finish, 0.04))
	root.add_child(lay_down(Meshes.cylinder(radius, size.z * 0.6, color, Vector3(0, 0, -size.z * 0.1), -1.0, finish)))
	root.add_child(lay_down(Meshes.ring(radius * 0.96, 0.05, color.lightened(0.25), Vector3(0, 0, front + 0.03), finish)))
	for i in BOLTS:
		var at := Vector3(radius * 0.76, 0, front + 0.025).rotated(Vector3.BACK, TAU * i / BOLTS)
		root.add_child(Meshes.ball(0.035, color.darkened(0.2), at, finish))
	root.add_child(lay_down(Meshes.ring(radius * 0.45, 0.035, BRASS, Vector3(0, 0, front - 0.05), "gold")))
	root.add_child(lay_down(Meshes.cylinder(0.05, 0.12, BRASS, Vector3(0, 0, front - 0.01), -1.0, "gold")))
	for i in 5:
		var way := Vector3.UP.rotated(Vector3.BACK, TAU * i / 5.0)
		root.add_child(bar(Vector3(0, 0, front - 0.05), way * radius * 0.6 + Vector3(0, 0, front - 0.05), 0.016,
			BRASS, "gold"))
	return root
