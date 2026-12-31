extends PartLook
## The back end of a space rocket: a striped tank, pipes, and a big bell.

const STRIPE := Color("c8322b")
const IRON := Color("4a4d52")
const PIPES := 4


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var rocket := Node3D.new()
	var radius := size.x * 0.4
	var front := -size.z / 2.0
	var tank := size.z * 0.55
	rocket.add_child(Meshes.cylinder(radius * 0.7, 0.1, color, Vector3(0, front + 0.05, 0), radius, finish))
	rocket.add_child(Meshes.cylinder(radius, tank - 0.1, color, Vector3(0, front + 0.05 + tank / 2.0, 0), -1.0, finish))
	for share in [0.3, 0.8]:
		rocket.add_child(Meshes.cylinder(radius * 1.01, 0.09, STRIPE, Vector3(0, front + tank * share, 0), -1.0, finish))
	var neck := front + tank
	rocket.add_child(Meshes.cylinder(radius * 0.6, 0.16, IRON, Vector3(0, neck + 0.08, 0), radius * 0.35, "metal"))
	var bell := size.z / 2.0 - neck - 0.14
	var bell_at := Vector3(0, size.z / 2.0 - bell / 2.0, 0)
	rocket.add_child(Meshes.cylinder(radius * 0.35, bell, IRON.lightened(0.15), bell_at, size.x / 2.0, "metal"))
	rocket.add_child(Meshes.cylinder(size.x * 0.45, 0.01, Color.BLACK, Vector3(0, size.z / 2.0, 0), -1.0, "plain"))
	for i in PIPES:
		var at := Vector3(radius * 0.75, neck + 0.12, 0).rotated(Vector3.UP, TAU * i / PIPES)
		rocket.add_child(Meshes.cylinder(0.022, 0.34, IRON.lightened(0.3), at, -1.0, "metal"))
	var holder := Node3D.new()
	holder.add_child(lay_down(rocket))
	return holder
