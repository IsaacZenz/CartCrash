class_name RandomBuilder
## Sticks random parts on a cart, the way a careless player would. For tests.


## Returns the plan with up to `count` more parts on it.
static func add_parts(plan: Array[PlannedPart], count: int, rng: RandomNumberGenerator) -> Array[PlannedPart]:
	var blueprint := Blueprint.new(plan)
	for i in count:
		var edit := random_edit(blueprint.plan, rng)
		if edit:
			blueprint.apply(edit)
	assert(PlanTree.is_sound(blueprint.plan), "The random cart can't be built")
	return blueprint.plan


## Points at a random spot on a random part, with this part or any. Returns [] if it doesn't fit there.
static func random_edit(plan: Array[PlannedPart], rng: RandomNumberGenerator, type := "") -> Array:
	var names := PartLibrary.for_building()
	var part := PlannedPart.new()
	part.type = type if type else names[rng.randi() % names.size()]
	var onto := plan[rng.randi() % plan.size()]
	var normal := Vector3.ZERO
	normal[rng.randi() % 3] = 1.0 if rng.randf() < 0.5 else -1.0
	var spot := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))
	spot = (spot * (Vector3.ONE - normal.abs()) + normal) * onto.def().size / 2.0
	var steps := Vector3(rng.randi_range(-3, 3), rng.randi_range(-12, 12), rng.randi_range(-3, 3))
	var turn := steps * HeldPart.SNAP_STEP if rng.randf() < 0.5 else Vector3.ZERO
	var basis := Basis.from_euler(onto.tilt)
	part.put(Placement.work_out(part.def(), onto.place() * spot, basis * normal, onto, turn, rng.randf() < 0.7))
	if onto.def().role == PartDef.Role.RIDER or FitRules.problem(plan, [part]):
		return []
	return ["add", part.type, part.at, part.tilt, onto.id]
