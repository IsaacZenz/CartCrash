extends FourLegs
## A cow with black spots. It has seen worse.

const WHITE := Color("ece7dc")
const BLACK := Color("25211f")
const PINK := Color("d79a92")
const HORN := Color("d8cba6")


func _init() -> void:
	add_blob(Vector3(0.85, 0.9, 1.75), Vector3(0, 1.0, 0.05), WHITE)
	add_blob(Vector3(0.8, 0.72, 0.8), Vector3(0, 1.12, -0.6), WHITE)
	for spot: Array in [[0.24, 1.15, 0.3], [-0.26, 1.05, -0.2], [0.27, 0.95, -0.45], [-0.24, 1.12, 0.6], [0.05, 1.3, 0.1]]:
		add_blob(Vector3(0.42, 0.44, 0.55), Vector3(spot[0], spot[1], spot[2]), BLACK)
	add_blob(Vector3(0.42, 0.5, 0.7), Vector3(0, 1.3, -0.95), WHITE)
	add_blob(Vector3(0.36, 0.38, 0.56), Vector3(0, 1.42, -1.25), BLACK)
	add_blob(Vector3(0.3, 0.26, 0.24), Vector3(0, 1.34, -1.48), PINK)
	add_blob(Vector3(0.45, 0.3, 0.45), Vector3(0, 0.62, 0.5), PINK)
	for side: float in [-1.0, 1.0]:
		var ear := add_blob(Vector3(0.28, 0.07, 0.14), Vector3(side * 0.27, 1.5, -1.08), BLACK)
		ear.rotation.z = -side * 0.3
		var horn := Meshes.cylinder(0.035, 0.2, HORN, Vector3(side * 0.13, 1.66, -1.12), 0.0)
		horn.rotation.z = -side * 0.5
		add_child(horn)
		add_child(Meshes.ball(0.035, WHITE, Vector3(side * 0.15, 1.5, -1.42), "ceramic"))
	var tail := Meshes.cylinder(0.02, 0.8, WHITE, Vector3(0, 0.95, 0.95), 0.03)
	tail.rotation.x = -0.15
	add_child(tail)
	add_blob(Vector3(0.1, 0.2, 0.1), Vector3(0, 0.52, 1.0), BLACK)
	add_legs(0.26, 0.6, 0.75, 0.1, WHITE, BLACK)
