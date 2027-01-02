class_name Shooter
extends RefCounted
## Decides when a rival throws a purse or fires a laser. They stop and turn around for it, which
## gives you a moment to get out of the way.

const AIM_TIME := 0.6
## Seconds between the shots of one burst.
const BURST_GAP := 0.35

var _me: Scavenger
var _scavenge: Scavenge
var _kind: RivalKind
var _rest: float
var _aimed_for := 0.0
var _target: Scavenger
## How many they fired of the burst they are in.
var _fired := 0


func _init(me: Scavenger, scavenge: Scavenge, kind: RivalKind) -> void:
	_me = me
	_scavenge = scavenge
	_kind = kind
	# So a whole crew doesn't fire at once.
	_rest = scavenge.crowd.luck.randf_range(0.3, 1.0) * kind.shot_rest


## Whoever they are aiming at right now, or null. Fires when they have aimed long enough.
func aim(delta: float) -> Scavenger:
	_rest -= delta
	if _rest > 0.0 or not _kind.shot or Limbs.arms(_me.walker.missing) == 0:
		return null
	if not _target or not _is_in_range(_target):
		_aimed_for = 0.0
		_fired = 0
		_target = _find_target()
		if not _target:
			return null
	_aimed_for += delta
	if _aimed_for >= AIM_TIME:
		_fire()
	return _target


func _fire() -> void:
	var aside := _scavenge.crowd.luck.either(1.0) * _kind.shot_miss
	_scavenge.crowd.swing(_me.number, ShotKind.find(_kind.shot).gravity > 0.0)
	_scavenge.shots.fire(_me, _kind.shot, aside, _target.walker.middle())
	_fired += 1
	if _fired < _kind.shot_burst:
		_aimed_for = AIM_TIME - BURST_GAP
		return
	_rest = _kind.shot_rest * _scavenge.crowd.luck.randf_range(0.8, 1.2)
	_target = null


func _find_target() -> Scavenger:
	var best: Scavenger = null
	for person in _scavenge.people:
		if person.walker.team != _me.walker.team and _is_in_range(person):
			if not best or _distance(person) < _distance(best):
				best = person
	return best


func _is_in_range(person: Scavenger) -> bool:
	var gap := _distance(person)
	return person.is_fair_game() and gap > _kind.shot_range.x and gap < _kind.shot_range.y


func _distance(person: Scavenger) -> float:
	return person.walker.global_position.distance_to(_me.walker.global_position)
