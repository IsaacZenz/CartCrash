class_name Target
## Where the held part would go when you point at a part of the cart, and what is wrong with
## that spot.

## Index of the part it would be stuck to, or -1 for nothing.
var onto := -1
## Measured from the middle of the deck.
var spot := Transform3D.IDENTITY
## Why it can't go there, or "" if it can.
var problem := ""


static func find(plan: Array[PlannedPart], held: HeldPart, aim: Aim, snapping: bool) -> Target:
	var target := Target.new()
	target.onto = aim.part
	if aim.part < 0:
		target.problem = "Point at the cart"
	elif held.def().is_steering():
		target._pick_seat(plan, held)
	elif held.def().is_control_panel:
		target._pick_panel_seat(plan, held)
	elif held.def().only_on_wheels:
		target._pick_wheel(plan, held)
	elif held.def().is_base():
		target._pick_base(plan, held)
	elif held.is_new() and SeatSwap.is_swap(plan, held.parts[0].type, aim.part):
		target._pick_old_seat(plan, held)
	else:
		target._pick_surface(plan, held, aim, snapping)
	if held.is_new() and target.problem == "":
		var type := held.parts[0].type
		target.problem = WeightLimit.problem(plan, type, target.onto) + Triggers.problem(plan, type)
		if not target.problem:
			target.problem = PartLimit.problem(plan, type)
	if target.problem == "" and SwivelPlatform.is_involved(plan, held.parts):
		target.problem = SwivelPlatform.problem(plan, held.added_to(plan, target.onto, target.spot))
	return target


## What you would pick up by pointing at a part: that part and what hangs from it. Pointing at
## a person means their seat. The deck can't be picked up.
static func pick(plan: Array[PlannedPart], index: int) -> Array[int]:
	if index >= 0 and plan[index].def().role == PartDef.Role.RIDER:
		index = plan[index].parent
	if index < Blueprint.DECK_PIECES:
		return []
	return PlanTree.hanging_from(plan, index)


func _pick_surface(plan: Array[PlannedPart], held: HeldPart, aim: Aim, snapping: bool) -> void:
	spot = Placement.work_out(held.def(), aim.at, aim.normal, plan[onto], held.turn, snapping)
	if plan[onto].def().role == PartDef.Role.RIDER:
		problem = "People don't hold parts"
	else:
		problem = FitRules.problem(plan, held.placed(spot))


## A base goes under the whole cart, wherever you point.
func _pick_base(plan: Array[PlannedPart], held: HeldPart) -> void:
	onto = 0
	# A little bigger, so the old one doesn't shine through it.
	spot = Transform3D(Basis.from_scale(Vector3.ONE * 1.02), Vector3.ZERO)
	problem = CartBase.problem(plan, held.parts[0].type)


## Wheel spikes have one place on each wheel.
func _pick_wheel(plan: Array[PlannedPart], held: HeldPart) -> void:
	onto = WheelMount.wheel_of(plan, onto)
	problem = WheelMount.problem(plan, held.def(), onto)
	if problem == "":
		spot = WheelMount.mount(plan[onto], held.def())
		problem = FitRules.problem(plan, held.placed(spot))


## A new seat takes the place of an old one, and whoever sits there stays.
func _pick_old_seat(plan: Array[PlannedPart], held: HeldPart) -> void:
	onto = DriverSeat.seat_of(plan, onto)
	spot = SeatSwap.place(plan[onto], held.def())
	problem = SeatSwap.problem(plan, onto, held.parts[0].type)


## A steering wheel has one place on each seat. People make room for it, and it takes the
## place of the old one.
func _pick_seat(plan: Array[PlannedPart], held: HeldPart) -> void:
	onto = DriverSeat.seat_of(plan, onto)
	if not DriverSeat.can_hold(plan, onto):
		onto = -1
		problem = "Point at the seat of whoever should drive"
		return
	spot = DriverSeat.mount(plan[onto], held.def())
	var others := plan.filter(func(part: PlannedPart) -> bool:
		return part.def().role != PartDef.Role.RIDER and not part.def().is_steering())
	problem = FitRules.problem(others, held.placed(spot))


## The control panel also has one place on each seat.
func _pick_panel_seat(plan: Array[PlannedPart], held: HeldPart) -> void:
	onto = DriverSeat.seat_of(plan, onto)
	problem = ControlSeat.problem(plan, onto)
	if onto >= 0:
		spot = ControlSeat.mount(plan, onto)
	if problem == "":
		var others := plan.filter(func(part: PlannedPart) -> bool:
			return part.def().role != PartDef.Role.RIDER and not part.def().is_control_panel)
		problem = FitRules.problem(others, held.placed(spot))
