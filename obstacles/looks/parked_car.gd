extends Node3D
## A car parked beside the street. Only scenery.

const GLASS := Color("1b2530")
const CHROME := Color("c3c7ca")
const RUBBER := Color("1d1d1f")


func _init(paint := Color("9a2f2a")) -> void:
	add_child(Meshes.box(Vector3(1.75, 0.55, 4.2), paint, Vector3(0, 0.62, 0), "paint", 0.16))
	add_child(Meshes.box(Vector3(1.5, 0.55, 2.1), GLASS, Vector3(0, 1.1, 0.2), "ceramic", 0.2))
	add_child(Meshes.box(Vector3(1.42, 0.08, 1.6), paint, Vector3(0, 1.39, 0.2), "paint", 0.04))
	for z: float in [-2.1, 2.1]:
		add_child(Meshes.box(Vector3(1.7, 0.16, 0.14), CHROME, Vector3(0, 0.45, z), "metal", 0.05))
		for x: float in [-0.62, 0.62]:
			var light := Color("f3ead0") if z < 0.0 else Color("8f1f1a")
			add_child(Meshes.box(Vector3(0.32, 0.15, 0.06), light, Vector3(x, 0.72, z), "ceramic", 0.04))
	for x: float in [-0.82, 0.82]:
		for z: float in [-1.3, 1.3]:
			var wheel := Meshes.cylinder(0.33, 0.2, RUBBER, Vector3(x, 0.33, z), -1.0, "rubber")
			wheel.rotation.z = PI / 2.0
			add_child(wheel)
			var cap := Meshes.cylinder(0.17, 0.22, CHROME, Vector3(x, 0.33, z), -1.0, "metal")
			cap.rotation.z = PI / 2.0
			add_child(cap)
