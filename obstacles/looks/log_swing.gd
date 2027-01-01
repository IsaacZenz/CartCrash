extends Node3D
## A log with a pointed end, and the ropes it hangs from. Lies across the road.

const BARK := Color("7a5a3a")
const CUT := Color("cba873")
const ROPE := Color("b39a6a")


func _init() -> void:
	var middle := Vector3(0, 0.28, 0)
	var trunk := Meshes.cylinder(0.28, 2.5, BARK, middle, 0.25, "bark")
	trunk.rotation.z = PI / 2.0
	add_child(trunk)
	for side: float in [-1.0, 1.0]:
		var point := Meshes.cylinder(0.26, 0.4, CUT, middle + Vector3(side * 1.44, 0, 0), 0.03, "wood")
		point.rotation.z = -side * PI / 2.0
		add_child(point)
		var up := middle + Vector3(side * 0.8, LogSwing.ROPE / 2.0, 0)
		var rope := Meshes.cylinder(0.03, LogSwing.ROPE, ROPE, up, -1.0, "fabric")
		rope.name = "Rope%d" % int(side + 1.0)
		add_child(rope)
		var band := Meshes.ring(0.31, 0.05, ROPE, middle + Vector3(side * 0.8, 0, 0), "fabric")
		band.rotation.z = PI / 2.0
		add_child(band)
