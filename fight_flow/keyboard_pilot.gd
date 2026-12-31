class_name KeyboardPilot
extends Pilot
## Steers with A and D or the arrow keys, and brakes with S or down.


func drive(cart: Cart) -> void:
	cart.steer = sideways()
	cart.braking = _held(KEY_S, KEY_DOWN)


## -1 is left, 1 is right.
static func sideways() -> float:
	return float(_held(KEY_D, KEY_RIGHT)) - float(_held(KEY_A, KEY_LEFT))


static func _held(key: Key, other: Key) -> bool:
	return Input.is_physical_key_pressed(key) or Input.is_physical_key_pressed(other)
