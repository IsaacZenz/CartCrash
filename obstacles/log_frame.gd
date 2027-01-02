class_name LogFrame
extends Node3D
## The two posts and the beam that a swinging log hangs from.

const POST := Color("6d5a41")
const STONE := Color("8d8a72")
const WIDE := 9.6


func _init(ground: Ground, z: float) -> void:
	var x := ground.road_x(z)
	var top := ground.height(x, z) + LogSwing.PIVOT
	for side: float in [-1.0, 1.0]:
		var foot := ground.height(x + side * WIDE, z) - 0.4
		var middle := Vector3(x + side * WIDE, (foot + top) / 2.0, z)
		add_child(Meshes.cylinder(0.3, top - foot + 0.6, POST, middle, 0.24, "bark"))
		add_child(Meshes.box(Vector3(1.4, 0.9, 1.4), STONE, Vector3(middle.x, foot + 0.7, z), "bark", 0.08))
	var beam := Meshes.cylinder(0.24, WIDE * 2.0 + 1.6, POST, Vector3(x, top + 0.1, z), -1.0, "bark")
	beam.rotation.z = PI / 2.0
	add_child(beam)
