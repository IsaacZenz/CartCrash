extends Object
## A toy-like ray gun with rings around the barrel. The barrel points up, like any business end.

const SHELL := Color("e8e2d0")
const TEAL := Color("1f8f8a")
const GLOW := Color("ff4fd8")


static func build() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(Vector3(0.035, 0.05, 0.13), TEAL, Vector3(0, 0, 0.03), "paint", 0.012))
	root.add_child(Meshes.cylinder(0.045, 0.2, SHELL, Vector3(0, 0.09, -0.05), 0.035, "ceramic"))
	root.add_child(Meshes.ball(0.047, SHELL, Vector3(0, -0.01, -0.05), "ceramic"))
	root.add_child(Meshes.cylinder(0.016, 0.22, TEAL, Vector3(0, 0.28, -0.05), -1.0, "metal"))
	for i in 3:
		root.add_child(Meshes.ring(0.045 - 0.008 * i, 0.014, TEAL, Vector3(0, 0.23 + 0.05 * i, -0.05), "paint"))
	root.add_child(Meshes.ball(0.026, GLOW, Vector3(0, 0.4, -0.05), "ceramic"))
	return root
