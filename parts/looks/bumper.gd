extends PartLook
## A chrome car bumper with rubber stops and two brackets behind it.

const RUBBER := Color("232220")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var bar := Vector3(size.x, size.y, size.z * 0.55)
	root.add_child(Meshes.box(bar, color, Vector3(0, 0, -size.z * 0.22), finish, 0.05))
	root.add_child(Meshes.box(
		Vector3(size.x * 0.96, size.y * 0.22, 0.03), RUBBER, Vector3(0, 0, -size.z * 0.5), "rubber"))
	for x in [-0.3, 0.3]:
		var bracket := Vector3(0.09, size.y * 0.5, size.z * 0.5)
		root.add_child(Meshes.box(bracket, color.darkened(0.5), Vector3(x * size.x, 0, size.z * 0.25), "metal"))
		root.add_child(Meshes.box(
			Vector3(0.07, size.y * 1.15, size.z * 0.62), RUBBER, Vector3(x * size.x, 0, -size.z * 0.22), "rubber"))
	return root
