class_name ControlSeat
## The control panel and the seat it is on. A cart needs one before anything can fire, and has at
## most one. With friends aboard it is always at the seat of one of them. Alone, any seat will do,
## because the driver can reach it from anywhere.

const TYPE := "control_panel"
## Where it stands on the driver's seat, next to the steering wheel, from the middle of the seat.
const BESIDE := Vector3(0.42, 0, -0.3)


static func find(plan: Array[PlannedPart]) -> int:
	return PlanTree.find_type(plan, TYPE)


## Why the panel can't go on this seat, or "" when it can. `seat` may be -1.
static func problem(plan: Array[PlannedPart], seat: int) -> String:
	if seat < 0 or not plan[seat].def().is_seat:
		return "Point at the seat it should go on"
	if _hangs_from_panel(plan, seat):
		return "That seat is stuck to the panel itself"
	if _sits_on(plan, "little_guy", seat):
		return "The Little Guy would press everything. Pick another seat"
	if _sits_on(plan, "driver", seat) and PlanTree.passengers(plan):
		return "The driver is busy. Put it on a friend's seat"
	return ""


static func mount(plan: Array[PlannedPart], seat: int) -> Transform3D:
	var place := DriverSeat.mount(plan[seat], PartLibrary.find(TYPE))
	if _sits_on(plan, "driver", seat):
		place = place.translated_local(BESIDE + Vector3(0, 0, DriverSeat.AHEAD))
	return place


## Puts the cart's panel on a seat. If no friend sits there, whoever had the panel moves along.
static func attach(plan: Array[PlannedPart], seat: int) -> void:
	var friend := _friend_on(plan, plan[find(plan)].parent)
	if friend < 0:
		friend = _spare_friend(plan)
	PlanTree.move(plan, find(plan), mount(plan, seat), seat)
	if friend >= 0 and _friend_on(plan, seat) < 0:
		DriverSeat.sit(plan, plan[friend], seat)


## Puts the panel back in a place that makes sense, after people changed seats. `had_it` is the
## friend who sat at it before, if they moved.
static func settle(plan: Array[PlannedPart], had_it := "") -> void:
	var panel := find(plan)
	if panel < 0:
		return
	var seat := plan[panel].parent
	var friend := PlanTree.find_type(plan, had_it)
	if friend < 0:
		friend = _friend_on(plan, seat)
	if friend < 0:
		friend = _spare_friend(plan)
	if friend >= 0:
		seat = plan[friend].parent
	elif _sits_on(plan, "little_guy", seat):
		seat = _drivers_seat(plan)
	if _hangs_from_panel(plan, seat):
		DriverSeat.let_go(plan, panel)
	attach(plan, seat)


## For when this seat is about to go.
static func save_from(plan: Array[PlannedPart], seat: int) -> void:
	var panel := find(plan)
	if panel >= 0 and plan[panel].parent == seat:
		var friend := _spare_friend(plan)
		attach(plan, plan[friend].parent if friend >= 0 else _drivers_seat(plan))


## Whether this friend sits at the panel.
static func is_at_it(plan: Array[PlannedPart], friend: int) -> bool:
	var panel := find(plan)
	return panel >= 0 and plan[panel].parent == plan[friend].parent


## The seat with the panel, if nobody sits there. Otherwise -1.
static func find_empty(plan: Array[PlannedPart]) -> int:
	var panel := find(plan)
	if panel < 0 or PlanTree.carries_rider(plan, plan[panel].parent):
		return -1
	return plan[panel].parent


## The friend on this seat, or -1.
static func _friend_on(plan: Array[PlannedPart], seat: int) -> int:
	for friend in PlanTree.passengers(plan):
		if plan[friend].parent == seat:
			return friend
	return -1


## Whoever has the least to do: a friend without a platform to turn if there is one, or -1.
static func _spare_friend(plan: Array[PlannedPart]) -> int:
	var friends := PlanTree.passengers(plan)
	for friend in friends:
		if SwivelPlatform.under(plan, friend) < 0:
			return friend
	return friends[0] if friends else -1


static func _drivers_seat(plan: Array[PlannedPart]) -> int:
	return plan[PlanTree.find_type(plan, "driver")].parent


static func _sits_on(plan: Array[PlannedPart], who: String, seat: int) -> bool:
	var rider := PlanTree.find_type(plan, who)
	return rider >= 0 and plan[rider].parent == seat


static func _hangs_from_panel(plan: Array[PlannedPart], seat: int) -> bool:
	var panel := find(plan)
	return panel >= 0 and seat in PlanTree.hanging_from(plan, panel)
