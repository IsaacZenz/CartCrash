extends Node3D
## Tall cactuses beside the road. The ones on the road are obstacles.

const COUNT := 90


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	var places := []
	for i in COUNT:
		var z := rng.randf_range(-Hill.end() + 3.0, Hill.end() - 3.0)
		var x := Hill.road_x(z) + (Hill.TRACK + rng.randf_range(3.0, 46.0)) * (1.0 if i % 2 else -1.0)
		var turn := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.7))
		places.append(Transform3D(turn, Hill.on_ground(x, z) + Vector3.DOWN * 0.1))
	add_child(Scatter.make(Bake.mesh(load("res://obstacles/looks/saguaro.gd").new()), places))
