extends FourLegs
## A camel in no hurry at all, with a rug on its back.

const FUR := Color("b98a55")
const DARK := Color("5d4128")
const RUG := Color("9c2f3a")
const GOLD := Color("d3a53c")


func _init() -> void:
	add_blob(Vector3(0.75, 0.85, 1.7), Vector3(0, 1.55, 0.1), FUR)
	add_blob(Vector3(0.55, 0.75, 0.65), Vector3(0, 2.0, 0.15), FUR)
	add_child(Meshes.box(Vector3(0.82, 0.5, 0.75), RUG, Vector3(0, 1.75, 0.15), "fabric", 0.15))
	add_child(Meshes.box(Vector3(0.84, 0.07, 0.77), GOLD, Vector3(0, 1.56, 0.15), "fabric", 0.02))
	for piece: Array in [[Vector3(0, 1.62, -0.85), 0.42], [Vector3(0, 1.85, -1.15), 0.34], [Vector3(0, 2.15, -1.3), 0.3]]:
		add_blob(Vector3(piece[1], 0.6, piece[1] * 1.2), piece[0], FUR)
	add_blob(Vector3(0.3, 0.3, 0.6), Vector3(0, 2.42, -1.48), FUR)
	add_blob(Vector3(0.24, 0.2, 0.22), Vector3(0, 2.36, -1.74), FUR.lightened(0.15))
	for side: float in [-1.0, 1.0]:
		add_blob(Vector3(0.08, 0.16, 0.06), Vector3(side * 0.13, 2.58, -1.28), DARK)
		add_blob(Vector3(0.06, 0.06, 0.05), Vector3(side * 0.13, 2.47, -1.58), DARK, "ceramic")
	add_legs(0.24, 0.6, 1.4, 0.1, FUR, DARK)
