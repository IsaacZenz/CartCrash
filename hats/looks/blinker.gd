class_name Blinker
extends Node3D
## A lamp that takes turns with others: `count` lamps, and this is number `turn`.

const DIM := 0.12

## Seconds that each one is on.
var pace := 0.7

var _lamp: MeshInstance3D
var _turn: int
var _count: int
var _clock := 0.0


func _init(lamp: MeshInstance3D, turn: int, count: int) -> void:
	_lamp = lamp
	_turn = turn
	_count = count
	add_child(lamp)


func _process(delta: float) -> void:
	_clock += delta
	var is_on := int(_clock / pace) % _count == _turn
	_lamp.material_override.emission_energy_multiplier = 2.2 if is_on else DIM
