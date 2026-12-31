class_name AimingPilot
extends Pilot
## Steers for where another cart will be when they meet, because that one may be all over the
## road. Used by rivals and by the automatic test.

## Looks at most this many seconds ahead.
const MOST_LEAD := 1.5

var _target: Cart
## Shifts the aim sideways, in metres.
var _miss: float


func _init(target: Cart, miss: float) -> void:
	_target = target
	_miss = miss


func drive(cart: Cart) -> void:
	var gap := _target.global_position - cart.global_position
	var closing := (cart.linear_velocity - _target.linear_velocity).dot(gap.normalized())
	var lead := minf(gap.length() / maxf(closing, 1.0), MOST_LEAD)
	var aside := _miss + _target.linear_velocity.x * lead
	var to := cart.to_local(_target.global_position + Vector3(aside, 0, 0))
	var is_past := to.z > -2.0
	cart.steer = 0.0 if is_past else clampf(atan2(to.x, -to.z) * 5.0, -1.0, 1.0)
