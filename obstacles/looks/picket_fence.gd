extends Node3D
## One piece of white picket fence, 2.4 m wide.

const WHITE := Color("ebe8df")
const WIDE := 2.4


func _init() -> void:
	for y: float in [0.3, 0.72]:
		add_child(Meshes.box(Vector3(WIDE, 0.09, 0.05), WHITE, Vector3(0, y, 0.04), "wood"))
	for i in 9:
		var x := (i - 4) * WIDE / 9.0
		add_child(Meshes.box(Vector3(0.12, 0.92, 0.035), WHITE, Vector3(x, 0.5, 0), "wood", 0.006))
		var tip := Meshes.box(Vector3(0.085, 0.085, 0.034), WHITE, Vector3(x, 0.96, 0), "wood", 0.006)
		tip.rotation.z = PI / 4.0
		add_child(tip)
