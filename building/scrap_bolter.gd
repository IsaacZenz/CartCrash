class_name ScrapBolter
## Bolts one random piece of scrap onto a free spot, a little crooked.

## Where scrap can go: what fits, where, and to what.
const SPOTS := [
	[["door", "plank_wall", "stop_sign", "lid"], Vector3(0.1, 0.75, -1.72), 1],
	[["pole", "log_ram"], Vector3(-0.45, 0.35, -2.2), 1],
	[["pole", "lance"], Vector3(0.4, 1.0, -2.0), 1],
	[["door", "side_plank", "stop_sign"], Vector3(-0.95, 0.6, -0.1), 0],
	[["door", "side_plank", "stop_sign"], Vector3(0.95, 0.6, -0.1), 0],
	[["toilet", "barrel", "crate"], Vector3(0.5, 0.45, 0.62), 0],
	[["toilet", "barrel", "crate"], Vector3(-0.5, 0.45, 0.62), 0],
	[["fridge", "toilet", "crate"], Vector3(0, 0.6, 1.8), 2],
]

const SPOT_GAP := 0.55
const MOST_CROOKED := 0.3


## Adds to `plan` and returns the name of the piece, or "" if every spot is taken.
static func add_to(plan: Array[PlannedPart], rng: RandomNumberGenerator) -> String:
	var free := SPOTS.filter(func(spot: Array) -> bool: return _is_free(spot[1], plan))
	if free.is_empty():
		return ""
	var spot: Array = free[rng.randi() % free.size()]
	var part := PlannedPart.new()
	part.type = spot[0][rng.randi() % spot[0].size()]
	part.at = spot[1]
	part.parent = spot[2]
	part.tilt = crooked(rng, MOST_CROOKED)
	plan.append(part)
	return part.type


static func crooked(rng: RandomNumberGenerator, most: float) -> Vector3:
	return Vector3(rng.randf_range(-most, most), rng.randf_range(-most, most), rng.randf_range(-most, most))


static func _is_free(at: Vector3, plan: Array[PlannedPart]) -> bool:
	return plan.slice(StarterCarts.BASE.size()).all(func(part: PlannedPart) -> bool:
		return part.at.distance_to(at) > SPOT_GAP)
