class_name LogSwing
extends Obstacle
## A log on ropes that swings across the road. The ropes snap when a cart hits it.

const ROPE := 4.6
const PIVOT := 5.7
const FAR := 0.95
## Swings, in radians per second.
const PACE := 1.7

var _middle := Vector3.ZERO
var _clock := 0.0
var _is_loose := false


func hang(z: float, phase: float) -> void:
	_middle = _ground.on_ground(_ground.road_x(z), z) + Vector3.UP * PIVOT
	_clock = phase
	position = _place()
	gravity_scale = 0.0
	lock_rotation = true


func step(delta: float, gap: float) -> void:
	_since_hit += delta
	_block_again(gap)
	if _is_loose:
		return
	freeze = false
	_clock += delta
	# Moved by speed instead of by place, so it hits like something with its own weight.
	linear_velocity = (_place() - position) / delta


func _place() -> Vector3:
	var turn := FAR * sin(_clock * PACE)
	return _middle + Vector3(sin(turn), -cos(turn), 0) * ROPE


func _give_way() -> void:
	_is_loose = true
	gravity_scale = 1.0
	lock_rotation = false
	for rope in find_children("Rope*", "", true, false):
		rope.visible = false
