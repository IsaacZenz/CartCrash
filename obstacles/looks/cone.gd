extends Node3D
## A traffic cone.

const ORANGE := Color("e0561f")
const WHITE := Color("eeeae2")


func _init() -> void:
	add_child(Meshes.box(Vector3(0.5, 0.05, 0.5), ORANGE.darkened(0.3), Vector3(0, 0.03, 0), "rubber"))
	add_child(Meshes.cylinder(0.2, 0.75, ORANGE, Vector3(0, 0.42, 0), 0.03, "rubber"))
	add_child(Meshes.cylinder(0.147, 0.16, WHITE, Vector3(0, 0.36, 0), 0.112, "rubber"))
	add_child(Meshes.cylinder(0.094, 0.1, WHITE, Vector3(0, 0.56, 0), 0.072, "rubber"))
