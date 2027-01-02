extends Node3D
## A thick jungle of palms and broad trees on both sides.

const COUNT := 640
const NEAREST := 12.0
const KINDS := 5


func _init(ground: Ground) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	var spots: Array[Array] = []
	for kind in KINDS:
		spots.append([])
	for i in COUNT:
		var x := NEAREST + (Hill.HALF_WIDTH - NEAREST - 2.0) * pow(rng.randf(), 1.7)
		var z := rng.randf_range(-ground.end() + 3.0, ground.end() - 3.0)
		var at := ground.on_ground(ground.road_x(z) + (x if i % 2 else -x), z) + Vector3.DOWN * 0.2
		var turn := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.6))
		spots[rng.randi() % KINDS].append(Transform3D(turn, at))
	for kind in KINDS:
		add_child(Scatter.make(TreeShape.oak(rng) if kind > 2 else PalmShape.grow(rng), spots[kind]))
