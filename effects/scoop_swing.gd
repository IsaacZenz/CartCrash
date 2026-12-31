class_name ScoopSwing
extends Node
## Swings a scoop up, holds it there for a moment and lets it sink back. Removes itself afterwards.

const UP := 1.3
const HOLD := 0.5
const SINK := 0.9

var _part: CartPart
var _age := 0.0


func _init(part: CartPart) -> void:
	_part = part


func _process(delta: float) -> void:
	_age += delta
	var rise := _part.def.lift_time
	var share := minf(_age / rise, 1.0) - smoothstep(rise + HOLD, rise + HOLD + SINK, _age)
	var arms: Node3D = _part.visual.get_node("Arms")
	arms.rotation.x = share * UP
	if _age > rise + HOLD + SINK:
		queue_free()
