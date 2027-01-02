class_name StartingSpots
## Where everyone gets up after a crash: next to the cart they sat on, or where they landed.

## People get up at least this far from each other, in metres.
const ROOM := 0.8


## Rows for Crowd.assemble(). `thrown` has the floppy bodies by the part they came from.
static func rows(carts: Array[Cart], thrown: Dictionary) -> Array:
	var found := []
	for number in 2:
		for part in carts[number].parts.filter(func(p: CartPart) -> bool: return p.is_rider() and not p.is_little_guy()):
			var at := _beside(carts[number], carts[1 - number], part)
			var missing: Array[String] = []
			if part.type == "driver":
				missing = carts[number].arms_off
			if thrown.has(part):
				at = thrown[part].torso.global_position
				missing = thrown[part].missing
			at = _make_room(at, found)
			var yaw := atan2(at.x, at.z)
			var spot := carts[number].context.ground.on_ground(at.x, at.z)
			found.append([number, carts[number].parts.find(part), spot, yaw, missing.duplicate()])
	return found


## Moves back along the road until nobody else gets up in the same place.
static func _make_room(at: Vector3, rows: Array) -> Vector3:
	while rows.any(func(row: Array) -> bool: return Vector2(row[2].x - at.x, row[2].z - at.z).length() < ROOM):
		at.z += signf(at.z if at.z else 1.0) * ROOM / 2.0
	return at


## On the side of the cart that is further from the other one.
static func _beside(cart: Cart, other: Cart, part: CartPart) -> Vector3:
	var spots: Array[Vector3] = []
	for x: float in [-2.1, 2.1]:
		spots.append(cart.to_global(Vector3(x, 0, part.at.z)))
	spots.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return a.distance_to(other.global_position) > b.distance_to(other.global_position))
	return spots[0]
