class_name RivalCarts
## Mans a rival's cart, and makes up a plain one: a starter cart with random junk bolted on. The ones
## you meet are in CartBook.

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

## Returns {name, plan}. `crew` counts the people besides the Little Guy, and `beaten`
## the rivals you beat so far.
static func make(rng: RandomNumberGenerator, crew: int, beaten := 0) -> Dictionary:
	var cart_name := StarterCarts.RIVAL_NAMES[rng.randi() % StarterCarts.RIVAL_NAMES.size()]
	var rows := StarterCarts.rows(cart_name)
	for junk: Array in JUNK:
		# The Lancer's pole is already in the way at the front.
		var blocked: bool = cart_name == "Lancer" and junk[1].z < -1.0
		if not blocked and rng.randf() < 0.4:
			var types: Array = junk[0].filter(func(kind: String) -> bool: return _fits_time(kind, beaten))
			var type: String = types[rng.randi() % types.size()]
			var up := Vector3.UP * PartLibrary.find(type).size.y / 2.0
			rows.append([type, junk[1] + up, junk[2]])
	var plan := PlannedPart.from_rows(rows)
	man(plan, crew, beaten)
	return {name = cart_name, plan = plan}


## Gets the crew aboard, on the seats and with the steering wheel they have by now. `hold` is how
## firmly the Little Guy sits, and `little_seat` gives them a better seat than the others.
static func man(plan: Array[PlannedPart], crew: int, beaten: int, hold := LITTLE_GUY_HOLD, little_seat := "") -> void:
	CrewSeats.fit(plan, crew)
	var seat := SEATS[mini(beaten / RIVALS_PER_SEAT, SEATS.size() - 1)]
	for i in plan.size():
		if plan[i].def().is_seat:
			SeatSwap.change(plan, i, seat)
	for part in plan:
		if part.type == "little_guy":
			part.hold = hold
		elif part.def().is_steering():
			part.type = STEERING if _fits_time(STEERING, beaten) else PLAIN_STEERING
	if little_seat:
		SeatSwap.change(plan, plan[PlanTree.find_type(plan, "little_guy")].parent, little_seat)


static func electrical_share(beaten: int) -> float:
	return lerpf(LEAST_ELECTRICAL, MOST_ELECTRICAL, minf(float(beaten) / RIVALS_TO_MOST, 1.0))


static func _fits_time(type: String, beaten: int) -> bool:
	return beaten >= ELECTRIC_PARTS_FROM or not PartLibrary.find(type).cost.has("electrical")
