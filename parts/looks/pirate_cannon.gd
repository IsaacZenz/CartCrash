extends PartLook
## An old cannon from a ship, on a wooden carriage with four little wheels.

const WOOD := Color("7d4f2c")
const BRASS := Color("b98f3a")
const ROPE := Color("c9b285")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var base := -size.y / 2.0
	var line := size.y * 0.22
	var front := -size.z / 2.0
	for side: float in [-1.0, 1.0]:
		var x := side * 0.17
		root.add_child(Meshes.box(Vector3(0.06, 0.24, size.z * 0.6), WOOD, Vector3(x, base + 0.2, 0.15), "wood"))
		root.add_child(Meshes.box(Vector3(0.06, 0.12, size.z * 0.3), WOOD, Vector3(x, base + 0.36, 0), "wood"))
		for z: float in [-0.1, 0.42]:
			var hub := Vector3(side * 0.2, base + 0.09, z)
			root.add_child(bar(hub, hub + Vector3(side * 0.05, 0, 0), 0.09, WOOD.darkened(0.3), "wood"))
	var bed := Vector3(0.34, 0.06, size.z * 0.5)
	root.add_child(Meshes.box(bed, WOOD.darkened(0.15), Vector3(0, base + 0.16, 0.15), "wood"))
	root.add_child(bar(Vector3(0, line, 0.45), Vector3(0, line, front), 0.155, color, finish, 0.105))
	root.add_child(Meshes.ball(0.155, color, Vector3(0, line, 0.45), finish))
	root.add_child(Meshes.ball(0.055, color, Vector3(0, line, 0.63), finish))
	for ring: Array in [[0.3, 0.17], [-0.05, 0.15], [-0.35, 0.135]]:
		root.add_child(lay_down(Meshes.ring(ring[1], 0.035, BRASS, Vector3(0, line, ring[0]), finish)))
	root.add_child(lay_down(Meshes.ring(0.14, 0.045, color.lightened(0.05), Vector3(0, line, front + 0.02), finish)))
	root.add_child(bar(Vector3(0, line, front + 0.06), Vector3(0, line, front - 0.005), 0.075, Color.BLACK))
	root.add_child(bar(Vector3(0, line + 0.13, 0.38), Vector3(0.03, line + 0.25, 0.42), 0.012, ROPE, "fabric"))
	return root
