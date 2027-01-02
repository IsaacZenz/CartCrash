class_name CartRiders
## Everything that happens to people on a cart: thrown, tipped out, or missing an arm.

## Force on a seated driver that pulls an arm off.
const ARM_FORCE := 125.0
## How high people fly. Higher is sillier.
const PERSON_LIFT := 0.75
## Seconds upside down before everyone without a belt falls out.
const FLIP_TIME := 0.35

var _cart: Cart
var _flipped_for := 0.0


func _init(cart: Cart) -> void:
	_cart = cart


func throw(p: CartPart, before: Vector3, violence: float) -> void:
	var lift := Vector3.UP * violence * PERSON_LIFT
	release(p, _cart.global_transform.translated_local(p.at), before * 0.85 + lift)


## Turns a rider who has come off into a floppy body.
func release(p: CartPart, from: Transform3D, velocity: Vector3) -> void:
	var missing: Array[String] = []
	if p.type == "driver":
		missing = _cart.arms_off
	var ragdoll := Ragdoll.new(p.def, p.team, p.is_little_guy(), missing)
	ragdoll.part = p
	_cart.get_parent().add_child(ragdoll)
	ragdoll.limb_popped.connect(func(at: Vector3, limb: String) -> void: _cart.limb_lost.emit(at, limb))
	ragdoll.throw(from, velocity)
	_cart.rider_lost.emit(_cart, p.is_little_guy(), ragdoll)


## Counts when this rider came off, in steps of the physics. Two carts often throw theirs in the very same step.
## Then whoever was pushed furthest past what they or their seat could take, came off a moment earlier.
func when_off(p: CartPart) -> float:
	var past := maxf(-p.health, 0.0)
	while p.parent >= 0:
		p = _cart.parts[p.parent]
		past = maxf(past, -p.health)
	return Engine.get_physics_frames() + 1.0 / (1.0 + past)


func spill_if_flipped(delta: float) -> void:
	_flipped_for = _flipped_for + delta if _cart.global_basis.y.y < 0.1 else 0.0
	if _flipped_for > FLIP_TIME:
		for i in _cart.parts.size():
			var p := _cart.parts[i]
			if p.attached and p.is_rider() and not (p.seat and p.seat.has_belt):
				_cart.breakage.break_off(i, _cart.linear_velocity, 0.0)


## Pulls an arm off if this hit landed on the driver hard enough.
func check_arm(index: int, load: float, velocity: Vector3) -> void:
	var p := _cart.parts[index]
	if p.type == "driver" and p.attached and load > ARM_FORCE and _cart.arms_off.is_empty():
		_lose_arm.call_deferred(p, velocity)


func _lose_arm(p: CartPart, velocity: Vector3) -> void:
	if not p.attached or not _cart.arms_off.is_empty():
		return
	var up := Vector3(randf_range(-2, 2), randf_range(5, 8), randf_range(-2, 2))
	tear_arm(p, ["l", "r"].pick_random(), velocity * 0.4 + up)


func tear_arm(p: CartPart, side: String, velocity: Vector3) -> void:
	_cart.arms_off.append("arm_" + side)
	p.visual.take_off(["arm_" + side, "hand_" + side])
	p.visual.sit()
	var arm := LooseArm.new(p.def, p.team, side)
	_cart.get_parent().add_child(arm)
	arm.throw(_cart.global_transform.translated_local(p.at), velocity)
	_cart.arm_torn.emit(arm)
	_cart.limb_lost.emit(_cart.to_global(p.at), "arm_" + side)
