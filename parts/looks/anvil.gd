extends PartLook
## A blacksmith's anvil.

const SHINE := Color("8d9195")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var bottom := -size.y / 2.0
	root.add_child(Meshes.box(Vector3(size.x * 0.6, 0.08, size.z), color, Vector3(0, bottom + 0.04, 0), finish, 0.02))
	root.add_child(Meshes.box(Vector3(size.x * 0.42, 0.06, size.z * 0.75), color, Vector3(0, bottom + 0.1, 0),
		finish, 0.02))
	root.add_child(Meshes.box(Vector3(size.x * 0.28, size.y * 0.4, size.z * 0.5), color.darkened(0.1),
		Vector3(0, -0.02, 0), finish, 0.02))
	var top := size.y / 2.0 - 0.07
	root.add_child(Meshes.box(Vector3(size.x * 0.62, 0.14, size.z * 0.7), color, Vector3(size.x * 0.19, top, 0),
		finish, 0.015))
	root.add_child(Meshes.box(Vector3(size.x * 0.6, 0.01, size.z * 0.64), SHINE,
		Vector3(size.x * 0.19, top + 0.068, 0), finish, 0.003))
	root.add_child(bar(Vector3(-size.x * 0.1, top + 0.01, 0), Vector3(-size.x / 2.0, top + 0.05, 0), 0.075,
		color, finish, 0.01))
	return root
