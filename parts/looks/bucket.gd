extends PartLook
## An upturned bucket to sit on.


static func build(size: Vector3, color: Color) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(size.x * 0.38, size.y, color, Vector3.ZERO, size.x * 0.5))
	root.add_child(Meshes.cylinder(size.x * 0.53, 0.05, color.darkened(0.3), Vector3(0, size.y / 2.0, 0)))
	return root
