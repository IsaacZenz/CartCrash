class_name SwivelPlatform
## The rules for swivel platforms: one seat on each, a small weight limit, and never one on top of
## another. Only a friend can turn one, see CartSwivel.


## The platform this part is on, or the part itself if it is one. -1 if none.
static func under(plan: Array[PlannedPart], index: int) -> int:
	while index >= 0 and not plan[index].def().is_swivel():
		index = plan[index].parent
	return index


## What stands on it, in kilograms. People don't count, and neither does the control panel,
## because it follows your friend around.
static func load_of(plan: Array[PlannedPart], platform: int) -> float:
	var total := 0.0
	for i in PlanTree.hanging_from(plan, platform).slice(1):
		var def := plan[i].def()
		if def.role != PartDef.Role.RIDER and not def.is_control_panel:
			total += def.mass
	return total


## Whether a change with these parts could break a rule here. Checking takes a copy of the plan.
static func is_involved(plan: Array[PlannedPart], moving: Array[PlannedPart]) -> bool:
	return (plan + moving).any(func(part: PlannedPart) -> bool:
		return part.def().is_swivel() or part.def().only_on_swivels)


## Why the plan may not change from one into the other, or "" when it may. A platform that already
## holds too much may stay that way, but can't get heavier.
static func problem(before: Array[PlannedPart], after: Array[PlannedPart]) -> String:
	for i in after.size():
		if after[i].def().only_on_swivels and under(after, i) < 0:
			return "That only goes on a swivel platform"
		if not after[i].def().is_swivel():
			continue
		var on_it := PlanTree.hanging_from(after, i).slice(1)
		if on_it.any(func(j: int) -> bool: return after[j].def().is_swivel()):
			return "A platform can't go on another platform"
		# A tank turret is a platform and a seat in one.
		if PlanTree.hanging_from(after, i).filter(func(j: int) -> bool: return after[j].def().is_seat).size() > 1:
			return "A platform has room for only one seat"
		var old := PlanTree.find_id(before, after[i].id) if after[i].id else -1
		var over_before := load_of(before, old) - before[old].def().swivel_holds if old >= 0 else 0.0
		var over := load_of(after, i) - after[i].def().swivel_holds
		if over > maxf(over_before, 0.0) + WeightLimit.ROUNDING:
			return "Too heavy: %d kg more than the platform can hold" % ceili(over - WeightLimit.ROUNDING)
	return ""


## Seats a friend on a seat that was just put on a platform, if nobody sits there yet. Whoever is at
## the control panel only goes when there is nobody else, so that everyone has something to do.
static func welcome(plan: Array[PlannedPart], seat: int) -> void:
	var friends := PlanTree.passengers(plan).filter(func(i: int) -> bool: return under(plan, i) < 0)
	if friends.is_empty() or not _is_empty_seat(plan, seat):
		return
	var friend: int = friends[0]
	for other: int in friends:
		if ControlSeat.is_at_it(plan, friend):
			friend = other
	var had_panel := plan[friend].type if ControlSeat.is_at_it(plan, friend) else ""
	DriverSeat.sit(plan, plan[friend], seat)
	ControlSeat.settle(plan, had_panel)


## A seat on a platform with nobody on it, or -1.
static func empty_seat(plan: Array[PlannedPart]) -> int:
	for i in plan.size():
		if _is_empty_seat(plan, i):
			return i
	return -1


static func _is_empty_seat(plan: Array[PlannedPart], index: int) -> bool:
	return plan[index].def().is_seat and under(plan, index) >= 0 and not PlanTree.carries_rider(plan, index)


static func warnings(plan: Array[PlannedPart]) -> Array[String]:
	var found: Array[String] = []
	for i in plan.size():
		if not plan[i].def().is_swivel():
			continue
		var on_it := PlanTree.hanging_from(plan, i).map(func(j: int) -> PartDef: return plan[j].def())
		if not on_it.any(func(def: PartDef) -> bool: return def.is_seat):
			found.append("The swivel platform needs a seat on it before a friend can turn it")
			continue
		var hit := SwivelReach.in_the_way(plan, i)
		if hit:
			found.append("Swung all the way around, the platform hits " + ", ".join(hit.slice(0, 3)))
	for who: String in ["driver", "little_guy"]:
		if under(plan, PlanTree.find_type(plan, who)) >= 0:
			found.append("Only a friend can turn a platform, not %s" % (
				"the driver" if who == "driver" else "the Little Guy"))
	return found
