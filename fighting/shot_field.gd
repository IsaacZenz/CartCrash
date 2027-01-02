class_name ShotField
extends Node3D
## Everything that was fired or thrown in a run. The host calls these functions, and a friend's
## computer calls the same ones through FootReplay.

signal shot(who: int, kind: String, at: Vector3, velocity: Vector3)
signal ended(number: int, at: Vector3)

## In the order they were fired, so both computers have the same numbers.
var all: Array[Shot] = []

var _ground: Ground


func _init(ground: Ground) -> void:
	_ground = ground


func shoot(who: int, kind: String, at: Vector3, velocity: Vector3) -> void:
	var fired := Shot.new(kind, who, at, velocity, _ground)
	add_child(fired)
	all.append(fired)
	shot.emit(who, kind, at, velocity)


## It hit someone or something.
func end(number: int, at: Vector3) -> void:
	all[number].end()
	ended.emit(number, at)
