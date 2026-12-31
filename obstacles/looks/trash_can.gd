extends Node3D
## A dented metal trash can, a little too full.

const ZINC := Color("9aa2a6")
const BAG := Color("23262a")


func _init() -> void:
	add_child(Meshes.cylinder(0.27, 0.85, ZINC, Vector3(0, 0.43, 0), 0.32, "metal"))
	for y: float in [0.2, 0.5, 0.84]:
		add_child(Meshes.ring(0.3 + y * 0.045, 0.03, ZINC.darkened(0.2), Vector3(0, y, 0), "metal"))
	add_child(Meshes.ball(0.27, BAG, Vector3(0, 0.88, 0), "rubber"))
	var lid := Meshes.cylinder(0.35, 0.07, ZINC, Vector3(0.05, 1.12, 0), 0.24, "metal")
	lid.rotation.z = -0.22
	add_child(lid)
	add_child(Meshes.box(Vector3(0.16, 0.05, 0.05), ZINC.darkened(0.3), Vector3(0.06, 1.18, 0), "metal"))
	for side: float in [-1.0, 1.0]:
		add_child(Meshes.box(Vector3(0.05, 0.05, 0.2), ZINC.darkened(0.3), Vector3(side * 0.33, 0.65, 0), "metal"))
