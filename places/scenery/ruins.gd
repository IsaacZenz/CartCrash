extends Node3D
## Old walls, stone heads and stepped temples between the trees.

const STONE := Color("8d8a72")
const TEMPLES := [Vector3(-44, 0.0, 20), Vector3(46, 0.45, 24), Vector3(48, -0.4, 18), Vector3(-50, -0.72, 26)]
const WALLS := 44
const HEADS := 12

var _ground: Ground


func _init(ground: Ground) -> void:
	_ground = ground
	var rng := RandomNumberGenerator.new()
	rng.seed = 29
	for spot: Vector3 in TEMPLES:
		add_child(_make_temple(spot))
	add_child(Scatter.make(Bake.mesh(_make_wall()), _spots(rng, WALLS, 2.0, 0.35)))
	add_child(Scatter.make(Bake.mesh(_make_head()), _spots(rng, HEADS, 3.2, 0.12)))


## Along the edge of the road, away from where people run around.
func _spots(rng: RandomNumberGenerator, count: int, aside: float, tilt: float) -> Array:
	var places := []
	for i in count:
		var side := 1.0 if i % 2 else -1.0
		var z := rng.randf_range(20.0, _ground.level.length - 18.0) * (1.0 if i % 4 < 2 else -1.0)
		var turn := Basis(Vector3.UP, side * -PI / 2.0 + rng.randf_range(-tilt, tilt))
		var at := _ground.on_ground(_ground.road_x(z) + side * (Ground.TRACK + aside), z)
		places.append(Transform3D(turn, at + Vector3.DOWN * rng.randf_range(0.1, 0.9)))
	return places


func _make_temple(spot: Vector3) -> Node3D:
	var temple := Node3D.new()
	var steps := 7
	var tall := spot.z * 0.1
	for i in steps:
		var wide := spot.z * (1.0 - 0.115 * i)
		var shade := STONE.darkened(0.04 * (i % 2))
		temple.add_child(Meshes.box(Vector3(wide, tall, wide), shade, Vector3(0, tall * (i + 0.5), 0), "bark", 0.08))
	var stairs := Meshes.box(Vector3(spot.z * 0.2, 0.6, spot.z * 0.9), STONE.lightened(0.1), Vector3.ZERO, "bark")
	stairs.position = Vector3(0, tall * steps * 0.5, spot.z * 0.33)
	stairs.rotation.x = 1.03
	temple.add_child(stairs)
	var house := Vector3(spot.z * 0.2, tall * 1.6, spot.z * 0.2)
	temple.add_child(Meshes.box(house, STONE, Vector3(0, tall * (steps + 0.8), 0), "bark"))
	var roof := Vector3(spot.z * 0.26, 0.4, spot.z * 0.26)
	temple.add_child(Meshes.box(roof, STONE, Vector3(0, tall * (steps + 1.7), 0), "bark"))
	temple.position = _ground.on_ground(spot.x, spot.y * _ground.level.length) + Vector3.DOWN * 2.5
	temple.rotation.y = -PI / 2.0 * signf(spot.x)
	return temple


func _make_wall() -> Node3D:
	var wall := Node3D.new()
	for row in 3:
		for i in 4 - row % 2 - row / 2:
			var at := Vector3((i - 1.5) * 1.05 + 0.5 * (row % 2), 0.32 + row * 0.62, 0)
			wall.add_child(Meshes.box(Vector3(1.02, 0.6, 0.7), STONE.darkened(0.06 * ((i + row) % 3)), at, "bark", 0.05))
	return wall


## Someone important, a long time ago.
func _make_head() -> Node3D:
	var head := Node3D.new()
	head.add_child(Meshes.box(Vector3(1.5, 2.2, 1.3), STONE, Vector3(0, 1.1, 0), "bark", 0.2))
	head.add_child(Meshes.box(Vector3(1.7, 0.35, 1.5), STONE, Vector3(0, 2.2, 0), "bark", 0.08))
	head.add_child(Meshes.box(Vector3(1.4, 0.24, 0.3), STONE, Vector3(0, 1.65, 0.68), "bark", 0.08))
	head.add_child(Meshes.box(Vector3(0.32, 0.75, 0.4), STONE, Vector3(0, 1.25, 0.72), "bark", 0.1))
	for x: float in [-0.4, 0.4]:
		head.add_child(Meshes.box(Vector3(0.34, 0.2, 0.1), STONE.darkened(0.6), Vector3(x, 1.4, 0.66)))
	head.add_child(Meshes.box(Vector3(0.85, 0.2, 0.12), STONE.darkened(0.6), Vector3(0, 0.6, 0.65)))
	return head
