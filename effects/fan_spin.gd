class_name FanSpin
extends Node
## Turns a fan for as long as it blows. It speeds up, slows down, and then removes itself.

const SPEED := 38.0
const SLOW_DOWN := 1.2

var _fan: Node3D
var _left: float
var _speed := 0.0


func _init(fan: Node3D, seconds: float) -> void:
	_fan = fan
	_left = seconds


func _process(delta: float) -> void:
	_left -= delta
	_speed = move_toward(_speed, SPEED if _left > 0.0 else 0.0, SPEED / SLOW_DOWN * delta)
	_fan.rotation.z += _speed * delta
	if _left < -SLOW_DOWN:
		queue_free()
