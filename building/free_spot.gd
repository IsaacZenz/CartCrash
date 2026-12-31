class_name FreeSpot
## Finds room on the deck for a seat that has nowhere to go.

## Tried in this order. Each is a place, and which deck piece is under it.
const SPOTS := [
	[Vector3(0, 0, 1.1), 2], [Vector3(0.42, 0, 1.1), 2], [Vector3(-0.42, 0, 1.1), 2],
	[Vector3(0, 0, -0.15), 0], [Vector3(0.5, 0, 0.3), 0], [Vector3(-0.5, 0, 0.3), 0],
	[Vector3(0, 0, -1.1), 1], [Vector3(0.45, 0, -0.9), 1], [Vector3(-0.45, 0, -0.9), 1],
]
const DECK_TOP := 0.11


## Moves a seat, and whoever sits on it, to the first spot with room. If there is none it
## goes on the first one anyway.
static func give(plan: Array[PlannedPart], seat: int) -> void:
	for spot: Array in SPOTS + [SPOTS[0]]:
		_put(plan, seat, spot)
		var moved: Array[PlannedPart] = []
		for i in PlanTree.hanging_from(plan, seat):
			moved.append(plan[i])
		var others := plan.filter(func(part: PlannedPart) -> bool: return part not in moved)
		if FitRules.problem(others, moved) == "":
			return


static func _put(plan: Array[PlannedPart], seat: int, spot: Array) -> void:
	var height := DECK_TOP + plan[seat].def().size.y / 2.0
	var place := Transform3D(Basis.IDENTITY, spot[0] + Vector3.UP * height)
	var shift := place * plan[seat].place().affine_inverse()
	for i in PlanTree.hanging_from(plan, seat):
		plan[i].put(shift * plan[i].place())
	plan[seat].parent = spot[1]
