class_name Spinner
extends Node3D
## Keeps whatever is in it turning around its X axis.

## Turns per second.
var speed: float


func _init(turns: float) -> void:
	speed = turns
	# It turns in _process, so there is nothing to smooth out.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _process(delta: float) -> void:
	rotate_x(-TAU * speed * delta)


## For something that lost its motor.
static func stop_all(model: Node3D) -> void:
	for node in model.find_children("*", "Node3D", true, false):
		if node is Spinner:
			node.set_process(false)
