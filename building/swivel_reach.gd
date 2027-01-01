class_name SwivelReach
## Looks ahead at what a swivel platform would hit on its own cart if it went all the way around, so
## you can see it while building. During a ride, CartSweep decides.

## How many spots on the way around are tried.
const STEPS := 36


## The names of what is in the way, people first.
static func in_the_way(plan: Array[PlannedPart], platform: int) -> Array[String]:
	var on_it := PlanTree.hanging_from(plan, platform)
	var swinging: Array[PlannedPart] = []
	for i in on_it:
		if i != platform and not Crew.is_passenger(plan[i].type):
			swinging.append(plan[i])
	var names: Array[String] = []
	for i in plan.size():
		if i in on_it:
			continue
		var title := title_of(plan[i])
		if title not in names and swinging.any(_hits.bind(plan[i], plan[platform].place())):
			if FitRules.is_person(plan[i]):
				names.push_front(title)
			else:
				names.append(title)
	return names


static func title_of(part: PlannedPart) -> String:
	if Crew.is_passenger(part.type):
		return "your friend"
	return {"little_guy": "your Little Guy", "driver": "the driver"}.get(
		part.type, "the " + part.def().name_shown())


## What touches from the start was built that way, and doesn't count.
static func _hits(swung: PlannedPart, other: PlannedPart, axle: Transform3D) -> bool:
	var half := FitRules.half_of(swung)
	var there := other.place()
	var there_half := FitRules.half_of(other)
	var from_axle := axle.origin.distance_to(swung.at) + half.length() + there_half.length()
	if axle.origin.distance_to(there.origin) > from_axle or Boxes.overlap(swung.place(), half, there, there_half):
		return false
	for step in range(1, STEPS):
		var turn := axle * Transform3D(Basis(Vector3.UP, TAU * step / STEPS)) * axle.affine_inverse()
		if Boxes.overlap(turn * swung.place(), half, there, there_half):
			return true
	return false
