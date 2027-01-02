extends Node3D
## White picket fences between the road and the fields. Only scenery: the ones across the road
## are obstacles.

const PIECE := 2.4
const ASIDE := 1.7

var _ground: Ground


func _init(ground: Ground) -> void:
	_ground = ground
	var places := []
	var z := -ground.level.length + 4.0
	var number := 0
	while z < ground.level.length - 4.0:
		number += 1
		for side: float in [-1.0, 1.0]:
			# A few are missing, and the way to the bins is open.
			if absf(z) > 24.0 and (number + int(side)) % 9:
				var from := _corner(side, z)
				var along := _corner(side, z + PIECE) - from
				var turn := Basis.looking_at(along.normalized()) * Basis(Vector3.UP, PI / 2.0)
				places.append(Transform3D(turn, from + along / 2.0))
		z += PIECE
	add_child(Scatter.make(Bake.mesh(load("res://obstacles/looks/picket_fence.gd").new()), places))


func _corner(side: float, z: float) -> Vector3:
	return _ground.on_ground(_ground.road_x(z) + side * (Ground.TRACK + ASIDE), z)
