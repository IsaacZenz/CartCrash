extends Node3D
## A snowman with a carrot, a scarf and bad timing.

const SNOW := Color("f4f8fc")
const COAL := Color("1d1d20")
const CARROT := Color("e0701f")
const SCARF := Color("a52a34")


func _init() -> void:
	for ball: Array in [[0.5, 0.42], [0.37, 1.08], [0.26, 1.6]]:
		add_child(Meshes.ball(ball[0], SNOW, Vector3(0, ball[1], 0), "plain"))
	add_child(Meshes.ring(0.3, 0.12, SCARF, Vector3(0, 1.38, 0), "fabric"))
	add_child(Meshes.box(Vector3(0.12, 0.45, 0.05), SCARF, Vector3(0.14, 1.18, -0.33), "fabric"))
	var nose := Meshes.cylinder(0.04, 0.3, CARROT, Vector3(0, 1.6, -0.38), 0.0)
	nose.rotation.x = -PI / 2.0
	add_child(nose)
	for side: float in [-1.0, 1.0]:
		add_child(Meshes.ball(0.03, COAL, Vector3(side * 0.09, 1.69, -0.23)))
		var arm := Meshes.cylinder(0.02, 0.75, Color("5b4028"), Vector3(side * 0.62, 1.25, 0), 0.012, "bark")
		arm.rotation.z = -side * 1.0
		add_child(arm)
	for i in 3:
		add_child(Meshes.ball(0.035, COAL, Vector3(0, 0.92 + 0.15 * i, -0.36)))
	add_child(Meshes.cylinder(0.3, 0.03, COAL, Vector3(0, 1.82, 0), -1.0, "fabric"))
	add_child(Meshes.cylinder(0.19, 0.3, COAL, Vector3(0, 1.97, 0), -1.0, "fabric"))
