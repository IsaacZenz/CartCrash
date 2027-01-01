extends Object
## A hard black briefcase, held by its handle.

const LEATHER := Color("1d1d20")
const BRASS := Color("d9a520")


static func build() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(Vector3(0.025, 0.025, 0.14), LEATHER, Vector3.ZERO, "rubber", 0.008))
	for z: float in [-0.06, 0.06]:
		root.add_child(Meshes.box(Vector3(0.02, 0.05, 0.02), BRASS, Vector3(0, 0.02, z), "gold", 0.004))
	root.add_child(Meshes.box(Vector3(0.1, 0.3, 0.42), LEATHER, Vector3(0, 0.19, 0), "fabric", 0.02))
	root.add_child(Meshes.box(Vector3(0.106, 0.012, 0.426), BRASS.darkened(0.3), Vector3(0, 0.19, 0), "gold", 0.004))
	for z: float in [-0.13, 0.13]:
		root.add_child(Meshes.box(Vector3(0.108, 0.035, 0.05), BRASS, Vector3(0, 0.06, z), "gold", 0.005))
	return root
