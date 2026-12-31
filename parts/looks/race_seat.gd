extends PartLook
## A racing seat: one hard shell with high sides, and holes for the straps.

const SHELL := Color("1f2022")
const STRIPE := Color("eeeae0")
const BACK := 0.82


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var top := size.y / 2.0
	root.add_child(Meshes.box(Vector3(size.x * 0.7, 0.14, size.z * 0.8), Color("4a4d50"),
		Vector3(0, -top + 0.07, 0), "metal"))
	root.add_child(Meshes.box(Vector3(size.x * 0.8, 0.1, size.z), color, Vector3(0, top - 0.05, 0), finish, 0.04))
	for side: float in [-1.0, 1.0]:
		var x := side * (size.x / 2.0 - 0.03)
		root.add_child(Meshes.box(Vector3(0.06, 0.3, size.z), SHELL, Vector3(x, top - 0.02, 0), "ceramic", 0.03))
	var back := Node3D.new()
	back.position = Vector3(0, top - 0.05, size.z / 2.0 - 0.03)
	back.rotation.x = 0.1
	back.add_child(Meshes.box(Vector3(size.x * 0.9, BACK, 0.06), SHELL, Vector3(0, BACK / 2.0, 0.03), "ceramic", 0.03))
	back.add_child(Meshes.box(Vector3(size.x * 0.6, BACK * 0.9, 0.05), color, Vector3(0, BACK / 2.0, -0.01),
		finish, 0.025))
	back.add_child(Meshes.box(Vector3(0.1, BACK * 0.92, 0.02), STRIPE, Vector3(0, BACK / 2.0, -0.03), finish, 0.01))
	for side: float in [-1.0, 1.0]:
		var x := side * size.x * 0.42
		back.add_child(Meshes.box(Vector3(0.05, BACK * 0.45, 0.22), SHELL, Vector3(x, BACK * 0.4, -0.08), "ceramic", 0.024))
		back.add_child(Meshes.box(Vector3(0.05, 0.2, 0.2), SHELL, Vector3(side * 0.2, BACK - 0.06, -0.07), "ceramic", 0.024))
		back.add_child(Meshes.box(Vector3(0.08, 0.035, 0.03), Color.BLACK, Vector3(side * 0.09, BACK * 0.72, -0.035)))
	root.add_child(back)
	return root
