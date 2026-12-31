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

## Junk a rival may have bolted on, so no two look quite the same. Each spot has a few parts to pick
## from, about as heavy and strong as each other, then where its underside is and what it is on.
const JUNK := [
	[["barrel", "television"], Vector3(-0.5, 0.11, 0.6), 0],
	[["crate", "disco_ball"], Vector3(0.5, 0.11, 0.6), 0],
	[["fridge"], Vector3(0, 0.11, 1.75), 2],
	[["lid", "stop_sign"], Vector3(0, 0.57, -1.85), 1],
	[["barrel", "television"], Vector3(0.52, 0.11, -1.15), 1],
	[["crate", "disco_ball"], Vector3(-0.52, 0.11, -1.15), 1],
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
			var type: String = junk[0][rng.randi() % junk[0].size()]
			var up := Vector3.UP * PartLibrary.find(type).size.y / 2.0
			rows.append([type, junk[1] + up, junk[2]])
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
