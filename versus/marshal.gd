class_name Marshal
extends Node
## Makes sure that two people who both steer really meet. Without it they pass each other, or one is
## through the valley before the other gets there. It treats both carts exactly the same, and only the host
## has one.

## How hard the one behind is helped along and the other held back, in m/s² for each metre between them,
## and at most.
const CATCH_UP := 0.2
const MOST_HELP := 3.0
## Slower than this (m/s) nobody is held back.
const CRAWL := 4.0
## Below this (metres from the middle) nobody is held back either, because there is no slope left to pick
## up speed again.
const LOW := 45.0
## The rails act on where a cart is headed this many metres further on, so it eases off instead of bouncing.
const LOOK_AHEAD := 12.0
## How quickly they turn a cart that is headed past them, in radians per second for each radian, and at most.
const TURN := 6.0
const MOST_TURN := 2.5
## A cart that got through the middle first is kept straight for this many metres more.
const PAST_MIDDLE := 20.0


var _run: CrashRun


func _init(run: CrashRun) -> void:
	name = "Marshal"
	_run = run


func _physics_process(delta: float) -> void:
	if _run.phase != CrashRun.Phase.RIDE:
		return
	var ahead := absf(_run.red.global_position.z) - absf(_run.blue.global_position.z)
	_pace(_run.blue, -ahead)
	_pace(_run.red, ahead)
	if _run.blue.global_position.z > _run.red.global_position.z:
		_keep_between(_run.blue, -1.0, delta)
		_keep_between(_run.red, 1.0, delta)


## `behind` is how much further from the middle this cart is than the other one.
func _pace(cart: Cart, behind: float) -> void:
	var speed := cart.linear_velocity.length()
	if behind < 0.0 and (speed < CRAWL or absf(cart.global_position.z) < LOW):
		return
	var help := clampf(behind * CATCH_UP, -MOST_HELP, MOST_HELP)
	cart.apply_central_force(cart.linear_velocity.normalized() * cart.mass * help)


## Turns a cart that is headed past the rails. That costs no speed and does no damage. `way` is which
## way along the valley it should go, 1 or -1.
func _keep_between(cart: Cart, way: float, delta: float) -> void:
	var at := cart.global_position
	var going := cart.linear_velocity
	if at.z * way < -Funnel.FROM or at.z * way > PAST_MIDDLE or going.z * way <= 0.0:
		return
	var room := Funnel.room(at.z + LOOK_AHEAD * way) if at.z * way < -LOOK_AHEAD else Funnel.NARROW
	var aside := at.x + going.x / absf(going.z) * LOOK_AHEAD
	if absf(aside) <= room:
		return
	var wanted := Vector3(clampf(aside, -room, room) - at.x, 0, LOOK_AHEAD * way)
	var off := Vector3(going.x, 0, going.z).signed_angle_to(wanted, Vector3.UP)
	cart.linear_velocity = going.rotated(Vector3.UP, clampf(off * TURN, -MOST_TURN, MOST_TURN) * delta)
	# The cart itself has to face that way too, or its wheels pull it back.
	var facing := (-cart.global_basis.z).slide(Vector3.UP)
	cart.angular_velocity.y = clampf(facing.signed_angle_to(wanted, Vector3.UP) * TURN, -MOST_TURN, MOST_TURN)
	# Being turned isn't a hit.
	cart.damage.expect(cart.linear_velocity)
