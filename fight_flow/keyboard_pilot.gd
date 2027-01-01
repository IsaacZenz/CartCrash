class_name KeyboardPilot
extends Pilot
## Steers with A and D or the arrow keys, and brakes with S or down. In another seat, A and D lean or
## swing your platform.

## Set while a menu needs the keys.
static var is_resting := false

var _seat: String


## `seat` is from Crew.SEATS.
func _init(seat := Crew.DRIVER) -> void:
	_seat = seat


func drive(cart: Cart) -> void:
	act(cart, _seat, sideways(), is_braking())


## What these keys do in this seat, for you and for friends.
static func act(cart: Cart, seat: String, way: float, is_held: bool) -> void:
	if seat == Crew.DRIVER:
		cart.steer = way
		cart.braking = is_held
	else:
		cart.leans[seat] = way


static func is_braking() -> bool:
	return _held(KEY_S, KEY_DOWN)


## -1 is left, 1 is right.
static func sideways() -> float:
	return float(_held(KEY_D, KEY_RIGHT)) - float(_held(KEY_A, KEY_LEFT))


static func _held(key: Key, other: Key) -> bool:
	return not is_resting and (Input.is_physical_key_pressed(key) or Input.is_physical_key_pressed(other))
