class_name PartLimit
## Parts that a cart can have only so many of, such as the garden gnome.


## Why this new part is one too many, or "" when it isn't.
static func problem(plan: Array[PlannedPart], type: String) -> String:
	var def := PartLibrary.find(type)
	if def.most_on_cart == 0 or _count(plan, type) < def.most_on_cart:
		return ""
	return "Only %d %s on a cart" % [def.most_on_cart, def.name_shown()]


## Takes off what is too much on carts from before there was a limit. Returns what came off.
static func settle(plan: Array[PlannedPart]) -> Array[String]:
	var off: Array[String] = []
	for index in range(plan.size() - 1, -1, -1):
		# Taking one off takes along what hangs from it, so the list may have become shorter.
		if index < plan.size() and _is_too_much(plan, index):
			off.append_array(Sale.types(plan, index))
			PlanTree.take_out(plan, index)
	return off


static func _is_too_much(plan: Array[PlannedPart], index: int) -> bool:
	var most := plan[index].def().most_on_cart
	return most > 0 and _count(plan, plan[index].type) > most and not PlanTree.carries_rider(plan, index)


static func _count(plan: Array[PlannedPart], type: String) -> int:
	return plan.filter(func(part: PlannedPart) -> bool: return part.type == type).size()
