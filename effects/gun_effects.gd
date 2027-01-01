class_name GunEffects
extends Node
## Smoke, flashes and sounds of the big weapons.

const SMOKE := Color("d8d3c8")
const FLASH := Color("ffb347")
const SOOT := Color("4a4640")

var _run: CrashRun
var _sounds: Sounds


func _init(sounds: Sounds) -> void:
	_sounds = sounds


func follow(run: CrashRun) -> void:
	_run = run
	run.guns.launched.connect(_on_launched)
	run.guns.struck.connect(_on_struck)


func _on_launched(shell: Shell) -> void:
	_sounds.play(shell.kind.sound)
	if shell.kind.has_rope:
		return
	var at := shell.global_position
	_run.add_child(Dust.new(at, SMOKE, 26, 5.0, 0.9))
	_run.add_child(Burst.new(at, FLASH, 16, 7.0, 0.05))


func _on_struck(at: Vector3, size: float) -> void:
	_sounds.play("thud", linear_to_db(size))
	_run.add_child(Burst.new(at, FLASH, roundi(6 + 14 * size), 3.0 + 5.0 * size, 0.05))
	if size > 0.5:
		_run.add_child(Dust.new(at, SOOT, roundi(24 * size), 5.0 * size, 1.1))
