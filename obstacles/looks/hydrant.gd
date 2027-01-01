extends Node3D
## A red fire hydrant that somebody put in the wrong place.

const RED := Color("b32a22")
const CAP := Color("d8b23a")


func _init() -> void:
	add_child(Meshes.cylinder(0.24, 0.1, RED, Vector3(0, 0.05, 0), -1.0, "paint"))
	add_child(Meshes.cylinder(0.17, 0.7, RED, Vector3(0, 0.42, 0), 0.16, "paint"))
	add_child(Meshes.cylinder(0.22, 0.07, RED.darkened(0.2), Vector3(0, 0.76, 0), -1.0, "paint"))
	add_child(Meshes.ball(0.18, RED, Vector3(0, 0.8, 0), "paint"))
	add_child(Meshes.cylinder(0.05, 0.1, CAP, Vector3(0, 1.0, 0), -1.0, "metal"))
	for turn: float in [0.0, PI / 2.0, -PI / 2.0]:
		var spout := Node3D.new()
		spout.rotation.y = turn
		var pipe := Meshes.cylinder(0.09, 0.16, CAP, Vector3(0, 0.55, -0.22), -1.0, "metal")
		pipe.rotation.x = PI / 2.0
		spout.add_child(pipe)
		add_child(spout)
