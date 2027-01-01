class_name CartCover
## Says who sits under a roof. Something solid above someone's head takes most of the thump when an arm
## lands on the cart.

## How far above someone's middle it looks, in metres, and in what steps.
const FROM := 0.35
const TO := 1.5
const STEP := 0.05
## The whole head has to be under it, so a pole doesn't count.
const HEAD := 0.13


## Whether something in `plan` covers the Little Guy.
static func has_roof(plan: Array[PlannedPart]) -> bool:
	var little := plan[PlanTree.find_type(plan, "little_guy")]
	return plan.any(func(part: PlannedPart) -> bool:
		return not FitRules.is_person(part) and is_over(part.place(), part.def().size, little.at))


## Whether something still on the cart covers this rider.
static func is_covered(cart: Cart, rider: CartPart) -> bool:
	return cart.parts.any(func(part: CartPart) -> bool:
		var place := Transform3D(Basis.from_euler(part.tilt), part.at)
		return part.attached and not part.is_rider() and is_over(place, part.def.size, rider.at))


static func is_over(place: Transform3D, size: Vector3, person: Vector3) -> bool:
	for side: Vector2 in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
		if not _is_above(place, size / 2.0, person + Vector3(side.x, 0, side.y) * HEAD):
			return false
	return true


static func _is_above(place: Transform3D, half: Vector3, from: Vector3) -> bool:
	var back := place.affine_inverse()
	for i in int((TO - FROM) / STEP):
		var spot := (back * (from + Vector3.UP * (FROM + i * STEP))).abs()
		if spot.x <= half.x and spot.y <= half.y and spot.z <= half.z:
			return true
	return false
