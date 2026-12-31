extends PartLook
## A length of pipe with a collar at each end.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(lay_down(Meshes.cylinder(size.x * 0.4, size.z, color, Vector3.ZERO, -1.0, finish)))
	for end in [-1.0, 1.0]:
		var at := Vector3(0, 0, end * (size.z / 2.0 - 0.04))
		root.add_child(lay_down(Meshes.cylinder(size.x * 0.5, 0.08, color.darkened(0.3), at, -1.0, finish)))
	return root
