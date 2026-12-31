extends PartLook
## A mattress: a soft, fat block with piping around both edges and buttons.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(size, color, Vector3.ZERO, finish, 0.1))
	for z in [-0.4, 0.4]:
		var piping := Vector3(size.x + 0.02, size.y + 0.02, 0.025)
		root.add_child(Meshes.box(piping, color.darkened(0.35), Vector3(0, 0, z * size.z), finish))
	for x in [-0.45, 0.0, 0.45]:
		for y in [-0.2, 0.2]:
			root.add_child(Meshes.ball(0.03, color.darkened(0.4), Vector3(x, y, -size.z / 2.0), finish))
	return root
