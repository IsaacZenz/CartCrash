extends Node3D
## A stroller full of watermelons. Nobody puts a baby on this road.

const CLOTH := Color("2f5d73")
const FRAME := Color("b9bec2")
const MELON := Color("3f7a35")


func _init() -> void:
	for side: float in [-1.0, 1.0]:
		for z: float in [-0.35, 0.35]:
			var wheel := Meshes.cylinder(0.14, 0.05, Color("222222"), Vector3(side * 0.24, 0.14, z), -1.0, "rubber")
			wheel.rotation.z = PI / 2.0
			add_child(wheel)
		var bar := Meshes.cylinder(0.018, 1.0, FRAME, Vector3(side * 0.22, 0.65, 0.35), -1.0, "metal")
		bar.rotation.x = 0.6
		add_child(bar)
	add_child(Meshes.box(Vector3(0.46, 0.04, 0.04), FRAME, Vector3(0, 1.06, 0.63), "rubber"))
	add_child(Meshes.box(Vector3(0.48, 0.32, 0.85), CLOTH, Vector3(0, 0.55, 0), "fabric", 0.1))
	var hood := Meshes.cylinder(0.26, 0.48, CLOTH.darkened(0.15), Vector3(0, 0.78, 0.2), -1.0, "fabric")
	hood.rotation.z = PI / 2.0
	add_child(hood)
	for i in 3:
		var melon := Meshes.ball(0.15, MELON, Vector3((i - 1) * 0.12, 0.76 + 0.05 * (i % 2), -0.18 - 0.05 * i), "paint")
		melon.scale = Vector3(1, 1, 1.35)
		add_child(melon)
