extends PartLook
## An oil drum with ribs and a rim at each end.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x / 2.0
	root.add_child(Meshes.cylinder(radius, size.y - 0.03, color, Vector3.ZERO, -1.0, finish))
	for y in [-0.5, -0.17, 0.17, 0.5]:
		root.add_child(Meshes.ring(radius + 0.015, 0.035, color.darkened(0.12), Vector3(0, y * (size.y - 0.03), 0), finish))
	var plug := Vector3(radius * 0.55, size.y / 2.0 - 0.01, 0)
	root.add_child(Meshes.cylinder(0.04, 0.02, color.darkened(0.4), plug, -1.0, finish))
	return root
