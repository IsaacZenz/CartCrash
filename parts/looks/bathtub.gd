extends PartLook
## A piece of a cast iron bathtub, with a rolled rim along both sides and a tap.

const BRASS := Color("c49b45")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(Vector3(size.x * 0.94, size.y * 0.5, size.z), color, Vector3(0, size.y * 0.24, 0),
		finish, 0.03))
	var belly := Vector3(size.x * 0.76, size.y * 0.55, size.z)
	root.add_child(Meshes.box(belly, color.darkened(0.1), Vector3(0, -size.y * 0.2, 0), finish, 0.05))
	root.add_child(Meshes.cylinder(0.05, 0.01, BRASS, Vector3(0.3, size.y * 0.5, 0), -1.0, "gold"))
	for side: float in [-1.0, 1.0]:
		var rim := Vector3(side * (size.x / 2.0 - 0.05), size.y * 0.38, 0)
		root.add_child(lay_down(Meshes.cylinder(0.06, size.z, color.lightened(0.3), rim, -1.0, finish)))
		var tap := Vector3(side * (size.x / 2.0 - 0.02), size.y * 0.2, 0.2)
		root.add_child(Meshes.ball(0.045, BRASS, tap, "gold"))
		root.add_child(bar(tap, tap + Vector3(side * 0.07, -0.09, 0), 0.02, BRASS, "gold"))
		var foot := Vector3(side * size.x * 0.34, -size.y * 0.42, -0.25)
		root.add_child(blob(Vector3(0.14, 0.1, 0.18), BRASS, foot, "gold"))
	return root
