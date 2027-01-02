class_name Brawler
extends RefCounted
## How one person fights: big clumsy swings, and how much they can take. Runs on the host.
## Everyone in the way gets hit, friends included.

## Seconds from the click to the blow, and until the next swing can start.
const STRIKE_AT := 0.32
const SWING_TIME := 0.75
const LUNGE := 2.6
const RIVAL_POWER := 0.7
const RECOVERY := 0.08
const STUMBLE := 0.45
## The wits you have left when something took a knockout for you.
const SOFTENED := 0.5

## 1 is wide awake, and 0 is a knockout.
var wits := 1.0
## Divides what a hit takes. A helmet makes it higher.
var toughness := 1.0

var _me: Scavenger
var _scavenge: Scavenge
var _uses_seen := 0
## Seconds into the swing, or below 0 when there is none.
var _clock := -1.0
var _style: Weapon


func _init(me: Scavenger, scavenge: Scavenge) -> void:
	_me = me
	_scavenge = scavenge
	_uses_seen = me.walker.input.uses


func is_swinging() -> bool:
	return _clock >= 0.0


## How far they can hit right now, in metres.
func reach() -> float:
	return _pick_style(_me.carrying.ready_one()).reach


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


## How hard they hit compared to you.
func might() -> float:
	return RIVAL_POWER if _me.walker.is_rival() else 1.0


## `push` is how hard and which way they are sent, in m/s. One of `limbs` comes off if this knocks
## them out.
func take_hit(power: float, push: Vector3, by: Scavenger, limbs: Array[String] = []) -> void:
	_scavenge.crowd.bonk(_me.walker.middle(), power)
	if _me.is_safe():
		return
	wits -= power / toughness
	if _me.brain:
		_me.brain.get_angry(by)
	if wits <= 0.0 and _me.gear.softens_knockout():
		wits = SOFTENED
	if wits > 0.0:
		_me.walker.velocity += push * 0.8
		_me.walker.stumble = STUMBLE
		if _me.carrying.loot:
			_me.carrying.put_down(push * 0.5 + Vector3.UP * 2.0)
		return
	if toughness > 1.0:
		toughness = 1.0
		_scavenge.crowd.knock_hat_off(_me.number)
	var body := _me.go_down(push + Vector3.UP * push.length() * 0.6, _scavenge.crowd)
	var left := limbs.filter(func(limb: String) -> bool: return limb not in body.missing)
	if left:
		body.pop_limb(_scavenge.crowd.luck.pick(left))


func _start() -> void:
	var held := _me.carrying.ready_one()
	if held and held.kind == Loot.Kind.LIMB:
		_scavenge.thrown.throw(_me)
		return
	_style = _pick_style(held)
	_clock = 0.0
	_me.walker.velocity += _me.walker.facing() * LUNGE
	_me.end_safety()
	_scavenge.crowd.swing(_me.number, _style.is_overhead)


func _pick_style(held: Loot) -> Weapon:
	if Limbs.arms(_me.walker.missing) == 0:
		return Weapon.find("head")
	if held and held.weapon:
		return Weapon.find(held.weapon)
	if _me.walker.weapon:
		return Weapon.find(_me.walker.weapon)
	return Weapon.find("club" if held and held.kind == Loot.Kind.SMALL else "fist")


func _strike() -> void:
	var walker := _me.walker
	for other in _scavenge.people:
		if other == _me or other.walker.is_down:
			continue
		var to := other.walker.global_position - walker.global_position
		to.y = 0.0
		if to.length() < _style.reach and to.normalized().dot(walker.facing()) > 0.35:
			var push := walker.facing() * _style.push
			other.brawler.take_hit(_style.power * might(), push, _me, _style.roll_limbs(_scavenge.crowd.luck))
