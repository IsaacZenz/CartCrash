class_name ScavengerBrain
extends RefCounted
## Decides for a rival on foot. Mostly they collect scrap. They swing at whoever comes close
## to what they want, and go after whoever hit them for a while. How close and how long depends on
## their RivalKind.

## Rivals walk at this share of your speed.
const PACE := 0.62
const REST := 1.3
## Slower than this share of walking speed for a moment means something is in the way.
const STUCK_SPEED := 0.3
const STUCK_TIME := 0.5
const SIDESTEP_TIME := 0.8
## They stop looking for more this many seconds before the end.
const HEAD_HOME := 9.0
## Seconds someone runs around in panic after a chicken pecks them.
const PANIC := 2.5
## How far they swerve while they do, in radians, and how fast.
const SWERVE := Vector2(0.9, 7.0)

## What they leave lying around.
const NO_SCRAP := [Loot.Kind.BIG, Loot.Kind.WEAPON]

var _me: Scavenger
var _scavenge: Scavenge
var _kind: RivalKind
var _shooter: Shooter
var _wanted: Loot
var _enemy: Scavenger
var _angry_for := 0.0
var _scary: Node3D
var _panic_for := 0.0
var _rest := 0.0
var _stuck_for := 0.0
var _sidestep := 0.0
var _side := 1.0


func _init(me: Scavenger, scavenge: Scavenge, kind: RivalKind) -> void:
	_me = me
	_scavenge = scavenge
	_kind = kind
	me.carrying.takes_weapons = false
	_shooter = Shooter.new(me, scavenge, kind)


func get_angry(at: Scavenger) -> void:
	_enemy = at
	_angry_for = _kind.grudge


func get_pecked(by: Node3D) -> void:
	get_scared(by)


## Drops everything and runs.
func get_scared(by: Node3D) -> void:
	_scary = by
	_panic_for = PANIC
	_wanted = null
	_me.carrying.drop_all()


func is_panicking() -> bool:
	return _panic_for > 0.0


func think(delta: float) -> void:
	_panic_for -= delta
	_angry_for -= delta
	_rest -= delta
	var foe := null if is_panicking() else _find_foe()
	var target := null if foe or is_panicking() else _shooter.aim(delta)
	if is_panicking():
		_run_away()
	elif foe:
		_attack(foe)
	elif target:
		_face(_gap(target.walker.global_position))
		_me.walker.input.move = Vector3.ZERO
	elif _is_done():
		_go(_scavenge.crowd.bins[_me.walker.team].global_position, delta)
	else:
		_collect(delta)


func _find_foe() -> Scavenger:
	if _angry_for > 0.0 and _enemy and _enemy.is_fair_game():
		return _enemy
	var nearest: Scavenger = null
	var closest := _kind.temper
	for person in _scavenge.people:
		var is_foe := person.walker.team != _me.walker.team and person.is_fair_game()
		if is_foe and _gap(person.walker.global_position).length() < closest:
			closest = _gap(person.walker.global_position).length()
			nearest = person
	return nearest


func _attack(foe: Scavenger) -> void:
	var to := _gap(foe.walker.global_position)
	_face(to)
	var reach := _me.brawler.reach()
	_me.walker.input.move = to.normalized() if to.length() > reach * 0.75 else Vector3.ZERO
	if to.length() < reach * 0.95 and _rest <= 0.0 and not _me.brawler.is_swinging():
		_rest = REST
		_me.walker.input.uses += 1


func _run_away() -> void:
	var swerve := SWERVE.x * sin(_panic_for * SWERVE.y)
	var way := -_gap(_scary.global_position).normalized().rotated(Vector3.UP, swerve)
	_face(way)
	_me.walker.input.move = way


func _is_done() -> bool:
	if _me.carrying.loot.is_empty():
		return false
	if _me.carrying.loot.any(_is_liked):
		return true
	return _me.carrying.is_full() or _scavenge.crowd.time_left < HEAD_HOME


func _collect(delta: float) -> void:
	if not _wanted or not _wanted.is_free():
		_wanted = _find_loot()
	if not _wanted:
		_me.walker.input.move = Vector3.ZERO
		if _me.carrying.loot:
			_go(_scavenge.crowd.bins[_me.walker.team].global_position, delta)
		return
	_go(_wanted.at(), delta)
	if _gap(_wanted.at()).length() < 0.7 and _me.carrying.target():
		_me.walker.input.grabs += 1
		_wanted = null


## What they like best comes first, however far away it is.
func _find_loot() -> Loot:
	var at := _me.walker.global_position
	var suits := func(loot: Loot) -> bool: return loot.kind not in NO_SCRAP and not _is_claimed(loot)
	var best: Loot = null
	if _kind.likes:
		best = _scavenge.loot.nearest(at, 60.0, func(loot: Loot) -> bool: return _is_liked(loot) and suits.call(loot))
	return best if best else _scavenge.loot.nearest(at, 60.0, suits)


func _is_liked(loot: Loot) -> bool:
	return loot.worth.has(_kind.likes)


## Someone else on the team is already after it.
func _is_claimed(loot: Loot) -> bool:
	return _scavenge.people.any(func(person: Scavenger) -> bool:
		return person != _me and person.brain and person.brain._wanted == loot)


## Walks somewhere, and steps aside when something is in the way.
func _go(to: Vector3, delta: float) -> void:
	var way := _gap(to).normalized()
	var speed := Vector2(_me.walker.velocity.x, _me.walker.velocity.z).length()
	var is_slow := speed < Limbs.speed(_me.walker.missing) * _me.walker.pace * STUCK_SPEED
	_stuck_for = _stuck_for + delta if is_slow else 0.0
	if _stuck_for > STUCK_TIME:
		_stuck_for = 0.0
		_sidestep = SIDESTEP_TIME
		_side = -_side
	_sidestep -= delta
	if _sidestep > 0.0:
		way = way.rotated(Vector3.UP, _side * 1.7)
	_face(way)
	_me.walker.input.move = way


func _face(way: Vector3) -> void:
	_me.walker.input.yaw = atan2(-way.x, -way.z)


func _gap(to: Vector3) -> Vector3:
	var gap := to - _me.walker.global_position
	gap.y = 0.0
	return gap
