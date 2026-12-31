class_name CrewSeats
## Makes room on a cart for the people riding it. With a friend aboard, the driver moves
## over and the friend sits beside them.

const SIDE := 0.42
const FRIEND_SEAT := Vector3(SIDE, 0.29, 1.1)
const FRIEND := Vector3(SIDE, 0.98, 1.1)


static func fit(plan: Array[PlannedPart], crew: int) -> void:
	var driver_x := -SIDE if crew > 1 else 0.0
	plan[StarterCarts.DRIVER_SEAT].at.x = driver_x
	plan[StarterCarts.DRIVER].at.x = driver_x
	if crew > 1:
		_seat_friend(plan)
	else:
		_take_out(plan, _find_friend(plan))
		_take_out(plan, _find_seat(plan))


## A friend who was thrown climbs back on, and gets a bucket if the seat is gone.
static func _seat_friend(plan: Array[PlannedPart]) -> void:
	if _find_friend(plan) >= 0:
		return
	var seat := _find_seat(plan)
	if seat < 0:
		seat = plan.size()
		plan.append(_part("bucket", FRIEND_SEAT, StarterCarts.BACK_DECK))
	plan.append(_part("passenger", FRIEND, seat))


static func _part(type: String, at: Vector3, parent: int) -> PlannedPart:
	return PlannedPart.from_rows([[type, at, parent]])[0]


static func _find_friend(plan: Array[PlannedPart]) -> int:
	return plan.find_custom(func(part: PlannedPart) -> bool: return part.type == "passenger")


static func _find_seat(plan: Array[PlannedPart]) -> int:
	return plan.find_custom(func(part: PlannedPart) -> bool: return part.at.is_equal_approx(FRIEND_SEAT))


## Removes a part that nothing hangs from, and keeps the others attached to the right parts.
static func _take_out(plan: Array[PlannedPart], index: int) -> void:
	if index < 0:
		return
	plan.remove_at(index)
	for part in plan:
		if part.parent > index:
			part.parent -= 1
