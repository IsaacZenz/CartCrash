extends Node3D
## A cleaning robot on its round, with a lamp for a face.

const SHELL := Color("d8dbe0")
const DARK := Color("2b3039")
const ORANGE := Color("d9772b")
const EYE := Color("7ff0ff")


func _init() -> void:
	add_child(Meshes.cylinder(0.42, 0.22, DARK, Vector3(0, 0.13, 0), 0.38, "rubber"))
	add_child(Meshes.cylinder(0.36, 0.7, SHELL, Vector3(0, 0.58, 0), 0.32, "ceramic"))
	add_child(Meshes.cylinder(0.365, 0.12, ORANGE, Vector3(0, 0.7, 0), 0.355, "ceramic"))
	var head := Meshes.ball(0.32, SHELL, Vector3(0, 0.95, 0), "ceramic")
	add_child(head)
	add_child(Meshes.box(Vector3(0.42, 0.16, 0.2), DARK, Vector3(0, 1.0, -0.2), "ceramic", 0.06))
	var eye := Meshes.box(Vector3(0.26, 0.06, 0.04), EYE, Vector3(0, 1.0, -0.31))
	eye.material_override.emission_enabled = true
	eye.material_override.emission = EYE
	add_child(eye)
	add_child(Meshes.cylinder(0.012, 0.35, DARK, Vector3(0.15, 1.35, 0.05)))
	add_child(Meshes.ball(0.04, ORANGE, Vector3(0.15, 1.54, 0.05)))
	for side: float in [-1.0, 1.0]:
		var brush := Meshes.cylinder(0.2, 0.07, ORANGE.darkened(0.3), Vector3(side * 0.34, 0.06, -0.34), 0.12, "fabric")
		add_child(brush)
