class_name PracticeCart
## The very first rival, whom new players learn on: a bare cart with nothing in front, and a
## Little Guy who hardly holds on.

const NAME := "Practice"
## How firmly their Little Guy holds on, against 1 for yours.
const HOLD := 0.2


static func is_for(level: Level) -> bool:
	return level.number == 0


## Returns {name, plan, trick}, like LevelCarts.
static func make(crew: int) -> Dictionary:
	var plan := PlannedPart.from_rows(StarterCarts.BASE)
	CrewSeats.fit(plan, crew)
	for part in plan:
		if part.type == "little_guy":
			part.hold = HOLD
		elif part.def().is_steering():
			part.type = RivalCarts.PLAIN_STEERING
	return {name = NAME, plan = plan, trick = ""}
