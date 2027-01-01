class_name FootReplay
extends RefCounted
## Repeats on a friend's computer what FootHappenings wrote down.

var doers := {
	"assemble": _assemble, "knock": _knock, "rise": _rise, "swing": _swing, "bonk": _bonk, "grab": _grab,
	"hold": _hold, "carry": _carry, "hint": _hint, "bank": _bank, "perfect": _perfect, "clock": _clock, "popped": _popped,
	"gear": _gear,
	"shoot": _shoot, "end_shot": _end_shot, "hat": _hat, "spoils": _spoils,
}

var _run: ReplayRun
var _movers: Movers
## Floppy bodies, by the number of their first piece. Shared with Replay.
var _thrown: Dictionary


func _init(run: ReplayRun, movers: Movers, thrown: Dictionary) -> void:
	_run = run
	run.crowd.spoils.fell.connect(_on_spoils_fell)
	_movers = movers
	_thrown = thrown


## From now on the host says where this body goes.
func take_over(ragdoll: Ragdoll) -> void:
	ragdoll.decides = false
	ragdoll.pieces.values().map(Puppet.make)
	_thrown[_movers.add(ragdoll.pieces.values())] = ragdoll


func _assemble(rows: Array) -> void:
	_run.crowd.assemble(rows)
	_run.start_scavenge()
	_movers.add(_run.crowd.walkers)
	_movers.add(_run.crowd.bolts.filter(func(bolt: Bolt) -> bool: return bolt != null))


func _knock(who: int) -> void:
	take_over(_run.crowd.knock(who, Vector3.ZERO))


func _rise(who: int, at: Vector3, yaw: float) -> void:
	_run.crowd.rise(who, at, yaw)


func _swing(who: int, has_club: bool) -> void:
	_run.crowd.swing(who, has_club)


func _bonk(at: Vector3, strength: float) -> void:
	_run.crowd.bonk(at, strength)


func _grab(at: Vector3) -> void:
	_run.crowd.grab(at)


func _hold(who: int, how: WalkPose.Hold) -> void:
	_run.crowd.hold(who, how)


func _carry(who: int, things: Array) -> void:
	_run.crowd.carry(who, things)


func _hint(who: int, words: String) -> void:
	_run.crowd.hint(who, words)


func _gear(who: int, what: String) -> void:
	_run.crowd.use_gear(who, what)


func _bank(team: String, numbers: Array, amount: Dictionary, perfect: String) -> void:
	_run.crowd.bank(team, numbers.map(_movers.thing_number), amount, perfect)


func _perfect(number: int) -> void:
	_movers.thing_number(number).make_perfect()


func _clock(left: float) -> void:
	_run.crowd.time_left = left


func _shoot(who: int, kind: String, at: Vector3, velocity: Vector3) -> void:
	_run.crowd.shots.shoot(who, kind, at, velocity)


func _end_shot(number: int, at: Vector3) -> void:
	_run.crowd.shots.end(number, at)


func _hat(who: int) -> void:
	_run.crowd.knock_hat_off(who)


func _spoils(who: int) -> void:
	_run.crowd.spoils.fall(who, _run.crowd.walkers[who], Vector3.ZERO)


## The host says where they go.
func _on_spoils_fell(_who: int, things: Array[LooseScrap]) -> void:
	things.map(Puppet.make)
	_movers.add(things)


func _popped(first: int, limb: String) -> void:
	_thrown[first].pop_limb(limb)
