extends PartLook
## A big wooden cable spool. Two round ends, a core, and some cable left on it.

const CABLE := Color("2b2b2e")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.y / 2.0
	for side: float in [-1.0, 1.0]:
		var end := Vector3(0, side * (size.x / 2.0 - 0.03), 0)
		root.add_child(Meshes.cylinder(radius, 0.06, color, end, -1.0, finish))
		root.add_child(Meshes.cylinder(radius * 0.22, 0.07, color.darkened(0.45), end, -1.0, finish))
		for i in 3:
			var board := Vector3(radius * 1.75, 0.02, 0.012)
			var at := end + Vector3(0, side * 0.025, (i - 1) * radius * 0.5)
			root.add_child(Meshes.box(board * Vector3(1.0 if i == 1 else 0.85, 1, 1), color.darkened(0.5), at, finish, 0.002))
		for i in 6:
			var bolt := Vector3(radius * 0.4, side * 0.035, 0).rotated(Vector3.UP, TAU * i / 6.0)
			root.add_child(Meshes.ball(0.018, Color("5c5a58"), end + bolt, "metal"))
	root.add_child(Meshes.cylinder(radius * 0.45, size.x - 0.1, color.darkened(0.2), Vector3.ZERO, -1.0, finish))
	for i in 4:
		root.add_child(Meshes.ring(radius * 0.6, 0.07, CABLE, Vector3(0, (i - 1.5) * 0.055, 0), "rubber"))
	return as_wheel(root)
