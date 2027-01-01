class_name Wobble
extends Node3D
## Swings around in a little circle, like the pupil of a googly eye.

var _reach: float
var _speed: float
var _clock := 0.0
var _home := Vector3.INF


func _init(reach: float, speed: float) -> void:
	_reach = reach
	_speed = speed
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _process(delta: float) -> void:
	if _home == Vector3.INF:
		_home = position
	_clock += delta * _speed
	var swing := sin(_clock * 2.3) * 1.4 + sin(_clock * 0.9) * 0.9
	position = _home + Vector3(sin(swing), -cos(swing), 0) * _reach * 0.8
