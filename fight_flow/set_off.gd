class_name SetOff
extends Node
## After the start lever, the cart leaves by itself. First everyone gets a moment to see whom
## they are up against. Going back to building, or Space, still works during that.

const MOMENT := 2.0

var _run: CrashRun
var _clock := 0.0


func _init(run: CrashRun) -> void:
	name = "SetOff"
	_run = run


static func is_on(run: CrashRun) -> bool:
	return run.has_node("SetOff")


func _physics_process(delta: float) -> void:
	_clock += delta
	if _run.phase != CrashRun.Phase.READY:
		queue_free()
	elif _clock >= MOMENT:
		_run.start_ride()
		queue_free()
