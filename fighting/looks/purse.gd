extends Object
## A sturdy old purse with a gold clasp. Whatever is in it is heavy.

const LEATHER := Color("7a2f4a")
const GOLD := Color("d9a520")


static func build() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(Vector3(0.26, 0.17, 0.11), LEATHER, Vector3.ZERO, "fabric", 0.035))
	root.add_child(Meshes.box(Vector3(0.24, 0.025, 0.07), GOLD, Vector3(0, 0.085, 0), "gold", 0.01))
	root.add_child(Meshes.ball(0.02, GOLD, Vector3(0, 0.108, 0), "gold"))
	var strap := Meshes.ring(0.1, 0.016, LEATHER.darkened(0.3), Vector3(0, 0.12, 0), "fabric")
	strap.rotation.x = PI / 2.0
	root.add_child(strap)
	return root
