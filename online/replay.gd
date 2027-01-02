class_name Replay
extends RefCounted
## Repeats on a friend's computer what the host wrote down in Happenings.
## Every name in RunEvents has a function here or in FootReplay.

## The two computers ended up with a different result. This is a bug if it ever happens.
signal disagreed(host_says: String, i_say: String)
signal agreed

var _run: ReplayRun
var _movers: Movers
var _carts: Array[Cart]
var _waiting: Array = []
## Thrown people, by the number of their first piece.
var _thrown := {}
var _foot: FootReplay
var _doers := {
	RunEvents.GO: _go,
	RunEvents.HIT: _hit,
	RunEvents.BUMP: _bump,
	RunEvents.BROKE: _broke,
	RunEvents.WORN: _worn,
	RunEvents.CHUNK: _chunk,
	RunEvents.THROWN: _throw,
	RunEvents.ARM: _arm,
	RunEvents.CARGO: _cargo,
	RunEvents.FINISH: _finish,
	RunEvents.FIRED: _fired,
	RunEvents.SHATTER: _shatter,
	RunEvents.CHICKEN: _chicken,
	RunEvents.PECK: _peck,
	RunEvents.SAWED: _sawed,
	RunEvents.PURSE: _purse,
	RunEvents.STRUCK: _struck,
	RunEvents.BLOW: _blow,
}


func _init(run: ReplayRun, movers: Movers) -> void:
	_run = run
	_movers = movers
	_carts = [run.blue, run.red]
	run.guns.launched.connect(func(shell: Shell) -> void: _movers.add([shell]))
	_foot = FootReplay.new(run, movers, _thrown)
	_doers.merge(_foot.doers)


func add(list: Array) -> void:
	_waiting.append_array(list)


## Does everything that had happened by `time` on the host's clock.
func catch_up(time: float) -> void:
	while _waiting and _waiting[0][0] <= time:
		var happening: Array = _waiting.pop_front()
		var event: String = happening[1]
		if _doers.has(event):
			_doers[event].callv(happening.slice(2))
		else:
			push_error("The host sent \"%s\", but Replay has no function for it" % event)


func _go() -> void:
	_run.start_ride()


func _hit(number: int, at: Vector3, strength: float) -> void:
	_carts[number].crashed.emit(at, strength)


func _bump(number: int, at: Vector3, strength: float) -> void:
	_carts[number].bumped.emit(at, strength)


func _broke(number: int, at: Vector3, color: Color) -> void:
	_carts[number].part_broke.emit(at, color)


func _worn(number: int, worn: Array) -> void:
	for row: Array in worn:
		_carts[number].parts[row[0]].match_wear(row[1], row[2])


func _chunk(number: int, pieces: Array, center: Vector3) -> void:
	var chunk := Debris.new()
	for piece: Array in pieces:
		var p := _carts[number].parts[piece[0]]
		p.detach()
		chunk.pieces.append({part = p, at = piece[1]})
	Puppet.make(chunk)
	_run.add_child(chunk)
	chunk.build(center)
	_movers.add([chunk])


func _shatter(number: int, index: int) -> void:
	_carts[number].parts[index].detach()
	_carts[number].shattered.emit(index)


func _chicken(number: int, index: int) -> void:
	_movers.add([_run.coop.open(_carts[number], index)])


func _struck(number: int, at: Vector3, team: String) -> void:
	_run.course.strike(number, at, team)


func _blow(at: Vector3, size: float) -> void:
	_run.guns.struck.emit(at, size)


func _peck(at: Vector3) -> void:
	_run.coop.pecked.emit(at)


func _throw(number: int, index: int, from: Transform3D) -> void:
	var cart := _carts[number]
	cart.parts[index].detach()
	cart.rider_lost.connect(_on_rider_lost, CONNECT_ONE_SHOT)
	cart.riders.release(cart.parts[index], from, Vector3.ZERO)


func _on_rider_lost(_cart: Cart, _is_little_guy: bool, ragdoll: Ragdoll) -> void:
	_foot.take_over(ragdoll)


func _arm(number: int, side: String) -> void:
	var cart := _carts[number]
	cart.arm_torn.connect(_on_arm_torn, CONNECT_ONE_SHOT)
	cart.riders.tear_arm(_find_driver(cart), side, Vector3.ZERO)


func _fired(number: int, which: int) -> void:
	_carts[number].triggers.pull(which)


func _sawed(number: int, at: Vector3) -> void:
	_carts[number].sawed.emit(at)


func _find_driver(cart: Cart) -> CartPart:
	return cart.parts[cart.parts.find_custom(func(p: CartPart) -> bool: return p.type == "driver")]


func _on_arm_torn(arm: LooseArm) -> void:
	arm.pieces.values().map(Puppet.make)
	_movers.add(arm.pieces.values())


func _cargo(container: int, looks: Array) -> void:
	_run.cargo.opened.connect(_on_cargo_opened, CONNECT_ONE_SHOT)
	var numbers: Array[int] = []
	numbers.assign(looks)
	_run.cargo.open_number(container, numbers, 0.0)


func _on_cargo_opened(_container: int, _looks: Array[int], pieces: Array[LooseScrap]) -> void:
	pieces.map(Puppet.make)
	_movers.add(pieces)


func _purse(at: Vector3) -> void:
	_run.purse.spilled.connect(_on_cash_spilled, CONNECT_ONE_SHOT)
	_run.purse.spill(at)


func _on_cash_spilled(_at: Vector3, _amount: int, wads: Array[LooseScrap]) -> void:
	wads.map(Puppet.make)
	_movers.add(wads)


func _finish(crashed: bool, host_says: String) -> void:
	_run.finish(crashed)
	if Standings.outcome(_run) != host_says:
		disagreed.emit(host_says, Standings.outcome(_run))
	else:
		agreed.emit()
