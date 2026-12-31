extends Object
## A garden hoe with a flat blade at the end of a long handle.

const WOOD := Color("a87f52")
const IRON := Color("5f6569")


static func build() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(0.017, 1.2, WOOD, Vector3(0, 0.1, 0), -1.0, "wood"))
	root.add_child(Meshes.cylinder(0.023, 0.09, IRON, Vector3(0, 0.71, 0), -1.0, "metal"))
	root.add_child(Meshes.box(Vector3(0.2, 0.02, 0.17), IRON, Vector3(0, 0.74, -0.09), "metal", 0.005))
	return root
