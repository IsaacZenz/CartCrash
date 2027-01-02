class_name Trees
extends Node3D
## Woods along both banks, thin near the track and thicker further out. Only scenery.

const COUNT := 620
const NEAREST := 14.0
const KINDS := 6

var _look: Dictionary


func _init(ground: Ground) -> void:
	_look = ground.level.place.scenery_look.get("trees", {})
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var nearest: float = _look.get("nearest", NEAREST)
	var spots: Array[Array] = []
	for kind in KINDS:
		spots.append([])
	for i in _look.get("count", COUNT):
		var x := nearest + (Hill.HALF_WIDTH - nearest - 2.0) * pow(rng.randf(), 1.5)
		var z := rng.randf_range(-ground.end() + 3.0, ground.end() - 3.0)
		var at := ground.on_ground(ground.road_x(z) + (x if i % 2 else -x), z) + Vector3.DOWN * 0.15
		var turn := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.75, 1.5))
		spots[rng.randi() % KINDS].append(Transform3D(turn, at))
	for kind in KINDS:
		add_child(Scatter.make(_grow(kind, rng), spots[kind]))


## Two pines for every oak, unless the place says otherwise.
func _grow(kind: int, rng: RandomNumberGenerator) -> ArrayMesh:
	var is_oak: bool = kind % 3 == 2 if not _look.has("oaks") else kind < _look.oaks * KINDS
	return TreeShape.oak(rng) if is_oak else TreeShape.pine(rng, _look.get("tint", TreeShape.PINE))
