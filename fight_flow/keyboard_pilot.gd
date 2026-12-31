class_name KeyboardPilot
extends Pilot
## Steers with A and D or the arrow keys, and brakes with S or down.


func drive(cart: Cart) -> void:
	cart.steer = float(_held(KEY_D, KEY_RIGHT)) - float(_held(KEY_A, KEY_LEFT))
	cart.braking = _held(KEY_S, KEY_DOWN)


func _held(key: Key, other: Key) -> bool:
	return Input.is_physical_key_pressed(key) or Input.is_physical_key_pressed(other)
