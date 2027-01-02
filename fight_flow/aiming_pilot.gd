class_name AimingPilot
extends Pilot
## Steers for where another cart will be when they meet, because that one may be all over the
## road. Used by rivals and by the automatic test.

## Looks at most this many seconds ahead.
const MOST_LEAD := 1.5
## Further from the target than this, it just follows the road, and looks this far ahead.
const FAR := 60.0
const ROAD_AHEAD := 13.0
## Any harder at this speed and the cart spins around. Aiming at a cart is worth that risk.
const EASY_STEER := 0.28
## How much it steers against a turn that is already going.
const COUNTER := 0.35
## How hard a rival is held back or helped along, so both carts reach the middle together even when
## one of them ran into something. In m/s² for each metre of difference, and at most.
const CATCH_UP := 0.35
const MOST_HELP := 5.0

## What is on the road, to steer around. Null when that doesn't matter.
var course: Course
## Only rivals do this. You get what gravity gives you.
var keeps_pace := false

var _target: Cart
## Shifts the aim sideways, in metres.
var _miss: float


func _init(target: Cart, miss: float) -> void:
	_target = target
	_miss = miss


func drive(cart: Cart) -> void:
	if _is_on_the_way(cart):
		_follow_road(cart)
		if keeps_pace:
			_keep_pace(cart)
		return
	var gap := _target.global_position - cart.global_position
	var closing := (cart.linear_velocity - _target.linear_velocity).dot(gap.normalized())
	var lead := minf(gap.length() / maxf(closing, 1.0), MOST_LEAD)
	var aside := _miss + _target.linear_velocity.x * lead
	var to := cart.to_local(_target.global_position + Vector3(aside, 0, 0))
	var is_past := to.z > -2.0
	cart.steer = 0.0 if is_past else clampf(atan2(to.x, -to.z) * 5.0, -1.0, 1.0)


## Only roads with bends or obstacles need looking at. On a plain one it aims from the start.
func _is_on_the_way(cart: Cart) -> bool:
	var is_plain := cart.context.ground.level.place.winding == 0.0 and (not course or course.things.is_empty())
	return not is_plain and cart.global_position.distance_to(_target.global_position) > FAR


func _follow_road(cart: Cart) -> void:
	var at := cart.global_position
	var way := signf(_target.global_position.z - at.z)
	var z := at.z + way * ROAD_AHEAD
	var x := cart.context.ground.road_x(z) + (course.gap_beside(at, way) if course else 0.0)
	var to := cart.to_local(cart.context.ground.on_ground(x, z))
	# Facing the wrong way, only time helps.
	var turning := cart.angular_velocity.y * COUNTER
	cart.steer = 0.0 if to.z > 0.0 else clampf(atan2(to.x, -to.z) + turning, -EASY_STEER, EASY_STEER)


func _keep_pace(cart: Cart) -> void:
	var behind := absf(cart.global_position.z) - absf(_target.global_position.z)
	var way := cart.linear_velocity.normalized()
	# Never held back so far down that it has no slope left to pick up speed again.
	if behind > 0.0 or (cart.linear_velocity.length() > 4.0 and absf(cart.global_position.z) > Course.LAST + 10.0):
		cart.apply_central_force(way * cart.mass * clampf(behind * CATCH_UP, -MOST_HELP, MOST_HELP))
