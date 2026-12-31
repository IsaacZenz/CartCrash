class_name CartKnocks
## What happens to this cart when something on the other one's swivel platform is swung into it.
## Physics only knows how fast whole carts move, so it would hardly notice the swing by itself.

## Kilograms behind a swing: the friend, the platform and what is on it all lend some weight.
const WEIGHT := 130.0
## How much of a knock shoves both carts. The rest goes into what gets hit.
const SHOVE := 0.25

var _cart: Cart


func _init(cart: Cart) -> void:
	_cart = cart


func feel(state: PhysicsDirectBodyState3D) -> void:
	for i in state.get_contact_count():
		var other := state.get_contact_collider_object(i) as Cart
		if not other or other.is_parked:
			continue
		var theirs := other.joins.part_of_shape(state.get_contact_collider_shape(i))
		var ours := _cart.joins.part_of_shape(state.get_contact_local_shape(i))
		if theirs < 0 or ours < 0 or not _cart.parts[ours].attached:
			continue
		var at := state.get_contact_collider_position(i)
		var speed := other.swivel.speed_at(other.parts[theirs], at)
		if speed:
			_take(other, theirs, ours, at, speed)
			# It bounced off, so it can't hit anything else in this step.
			return


## Both sides feel the same knock, and neither can push harder than its weakest join holds.
func _take(other: Cart, theirs: int, ours: int, at: Vector3, speed: Vector3) -> void:
	var load := minf(speed.length() * WEIGHT, other.joins.holding_strength(theirs) * CartDamage.EVEN_MATCH)
	var sharpness := other.parts[theirs].def.sharpness
	other.swivel.bounce()
	other.damage.strike(theirs, minf(load, _cart.joins.holding_strength(ours)), other.linear_velocity, speed.length())
	_cart.damage.strike(ours, load * sharpness, _cart.linear_velocity, speed.length())
	var shove := speed.normalized() * load * SHOVE
	_shove.call_deferred(_cart, shove, at)
	_shove.call_deferred(other, -shove, at)
	_cart.crashed.emit(at, speed.length())


## After the step, or CartDamage would take it for one more hit.
static func _shove(cart: Cart, push: Vector3, at: Vector3) -> void:
	if not cart.freeze:
		cart.apply_impulse(push, at - cart.global_position)
		cart.damage.expect(cart.linear_velocity + push / cart.mass)
