class_name PlannedPart
## One part of a cart that hasn't been built yet. A cart plan is a list of these.
##
## The first rows of every plan match StarterCarts.BASE one to one, so a missing
## wheel is easy to spot and replace.

var type := ""
var at := Vector3.ZERO
## Index in the plan of the part this hangs from, or -1 for the middle of the deck.
var parent := -1
var tilt := Vector3.ZERO
## 1 is new, 0 falls off.
var health := 1.0
## Scales the part's strength.
var hold := 1.0


static func from_rows(rows: Array) -> Array[PlannedPart]:
	var plan: Array[PlannedPart] = []
	for row: Array in rows:
		var part := PlannedPart.new()
		part.type = row[0]
		part.at = row[1]
		part.parent = row[2]
		plan.append(part)
	return plan
