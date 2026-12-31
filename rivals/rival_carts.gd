class_name RivalCarts
## Makes up a rival cart: a starter cart with random junk bolted on.

## How firmly a rival's Little Guy holds on, against 1 for yours. The rival resets every
## run, so without this a duel drags on for about eight crashes.
const LITTLE_GUY_HOLD := 0.55
## Your cart can barely steer at first. Rivals can, or half the runs would miss.
const SEAT := "steering_stool"

## Junk a rival may have bolted on, so no two look quite the same.
const JUNK := [
	["barrel", Vector3(-0.5, 0.48, 0.6), 0],
	["crate", Vector3(0.5, 0.39, 0.6), 0],
	["fridge", Vector3(0, 0.71, 1.75), 2],
	["lid", Vector3(0, 0.95, -1.85), 1],
	["barrel", Vector3(0.52, 0.48, -1.15), 1],
	["crate", Vector3(-0.52, 0.39, -1.15), 1],
]


## Patching up also restores this much wear on the parts that survived (1 is good as new).
const REPAIR := 0.3


## Returns {name, plan}.
static func make(rng: RandomNumberGenerator) -> Dictionary:
	var cart_name := StarterCarts.NAMES[rng.randi() % StarterCarts.NAMES.size()]
	var rows := StarterCarts.rows(cart_name)
	for junk in JUNK:
		# The Lancer's pole is already in the way at the front.
		var blocked: bool = cart_name == "Lancer" and junk[1].z < -1.0
		if not blocked and rng.randf() < 0.4:
			rows.append(junk)
	var plan := PlannedPart.from_rows(rows)
	for part in plan:
		if part.type == "little_guy":
			part.hold = LITTLE_GUY_HOLD
		elif part.type == "stool":
			part.type = SEAT
	return {name = cart_name, plan = plan}
