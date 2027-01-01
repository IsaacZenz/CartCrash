class_name Triggers
## Parts that do something when you press their number key, such as boosters.

## One for each number key.
const MOST := 9


static func count(plan: Array[PlannedPart]) -> int:
	return plan.filter(func(part: PlannedPart) -> bool: return part.def().trigger != "").size()


## Why this new part is one too many, or "" when it isn't.
static func problem(plan: Array[PlannedPart], type: String) -> String:
	if PartLibrary.find(type).trigger == "" or count(plan) < MOST:
		return ""
	return "The control panel has only %d buttons" % MOST


## Whether something here can only be fired from the control panel. Whoever turns a swivel platform fires the
## weapons on it.
static func needs_panel(plan: Array[PlannedPart]) -> bool:
	for i in plan.size():
		if plan[i].def().trigger != "" and not (plan[i].def().shot and _has_gunner(plan, i)):
			return true
	return false


static func _has_gunner(plan: Array[PlannedPart], index: int) -> bool:
	var platform := SwivelPlatform.under(plan, index)
	return PlanTree.passengers(plan).any(func(i: int) -> bool: return SwivelPlatform.under(plan, i) == platform)
