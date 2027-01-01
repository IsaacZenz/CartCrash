class_name SeatSwap
## Puts a new seat where an old one is. Whoever sat there stays, and so do the steering wheel and
## the control panel.


## Whether sticking this part on that spot means changing the seat there. A tank turret has a seat in
## it, but it is much more than that.
static func is_swap(plan: Array[PlannedPart], type: String, onto: int) -> bool:
	var seat := DriverSeat.seat_of(plan, onto)
	return _is_plain_seat(PartLibrary.find(type)) and seat >= 0 and _is_plain_seat(plan[seat].def())


## Why the seat can't be changed, or "" when it can.
static func problem(plan: Array[PlannedPart], seat: int, type: String) -> String:
	if plan[seat].type == type and plan[seat].health >= 1.0:
		return "That seat is already there"
	var fresh := PlannedPart.new()
	fresh.type = type
	fresh.put(place(plan[seat], fresh.def()))
	var on_seat := PlanTree.hanging_from(plan, seat)
	var others: Array[PlannedPart] = []
	for i in plan.size():
		if i not in on_seat:
			others.append(plan[i])
	return FitRules.problem(others, [fresh])


## Stands on the same spot, however tall it is.
static func place(old: PlannedPart, def: PartDef) -> Transform3D:
	var up := (def.size.y - old.def().size.y) / 2.0
	return old.place().translated_local(Vector3.UP * up)


static func change(plan: Array[PlannedPart], seat: int, type: String) -> void:
	plan[seat].put(place(plan[seat], PartLibrary.find(type)))
	plan[seat].type = type
	plan[seat].health = 1.0
	plan[seat].hold = 1.0
	for part in plan:
		if part.parent != seat:
			continue
		if part.def().role == PartDef.Role.RIDER:
			part.put(PlanTree.on_seat(plan[seat], part.def()))
		elif part.def().is_steering():
			PlanTree.move(plan, plan.find(part), DriverSeat.mount(plan[seat], part.def()), seat)
	# It stands next to the seat, so its height depends on the seat too.
	ControlSeat.settle(plan)


static func _is_plain_seat(def: PartDef) -> bool:
	return def.is_seat and not def.is_swivel()
