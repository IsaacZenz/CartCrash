extends PartLook
## A barrel with two bands.


static func build(size: Vector3, color: Color) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(size.x / 2.0, size.y, color))
	for y in [-0.22, 0.22]:
		root.add_child(Meshes.cylinder(size.x / 2.0 + 0.02, 0.06, color.darkened(0.4), Vector3(0, y, 0)))
	return root
