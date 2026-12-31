class_name RivalCarts
## Makes up a rival cart: a starter cart with random junk bolted on.

## How firmly a rival's Little Guy holds on, against 1 for yours. The rival resets every
## run, so without this a duel drags on for about eight crashes.
const LITTLE_GUY_HOLD := 0.5
## Your cart can barely steer at first. Rivals can, or half the runs would miss.
const STEERING := "race_wheel"

## What everyone on a rival cart sits on, better after every few rivals you beat. No car seat,
## because then hardly anyone comes off and a duel never ends.
const SEATS: Array[String] = ["bucket", "stool", "chair"]
const RIVALS_PER_SEAT := 2

## Junk a rival may have bolted on, so no two look quite the same.
const JUNK := [
	["barrel", Vector3(-0.5, 0.48, 0.6), 0],
	["crate", Vector3(0.5, 0.39, 0.6), 0],
	["fridge", Vector3(0, 0.71, 1.75), 2],
	["lid", Vector3(0, 0.95, -1.85), 1],
	["barrel", Vector3(0.52, 0.48, -1.15), 1],
	["crate", Vector3(-0.52, 0.39, -1.15), 1],
]


## Returns {name, plan}. `crew` counts the people besides the Little Guy, and `beaten`
## the rivals you beat so far.
static func make(rng: RandomNumberGenerator, crew: int, beaten := 0) -> Dictionary:
	var cart_name := StarterCarts.RIVAL_NAMES[rng.randi() % StarterCarts.RIVAL_NAMES.size()]
	var rows := StarterCarts.rows(cart_name)
	for junk in JUNK:
		# The Lancer's pole is already in the way at the front.
		var blocked: bool = cart_name == "Lancer" and junk[1].z < -1.0
		if not blocked and rng.randf() < 0.4:
			rows.append(junk)
	var plan := PlannedPart.from_rows(rows)
	CrewSeats.fit(plan, crew)
	var seat := SEATS[mini(beaten / RIVALS_PER_SEAT, SEATS.size() - 1)]
	for i in plan.size():
		if plan[i].def().is_seat:
			SeatSwap.change(plan, i, seat)
	for part in plan:
		if part.type == "little_guy":
			part.hold = LITTLE_GUY_HOLD
		elif part.def().is_steering():
			part.type = STEERING
	return {name = cart_name, plan = plan}
