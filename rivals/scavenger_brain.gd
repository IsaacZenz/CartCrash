class_name ScavengerBrain
extends RefCounted
## Decides for a rival on foot. Mostly they collect scrap. They swing at whoever comes close
## to what they want, and go after whoever hit them for a while.

## Rivals walk at this share of your speed.
const PACE := 0.62
const TOO_CLOSE := 1.7
const GRUDGE := 5.0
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

var _me: Scavenger
var _scavenge: Scavenge
var _wanted: Loot
var _enemy: Scavenger
var _angry_for := 0.0
var _scary: Node3D
var _panic_for := 0.0
var _rest := 0.0
var _stuck_for := 0.0
var _sidestep := 0.0
var _side := 1.0


func _init(me: Scavenger, scavenge: Scavenge) -> void:
	_me = me
	_scavenge = scavenge


func get_angry(at: Scavenger) -> void:
	_enemy = at
	_angry_for = GRUDGE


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
	var foe := _find_foe()
	if is_panicking():
		_run_away()
	elif foe:
		_attack(foe)
	elif _is_done():
		_go(_scavenge.crowd.bins[_me.walker.team].global_position, delta)
	else:
		_collect(delta)


func _find_foe() -> Scavenger:
	if _angry_for > 0.0 and _enemy and not _enemy.walker.is_down:
		return _enemy
	for person in _scavenge.people:
		var is_foe := person.walker.team != _me.walker.team and not person.walker.is_down
		if is_foe and _gap(person.walker.global_position).length() < TOO_CLOSE:
			return person
	return null


func _attack(foe: Scavenger) -> void:
	var to := _gap(foe.walker.global_position)
	_face(to)
	_me.walker.input.move = to.normalized() if to.length() > 1.0 else Vector3.ZERO
	if to.length() < 1.3 and _rest <= 0.0 and not _me.brawler.is_swinging():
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
	return _me.carrying.is_full() or _scavenge.crowd.time_left < HEAD_HOME


func _collect(delta: float) -> void:
	if not _wanted or not _wanted.is_free():
		_wanted = _scavenge.loot.nearest(_me.walker.global_position, 60.0, func(loot: Loot) -> bool:
			return loot.kind != Loot.Kind.BIG and not _is_claimed(loot))
	if not _wanted:
		_me.walker.input.move = Vector3.ZERO
		if _me.carrying.loot:
			_go(_scavenge.crowd.bins[_me.walker.team].global_position, delta)
		return
	_go(_wanted.at(), delta)
	if _gap(_wanted.at()).length() < 0.7 and _me.carrying.target():
		_me.walker.input.grabs += 1
		_wanted = null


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
