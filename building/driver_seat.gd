class_name DriverSeat
## The steering wheel and the seat it is on. A cart always has exactly one steering wheel, and
## whoever drives sits behind it. That is why putting it on another seat moves the driver too, or makes
## the friend who sits there the driver.

## The free one. A cart gets it when it has no other.
const FREE := "pot_lid_wheel"
## How far in front of the middle of the seat it stands, in metres.
const AHEAD := 0.45


static func find_wheel(plan: Array[PlannedPart]) -> int:
	return plan.find_custom(func(part: PlannedPart) -> bool: return part.def().is_steering())


## The seat you mean when you point at a part: the seat itself, or who or what is on it.
## Returns -1 when it is about something else.
static func seat_of(plan: Array[PlannedPart], index: int) -> int:
	if index >= 0 and (plan[index].def().role == PartDef.Role.RIDER or plan[index].def().is_steering()):
		index = plan[index].parent
	return index if index >= 0 and plan[index].def().is_seat else -1


## A seat that is itself stuck to the steering wheel can't hold it.
static func can_hold(plan: Array[PlannedPart], index: int) -> bool:
	return index >= 0 and plan[index].def().is_seat and index not in PlanTree.hanging_from(plan, find_wheel(plan))


## Where a steering wheel goes on this seat: on the floor in front, within reach of the hands.
static func mount(seat: PlannedPart, def: PartDef) -> Transform3D:
	var up := (def.size.y - seat.def().size.y) / 2.0
	return seat.place() * Transform3D(Basis.IDENTITY, Vector3(0, up, -AHEAD))


## The friend on this seat, such as "passenger_2", or "". They drive once the steering wheel is there.
static func friend_on(plan: Array[PlannedPart], seat: int) -> String:
	for part in plan:
		if seat >= 0 and part.parent == seat and Crew.is_passenger(part.type):
			return part.type
	return ""


## The friend who drives after this edit, if it puts the steering wheel on their seat. See Blueprint.
static func friend_taking_over(plan: Array[PlannedPart], edit: Array) -> String:
	var is_wheel := false
	if edit[0] == "add":
		is_wheel = PartLibrary.has(edit[1]) and PartLibrary.find(edit[1]).is_steering()
	elif edit[0] == "move":
		is_wheel = PlanTree.find_id(plan, edit[1]) == find_wheel(plan)
	return friend_on(plan, PlanTree.find_id(plan, edit[4])) if is_wheel else ""


## Puts the cart's steering wheel on a seat. Whoever sat there trades places with the driver. When that
## is a friend, Blueprint.wheel_given makes the two people trade those places, so both stay in their chair.
static func attach(plan: Array[PlannedPart], seat: int) -> void:
	var wheel := find_wheel(plan)
	PlanTree.move(plan, wheel, mount(plan[seat], plan[wheel].def()), seat)
	var driver := PlanTree.find_type(plan, "driver")
	var old_seat := plan[driver].parent
	var had_panel := ""
	for i in plan.size():
		if plan[i].parent == seat and i != driver and plan[i].def().role == PartDef.Role.RIDER:
			if Crew.is_passenger(plan[i].type) and ControlSeat.is_at_it(plan, i):
				had_panel = plan[i].type
			sit(plan, plan[i], old_seat)
	sit(plan, plan[driver], seat)
	ControlSeat.settle(plan, had_panel)


## Turns the steering wheel into another kind, good as new. What is stuck to it stays.
static func change(plan: Array[PlannedPart], type: String, seat: int) -> void:
	var wheel := plan[find_wheel(plan)]
	wheel.type = type
	wheel.health = 1.0
	wheel.hold = 1.0
	attach(plan, seat)


## Carts saved by older versions may have no steering wheel, or several, stuck anywhere. Keeps
## the best one and puts it on the driver's seat. Returns the types that were taken off.
static func settle(plan: Array[PlannedPart]) -> Array[String]:
	var removed: Array[String] = []
	var wheels := plan.filter(func(part: PlannedPart) -> bool: return part.def().is_steering())
	wheels.sort_custom(func(a: PlannedPart, b: PlannedPart) -> bool: return a.def().steering > b.def().steering)
	var driver_seat := plan[PlanTree.find_type(plan, "driver")].parent
	if wheels.size() == 1 and wheels[0].parent == driver_seat:
		return removed
	for wheel: PlannedPart in wheels:
		let_go(plan, plan.find(wheel))
	for wheel: PlannedPart in wheels.slice(1):
		removed.append(wheel.type)
		PlanTree.take_out(plan, plan.find(wheel))
	if wheels.is_empty():
		var free := PlannedPart.new()
		free.type = FREE
		free.parent = 0
		plan.append(free)
	attach(plan, plan[PlanTree.find_type(plan, "driver")].parent)
	return removed


static func sit(plan: Array[PlannedPart], rider: PlannedPart, seat: int) -> void:
	rider.parent = seat
	rider.put(PlanTree.on_seat(plan[seat], rider.def()))


## Whatever hung from this part now hangs from what holds the part.
static func let_go(plan: Array[PlannedPart], index: int) -> void:
	for part in plan:
		if part.parent == index:
			part.parent = plan[index].parent
