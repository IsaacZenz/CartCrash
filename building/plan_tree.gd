class_name PlanTree
## Answers what hangs from what in a plan, and takes parts out without mixing that up.

## From the top of a seat to the middle of a full-grown person on it, in metres.
const SITTING := 0.535


## The part and everything that hangs from it, the part itself first.
static func hanging_from(plan: Array[PlannedPart], index: int) -> Array[int]:
	var found: Array[int] = [index]
	for i in plan.size():
		if plan[i].parent == index:
			found.append_array(hanging_from(plan, i))
	return found


## Sticks a part to another one, and takes along everything that hangs from it.
static func move(plan: Array[PlannedPart], index: int, place: Transform3D, onto: int) -> void:
	var shift := place * plan[index].place().affine_inverse()
	for i in hanging_from(plan, index):
		plan[i].put(shift * plan[i].place())
	plan[index].parent = onto


## Removes a part and everything that hangs from it.
static func take_out(plan: Array[PlannedPart], index: int) -> void:
	var going := hanging_from(plan, index)
	going.sort()
	going.reverse()
	for gone in going:
		plan.remove_at(gone)
		for part in plan:
			if part.parent > gone:
				part.parent -= 1


static func carries_rider(plan: Array[PlannedPart], index: int) -> bool:
	return hanging_from(plan, index).any(func(i: int) -> bool:
		return plan[i].def().role == PartDef.Role.RIDER)


static func find_type(plan: Array[PlannedPart], type: String) -> int:
	return plan.find_custom(func(part: PlannedPart) -> bool: return part.type == type)


## Everyone but the driver and the Little Guy, as places in the plan.
static func passengers(plan: Array[PlannedPart]) -> Array[int]:
	var found: Array[int] = []
	for i in plan.size():
		if Crew.is_passenger(plan[i].type):
			found.append(i)
	return found


static func find_id(plan: Array[PlannedPart], id: int) -> int:
	return plan.find_custom(func(part: PlannedPart) -> bool: return part.id == id)


## A seat nobody sits on, or -1.
static func find_empty_seat(plan: Array[PlannedPart]) -> int:
	for i in plan.size():
		if plan[i].def().is_seat and hanging_from(plan, i).size() == 1:
			return i
	return -1


## Where someone sits on this seat.
static func on_seat(seat: PlannedPart, rider: PartDef) -> Transform3D:
	var up := seat.def().size.y / 2.0 - seat.def().sits_deep + SITTING * rider.body_scale
	return seat.place() * Transform3D(Basis.IDENTITY, Vector3(0, up, 0))


## False if a plan from a file or another computer can't be built.
static func is_sound(plan: Array[PlannedPart]) -> bool:
	if plan.size() < Blueprint.DECK_PIECES or plan.size() > Blueprint.MOST_PARTS + 10:
		return false
	for i in plan.size():
		if not PartLibrary.has(plan[i].type) or not plan[i].place().is_finite():
			return false
		if (plan[i].parent < 0) != (i == 0) or plan[i].parent >= plan.size():
			return false
		var up := i
		for step in plan.size():
			up = plan[up].parent if up >= 0 else -1
		if up >= 0:
			return false
	return find_type(plan, "driver") >= 0 and find_type(plan, "little_guy") >= 0
