class_name PatchUp
## Turns what is left of a cart into its next plan. Broken parts stay gone, except that the
## deck, wheels and seats come back as basic parts, which are free.

## How much wear is repaired on the parts that survived (1 is good as new).
const REPAIR := 0.3
const MOST_CROOKED := 0.06

var plan: Array[PlannedPart] = []
## Names of the parts that were added.
var added: Array[String] = []

var _cart: Cart
var _rng: RandomNumberGenerator


static func of(cart: Cart, rng: RandomNumberGenerator) -> PatchUp:
	var patch := PatchUp.new()
	patch._cart = cart
	patch._rng = rng
	patch._keep_survivors()
	return patch


func _keep_survivors() -> void:
	var kept := range(_cart.parts.size()).filter(_stays)
	for i: int in kept:
		plan.append(_next_version(_cart.parts[i]))
		plan[-1].parent = kept.find(_cart.parts[i].parent)
	# A seat whose support broke off needs a new place. It has no parent any more.
	for i in range(1, plan.size()):
		if plan[i].parent < 0:
			FreeSpot.give(plan, i)


## A free part only comes back if what held it is still there. People and their seats
## always come back.
func _stays(index: int) -> bool:
	var part := _cart.parts[index]
	if part.attached or part.is_rider() or index == 0:
		return true
	if part.def.basic_version == "":
		return false
	return _has_rider(index) or _stays(part.parent)


func _has_rider(seat: int) -> bool:
	return _cart.parts.any(func(p: CartPart) -> bool: return p.is_rider() and p.parent == seat)


func _next_version(old: CartPart) -> PlannedPart:
	var part := PlannedPart.new()
	part.type = old.type
	# A swivel platform starts every run facing the way it was built.
	part.at = old.rest_at
	part.tilt = old.rest_tilt
	part.hold = old.hold
	if old.is_rider():
		# A loosened rider stays as loose as they were, and a thrown one climbs back on.
		part.health = old.health if old.attached else 1.0
	elif old.attached:
		part.health = minf(old.health + REPAIR, 1.0)
	else:
		part.type = old.def.basic_version
		# A wheel only leans. If it also pointed sideways, the cart would never go straight.
		part.tilt += _crooked() * (Vector3.BACK if old.is_wheel() else Vector3.ONE)
		added.append(old.def.basic_version)
	return part


func _crooked() -> Vector3:
	var most := MOST_CROOKED
	return Vector3(_rng.randf_range(-most, most), _rng.randf_range(-most, most), _rng.randf_range(-most, most))
