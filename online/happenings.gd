class_name Happenings
extends RefCounted
## Writes down what happens in a run on the host, so a friend's computer can repeat it.
## Replay reads the list back. The names are in RunEvents.

var _run: CrashRun
var _movers: Movers
var _carts: Array[Cart]
var _list: Array = []
var _foot: FootHappenings
## Gives the time in milliseconds.
var _clock: Callable
## Health of each part when it was last written down, one list per cart.
var _known_health: Array = []


func _init(run: CrashRun, movers: Movers, clock: Callable) -> void:
	_run = run
	_clock = clock
	_movers = movers
	_carts = [run.blue, run.red]
	run.started.connect(func() -> void: _note(RunEvents.GO, []))
	run.finished.connect(_on_finished)
	run.cargo.opened.connect(_on_cargo_opened)
	run.purse.spilled.connect(_on_cash_spilled)
	run.course.struck.connect(func(number: int, at: Vector3, team: String) -> void:
		_note(RunEvents.STRUCK, [number, at, team]))
	run.guns.launched.connect(func(shell: Shell) -> void: _movers.add([shell]))
	run.guns.struck.connect(func(at: Vector3, size: float) -> void: _note(RunEvents.BLOW, [at, size]))
	run.coop.let_out.connect(_on_chicken_out)
	run.coop.pecked.connect(func(at: Vector3) -> void: _note(RunEvents.PECK, [at]))
	_foot = FootHappenings.new(run, movers, _note)
	for cart in _carts:
		var number := _carts.find(cart)
		_known_health.append(cart.parts.map(func(p: CartPart) -> float: return p.health))
		cart.crashed.connect(func(at: Vector3, strength: float) -> void: _note(RunEvents.HIT, [number, at, strength]))
		cart.bumped.connect(func(at: Vector3, strength: float) -> void: _note(RunEvents.BUMP, [number, at, strength]))
		cart.part_broke.connect(func(at: Vector3, color: Color) -> void: _note(RunEvents.BROKE, [number, at, color]))
		cart.shattered.connect(func(index: int) -> void: _note(RunEvents.SHATTER, [number, index]))
		cart.chunk_lost.connect(_on_chunk_lost.bind(number))
		cart.rider_lost.connect(_on_rider_lost.bind(number))
		cart.fired.connect(func(which: int, _part: CartPart) -> void: _note(RunEvents.FIRED, [number, which]))
		cart.sawed.connect(func(at: Vector3) -> void: _note(RunEvents.SAWED, [number, at]))
		cart.arm_torn.connect(_on_arm_torn.bind(number))


## Hands over everything since the last time.
func take() -> Array:
	_note_wear()
	_foot.note_clock()
	var list := _list
	_list = []
	return list


func _note(name: String, details: Array) -> void:
	_list.append([_clock.call(), name] + details)


func _note_wear() -> void:
	for number in _carts.size():
		var worn := []
		var known: Array = _known_health[number]
		for i in known.size():
			var p := _carts[number].parts[i]
			if p.attached and p.health != known[i]:
				known[i] = p.health
				worn.append([i, p.health, p.rest_tilt])
		if worn:
			_note(RunEvents.WORN, [number, worn])


func _on_chunk_lost(chunk: Debris, number: int) -> void:
	var pieces := chunk.pieces.map(func(piece: Dictionary) -> Array:
		return [_carts[number].parts.find(piece.part), piece.at])
	_note(RunEvents.CHUNK, [number, pieces, chunk.global_position])
	_movers.add([chunk])


func _on_chicken_out(cart: Cart, index: int, chicken: Chicken) -> void:
	_note(RunEvents.CHICKEN, [_carts.find(cart), index])
	_movers.add([chicken])


func _on_rider_lost(cart: Cart, _is_little_guy: bool, ragdoll: Ragdoll, number: int) -> void:
	var first := _movers.add(ragdoll.pieces.values())
	_note(RunEvents.THROWN, [number, cart.parts.find(ragdoll.part), ragdoll.thrown_from])
	_foot.watch_limbs(ragdoll, first)


func _on_arm_torn(arm: LooseArm, number: int) -> void:
	_note(RunEvents.ARM, [number, arm.side])
	_movers.add(arm.pieces.values())


func _on_cargo_opened(container: int, looks: Array[int], pieces: Array[LooseScrap]) -> void:
	_note(RunEvents.CARGO, [container, looks])
	_movers.add(pieces)


func _on_cash_spilled(at: Vector3, _amount: int, wads: Array[LooseScrap]) -> void:
	_note(RunEvents.PURSE, [at])
	_movers.add(wads)


## The result goes along so the friend's computer can check that it agrees.
func _on_finished(crashed: bool) -> void:
	_note_wear()
	_note(RunEvents.FINISH, [crashed, Standings.outcome(_run)])
