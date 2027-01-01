class_name RivalCarts
## Makes up a rival cart: a starter cart with random junk bolted on.

## How firmly a rival's Little Guy holds on, against 1 for yours. The rival resets every
## run, so without this a duel drags on for about eight crashes.
const LITTLE_GUY_HOLD := 0.5
## Your cart can barely steer at first. Rivals can, or half the runs would miss. The first ones do
## it without electronics.
const STEERING := "race_wheel"
const PLAIN_STEERING := "ship_wheel"
## Makes up for the plain one.
const DRIVER_SKILL := 1.8

## What everyone on a rival cart sits on, better after every few rivals you beat. No car seat,
## because then hardly anyone comes off and a duel never ends.
const SEATS: Array[String] = ["bucket", "stool", "chair"]
const RIVALS_PER_SEAT := 2

## How much of a rival's loose scrap is electrical: hardly any for the first one, and more with each
## rival you beat, until it is the most.
const LEAST_ELECTRICAL := 0.04
const MOST_ELECTRICAL := 0.3
const RIVALS_TO_MOST := 10
## Rivals beaten before they have parts that take electrical scrap to make.
const ELECTRIC_PARTS_FROM := 3

## Junk a rival may have bolted on, so no two look quite the same. Each spot has a few parts to pick
## from, about as heavy and strong as each other, then where its underside is and what it is on.
const JUNK := [
	[["barrel", "television"], Vector3(-0.5, 0.11, 0.6), 0],
	[["crate", "disco_ball"], Vector3(0.5, 0.11, 0.6), 0],
	[["door", "fridge"], Vector3(0, 0.11, 1.75), 2],
	[["lid", "stop_sign"], Vector3(0, 0.57, -1.85), 1],
	[["barrel", "television"], Vector3(0.52, 0.11, -1.15), 1],
	[["crate", "disco_ball"], Vector3(-0.52, 0.11, -1.15), 1],
]
## How many of those spots, from the first, a cart with a trick has free.
const BESIDE_TRICK := 2


## Returns {name, plan}. `crew` counts the people besides the Little Guy, and `beaten`
## the rivals you beat so far. `only` asks for this starter cart, and `trick` for one from RivalTricks.
static func make(rng: RandomNumberGenerator, crew: int, beaten := 0, only := "", trick := "") -> Dictionary:
	var cart_name := StarterCarts.RIVAL_NAMES[rng.randi() % StarterCarts.RIVAL_NAMES.size()]
	if only:
		cart_name = only
	var rows := RivalTricks.rows(trick) if trick else StarterCarts.rows(cart_name)
	# What a trick needs is where the rest of the junk would go.
	for junk: Array in JUNK.slice(0, BESIDE_TRICK) if trick else JUNK:
		# The Lancer's pole is already in the way at the front.
		var blocked: bool = not trick and cart_name == "Lancer" and junk[1].z < -1.0
		if not blocked and rng.randf() < 0.4:
			var types: Array = junk[0].filter(func(kind: String) -> bool: return _fits_time(kind, beaten))
			var type: String = types[rng.randi() % types.size()]
			var up := Vector3.UP * PartLibrary.find(type).size.y / 2.0
			rows.append([type, junk[1] + up, junk[2]])
	var plan := PlannedPart.from_rows(rows)
	if trick:
		cart_name = trick.capitalize()
		RivalTricks.finish(plan, trick)
	CrewSeats.fit(plan, crew)
	var seat := SEATS[mini(beaten / RIVALS_PER_SEAT, SEATS.size() - 1)]
	for i in plan.size():
		if plan[i].def().is_seat:
			SeatSwap.change(plan, i, seat)
	for part in plan:
		if part.type == "little_guy":
			part.hold = RivalTricks.HOLD.get(trick, LITTLE_GUY_HOLD)
		elif part.def().is_steering():
			part.type = STEERING if _fits_time(STEERING, beaten) else PLAIN_STEERING
	return {name = cart_name, plan = plan}


static func electrical_share(beaten: int) -> float:
	return lerpf(LEAST_ELECTRICAL, MOST_ELECTRICAL, minf(float(beaten) / RIVALS_TO_MOST, 1.0))


static func _fits_time(type: String, beaten: int) -> bool:
	return beaten >= ELECTRIC_PARTS_FROM or not PartLibrary.find(type).cost.has("electrical")
