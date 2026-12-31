extends PartLook
## A front door with panels, a frame around each, and a knob.

const BRASS := Color("b98d3c")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(Vector3(size.x, size.y, size.z * 0.55), color.darkened(0.12), Vector3.ZERO, finish))
	for x in [-0.44, 0.0, 0.44]:
		root.add_child(Meshes.box(Vector3(0.12, size.y, size.z), color, Vector3(x * size.x, 0, 0), finish))
	for y in [-0.46, 0.05, 0.46]:
		root.add_child(Meshes.box(Vector3(size.x, 0.13, size.z), color, Vector3(0, y * size.y, 0), finish))
	for z in [-1.0, 1.0]:
		root.add_child(Meshes.ball(0.035, BRASS, Vector3(size.x * 0.42, -0.02, z * (size.z / 2.0 + 0.04)), "gold"))
	return root
