class_name SwingPilot
extends Pilot
## A pretend friend on every swivel platform. Swings to and fro just before the carts meet.

## Seconds each way.
const EACH_WAY := 0.7
## Starts at this distance, in metres.
const NEAR := 9.0

var _run: CrashRun
## Can be switched off, to compare with a platform that nobody turns.
var _is_still := "--still" in OS.get_cmdline_user_args()


func _init(run: CrashRun) -> void:
	_run = run


func drive(cart: Cart) -> void:
	var gap := _run.player.global_position.distance_to(_run.rival.global_position)
	var is_swinging := not _is_still and (_run.phase == CrashRun.Phase.CRASH or gap < NEAR)
	cart.lean_all((1.0 if fmod(_run.clock, EACH_WAY * 2.0) < EACH_WAY else -1.0) if is_swinging else 0.0)
