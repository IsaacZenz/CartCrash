extends Object
## A hard black briefcase, held by its handle.

const LEATHER := Color("1d1d20")
const BRASS := Color("d9a520")
const LINING := Color("7c2f35")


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


## Burst open and empty, lying on its back.
static func build_open() -> Node3D:
	var root := Node3D.new()
	for side: float in [-1.0, 1.0]:
		var half := Node3D.new()
		half.rotation.z = side * -0.25
		half.add_child(Meshes.box(Vector3(0.3, 0.02, 0.42), LEATHER, Vector3(side * 0.15, 0, 0), "fabric", 0.006))
		half.add_child(Meshes.box(Vector3(0.27, 0.01, 0.39), LINING, Vector3(side * 0.15, 0.012, 0), "fabric", 0.003))
		for z: float in [-0.2, 0.2]:
			half.add_child(Meshes.box(Vector3(0.3, 0.06, 0.015), LEATHER, Vector3(side * 0.15, 0.03, z), "fabric", 0.004))
		half.add_child(Meshes.box(Vector3(0.015, 0.06, 0.42), BRASS, Vector3(side * 0.295, 0.03, 0), "gold", 0.004))
		root.add_child(half)
	return root
