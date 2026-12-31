class_name Crown
extends Node3D
## The Little Guy's crown. Sits on the head bone, which is at the top of the neck.

const GOLD := Color("d9a520")
const JEWEL := Color("a3161f")
const RADIUS := 0.085
const POINTS := 7


func _init() -> void:
	position = Vector3(0, 0.2, -0.02)
	rotation.x = -0.12
	add_child(Meshes.cylinder(RADIUS, 0.05, GOLD, Vector3.ZERO, RADIUS * 1.08, "gold"))
	for i in POINTS:
		var turn := TAU * i / POINTS
		var at := Vector3(0, 0.05, -RADIUS).rotated(Vector3.UP, turn)
		add_child(Meshes.cylinder(0.024, 0.06, GOLD, at, 0.004, "gold"))
		add_child(Meshes.ball(0.01, GOLD, at + Vector3(0, 0.035, 0), "gold"))
	add_child(Meshes.ball(0.014, JEWEL, Vector3(0, 0, -RADIUS * 1.04)))

