class_name BodyPlan
## The pieces of a person, sitting, facing -Z. Used on the cart and as a ragdoll.
## `to` is the piece it hangs from, `pin` where they meet, `along` which way the limb points.
## `bend` is how far it swings: one number for a ball joint, or [least, most] for a
## knee or elbow, which only folds one way. All in degrees.
static func make(s: float) -> Dictionary:
	var plan := {
		hips = {at = Vector3(0, -0.24, 0), size = Vector3(0.34, 0.18, 0.24), mass = 0.18},
		chest = {at = Vector3(0, 0.03, 0), size = Vector3(0.4, 0.34, 0.25), mass = 0.24,
			to = "hips", pin = Vector3(0, -0.14, 0), along = Vector3.UP, bend = 35.0},
		head = {at = Vector3(0, 0.42, 0), size = Vector3(0.42, 0.42, 0.42), mass = 0.1,
			to = "chest", pin = Vector3(0, 0.22, 0), along = Vector3.UP, bend = 45.0},
	}
	for side in [["l", -1.0], ["r", 1.0]]:
		var x: float = side[1]
		plan["arm_" + side[0]] = {at = Vector3(0.26 * x, 0.02, -0.02), size = Vector3(0.11, 0.3, 0.12), mass = 0.05,
			to = "chest", pin = Vector3(0.25 * x, 0.16, 0), along = Vector3.DOWN, bend = 100.0}
		plan["hand_" + side[0]] = {at = Vector3(0.26 * x, -0.13, -0.18), size = Vector3(0.1, 0.1, 0.32), mass = 0.04,
			to = "arm_" + side[0], pin = Vector3(0.26 * x, -0.13, -0.02), along = Vector3.FORWARD, bend = [-85.0, 50.0]}
		plan["leg_" + side[0]] = {at = Vector3(0.11 * x, -0.27, -0.24), size = Vector3(0.14, 0.14, 0.36), mass = 0.09,
			to = "hips", pin = Vector3(0.11 * x, -0.27, -0.06), along = Vector3.FORWARD, bend = 75.0}
		plan["foot_" + side[0]] = {at = Vector3(0.11 * x, -0.45, -0.42), size = Vector3(0.13, 0.36, 0.13), mass = 0.06,
			to = "leg_" + side[0], pin = Vector3(0.11 * x, -0.27, -0.42), along = Vector3.DOWN, bend = [-40.0, 88.0]}
	for piece in plan.values():
		piece.at *= s
		piece.size *= s
		if piece.has("pin"):
			piece.pin *= s
	return plan
