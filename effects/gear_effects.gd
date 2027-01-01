class_name GearEffects
extends Node
## Sounds and puffs for what gear does on foot.

const HONK := Color("fff2b0")
const PLASTIC := Color("f1efe6")
const RED := Color("b8382e")

var _run: CrashRun
var _sounds: Sounds


func _init(sounds: Sounds) -> void:
	_sounds = sounds


func follow(run: CrashRun) -> void:
	_run = run
	run.crowd.geared.connect(_on_geared)


func _on_geared(who: int, what: String) -> void:
	var at := _run.crowd.walkers[who].middle()
	match what:
		"honk":
			_sounds.play("honk")
			_run.add_child(Burst.new(at + Vector3.UP * 0.6, HONK, 30, 8.0, 0.05))
		"break":
			_sounds.play("shatter", -4.0)
			for color: Color in [PLASTIC, RED]:
				_run.add_child(Burst.new(at, color, 14, 4.5, 0.09))
		"shoot":
			_sounds.play("twang")
		"fetch":
			_sounds.play("grab", -6.0)
		"wound":
			_sounds.play("click", -6.0)
