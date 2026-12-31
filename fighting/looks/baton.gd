extends Object
## An old wooden truncheon with a strap.

const WOOD := Color("3a2416")


static func build() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(0.017, 0.16, WOOD.lightened(0.1), Vector3.ZERO, -1.0, "wood"))
	root.add_child(Meshes.ring(0.026, 0.012, WOOD, Vector3(0, 0.08, 0), "wood"))
	root.add_child(Meshes.cylinder(0.02, 0.36, WOOD, Vector3(0, 0.26, 0), 0.028, "wood"))
	root.add_child(Meshes.ball(0.028, WOOD, Vector3(0, 0.44, 0), "wood"))
	var strap := Meshes.ring(0.04, 0.008, WOOD.darkened(0.4), Vector3(0, -0.11, 0), "fabric")
	strap.rotation.x = PI / 2.0
	root.add_child(strap)
	return root
