class_name BlankCart
## What is left of a cart when everything on it is sold: the base, and free seats with the same
## people on them. Without those you couldn't ride.


static func of(plan: Array[PlannedPart]) -> Array[PlannedPart]:
	var deck := Blueprint.DECK_PIECES
	var blank := PlannedPart.copy(plan.slice(0, deck))
	var rows := StarterCarts.BASE
	var kept := range(deck, rows.size()).filter(func(i: int) -> bool:
		return PartLibrary.find(rows[i][0]).role != PartDef.Role.WHEEL)
	for part in PlannedPart.from_rows(kept.map(func(i: int) -> Array: return rows[i])):
		# The rows of the wheels are gone, so the others moved up.
		if part.parent >= deck:
			part.parent = deck + kept.find(part.parent)
		blank.append(part)
	CrewSeats.fit_seats(blank, _seats_in(plan))
	for part in blank:
		if part.def().role == PartDef.Role.RIDER:
			_keep_hold(part, plan[PlanTree.find_type(plan, part.type)])
	return blank


## False when there is nothing on the cart that selling would take off.
static func can_clear(plan: Array[PlannedPart]) -> bool:
	return _types(plan) != _types(of(plan))


## Returns false when there was nothing to sell. `shop` may be null.
static func sell(plan: Array[PlannedPart], shop: Shop) -> bool:
	if not can_clear(plan):
		return false
	if shop:
		Materials.add(shop.pile, Sale.worth(shop, going(plan)))
	plan.assign(of(plan))
	return true


## Everything the shopkeeper would take.
static func going(plan: Array[PlannedPart]) -> Array[String]:
	var types: Array[String] = []
	for part in plan.slice(Blueprint.DECK_PIECES):
		if part.def().role != PartDef.Role.RIDER:
			types.append(part.type)
	return types


static func _seats_in(plan: Array[PlannedPart]) -> Array[String]:
	var seats: Array[String] = []
	seats.assign(Crew.SEATS.filter(func(who: String) -> bool: return PlanTree.find_type(plan, who) >= 0))
	return seats


## Selling the cart doesn't make anybody feel better.
static func _keep_hold(rider: PlannedPart, before: PlannedPart) -> void:
	rider.id = before.id
	rider.health = before.health
	rider.hold = before.hold


static func _types(plan: Array[PlannedPart]) -> Array:
	var types := plan.map(func(part: PlannedPart) -> String: return part.type)
	types.sort()
	return types
