extends PartLook
## A saggy sack to sit in, with a dent where you go.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(blob(size * Vector3(1.05, 1.0, 1.05), color, Vector3.ZERO, finish))
	root.add_child(blob(size * Vector3(0.95, 1.2, 0.5), color.lightened(0.05),
		Vector3(0, size.y * 0.3, size.z * 0.34), finish))
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * size.x * 0.36, size.y * 0.12, 0)
		root.add_child(blob(size * Vector3(0.4, 0.85, 0.85), color.darkened(0.08), at, finish))
	root.add_child(Meshes.cylinder(0.03, 0.07, color.darkened(0.3), Vector3(0, size.y * 0.85, size.z * 0.34),
		0.05, finish))
	return root
