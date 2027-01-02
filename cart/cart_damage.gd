class_name CartDamage
## Decides what a hit does: which parts wear, which give out, and how much the cart slows.
##
## Two carts always feel the same force, and neither can push harder than the weaker of
## the two parts that touch can hold. So the stronger part wins, and weak parts work as
## a crumple zone.

## A hit smaller than this speed change (m/s) can't break anything.
const MIN_HIT := 0.9
## However weak the parts in front are, at least this share of a hit slows the cart.
const MIN_SHARE := 0.3
## Joins this close in strength both wear when they meet.
const EVEN_MATCH := 1.25

var _cart: Cart
var _last_velocity := Vector3.ZERO
var _last_spin := Vector3.ZERO


func _init(cart: Cart) -> void:
	_cart = cart


## Tells the cart about a speed change that isn't a hit.
func expect(velocity: Vector3) -> void:
	_last_velocity = velocity


## How fast the cart went before whatever it just touched slowed it.
func speed_before() -> Vector3:
	return _last_velocity


## A blow to one part that the cart's own speed has nothing to do with. `violence` is how fast it
## came in, in m/s.
func strike(index: int, load: float, velocity: Vector3, violence: float) -> void:
	var worn_out: Array[int] = []
	_wear_down_to_deck(index, load, worn_out)
	_cart.riders.check_arm(index, load, velocity)
	for gone in worn_out:
		_cart.breakage.break_off.call_deferred(gone, velocity, violence)


## Something solid that isn't a cart stopped it, by this much speed.
func slam(at: Vector3, stop: float) -> void:
	var touch := CartContacts.Touch.new()
	touch.part = _cart.joins.nearest_part(at)
	touch.push = 1.0
	var contacts := CartContacts.new()
	contacts.touches.append(touch)
	contacts.total_push = 1.0
	var worn_out: Array[int] = []
	_wear_struck_parts(contacts, _cart.mass * stop, worn_out)
	_tug_other_parts(contacts, stop, worn_out)
	for index in worn_out:
		_cart.breakage.break_off.call_deferred(index, _last_velocity, stop)


func check(state: PhysicsDirectBodyState3D, order: Array[int]) -> void:
	var change := state.linear_velocity - _last_velocity
	if order and change.length() > MIN_HIT:
		var contacts := CartContacts.read(_cart, state, order)
		if contacts.total_push > 0.0:
			_take_hit(state, change, contacts)
	_last_velocity = state.linear_velocity
	_last_spin = state.angular_velocity


func _take_hit(state: PhysicsDirectBodyState3D, change: Vector3, contacts: CartContacts) -> void:
	var worn_out: Array[int] = []
	var momentum := _cart.mass * change.length()
	var passed := _wear_struck_parts(contacts, momentum, worn_out)
	var share := clampf(passed / momentum, MIN_SHARE, 1.0)
	var felt := change * share
	_tug_other_parts(contacts, felt.length(), worn_out)

	_cart.hardest_hit = maxf(_cart.hardest_hit, felt.length())
	state.linear_velocity = _last_velocity + felt
	state.angular_velocity = _last_spin + (state.angular_velocity - _last_spin) * share
	if contacts.hit_cart:
		_cart.crashed.emit(contacts.where, change.length())
	for index in worn_out:
		# Changing shapes has to wait until the physics step is over.
		_cart.breakage.break_off.call_deferred(index, _last_velocity, change.length())


## Returns how much of the hit gets through to the rest of the cart.
func _wear_struck_parts(contacts: CartContacts, momentum: float, worn_out: Array[int]) -> float:
	var passed := 0.0
	for touch in contacts.touches:
		var load := momentum * touch.push / contacts.total_push
		if touch.other and touch.other_part >= 0:
			load = minf(load, touch.other.joins.holding_strength(touch.other_part) * EVEN_MATCH)
		passed += minf(load, _cart.joins.holding_strength(touch.part))
		_cart.riders.check_arm(touch.part, load, _last_velocity)
		_wear_down_to_deck(touch.part, load * _sharpness(touch), worn_out)
	return passed


func _sharpness(touch: CartContacts.Touch) -> float:
	return touch.other.parts[touch.other_part].def.sharpness if touch.other and touch.other_part >= 0 else 1.0


## The push travels from the part that was hit through each join to the middle of the cart.
func _wear_down_to_deck(index: int, load: float, worn_out: Array[int]) -> void:
	while _cart.parts[index].attached and _cart.parts[index].parent >= 0:
		var p := _cart.parts[index]
		if p.wear(load) and index not in worn_out:
			worn_out.append(index)
		load = minf(load, p.strength)
		index = p.parent


## A sudden stop tugs on everything that wasn't hit directly, including riders.
func _tug_other_parts(contacts: CartContacts, stop: float, worn_out: Array[int]) -> void:
	var touched := contacts.touches.map(func(touch: CartContacts.Touch) -> int: return touch.part)
	for index in _cart.parts.size():
		var p := _cart.parts[index]
		if p.attached and p.parent >= 0 and index not in touched:
			if p.wear(_cart.joins.weight_hanging_from(index) * stop) and index not in worn_out:
				worn_out.append(index)
