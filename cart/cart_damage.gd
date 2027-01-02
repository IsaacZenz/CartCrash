class_name CartDamage
## Decides what a hit does: which parts wear, which give out, and how much the cart slows. Whatever hurts a
## cart comes through apply() as a Blow. Nothing else wears parts down.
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


## The only way to hurt a cart.
static func apply(blow: Blow) -> Blow.Result:
	return apply_together([blow])


## The same for one hit that several parts of a cart feel. They only come off once all of them felt it.
## `tell` is called in between, for whoever has to hear of the hit before that.
static func apply_together(blows: Array[Blow], tell := Callable()) -> Blow.Result:
	var result := Blow.Result.new()
	# Which blow finished which part. A second one doesn't break it off again.
	var finished := {}
	for blow in blows:
		for index in _wear_down(blow, result):
			if index not in finished:
				finished[index] = blow
	if tell:
		tell.call()
	for index: int in finished:
		result.lost.append(index)
		var blow: Blow = finished[index]
		var break_off := blow.cart.breakage.break_off.bind(index, blow.velocity + blow.along, blow.speed)
		if blow.at_once:
			break_off.call()
		else:
			break_off.call_deferred()
	return result


## How much cutting a part takes until it gives out.
static func left_in(part: CartPart) -> float:
	return part.health * part.strength * part.toughness


## Something solid that isn't a cart stopped it, by this much speed.
func slam(at: Vector3, stop: float, source: String) -> Blow.Result:
	var part := _cart.joins.nearest_part(at)
	var blows: Array[Blow] = [_impact(part, _cart.mass * stop, stop, source)]
	blows.append_array(_tugs([part], stop, stop, source))
	return apply_together(blows)


func check(state: PhysicsDirectBodyState3D, order: Array[int]) -> void:
	var change := state.linear_velocity - _last_velocity
	if order and change.length() > MIN_HIT:
		var contacts := CartContacts.read(_cart, state, order)
		if contacts.total_push > 0.0:
			_take_hit(state, change, contacts)
	_last_velocity = state.linear_velocity
	_last_spin = state.angular_velocity


func _take_hit(state: PhysicsDirectBodyState3D, change: Vector3, contacts: CartContacts) -> void:
	var source := "crash" if contacts.hit_cart else "bump"
	var momentum := _cart.mass * change.length()
	var blows: Array[Blow] = []
	# How much of the hit gets through to the rest of the cart.
	var passed := 0.0
	for touch in contacts.touches:
		var load := momentum * touch.push / contacts.total_push
		if touch.other and touch.other_part >= 0:
			load = minf(load, touch.other.joins.holding_strength(touch.other_part) * EVEN_MATCH)
		passed += minf(load, _cart.joins.holding_strength(touch.part))
		var blow := _impact(touch.part, load, change.length(), source)
		blow.bite = _sharpness(touch)
		blows.append(blow)
	var share := clampf(passed / momentum, MIN_SHARE, 1.0)
	var felt := change * share
	var touched := contacts.touches.map(func(touch: CartContacts.Touch) -> int: return touch.part)
	blows.append_array(_tugs(touched, felt.length(), change.length(), source))

	_cart.hardest_hit = maxf(_cart.hardest_hit, felt.length())
	state.linear_velocity = _last_velocity + felt
	state.angular_velocity = _last_spin + (state.angular_velocity - _last_spin) * share
	apply_together(blows, func() -> void:
		if contacts.hit_cart:
			_cart.crashed.emit(contacts.where, change.length()))


func _sharpness(touch: CartContacts.Touch) -> float:
	return touch.other.parts[touch.other_part].def.sharpness if touch.other and touch.other_part >= 0 else 1.0


func _impact(part: int, load: float, speed: float, source: String) -> Blow:
	var blow := Blow.new(_cart, part, Blow.Kind.IMPACT, source, load, speed)
	blow.velocity = _last_velocity
	return blow


## A sudden stop tugs on everything that wasn't hit directly, including riders.
func _tugs(touched: Array, stop: float, speed: float, source: String) -> Array[Blow]:
	var tugs: Array[Blow] = []
	for index in _cart.parts.size():
		var p := _cart.parts[index]
		if p.attached and p.parent >= 0 and index not in touched:
			var load := _cart.joins.weight_hanging_from(index) * stop
			var tug := Blow.new(_cart, index, Blow.Kind.JOLT, source, load, speed)
			tug.velocity = _last_velocity
			tugs.append(tug)
	return tugs


## Wears down whatever feels this blow, and returns the parts that gave out.
static func _wear_down(blow: Blow, result: Blow.Result) -> Array[int]:
	var parts := blow.cart.parts
	var part := parts[blow.part]
	var load := blow.load * blow.bite
	if blow.kind == Blow.Kind.SMASH and (part.parent < 0 or not part.attached or blow.cart.is_parked):
		return []
	if blow.kind != Blow.Kind.JOLT and not blow.spares_arms:
		blow.cart.riders.check_arm(blow.part, blow.load, blow.velocity)
	var before := part.health
	var gone := false
	match blow.kind:
		Blow.Kind.IMPACT:
			return _wear_down_to_deck(blow.cart, blow.part, load, result)
		Blow.Kind.JOLT:
			gone = part.wear(load)
		Blow.Kind.CUT:
			gone = part.cut(load)
		Blow.Kind.SMASH:
			# A good seat helps against this too.
			var eased := part.seat.keeps_in if part.seat else 1.0
			var takes := left_in(part) * eased
			gone = part.cut(load / eased)
			result.power_left = maxf(load - takes, 0.0) if gone else 0.0
	result.wear += before - part.health
	return [blow.part] if gone else []


## The push travels from the part that was hit through each join to the middle of the cart.
static func _wear_down_to_deck(cart: Cart, index: int, load: float, result: Blow.Result) -> Array[int]:
	var gone: Array[int] = []
	while cart.parts[index].attached and cart.parts[index].parent >= 0:
		var p := cart.parts[index]
		var before := p.health
		if p.wear(load):
			gone.append(index)
		result.wear += before - p.health
		load = minf(load, p.strength)
		index = p.parent
	return gone
