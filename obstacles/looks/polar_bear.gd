extends FourLegs
## A polar bear who was here first.

const FUR := Color("f0ebdc")
const NOSE := Color("1f1d1c")


func _init() -> void:
	add_blob(Vector3(1.0, 1.0, 1.8), Vector3(0, 0.95, 0.15), FUR, "plain")
	add_blob(Vector3(0.85, 0.85, 1.0), Vector3(0, 1.02, -0.6), FUR, "plain")
	add_blob(Vector3(0.5, 0.52, 0.8), Vector3(0, 1.15, -1.05), FUR, "plain")
	add_blob(Vector3(0.46, 0.42, 0.5), Vector3(0, 1.22, -1.38), FUR, "plain")
	add_blob(Vector3(0.24, 0.22, 0.34), Vector3(0, 1.15, -1.64), FUR, "plain")
	add_blob(Vector3(0.1, 0.08, 0.08), Vector3(0, 1.2, -1.8), NOSE, "ceramic")
	add_blob(Vector3(0.18, 0.05, 0.2), Vector3(0, 1.06, -1.66), NOSE)
	for side: float in [-1.0, 1.0]:
		add_blob(Vector3(0.15, 0.17, 0.08), Vector3(side * 0.19, 1.42, -1.25), FUR, "plain")
		add_blob(Vector3(0.05, 0.06, 0.04), Vector3(side * 0.12, 1.29, -1.6), NOSE, "ceramic")
	add_blob(Vector3(0.16, 0.16, 0.16), Vector3(0, 1.05, 1.05), FUR, "plain")
	add_legs(0.32, 0.6, 0.72, 0.17, FUR, FUR.darkened(0.12))
