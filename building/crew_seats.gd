class_name CrewSeats
## Makes sure everyone riding has a seat. A friend takes an empty one, best of all on a swivel
## platform, because only they can turn it. Without one, they get a metal pail.

const EXTRA_SEAT := "bucket"
## On a cart whose driver still sits in the usual spot, the driver moves over for a friend.
const SIDE := 0.42
const USUAL_SPOT := Vector3(0, 0.29, 1.1)


static func fit(plan: Array[PlannedPart], crew: int) -> void:
	var friend := PlanTree.find_type(plan, "passenger")
	if crew > 1 and friend < 0:
		_seat_friend(plan)
	elif crew < 2 and friend >= 0:
		var seat := plan[friend].parent
		PlanTree.take_out(plan, friend)
		seat -= int(seat > friend)
		if plan[seat].type == EXTRA_SEAT and SwivelPlatform.under(plan, seat) < 0:
			ControlSeat.save_from(plan, seat)
			PlanTree.take_out(plan, seat)
		_slide_driver(plan, -SIDE, 0.0)


static func _seat_friend(plan: Array[PlannedPart]) -> void:
	var seat := SwivelPlatform.empty_seat(plan)
	if seat < 0:
		seat = ControlSeat.find_empty(plan)
	if seat < 0:
		seat = PlanTree.find_empty_seat(plan)
	if seat < 0:
		_slide_driver(plan, 0.0, -SIDE)
		seat = plan.size()
		plan.append(PlannedPart.from_rows([[EXTRA_SEAT, USUAL_SPOT, StarterCarts.BACK_DECK]])[0])
		plan.append(_friend_on(plan, seat))
		FreeSpot.give(plan, seat)
	else:
		plan.append(_friend_on(plan, seat))
	ControlSeat.settle(plan)


static func _friend_on(plan: Array[PlannedPart], seat: int) -> PlannedPart:
	var friend := PlannedPart.new()
	friend.type = "passenger"
	friend.put(PlanTree.on_seat(plan[seat], friend.def()))
	friend.parent = seat
	return friend


## Only touches a driver who sits exactly where they were put, not one the player moved.
static func _slide_driver(plan: Array[PlannedPart], from_x: float, to_x: float) -> void:
	var driver := PlanTree.find_type(plan, "driver")
	var seat := plan[driver].parent
	if plan[seat].at.is_equal_approx(USUAL_SPOT + Vector3(from_x, 0, 0)):
		PlanTree.move(plan, seat, plan[seat].place().translated(Vector3(to_x - from_x, 0, 0)), plan[seat].parent)
