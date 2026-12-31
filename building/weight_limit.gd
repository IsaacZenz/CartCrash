class_name WeightLimit
## How much a cart's base can hold. Nothing goes on that would put it over the limit.
##
## A cart can still be over it: one saved before there were limits, or one that a friend's seat
## was added to. Such a cart keeps everything and can ride. It just can't get any heavier.

## Weights are sums of fractions, so they are never exactly equal.
const ROUNDING := 0.01


## What is stuck on the base, in kilograms. The base itself and the people don't count.
static func load_of(plan: Array[PlannedPart]) -> float:
	var total := 0.0
	for part in plan.slice(Blueprint.DECK_PIECES):
		if part.def().role != PartDef.Role.RIDER:
			total += part.def().mass
	return total


static func limit_of(plan: Array[PlannedPart]) -> float:
	return CartBase.def_of(plan).holds


## Why this new part is too much for the cart, or "" when it isn't. Changing the base, the
## steering wheel or a seat takes the old one off first, and a second control panel only moves
## the first. `onto` is the part it goes on.
static func problem(plan: Array[PlannedPart], type: String, onto := -1) -> String:
	var def := PartLibrary.find(type)
	var over_now := load_of(plan) - limit_of(plan)
	var over := over_now
	if def.is_base():
		over += limit_of(plan) - def.holds
	elif def.is_steering():
		over += def.mass - plan[DriverSeat.find_wheel(plan)].def().mass
	elif SeatSwap.is_swap(plan, type, onto):
		over += def.mass - plan[DriverSeat.seat_of(plan, onto)].def().mass
	elif not def.is_control_panel or ControlSeat.find(plan) < 0:
		over += def.mass
	if over <= maxf(over_now, 0.0) + ROUNDING:
		return ""
	var too_much := ceili(over - ROUNDING)
	if def.is_base():
		return "Your cart is %d kg too heavy for this base" % too_much
	return "Too heavy: %d kg more than your base can hold" % too_much
