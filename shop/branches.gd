class_name Branches
## Which parts have to be unlocked in what order. The order itself is in each part's data file,
## as `comes_after`.


## True when at least one part of this family has to be unlocked.
static func has(family: PartDef.Family) -> bool:
	return _members(family).any(func(type: String) -> bool: return PartLibrary.find(type).unlock_price > 0)


## The family as rows of part names. Every row goes from a part to the one after it. Where two
## parts come after the same one, the cheapest goes on a row of its own.
static func lines(family: PartDef.Family) -> Array[Array]:
	var found: Array[Array] = []
	var waiting := _after("", family)
	while waiting:
		var line: Array[String] = [waiting.pop_front()]
		var next := _after(line[-1], family)
		while next:
			line.append(next.pop_back())
			waiting.append_array(next)
			next = _after(line[-1], family)
		found.append(line)
	return found


## What comes right after a part, from cheap to expensive.
static func _after(before: String, family: PartDef.Family) -> Array[String]:
	var next := _members(family).filter(func(type: String) -> bool: return PartLibrary.find(type).comes_after == before)
	next.sort_custom(func(a: String, b: String) -> bool:
		return PartLibrary.find(a).unlock_price < PartLibrary.find(b).unlock_price)
	return next


static func _members(family: PartDef.Family) -> Array[String]:
	return PartLibrary.for_building().filter(func(type: String) -> bool: return PartLibrary.find(type).family == family)
