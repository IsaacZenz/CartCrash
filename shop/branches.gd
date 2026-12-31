class_name Branches
## Which parts have to be unlocked in what order. The order itself is in each part's data file,
## as `comes_after`. When several parts come after the same one, the branch splits there.


## Where each part of a family goes in a drawing of its branch, as {name: Vector2(step, row)}.
## Steps go from left to right. Every path gets its own row, and a part that splits sits
## halfway between what comes after it.
static func places(family: PartDef.Family) -> Dictionary:
	var found := {}
	var rows := 0
	for first in after("", family):
		rows = _place(first, 0, rows, family, found)
	return found


## What comes right after a part, from cheap to expensive.
static func after(before: String, family: PartDef.Family) -> Array[String]:
	var next := PartLibrary.for_building().filter(func(type: String) -> bool:
		return PartLibrary.find(type).family == family and PartLibrary.find(type).comes_after == before)
	next.sort_custom(func(a: String, b: String) -> bool:
		return PartLibrary.find(a).unlock_price < PartLibrary.find(b).unlock_price)
	return next


## Everything you have to unlock before this part.
static func before(type: String) -> Array[String]:
	var steps: Array[String] = []
	var step := PartLibrary.find(type).comes_after
	while step:
		steps.append(step)
		step = PartLibrary.find(step).comes_after
	return steps


## Puts down a part and everything after it, from this row on. Returns the next empty row.
static func _place(type: String, step: int, row: int, family: PartDef.Family, found: Dictionary) -> int:
	var next := after(type, family)
	var end := row
	for part in next:
		end = _place(part, step + 1, end, family, found)
	found[type] = Vector2(step, (found[next[0]].y + found[next[-1]].y) / 2.0 if next else float(row))
	return maxi(end, row + 1)
