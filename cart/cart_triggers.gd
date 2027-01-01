class_name CartTriggers
## Everything on a cart that a number key fires, and who gets to press the keys. Each works once
## a ride, and is ready again for the next one.

enum State { READY, ACTIVE, USED, LOST }

var _cart: Cart
## In the order of their keys, which doesn't change when one breaks off.
var _parts: Array[CartPart] = []
var _used: Array[CartPart] = []


func _init(cart: Cart) -> void:
	_cart = cart
	_parts.assign(cart.parts.filter(func(p: CartPart) -> bool: return p.def.trigger != "").slice(0, Triggers.MOST))


func all() -> Array[CartPart]:
	return _parts


## The type of the person who fires things, or "" when nobody can. Whoever sits at the control
## panel does. With nobody there it's the driver, and without a panel nothing works.
func operator() -> String:
	var panel := _cart.parts.find_custom(func(p: CartPart) -> bool: return p.attached and p.def.is_control_panel)
	if panel < 0:
		return ""
	for p in _cart.parts:
		if p.attached and Crew.is_passenger(p.type) and p.parent == _cart.parts[panel].parent:
			return p.type
	return "driver" if _cart.has_driver() else ""


## Who fires this one. A weapon on a swivel platform is up to whoever turns it. When nobody does, it is on
## the control panel like everything else.
func who_fires(part: CartPart) -> String:
	var gunner := _cart.swivel.gunner_of(part) if part.def.shot else ""
	return gunner if gunner else operator()


## The number of the first weapon that whoever has this seat can aim and fire, or 0.
func loaded_gun(seat: String) -> int:
	return _parts.find_custom(func(p: CartPart) -> bool:
		return p.def.shot != "" and state(p) == State.READY and _cart.swivel.gunner_of(p) == seat) + 1


func state(part: CartPart) -> State:
	if not part.attached:
		return State.LOST
	if part not in _used:
		return State.READY
	return State.ACTIVE if share_left(part) > 0.0 else State.USED


## How much of its time is left while it works, from 1 to 0.
func share_left(part: CartPart) -> float:
	if part.def.lift > 0.0:
		return _cart.scoops.left(part) / part.def.lift_time
	return _cart.boosters.left(part) / maxf(part.def.burn, 0.01)


## Fires the one with this key, counted from 1. False when it can't.
func pull(number: int) -> bool:
	if number < 1 or number > _parts.size() or state(_parts[number - 1]) != State.READY:
		return false
	var part := _parts[number - 1]
	_used.append(part)
	if part.def.push > 0.0:
		_cart.boosters.light(part)
	if part.def.lift > 0.0:
		_cart.scoops.fling(part)
	_cart.fired.emit(number, part)
	return true
