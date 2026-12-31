class_name WheelMount
## Where wheel spikes go: on the middle of a wheel, on the side away from the cart.


## The wheel you mean by pointing at a part: that one, or the one it is stuck to. -1 if none.
static func wheel_of(plan: Array[PlannedPart], index: int) -> int:
	while index >= 0 and plan[index].def().role != PartDef.Role.WHEEL:
		index = plan[index].parent
	return index


## Why this part can't go there, or "" when it can. `onto` may be -1.
static func problem(plan: Array[PlannedPart], def: PartDef, onto: int) -> String:
	if not def.only_on_wheels or (onto >= 0 and plan[onto].def().role == PartDef.Role.WHEEL):
		return ""
	return "Point at the wheel it should go on"


static func mount(wheel: PlannedPart, def: PartDef) -> Transform3D:
	var axle := Basis.from_euler(wheel.tilt).x
	var out := axle if axle.dot(wheel.at) >= 0.0 else -axle
	var up := Vector3.FORWARD if absf(out.y) > 0.9 else Vector3.UP
	var away := (wheel.def().size.x + def.size.z) / 2.0 - Placement.SINK
	return Transform3D(Basis.looking_at(out, up), wheel.at + out * away)
