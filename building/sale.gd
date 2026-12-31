class_name Sale
## What the shopkeeper would give for a part of the cart, together with what hangs from it.


## Why it can't be sold, or "" when it can.
static func problem(plan: Array[PlannedPart], index: int) -> String:
	if index < Blueprint.DECK_PIECES:
		return "That can't come off the cart"
	if plan[index].type == DriverSeat.FREE:
		return "You need that one to drive"
	if PlanTree.carries_rider(plan, index):
		return "Someone is sitting on that"
	return ""


## The parts that would go. Taking off the steering wheel leaves what is stuck to it, because
## the free one comes in its place.
static func types(plan: Array[PlannedPart], index: int) -> Array[String]:
	var going: Array[String] = [plan[index].type]
	if not plan[index].def().is_steering():
		for i in PlanTree.hanging_from(plan, index).slice(1):
			going.append(plan[i].type)
	return going


static func worth(shop: Shop, going: Array[String]) -> Dictionary:
	var total := {}
	for type in going:
		Materials.add(total, shop.sale_value(type))
	return total
