class_name CartKit
## Turns the short way rival carts are written in rivals/carts into a plan.
##
## Each row is [words, where, what it is on] and may end with how it is turned. The words are the
## part's name, with "pair" in front for one on the right and its mirror image on the left, "maybe" in
## front for one that only some have, and "#name" behind so that other parts can go on it. What it is
## on is such a name, or 0, 1 or 2 for the middle, front or back of the deck. What goes on a pair
## goes on the right one, and the other half of another pair goes on the left one.

## Stands a long part on its end, or lays a wall flat.
const UPRIGHT := Vector3(PI / 2.0, 0, 0)
const TO_LEFT := Vector3(0, PI / 2.0, 0)
const TO_RIGHT := Vector3(0, -PI / 2.0, 0)
const BACKWARDS := Vector3(0, PI, 0)

const MAYBE := 0.5
## The bottom of the wheels, and how far out they start, from the middle of the deck.
const ROAD := -0.47
const WHEELS_FROM := 0.85

const LEFT := "left "
const WHEELS: Array[int] = [3, 4, 5, 6]
const LITTLE_SEAT := 7
const DRIVER_SEAT := 9


## `cart` is from a file in rivals/carts. Nobody but the driver and the Little Guy is on it yet.
static func build(cart: Dictionary, rng: RandomNumberGenerator) -> Array[PlannedPart]:
	var plan := PlannedPart.from_rows(StarterCarts.BASE)
	for i in WHEELS:
		var type: String = cart.get("front_wheels" if i < WHEELS[2] else "back_wheels", plan[i].type)
		plan[i].type = type
		plan[i].at = wheel_spot(type, plan[i].at.z, signf(plan[i].at.x))
	var names := {}
	for row: Array in cart.rows:
		_add(plan, names, row, rng)
	_move_seat(plan, names, LITTLE_SEAT, cart.get("little", []))
	_move_seat(plan, names, DRIVER_SEAT, cart.get("driver", []))
	return plan


## Every size of wheel touches the same road.
static func wheel_spot(type: String, z: float, side: float) -> Vector3:
	var size := PartLibrary.find(type).size
	return Vector3((WHEELS_FROM + size.x / 2.0) * side, ROAD + size.y / 2.0, z)


## Swaps left and right.
static func mirror(plan: Array[PlannedPart]) -> void:
	for part in plan:
		part.at.x = -part.at.x
		part.tilt = _mirrored(part.tilt)


static func _add(plan: Array[PlannedPart], names: Dictionary, row: Array, rng: RandomNumberGenerator) -> void:
	var words: PackedStringArray = row[0].split(" ")
	var label := words[-1] if words[-1].begins_with("#") else ""
	var type := words[-2] if label else words[-1]
	if "maybe" in words and rng.randf() > MAYBE:
		return
	var tilt: Vector3 = row[3] if row.size() > 3 else Vector3.ZERO
	names[label] = plan.size()
	plan.append_array(PlannedPart.from_rows([[type, row[1], _index(names, row[2]), tilt]]))
	if "pair" in words:
		var at: Vector3 = row[1] * Vector3(-1, 1, 1)
		var onto := _index(names, row[2], LEFT)
		names[LEFT + label] = plan.size()
		plan.append_array(PlannedPart.from_rows([[type, at, onto, _mirrored(tilt)]]))


static func _index(names: Dictionary, onto: Variant, side := "") -> int:
	return onto if onto is int else names.get(side + "#" + onto, names["#" + onto])


## `spot` is [where the seat stands, what it is on], or empty to leave it.
static func _move_seat(plan: Array[PlannedPart], names: Dictionary, seat: int, spot: Array) -> void:
	if spot:
		var at: Vector3 = spot[0] + Vector3.UP * plan[seat].def().size.y / 2.0
		PlanTree.move(plan, seat, Transform3D(Basis.IDENTITY, at), _index(names, spot[1]))


static func _mirrored(tilt: Vector3) -> Vector3:
	return Vector3(tilt.x, -tilt.y, -tilt.z)
