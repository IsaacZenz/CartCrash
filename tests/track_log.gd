class_name TrackLog
extends Node
## Writes down where everything is at every physics tick, so tools/check_repeats.py can find the first
## tick where two games with the same seed differ.

## Each line is the run, the tick, the phase, the slow motion, the blue cart, the red one, and then one
## number made from everything else that moves.
var _file: FileAccess
var _run: CrashRun
var _runs := 0
var _tick := 0


func _init(path: String) -> void:
	# After everyone else has had their say in this tick.
	process_physics_priority = 1000
	_file = FileAccess.open(path, FileAccess.WRITE)


func follow(run: CrashRun) -> void:
	_run = run
	_runs += 1
	_tick = 0


func _physics_process(_delta: float) -> void:
	_tick += 1
	var phase: String = CrashRun.Phase.keys()[_run.phase]
	_file.store_line("\t".join([_runs, _tick, phase, _exact(Engine.time_scale), _place(_run.blue), _place(_run.red),
		_others()]))


func _place(cart: Cart) -> String:
	var spin := cart.global_basis.get_rotation_quaternion()
	var at := cart.global_position
	return " ".join([at.x, at.y, at.z, spin.x, spin.y, spin.z, spin.w].map(_exact))


## Every bit of the number counts, so this doesn't round.
func _exact(number: float) -> String:
	return String.num_scientific(number)


## Debris, bodies, scrap and everyone on foot.
func _others() -> int:
	var places := []
	for thing: Node in _run.find_children("*", "CollisionObject3D", true, false) + _run.crowd.walkers:
		places.append(thing.global_transform)
	return hash(var_to_bytes(places))
