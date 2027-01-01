extends Object
## A wooden baseball bat with a taped grip and a few nicks.

const WOOD := Color("c99a5b")
const TAPE := Color("2a2a2c")


static func build() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(0.026, 0.02, WOOD, Vector3(0, -0.1, 0), -1.0, "wood"))
	root.add_child(Meshes.cylinder(0.016, 0.24, TAPE, Vector3(0, 0.02, 0), -1.0, "fabric"))
	root.add_child(Meshes.cylinder(0.016, 0.28, WOOD, Vector3(0, 0.28, 0), 0.034, "wood"))
	root.add_child(Meshes.cylinder(0.034, 0.3, WOOD, Vector3(0, 0.57, 0), 0.037, "wood"))
	root.add_child(Meshes.ball(0.037, WOOD, Vector3(0, 0.72, 0), "wood"))
	root.add_child(Meshes.cylinder(0.0375, 0.02, Color("b8382e"), Vector3(0, 0.46, 0), -1.0, "paint"))
	return root
