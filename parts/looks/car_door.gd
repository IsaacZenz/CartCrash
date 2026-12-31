extends PartLook
## The door of a small car, with its window, handle and mirror.

const CHROME := Color("c6cacd")
const GLASS := Color("9fc0c8")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var low := size.y * 0.6
	var y := -size.y / 2.0 + low / 2.0
	root.add_child(Meshes.box(Vector3(size.x, low, size.z), color, Vector3(0, y, 0), finish, 0.04))
	root.add_child(Meshes.box(Vector3(size.x * 0.96, 0.03, size.z * 1.1), color.darkened(0.35),
		Vector3(0, y, 0), finish, 0.01))
	root.add_child(Meshes.box(Vector3(0.16, 0.035, 0.03), CHROME,
		Vector3(size.x * 0.34, y + 0.11, -size.z / 2.0 - 0.01), "metal"))
	var sill := y + low / 2.0
	var top := size.y / 2.0 - 0.025
	var front := -size.x * 0.46
	root.add_child(bar(Vector3(front, sill, 0), Vector3(-size.x * 0.24, top, 0), 0.025, color.darkened(0.2), finish))
	root.add_child(bar(Vector3(-size.x * 0.24, top, 0), Vector3(size.x * 0.46, top, 0), 0.025,
		color.darkened(0.2), finish))
	root.add_child(bar(Vector3(size.x * 0.46, sill, 0), Vector3(size.x * 0.46, top, 0), 0.025,
		color.darkened(0.2), finish))
	var glass := Vector3(size.x * 0.68, top - sill, 0.015)
	root.add_child(Meshes.box(glass, GLASS, Vector3(size.x * 0.11, (top + sill) / 2.0, 0), "ceramic", 0.004))
	root.add_child(Meshes.box(Vector3(0.12, 0.09, 0.1), color, Vector3(front + 0.05, sill + 0.05,
		-size.z / 2.0 - 0.05), finish, 0.03))
	return root
