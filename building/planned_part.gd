class_name PlannedPart
## One part of a cart that hasn't been built yet. A cart plan is a list of these.
## The first three rows of every plan are the deck, which is never moved or removed.

var type := ""
var at := Vector3.ZERO
## Index in the plan of the part this hangs from, or -1 for the middle of the deck.
var parent := -1
var tilt := Vector3.ZERO
## 1 is new, 0 falls off.
var health := 1.0
## Scales the part's strength.
var hold := 1.0
## Names this part while building, because its index changes. Blueprint hands these out.
var id := 0


## Each row is [type, at, parent], and may go on with tilt, health, hold and id.
static func from_rows(rows: Array) -> Array[PlannedPart]:
	var plan: Array[PlannedPart] = []
	for row: Array in rows:
		var part := PlannedPart.new()
		part.type = row[0]
		part.at = row[1]
		part.parent = row[2]
		if row.size() > 3:
			part.tilt = row[3]
		if row.size() > 6:
			part.health = row[4]
			part.hold = row[5]
			part.id = row[6]
		plan.append(part)
	return plan


static func to_rows(plan: Array[PlannedPart]) -> Array:
	return plan.map(func(part: PlannedPart) -> Array:
		return [part.type, part.at, part.parent, part.tilt, part.health, part.hold, part.id])


## Whether this could have come from to_rows().
static func are_rows(rows: Variant) -> bool:
	var kinds := [TYPE_STRING, TYPE_VECTOR3, TYPE_INT, TYPE_VECTOR3, TYPE_FLOAT, TYPE_FLOAT, TYPE_INT]
	return rows is Array and rows.all(func(row: Variant) -> bool:
		return row is Array and row.map(func(value: Variant) -> int: return typeof(value)) == kinds)


static func copy(plan: Array[PlannedPart]) -> Array[PlannedPart]:
	return from_rows(to_rows(plan))


func def() -> PartDef:
	return PartLibrary.find(type)


## Where it is and how it is turned, measured from the middle of the deck.
func place() -> Transform3D:
	return Transform3D(Basis.from_euler(tilt), at)


func put(where: Transform3D) -> void:
	at = where.origin
	tilt = where.basis.get_euler()
