class_name FitRules
## Says why a part can't go somewhere. Parts may poke through each other, because that is
## half the fun, but not sit inside each other or inside a person.

## Only this much of a person's box counts, so things can be close to them.
const PERSON := 0.72


## `moving` is what is being placed, already where it would go, the held part first.
## Returns "" when it fits.
static func problem(plan: Array[PlannedPart], moving: Array[PlannedPart]) -> String:
	if not Blueprint.is_in_reach(moving[0].at):
		return "Too far from the cart"
	var ids := moving.map(func(part: PlannedPart) -> int: return part.id)
	for there in plan:
		if there.id in ids and there.id > 0:
			continue
		for part in moving:
			if _is_person(there) or _is_person(part):
				if _is_deck(plan, there) or not _overlap(there, part):
					continue
				return "Someone needs that space"
			if _is_inside(there, part) or _is_inside(part, there):
				return "Something is already there"
	return ""


static func _is_person(part: PlannedPart) -> bool:
	return part.def().role == PartDef.Role.RIDER


## Nobody is bothered by the deck under their own feet.
static func _is_deck(plan: Array[PlannedPart], part: PlannedPart) -> bool:
	return plan.find(part) in range(Blueprint.DECK_PIECES)


static func _is_inside(part: PlannedPart, box: PlannedPart) -> bool:
	var spot := (box.place().affine_inverse() * part.at).abs()
	var half := box.def().size / 2.0
	return spot.x < half.x and spot.y < half.y and spot.z < half.z


## Whether two turned boxes touch: they don't if some direction separates them.
static func _overlap(a: PlannedPart, b: PlannedPart) -> bool:
	var one := Basis.from_euler(a.tilt)
	var two := Basis.from_euler(b.tilt)
	var directions: Array[Vector3] = [one.x, one.y, one.z, two.x, two.y, two.z]
	for i in 3:
		for j in 3:
			directions.append(one[i].cross(two[j]))
	for direction in directions:
		if direction.length_squared() < 0.001:
			continue
		var gap := absf((b.at - a.at).dot(direction))
		if gap > _reach(a, one, direction) + _reach(b, two, direction):
			return false
	return true


static func _reach(part: PlannedPart, basis: Basis, direction: Vector3) -> float:
	var half := part.def().size / 2.0 * (PERSON if _is_person(part) else 1.0)
	return (absf(basis.x.dot(direction)) * half.x + absf(basis.y.dot(direction)) * half.y
		+ absf(basis.z.dot(direction)) * half.z)
