class_name Swaps
## New parts that take the place of what is there: a base, a steering wheel, a control panel, or
## a seat on a seat. What comes in gets the id 0, and Blueprint gives it a new one.


static func is_swap(plan: Array[PlannedPart], type: String, onto: int) -> bool:
	var def := PartLibrary.find(type)
	return def.is_base() or def.is_steering() or def.is_control_panel or SeatSwap.is_swap(plan, type, onto)


## The old one is traded in, so you have to be able to pay already. Returns false when it can't be
## done. `shop` may be null.
static func make(plan: Array[PlannedPart], shop: Shop, type: String, onto: int) -> bool:
	var def := PartLibrary.find(type)
	if def.is_control_panel:
		return put_panel(plan, onto)
	var old := 0
	var problem := ""
	if def.is_base():
		problem = CartBase.problem(plan, type)
	elif def.is_steering():
		old = DriverSeat.find_wheel(plan)
		problem = "" if DriverSeat.can_hold(plan, onto) else "Not a seat"
	else:
		old = DriverSeat.seat_of(plan, onto)
		problem = SeatSwap.problem(plan, old, type)
	if problem:
		return false
	if shop:
		shop.take(type)
		shop.sell(plan[old].type)
	if def.is_base():
		CartBase.change(plan, type)
	elif def.is_steering():
		put_steering(plan, type, onto)
	else:
		SeatSwap.change(plan, old, type)
		plan[old].id = 0
	return true


static func put_steering(plan: Array[PlannedPart], type: String, seat: int) -> void:
	plan[DriverSeat.find_wheel(plan)].id = 0
	DriverSeat.change(plan, type, seat)


## A cart has one control panel at most, so another one only moves it. It is free.
static func put_panel(plan: Array[PlannedPart], seat: int) -> bool:
	if ControlSeat.problem(plan, seat):
		return false
	if ControlSeat.find(plan) < 0:
		plan.append(PlannedPart.from_rows([[ControlSeat.TYPE, Vector3.ZERO, seat]])[0])
	ControlSeat.attach(plan, seat)
	return true
