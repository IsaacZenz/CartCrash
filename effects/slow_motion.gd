class_name SlowMotion
extends Node
## Slows the whole game for the moment of a crash, then eases back.

const SLOWEST := 0.16
## Seconds, counted in real time.
const LENGTH := 1.7
const EASE := 0.7

var _left := 0.0


func start() -> void:
	_left = LENGTH
	Engine.time_scale = SLOWEST


func stop() -> void:
	_left = 0.0
	Engine.time_scale = 1.0


func _process(delta: float) -> void:
	if _left > 0.0:
		_left -= delta / Engine.time_scale
		Engine.time_scale = clampf(remap(_left, EASE, 0.0, SLOWEST, 1.0), SLOWEST, 1.0)
