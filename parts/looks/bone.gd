extends PartLook
## One huge bone with two knuckles at each end.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var end := size.z / 2.0 - 0.09
	root.add_child(bar(Vector3(0, 0, -end), Vector3.ZERO, size.x * 0.4, color, finish, size.x * 0.3))
	root.add_child(bar(Vector3.ZERO, Vector3(0, 0, end), size.x * 0.3, color, finish, size.x * 0.4))
	for z: float in [-end, end]:
		for x: float in [-1.0, 1.0]:
			root.add_child(Meshes.ball(size.x * 0.44, color.lightened(0.15), Vector3(x * size.x * 0.33, 0, z), finish))
	return root
