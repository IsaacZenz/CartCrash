class_name RivalPilot
extends AimingPilot
## The rival's driver. Aims for you, and fires what is on their cart, once a ride like you: a cannon or
## a harpoon when it points at you, an engine for the last stretch, and a scoop when the carts meet.

## Metres between the carts. Any closer, and a shot would hit at the same time as the cart.
const FARTHEST_SHOT := 34.0
const NEAREST_SHOT := 9.0
## They fire when they would miss the middle of your cart by less than this, in metres.
const GOOD_ENOUGH := 0.9
const ENGINE_FROM := 45.0
const SCOOP_FROM := 4.6


func drive(cart: Cart) -> void:
	super(cart)
	var all := cart.triggers.all()
	if all.is_empty() or not cart.has_driver():
		return
	for i in all.size():
		if cart.triggers.state(all[i]) == CartTriggers.State.READY and _is_time(cart, all[i], _target):
			cart.triggers.pull(i + 1)


static func _is_time(cart: Cart, part: CartPart, target: Cart) -> bool:
	var gap := cart.global_position.distance_to(target.global_position)
	if part.def.lift > 0.0:
		return gap < SCOOP_FROM
	if part.def.push > 0.0:
		return gap < ENGINE_FROM and _off_by(cart, part, target, gap) < GOOD_ENOUGH * 2.0
	return gap < FARTHEST_SHOT and gap > NEAREST_SHOT and _off_by(cart, part, target, gap) < GOOD_ENOUGH


## How far beside your cart it points, in metres.
static func _off_by(cart: Cart, part: CartPart, target: Cart, gap: float) -> float:
	var place := PartHits.place(cart, part)
	var speed := ShellKind.find(part.def.shot).speed if part.def.shot else cart.linear_velocity.length()
	var closing := target.linear_velocity - cart.linear_velocity
	# Both keep going while the shot is on its way.
	var there := target.global_position + closing * gap / (speed + closing.length())
	var aim := place.affine_inverse() * there
	return absf(aim.x) if aim.z < 0.0 else INF
