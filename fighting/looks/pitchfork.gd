extends Object
## Three tines on a long handle, held near the middle.

const WOOD := Color("9a7148")
const IRON := Color("6d7276")


static func build() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(0.017, 1.15, WOOD, Vector3(0, 0.1, 0), -1.0, "wood"))
	root.add_child(Meshes.cylinder(0.024, 0.1, IRON, Vector3(0, 0.68, 0), 0.018, "metal"))
	root.add_child(Meshes.box(Vector3(0.24, 0.022, 0.022), IRON, Vector3(0, 0.73, 0), "metal", 0.006))
	for x: float in [-0.11, 0.0, 0.11]:
		root.add_child(Meshes.cylinder(0.011, 0.32, IRON, Vector3(x, 0.89, 0), 0.002, "metal"))
	return root
