extends Object
## A short, wide cutlass with a brass guard around the hand.

const STEEL := Color("cdd3d8")
const BRASS := Color("d9a520")
const LEATHER := Color("4a2f22")


static func build() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(0.018, 0.16, LEATHER, Vector3.ZERO, -1.0, "fabric"))
	root.add_child(Meshes.ball(0.028, BRASS, Vector3(0, -0.09, 0), "gold"))
	root.add_child(Meshes.box(Vector3(0.05, 0.02, 0.2), BRASS, Vector3(0, 0.085, 0), "gold", 0.008))
	root.add_child(Meshes.box(Vector3(0.02, 0.16, 0.012), BRASS, Vector3(0, 0, -0.085), "gold", 0.004))
	# Each piece leans a little further, so the blade curves.
	var at := Vector3(0, 0.09, 0)
	for i in 4:
		var lean := 0.09 * i
		var way := Vector3.UP.rotated(Vector3.RIGHT, lean)
		var piece := Meshes.box(Vector3(0.012, 0.17, 0.05 + 0.006 * i), STEEL, at + way * 0.08, "metal", 0.004)
		piece.rotation.x = lean
		root.add_child(piece)
		at += way * 0.155
	var tip := Meshes.box(Vector3(0.011, 0.09, 0.045), STEEL, at + Vector3(0, 0.02, 0.012), "metal", 0.004)
	tip.rotation.x = 0.75
	root.add_child(tip)
	return root
