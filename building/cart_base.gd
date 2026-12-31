class_name CartBase
## The base of a cart: the first pieces of its plan, which are all of one kind. A cart always has
## one, so a new base takes the place of the old one and everything on it stays where it is.


## The middle piece never breaks off, so it says which base this is.
static func def_of(plan: Array[PlannedPart]) -> PartDef:
	return plan[0].def()


## Why this base can't go under the cart, or "" when it can.
static func problem(plan: Array[PlannedPart], type: String) -> String:
	return "Your cart already has this base" if plan[0].type == type else WeightLimit.problem(plan, type)


## Puts another base under the cart, good as new.
static func change(plan: Array[PlannedPart], type: String) -> void:
	for piece in plan.slice(0, Blueprint.DECK_PIECES):
		piece.type = type
		piece.tilt = Vector3.ZERO
		piece.health = 1.0
		piece.hold = 1.0


## The pieces of a base that isn't under a cart yet.
static func pieces(type: String) -> Array[PlannedPart]:
	var plan := PlannedPart.from_rows(StarterCarts.BASE.slice(0, Blueprint.DECK_PIECES))
	change(plan, type)
	return plan
