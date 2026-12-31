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
