extends Node3D
## A big round bale of hay, wrapped in twine. Its middle is at 0, because it rolls.

const HAY := Color("cfa850")
const TWINE := Color("7d6430")
const SIZE := 1.3


func _init() -> void:
	var bale := Node3D.new()
	bale.rotation.z = PI / 2.0
	bale.add_child(Meshes.cylinder(SIZE / 2.0, SIZE * 0.95, HAY, Vector3.ZERO, -1.0, "bark"))
	for i in 3:
		bale.add_child(Meshes.ring(SIZE / 2.0 + 0.015, 0.03, TWINE, Vector3(0, (i - 1) * 0.36, 0)))
	for end: float in [-1.0, 1.0]:
		for ring in 3:
			var at := Vector3(0, end * SIZE * 0.475, 0)
			bale.add_child(Meshes.ring(SIZE * (0.42 - 0.13 * ring), 0.05, HAY.darkened(0.25), at, "bark"))
	add_child(bale)
