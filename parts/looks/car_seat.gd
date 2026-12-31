extends PartLook
## A seat out of a wrecked car: padded, on rusty rails, with raised sides, a headrest and a strap.

const STRAP := Color("a3231c")
const RAIL := Color("6b5548")
## How far the back leans, in radians, and how high it goes.
const LEAN := 0.12
const BACK := 0.66


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var top := size.y / 2.0
	var edge := size.x / 2.0 - 0.05
	for x: float in [-0.2, 0.2]:
		root.add_child(Meshes.box(Vector3(0.05, 0.06, size.z), RAIL, Vector3(x, -top + 0.03, 0), "metal"))
		for z: float in [-0.2, 0.2]:
			root.add_child(Meshes.box(Vector3(0.04, 0.12, 0.06), RAIL, Vector3(x, -top + 0.1, z), "metal"))
	root.add_child(Meshes.box(Vector3(size.x - 0.1, 0.2, size.z), color, Vector3(0, top - 0.1, 0), finish, 0.05))
	for x: float in [-edge, edge]:
		root.add_child(Meshes.box(Vector3(0.1, 0.23, size.z), color.darkened(0.3), Vector3(x, top - 0.07, 0), finish, 0.045))
	root.add_child(_back(size, color, finish))
	return root


static func _back(size: Vector3, color: Color, finish: String) -> Node3D:
	var back := Node3D.new()
	back.position = Vector3(0, size.y / 2.0 - 0.06, size.z / 2.0 - 0.02)
	back.rotation.x = LEAN
	var middle := BACK / 2.0
	back.add_child(Meshes.box(Vector3(size.x - 0.14, BACK, 0.12), color, Vector3(0, middle, 0), finish, 0.05))
	for x in [-1.0, 1.0]:
		var side := Vector3(x * (size.x / 2.0 - 0.07), middle - 0.04, -0.05)
		back.add_child(Meshes.box(Vector3(0.1, BACK - 0.12, 0.2), color.darkened(0.3), side, finish, 0.045))
		back.add_child(Meshes.cylinder(0.01, 0.12, RAIL, Vector3(x * 0.07, BACK + 0.03, 0), -1.0, "metal"))
	back.add_child(Meshes.box(Vector3(0.28, 0.16, 0.1), color, Vector3(0, BACK + 0.13, 0), finish, 0.045))
	var strap := Meshes.box(Vector3(0.045, BACK * 1.02, 0.01), STRAP, Vector3(0.0, middle, -0.066), "fabric", 0.004)
	strap.rotation.z = -0.5
	strap.scale.y = 0.85
	back.add_child(strap)
	return back
