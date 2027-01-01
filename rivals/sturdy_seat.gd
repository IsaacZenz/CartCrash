class_name SturdySeat
## For a rival's Little Guy who sits up high or right at the front, where every bump reaches them first:
## a car seat with a belt, and a firm join under it. It takes a good hit to get them off, not just any.

const SEAT := "car_seat"
## Higher above the middle of the deck than this, or further to the front, in metres.
const HIGH := 0.5
const FRONT := -0.7
## The least that whatever they sit on up there can take.
const JOIN := 1600.0
## How firmly they hold on at least, against 1 for yours.
const HOLD := 0.42


static func is_needed(plan: Array[PlannedPart]) -> bool:
	var at := plan[_seat(plan)].at
	return at.y > HIGH or at.z < FRONT


static func give(plan: Array[PlannedPart]) -> void:
	var little := plan[PlanTree.find_type(plan, "little_guy")]
	little.hold = maxf(little.hold, HOLD)
	SeatSwap.change(plan, little.parent, SEAT)
	var under := plan[little.parent].parent
	while under >= Blueprint.DECK_PIECES:
		plan[under].hold = maxf(1.0, JOIN / plan[under].def().strength)
		under = plan[under].parent


static func _seat(plan: Array[PlannedPart]) -> int:
	return plan[PlanTree.find_type(plan, "little_guy")].parent
