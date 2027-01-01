extends Node3D
## A tall cactus with its arms up, as if it were being robbed.

const GREEN := Color("4f7346")
const FLOWER := Color("e2559a")


func _init() -> void:
	_add_stem(Vector3.ZERO, 2.5, 0.24)
	for side: float in [-1.0, 1.0]:
		var y := 1.05 + 0.3 * side
		var elbow := Meshes.cylinder(0.13, 0.55, GREEN, Vector3(side * 0.34, y, 0), -1.0, "fabric")
		elbow.rotation.z = PI / 2.0
		add_child(elbow)
		add_child(Meshes.ball(0.135, GREEN, Vector3(side * 0.6, y, 0), "fabric"))
		_add_stem(Vector3(side * 0.6, y, 0), 0.8, 0.13)
	add_child(Meshes.ball(0.08, FLOWER, Vector3(0.05, 2.74, 0), "fabric"))


## With ribs, so it doesn't look like a pipe.
func _add_stem(from: Vector3, tall: float, radius: float) -> void:
	add_child(Meshes.cylinder(radius, tall, GREEN, from + Vector3.UP * tall / 2.0, -1.0, "fabric"))
	add_child(Meshes.ball(radius, GREEN, from + Vector3.UP * tall, "fabric"))
	for i in 9:
		var out := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 9.0) * radius
		add_child(Meshes.cylinder(0.022, tall, GREEN.lightened(0.25), from + out + Vector3.UP * tall / 2.0))
