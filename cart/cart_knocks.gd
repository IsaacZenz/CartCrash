class_name CartKnocks
## What happens when something on a swivel platform is swung into a cart, the other one's or its own.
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
		_knock_thrown(state, i)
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


## Something on our platform touches a person who was thrown off a cart, no matter whose.
func _knock_thrown(state: PhysicsDirectBodyState3D, contact: int) -> void:
	var body := state.get_contact_collider_object(contact) as RigidBody3D
	var ours := _cart.joins.part_of_shape(state.get_contact_local_shape(contact))
	if ours >= 0 and not _cart.is_parked and body and body.get_parent() is Ragdoll:
		var speed := _cart.swivel.speed_at(_cart.parts[ours], state.get_contact_collider_position(contact))
		if speed:
			body.set_deferred("linear_velocity", speed + _cart.linear_velocity)


func _take(other: Cart, theirs: int, ours: int, at: Vector3, speed: Vector3) -> void:
	_cart.crashed.emit(at, speed.length())
	if _chop(other.parts[theirs], _cart, ours, speed):
		other.swivel.go_through(other.parts[theirs])
		return
	var load := _hurt(other, theirs, _cart, ours, speed.length())
	other.swivel.bounce(other.parts[theirs])
	var push := speed.normalized() * load * SHOVE
	shove.call_deferred(_cart, push, at)
	shove.call_deferred(other, -push, at)


## The same within one cart, which doesn't move it. It isn't the crash either. True when the swing
## goes on.
static func bump(cart: Cart, swung: int, struck: int, at: Vector3, speed: Vector3) -> bool:
	cart.bumped.emit(at, speed.length())
	if _chop(cart.parts[swung], cart, struck, speed):
		return true
	_hurt(cart, swung, cart, struck, speed.length())
	return false


## An axe takes off what it hits, if that isn't too strong. What holds is hurt like by any other swing.
static func _chop(with: CartPart, to: Cart, index: int, speed: Vector3) -> bool:
	var struck := to.parts[index]
	if with.def.chops <= 0.0 or struck.parent < 0:
		return false
	# A good seat helps against this too.
	var power := with.def.chops * speed.length() / (struck.seat.keeps_in if struck.seat else 1.0)
	if power < struck.health * struck.strength * struck.toughness:
		return false
	to.riders.check_arm(index, power, to.linear_velocity)
	struck.cut(power)
	to.breakage.break_off.call_deferred(index, to.linear_velocity + speed, speed.length())
	return true


## Both sides feel the same knock, and neither can push harder than its weakest join holds.
static func _hurt(from: Cart, swung: int, to: Cart, struck: int, speed: float) -> float:
	var load := minf(speed * WEIGHT, from.joins.holding_strength(swung) * CartDamage.EVEN_MATCH)
	var back := minf(load, to.joins.holding_strength(struck))
	from.damage.strike(swung, back, from.linear_velocity, speed)
	to.damage.strike(struck, load * from.parts[swung].def.sharpness, to.linear_velocity, speed)
	return load


## Not during the step, or CartDamage would take it for one more hit.
static func shove(cart: Cart, push: Vector3, at: Vector3) -> void:
	if not cart.freeze:
		cart.apply_impulse(push, at - cart.global_position)
		cart.damage.expect(cart.linear_velocity + push / cart.mass)
