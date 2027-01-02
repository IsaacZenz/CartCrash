class_name FootHappenings
extends RefCounted
## Writes down what people on foot do on the host. FootReplay repeats it. This is the second
## half of Happenings, about the scramble for scrap.

var _run: CrashRun
var _movers: Movers
## Happenings._note: takes a name and the details.
var _note: Callable
var _last_second := -1


func _init(run: CrashRun, movers: Movers, note: Callable) -> void:
	_run = run
	_movers = movers
	_note = note
	var crowd := run.crowd
	crowd.assembled.connect(_on_assembled)
	crowd.knocked.connect(_on_knocked)
	crowd.got_up.connect(func(who: int, at: Vector3, yaw: float) -> void: _note.call(RunEvents.RISE, [who, at, yaw]))
	crowd.hat_lost.connect(func(who: int) -> void: _note.call(RunEvents.HAT, [who]))
	crowd.swung.connect(func(who: int, has_club: bool) -> void: _note.call(RunEvents.SWING, [who, has_club]))
	crowd.bonked.connect(func(at: Vector3, strength: float) -> void: _note.call(RunEvents.BONK, [at, strength]))
	crowd.grabbed.connect(func(at: Vector3) -> void: _note.call(RunEvents.GRAB, [at]))
	crowd.held.connect(func(who: int, how: WalkPose.Hold) -> void: _note.call(RunEvents.HOLD, [who, how]))
	crowd.carried.connect(func(who: int, things: Array) -> void: _note.call(RunEvents.CARRY, [who, things]))
	crowd.hinted.connect(func(who: int, words: String) -> void: _note.call(RunEvents.HINT, [who, words]))
	crowd.geared.connect(func(who: int, what: String) -> void: _note.call(RunEvents.GEAR, [who, what]))
	crowd.banked.connect(_on_banked)
	crowd.shots.shot.connect(func(who: int, kind: String, at: Vector3, velocity: Vector3) -> void:
		_note.call(RunEvents.SHOOT, [who, kind, at, velocity]))
	crowd.shots.ended.connect(func(number: int, at: Vector3) -> void: _note.call(RunEvents.END_SHOT, [number, at]))
	crowd.spoils.fell.connect(func(who: int, things: Array[LooseScrap]) -> void:
		_note.call(RunEvents.SPOILS, [who])
		_movers.add(things))
	run.scavenge.loot.perfect_found.connect(func(chunk: Debris) -> void:
		_note.call(RunEvents.PERFECT, [_movers.number_of(chunk)]))


## `first` is the number of the body's first piece.
func watch_limbs(ragdoll: Ragdoll, first: int) -> void:
	ragdoll.limb_popped.connect(func(_at: Vector3, limb: String) -> void: _note.call(RunEvents.POPPED, [first, limb]))


## Once a second, because the clock runs faster while everyone naps.
func note_clock() -> void:
	var second := ceili(_run.crowd.time_left)
	if second != _last_second and _run.phase == CrashRun.Phase.SCAVENGE:
		_last_second = second
		_note.call(RunEvents.CLOCK, [_run.crowd.time_left])


func _on_assembled(rows: Array) -> void:
	_note.call(RunEvents.ASSEMBLE, [rows])
	_movers.add(_run.crowd.walkers)
	_movers.add(_run.crowd.bolts.filter(func(bolt: Bolt) -> bool: return bolt != null))


func _on_knocked(who: int, ragdoll: Ragdoll) -> void:
	_note.call(RunEvents.KNOCK, [who])
	watch_limbs(ragdoll, _movers.add(ragdoll.pieces.values()))


func _on_banked(team: String, bodies: Array, amount: Dictionary, perfect: String) -> void:
	_note.call(RunEvents.BANK, [team, bodies.map(_movers.number_of), amount, perfect])
