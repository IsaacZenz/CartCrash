class_name Brawler
extends RefCounted
## How one person fights: big clumsy swings, and how much they can take. Runs on the host.
## Everyone in the way gets hit, friends included.

## Seconds from the click to the blow, and until the next swing can start.
const STRIKE_AT := 0.32
const SWING_TIME := 0.75
const LUNGE := 2.6
## Reach in metres, and how much of a full set of wits a hit takes.
const FIST := {reach = 1.35, power = 0.6, push = 4.0}
const CLUB := {reach = 1.9, power = 1.0, push = 6.0}
const HEAD := {reach = 1.15, power = 0.4, push = 4.5}
## How often a club takes an arm along.
const ARM_CHANCE := 0.2
const RIVAL_POWER := 0.7
const RECOVERY := 0.08
const STUMBLE := 0.45

## 1 is wide awake, and 0 is a knockout.
var wits := 1.0

var _me: Scavenger
var _scavenge: Scavenge
var _uses_seen := 0
## Seconds into the swing, or below 0 when there is none.
var _clock := -1.0
var _style := FIST


func _init(me: Scavenger, scavenge: Scavenge) -> void:
	_me = me
	_scavenge = scavenge
	_uses_seen = me.walker.input.uses


func is_swinging() -> bool:
	return _clock >= 0.0


func recover() -> void:
	wits = 1.0
	_clock = -1.0
	_uses_seen = _me.walker.input.uses


func update(delta: float) -> void:
	wits = minf(wits + RECOVERY * delta, 1.0)
	if is_swinging():
		var before := _clock
		_clock += delta
		if before < STRIKE_AT and _clock >= STRIKE_AT:
			_strike()
		if _clock >= SWING_TIME:
			_clock = -1.0
			_uses_seen = _me.walker.input.uses
	elif _me.walker.input.uses != _uses_seen:
		_uses_seen = _me.walker.input.uses
		_start()


## `push` is how hard and which way they are sent, in m/s.
func take_hit(power: float, push: Vector3, by: Scavenger, takes_arm := false) -> void:
	wits -= power
	_scavenge.crowd.bonk(_me.walker.middle(), power)
	if _me.brain:
		_me.brain.get_angry(by)
	if wits > 0.0:
		_me.walker.velocity += push * 0.8
		_me.walker.stumble = STUMBLE
		if _me.carrying.loot:
			_me.carrying.put_down(push * 0.5 + Vector3.UP * 2.0)
		return
	var body := _me.go_down(push + Vector3.UP * push.length() * 0.6, _scavenge.crowd)
	var arms := ["arm_l", "arm_r"].filter(func(arm: String) -> bool: return arm not in body.missing)
	if takes_arm and arms:
		body.pop_limb(arms.pick_random())


func _start() -> void:
	var held := _me.carrying.ready_one()
	if held and held.kind == Loot.Kind.LIMB:
		_scavenge.thrown.throw(_me)
		return
	_style = FIST
	if Limbs.arms(_me.walker.missing) == 0:
		_style = HEAD
	elif held and held.kind == Loot.Kind.SMALL:
		_style = CLUB
	_clock = 0.0
	_me.walker.velocity += _me.walker.facing() * LUNGE
	_scavenge.crowd.swing(_me.number, _style == CLUB)


func _strike() -> void:
	var walker := _me.walker
	for other in _scavenge.people:
		if other == _me or other.walker.is_down:
			continue
		var to := other.walker.global_position - walker.global_position
		to.y = 0.0
		if to.length() < _style.reach and to.normalized().dot(walker.facing()) > 0.35:
			var power: float = _style.power * (1.0 if walker.is_mine() else RIVAL_POWER)
			var takes_arm := _style == CLUB and randf() < ARM_CHANCE
			other.brawler.take_hit(power, walker.facing() * _style.push, _me, takes_arm)
