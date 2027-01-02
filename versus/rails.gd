class_name Rails
extends Node3D
## The wooden rails along the funnel. They are only there to see: Marshal does the steering, or hitting
## one would wreck a cart before it met the other.

const WOOD := Color("9a6f42")
const STRIPE := Color("c8452f")
const STEP := 4.0
const HEIGHT := 0.42
## From the middle of a cart to its side, with a little to spare.
const BESIDE := 1.25

var _ground: Ground


func _init(ground: Ground) -> void:
	_ground = ground
	name = "Rails"
	for way: float in [-1.0, 1.0]:
		for side: float in [-1.0, 1.0]:
			var number := 0
			var z := Funnel.TO
			while z < Funnel.FROM - 0.1:
				var next := minf(z + STEP, Funnel.FROM)
				_add_board(_spot(z * way, side), _spot(next * way, side), STRIPE if number % 2 else WOOD)
				number += 1
				z = next
			_add_post(_spot(Funnel.FROM * way, side))


func _spot(z: float, side: float) -> Vector3:
	return _ground.on_ground(side * (Funnel.room(z) + BESIDE), z)


func _add_board(from: Vector3, to: Vector3, color: Color) -> void:
	var board := Meshes.box(Vector3(0.07, 0.2, from.distance_to(to) + 0.05), color, Vector3.ZERO, "wood")
	board.look_at_from_position((from + to) / 2.0 + Vector3.UP * HEIGHT, to + Vector3.UP * HEIGHT)
	add_child(board)
	_add_post(from)


func _add_post(at: Vector3) -> void:
	add_child(Meshes.box(Vector3(0.12, 0.75, 0.12), WOOD.darkened(0.25), at + Vector3.UP * 0.25, "wood"))
