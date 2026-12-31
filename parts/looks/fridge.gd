extends PartLook
## An old fridge with a freezer door on top and two handles.

const DARK := Color("3a3a3c")
const HANDLE := Color("b9bcc0")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(size - Vector3(0, 0, 0.06), color, Vector3(0, 0, 0.03), finish, 0.03))
	for door in [[0.68, -0.15], [0.29, 0.345]]:
		var panel := Vector3(size.x, size.y * door[0], 0.05)
		var y: float = size.y * door[1]
		root.add_child(Meshes.box(panel, color, Vector3(0, y, -size.z / 2.0 + 0.02), finish, 0.02))
		var grip := Vector3(0.03, panel.y * 0.4, 0.04)
		root.add_child(Meshes.box(grip, HANDLE, Vector3(size.x * 0.38, y, -size.z / 2.0 - 0.02), "metal"))
	root.add_child(Meshes.box(Vector3(size.x * 0.9, 0.06, 0.03), DARK, Vector3(0, -size.y * 0.47, -size.z / 2.0 + 0.03)))
	return root
