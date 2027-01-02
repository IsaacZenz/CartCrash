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


## Counts physics ticks and not drawn frames, because it changes how far each tick goes. Otherwise the same
## crash would go differently on a faster screen.
func _physics_process(_delta: float) -> void:
	if _left > 0.0:
		_left -= 1.0 / Engine.physics_ticks_per_second
		Engine.time_scale = clampf(remap(_left, EASE, 0.0, SLOWEST, 1.0), SLOWEST, 1.0)
