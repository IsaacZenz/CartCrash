class_name BoneEnd
## A clean cartoon bone, for where an arm came off.

const WHITE := Color("efe9d8")
const SIZE := 0.05


static func make(size: float) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(size * 0.35, size * 1.8, WHITE, Vector3(0, size * 0.7, 0)))
	for x in [-0.4, 0.4]:
		root.add_child(Meshes.ball(size * 0.5, WHITE, Vector3(x * size, size * 1.7, 0)))
	return root
