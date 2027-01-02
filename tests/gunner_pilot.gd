class_name GunnerPilot
extends Pilot
## A pretend friend behind a big weapon. Turns it towards the rival and fires once it points there.

## Fires from this close, in metres.
const NEAR := 30.0
## And when it is off by less than this, in radians.
const STEADY := 0.04

var _run: CrashRun
## Can be switched off, to compare with a weapon that nobody uses.
var _is_still := "--still" in OS.get_cmdline_user_args()


func _init(run: CrashRun) -> void:
	_run = run


func drive(cart: Cart) -> void:
	var number := cart.triggers.loaded_gun("passenger")
	if _is_still or not number:
		cart.lean_all(0.0)
		return
	var gun := cart.triggers.all()[number - 1]
	var place := PartHits.place(cart, gun)
	var gap := _run.red.global_position - place.origin
	# Both keep going while the shot is on its way.
	var closing := _run.red.linear_velocity - cart.linear_velocity
	gap += closing * gap.length() / (ShellKind.find(gun.def.shot).speed + closing.length())
	var aim := place.basis.inverse() * gap
	var off := atan2(-aim.x, -aim.z)
	cart.lean_all(clampf(-off * 4.0, -1.0, 1.0))
	if gap.length() < NEAR and absf(off) < STEADY:
		_run.fire(Teams.BLUE, "passenger", number)
