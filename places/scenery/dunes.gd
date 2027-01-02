extends Node3D
## Pyramids far away, and a few broken columns, half under the sand.

const STONE := Color("cda671")
## Side of the road, share of the hill's length, and size in metres.
const PYRAMIDS := [Vector3(-66, 0.0, 34), Vector3(68, -0.35, 26), Vector3(-70, 0.7, 24), Vector3(64, 0.45, 40)]
const COLUMNS := 26

var _ground: Ground


func _init(ground: Ground) -> void:
	_ground = ground
	for spot: Vector3 in PYRAMIDS:
		add_child(_make_pyramid(spot))
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var places := []
	for i in COLUMNS:
		var z := rng.randf_range(-ground.level.length, ground.level.length)
		var x := ground.road_x(z) + (Ground.TRACK + rng.randf_range(4.0, 24.0)) * (1.0 if i % 2 else -1.0)
		var tilt := Basis.from_euler(Vector3(rng.randf_range(-0.5, 0.5), rng.randf() * TAU, rng.randf_range(-0.4, 0.4)))
		places.append(Transform3D(tilt, ground.on_ground(x, z) + Vector3.DOWN * rng.randf_range(0.2, 1.6)))
	add_child(Scatter.make(Bake.mesh(_make_column()), places))


func _make_pyramid(spot: Vector3) -> Node3D:
	var pyramid := Node3D.new()
	var steps := 14
	for i in steps:
		var wide := spot.z * (1.0 - float(i) / steps)
		var tall := spot.z * 0.62 / steps
		pyramid.add_child(Meshes.box(Vector3(wide, tall, wide), STONE, Vector3(0, tall * (i + 0.5), 0), "bark", 0.05))
	pyramid.position = _ground.on_ground(spot.x, spot.y * _ground.level.length) + Vector3.DOWN * 5.0
	pyramid.rotation.y = 0.5
	return pyramid


func _make_column() -> Node3D:
	var column := Node3D.new()
	for i in 4:
		column.add_child(Meshes.cylinder(0.5 - i * 0.015, 0.92, STONE, Vector3(0, 0.5 + i * 0.95, 0), -1.0, "bark"))
	column.add_child(Meshes.box(Vector3(1.4, 0.3, 1.4), STONE, Vector3(0, 4.0, 0), "bark"))
	return column
