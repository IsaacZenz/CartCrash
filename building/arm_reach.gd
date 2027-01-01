class_name ArmReach
## Looks ahead at what a wooden arm hits on its own cart on the way down, so you can see it while
## building. During a ride, CartArms decides.

## How many spots on the way are tried.
const STEPS := 24


static func warnings(plan: Array[PlannedPart]) -> Array[String]:
	var found: Array[String] = []
	for i in plan.size():
		if plan[i].def().arm_length > 0.0:
			var names := in_the_way(plan, i)
			if names:
				found.append("On its way down, the wooden arm hits " + ", ".join(names.slice(0, 3)))
	return found


## The names of what is in the way, people first.
static func in_the_way(plan: Array[PlannedPart], arm: int) -> Array[String]:
	var names: Array[String] = []
	for i in plan.size():
		var title := SwivelReach.title_of(plan[i])
		if i == arm or title in names or not _hits(plan[arm], plan[i]):
			continue
		if FitRules.is_person(plan[i]):
			names.push_front(title)
		else:
			names.append(title)
	return names


## What touches from the start was built that way, and doesn't count.
static func _hits(arm: PlannedPart, other: PlannedPart) -> bool:
	if _touches(arm, other, ArmPath.RAISED):
		return false
	return range(1, STEPS + 1).any(func(step: int) -> bool:
		return _touches(arm, other, lerpf(ArmPath.RAISED, ArmPath.DOWN, float(step) / STEPS)))


static func _touches(arm: PlannedPart, other: PlannedPart, angle: float) -> bool:
	return ArmPath.boxes(arm.def(), angle).any(func(box: Array) -> bool:
		return Boxes.overlap(arm.place() * box[0], box[1], other.place(), FitRules.half_of(other)))
