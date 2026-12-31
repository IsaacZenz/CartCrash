class_name BodyPlan
## The pieces of a person, sitting, facing -Z. Used on the cart and when thrown.
##
## `to` is the piece it hangs from, `pin` where they meet, `along` which way the limb points.
## `bend` is how far it swings: one number for a ball joint, or [least, most] for a
## knee or elbow, which only folds one way. All in degrees.

## Where the models have their hip bone. They are built around it.
const PELVIS := Vector3(0, -0.42, 0)
const SIDES := {"l": -1.0, "r": 1.0}


static func make(body_scale: float) -> Dictionary:
	var plan := _trunk()
	for side: String in SIDES:
		_add_arm(plan, side, SIDES[side])
		_add_leg(plan, side, SIDES[side])
	for piece: Dictionary in plan.values():
		piece.at *= body_scale
		piece.size *= body_scale
		if piece.has("pin"):
			piece.pin *= body_scale
	return plan


static func _trunk() -> Dictionary:
	return {
		hips = {at = Vector3(0, -0.4, -0.02), size = Vector3(0.32, 0.2, 0.22), mass = 0.18},
		chest = {at = Vector3(0, -0.06, -0.06), size = Vector3(0.34, 0.42, 0.22), mass = 0.26,
			to = "hips", pin = Vector3(0, -0.26, -0.05), along = Vector3.UP, bend = 50.0},
		head = {at = Vector3(0, 0.29, -0.1), size = Vector3(0.24, 0.24, 0.24), mass = 0.08,
			to = "chest", pin = Vector3(0, 0.17, -0.08), along = Vector3.UP, bend = 60.0},
	}


static func _add_arm(plan: Dictionary, side: String, x: float) -> void:
	plan["arm_" + side] = {at = Vector3(0.18 * x, -0.08, -0.08), size = Vector3(0.1, 0.25, 0.1), mass = 0.05,
		to = "chest", pin = Vector3(0.18 * x, 0.04, -0.08), along = Vector3.DOWN, bend = 120.0}
	plan["hand_" + side] = {at = Vector3(0.18 * x, -0.2, -0.28), size = Vector3(0.08, 0.08, 0.38), mass = 0.04,
		to = "arm_" + side, pin = Vector3(0.18 * x, -0.2, -0.08), along = Vector3.FORWARD, bend = [-88.0, 55.0]}


static func _add_leg(plan: Dictionary, side: String, x: float) -> void:
	plan["leg_" + side] = {at = Vector3(0.11 * x, -0.43, -0.27), size = Vector3(0.15, 0.15, 0.4), mass = 0.09,
		to = "hips", pin = Vector3(0.11 * x, -0.43, -0.06), along = Vector3.FORWARD, bend = 95.0}
	plan["foot_" + side] = {at = Vector3(0.11 * x, -0.66, -0.47), size = Vector3(0.11, 0.48, 0.12), mass = 0.06,
		to = "leg_" + side, pin = Vector3(0.11 * x, -0.43, -0.47), along = Vector3.DOWN, bend = [-50.0, 90.0]}
