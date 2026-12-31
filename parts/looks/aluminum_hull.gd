extends PartLook
## A piece of a small aluminum boat: ribbed plate with a rolled edge along both sides.

const RIBS := 3


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(Vector3(size.x * 0.96, size.y * 0.35, size.z), color, Vector3(0, size.y * 0.3, 0), finish))
	var belly := Vector3(size.x * 0.62, size.y * 0.5, size.z)
	root.add_child(Meshes.box(belly, color.darkened(0.18), Vector3(0, -size.y * 0.22, 0), finish, 0.05))
	for i in RIBS:
		var z := (i - (RIBS - 1) / 2.0) * size.z / RIBS
		var rib := Vector3(size.x * 0.9, 0.03, 0.05)
		root.add_child(Meshes.box(rib, color.lightened(0.15), Vector3(0, size.y * 0.5, z), finish))
	for side in [-1.0, 1.0]:
		var x: float = side * (size.x / 2.0 - 0.045)
		var edge := Meshes.cylinder(0.05, size.z, color.darkened(0.08), Vector3(x, size.y * 0.32, 0), -1.0, finish)
		root.add_child(lay_down(edge))
		for i in 5:
			var at := Vector3(side * size.x * 0.4, size.y * 0.48, (i - 2) * size.z * 0.2)
			root.add_child(Meshes.ball(0.013, color.darkened(0.35), at, finish))
	return root
