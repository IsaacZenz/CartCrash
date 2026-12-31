class_name Trees
extends Node3D
## Woods along both banks, thin near the track and thicker further out. Only scenery.

const COUNT := 620
const NEAREST := 14.0
const KINDS := 6


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var spots: Array[Array] = []
	for kind in KINDS:
		spots.append([])
	for i in COUNT:
		var x := NEAREST + (Hill.HALF_WIDTH - NEAREST - 2.0) * pow(rng.randf(), 1.5)
		var z := rng.randf_range(-Hill.END + 3.0, Hill.END - 3.0)
		var at := Hill.on_ground(x if i % 2 else -x, z) + Vector3.DOWN * 0.15
		var turn := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.75, 1.5))
		spots[rng.randi() % KINDS].append(Transform3D(turn, at))
	for kind in KINDS:
		# Two pines for every oak.
		var shape := TreeShape.oak(rng) if kind % 3 == 2 else TreeShape.pine(rng)
		add_child(Scatter.make(shape, spots[kind]))
