extends PartLook
## A heavy iron weight with a handle on top.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var body := size.y * 0.78
	var base := -size.y / 2.0 + body / 2.0
	root.add_child(Meshes.box(Vector3(size.x, body, size.z), color, Vector3(0, base, 0), finish, 0.05))
	root.add_child(Meshes.box(
		Vector3(size.x * 0.9, body * 0.12, size.z * 1.02), color.lightened(0.12), Vector3(0, base, 0), finish))
	var top := size.y / 2.0
	for x in [-0.2, 0.2]:
		var post := Vector3(x * size.x, top - size.y * 0.12, 0)
		root.add_child(Meshes.cylinder(0.025, size.y * 0.24, color, post, -1.0, finish))
	root.add_child(Meshes.box(
		Vector3(size.x * 0.5, 0.05, 0.05), color, Vector3(0, top - 0.025, 0), finish, 0.02))
	return root
