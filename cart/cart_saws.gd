class_name CartSaws
## Wears down whatever part of this cart a saw on the other one leans against, for as long as they
## touch. An ordinary hit is up to CartDamage. People are left alone: a saw only scares them.

## Seconds between two showers of sparks.
const SPARKS_EVERY := 0.1
## How hard a part that is sawn off gets thrown, in m/s.
const TOSS := 3.0
## What turns with a wheel cuts at its best from this speed on, in m/s.
const FULL_SPEED := 8.0

var _cart: Cart
var _since_sparks := 0.0


func _init(cart: Cart) -> void:
	_cart = cart


func feel(state: PhysicsDirectBodyState3D) -> void:
	_since_sparks += state.step
	# A saw may touch the same part in several places, which doesn't make it cut faster.
	var bites := {}
	for i in state.get_contact_count():
		var other := state.get_contact_collider_object(i) as Cart
		if not other:
			continue
		var index := _cart.joins.part_of_shape(state.get_contact_local_shape(i))
		var bite := bite_of(other, other.joins.part_of_shape(state.get_contact_collider_shape(i)))
		if bite <= 0.0 or not _can_cut(index):
			continue
		bites[index] = maxf(bites.get(index, 0.0), bite)
		if _since_sparks > SPARKS_EVERY:
			_since_sparks = 0.0
			_cart.sawed.emit(state.get_contact_collider_position(i))
	for index: int in bites:
		if _cart.parts[index].cut(bites[index] * state.step):
			# Changing shapes has to wait until the physics step is over.
			_cart.breakage.break_off.call_deferred(index, state.linear_velocity, TOSS)


## How fast this part of a cart cuts right now.
static func bite_of(cart: Cart, index: int) -> float:
	if index < 0 or cart.is_parked:
		return 0.0
	var part := cart.parts[index]
	if CartHubs.is_on_wheel(cart, part):
		return part.def.cuts * clampf(cart.linear_velocity.length() / FULL_SPEED, 0.0, 1.0)
	return part.def.cuts


func _can_cut(index: int) -> bool:
	return index >= 0 and _cart.parts[index].parent >= 0 and not _cart.parts[index].is_rider()
