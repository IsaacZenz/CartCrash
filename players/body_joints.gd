class_name BodyJoints
## The two kinds of joint in a body. Angles are in degrees.

## A hinge turns around its own Z, which has to point sideways across the body.
const HINGE_FACING := Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0))
const TWIST := 30.0


## Knees and elbows, which only fold one way.
static func hinge(least: float, most: float) -> HingeJoint3D:
	var joint := HingeJoint3D.new()
	joint.set_flag(HingeJoint3D.FLAG_USE_LIMIT, true)
	joint.set_param(HingeJoint3D.PARAM_LIMIT_LOWER, deg_to_rad(least))
	joint.set_param(HingeJoint3D.PARAM_LIMIT_UPPER, deg_to_rad(most))
	return joint


## Shoulders, hips, neck and spine. Twists around its own X, which has to point along the limb.
static func cone(swing: float) -> ConeTwistJoint3D:
	var joint := ConeTwistJoint3D.new()
	joint.set_param(ConeTwistJoint3D.PARAM_SWING_SPAN, deg_to_rad(swing))
	joint.set_param(ConeTwistJoint3D.PARAM_TWIST_SPAN, deg_to_rad(TWIST))
	return joint
