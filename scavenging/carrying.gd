class_name Carrying
extends RefCounted
## What someone has in their hands, or between their teeth. Each holds one small thing, and a
## big piece takes both hands. Runs on the host.

const REACH := 2.1
## Things this close can be picked up without facing them, in metres.
const UNDERFOOT := 0.8
## How fast something turns when it is let go, in radians a second.
const SPIN := 3.0
const EACH_SLOWS := 0.04
## A big piece of this many kilograms slows you as much as anything can.
const HEAVIEST := 70.0
## Where things are held, from the middle of the lower arm and of the head.
const FINGERS := Vector3(0, 0, -0.19)
const TEETH := Vector3(0, -0.07, -0.16)

## In the order of Limbs.grips(), so the first one is in the right hand if there is one.
var loot: Array[Loot] = []
## How many small things a vacuum cleaner has room for. It takes both hands, so while this isn't 0
## they can only put it on their back and lift something big. Then the tank spills.
var tank := 0
## Rivals leave weapons that lie around alone.
var takes_weapons := true

var _walker: Walker
var _list: LootList
var _crowd: Crowd
var _grabs_seen := 0


func _init(walker: Walker, list: LootList, crowd: Crowd) -> void:
	_walker = walker
	_list = list
	_crowd = crowd
	_grabs_seen = walker.input.grabs


func has_big() -> bool:
	return not loot.is_empty() and loot[0].kind == Loot.Kind.BIG


func is_full() -> bool:
	return has_big() or loot.size() >= (tank if tank else Limbs.grips(_walker.missing).size())


## The thing that a left click uses.
func ready_one() -> Loot:
	return loot[0] if loot and not tank else null


## What a right click would pick up, or null.
func target() -> Loot:
	if is_full() and not tank:
		return null
	return _list.nearest(_walker.global_position, REACH, _suits)


func update() -> void:
	if _walker.input.grabs != _grabs_seen:
		_grabs_seen = _walker.input.grabs
		var wanted := target()
		if wanted:
			pick_up(wanted)
		elif loot and not tank:
			put_down(Vector3.UP)
	if loot and _crowd.bins[_walker.team].is_close(_walker.global_position):
		_empty_into_bin()
	_hold()


func pick_up(wanted: Loot) -> void:
	if wanted.kind == Loot.Kind.BIG:
		# Only a tank can have something in it by now.
		drop_all()
		tank = 0
	wanted.take(_walker)
	if wanted.weapon:
		# A weapon goes in the right hand, which is the one that swings.
		loot.push_front(wanted)
	else:
		loot.append(wanted)
	_crowd.grab(wanted.at())


## Lets go of the last thing, or of `wanted`.
func put_down(push: Vector3, wanted: Loot = null) -> Loot:
	var gone: Loot = wanted if wanted else loot[-1]
	loot.erase(gone)
	gone.let_go(_walker.velocity + _walker.facing() * 1.5 + push, _crowd.luck.any_way(SPIN))
	return gone


func drop_all() -> void:
	while loot:
		put_down(Vector3(_crowd.luck.either(2), 3, _crowd.luck.either(2)))
	_hold()


func _suits(wanted: Loot) -> bool:
	if (wanted.kind != Loot.Kind.BIG) if tank else (wanted.kind == Loot.Kind.BIG and loot):
		return false
	if wanted.weapon and (not takes_weapons or Limbs.arms(_walker.missing) == 0):
		return false
	var to := wanted.at() - _walker.global_position
	to.y = 0.0
	return to.length() < UNDERFOOT or to.normalized().dot(_walker.facing()) > 0.3


func _empty_into_bin() -> void:
	var weapons := loot.filter(func(thing: Loot) -> bool: return thing.weapon != "")
	for thing in loot:
		if thing in weapons:
			continue
		thing.is_gone = true
		var amount := {} if thing.perfect else _crowd.worth_to(_walker.team, thing.worth)
		_crowd.bank(_walker.team, thing.bodies, amount, thing.perfect)
	loot.assign(weapons)


func _hold() -> void:
	var busy := 2 if tank else loot.size()
	var way := [WalkPose.Hold.NOTHING, WalkPose.Hold.ONE_HAND, WalkPose.Hold.BOTH_HANDS][busy] as WalkPose.Hold
	if has_big():
		way = WalkPose.Hold.OVERHEAD if _can_lift() else WalkPose.Hold.NOTHING
	var who := _crowd.walkers.find(_walker)
	_crowd.hold(who, way)
	_crowd.carry(who, loot.map(func(thing: Loot) -> Array: return thing.label()))
	_walker.burden = 1.0 - EACH_SLOWS * loot.size()
	if has_big():
		_walker.burden = lerpf(0.75, 0.35, clampf(loot[0].mass() / HEAVIEST, 0.0, 1.0))
		_walker.burden *= 0.75 if Limbs.arms(_walker.missing) < 2 else 1.0
		_hold_big()
	elif tank:
		_keep_in_tank()
	elif loot:
		_hold_small()


## Over your head, or dragged behind you when that can't be done.
func _hold_big() -> void:
	var big := loot[0]
	var at := Vector3(0, 1.92, 0) if _can_lift() else Vector3(0, 0.1, 1.1)
	var turn := Basis(Vector3.UP, _walker.rotation.y - _turned_from(big))
	var spot := _walker.global_transform * at + Vector3.UP * big.half_height()
	big.carry_to(Transform3D(turn * big.bodies[0].global_basis, spot))


func _can_lift() -> bool:
	return Limbs.arms(_walker.missing) > 0 and Limbs.legs(_walker.missing) > 0


## Keeps a big piece turning along with whoever carries it.
func _turned_from(big: Loot) -> float:
	var before: float = big.bodies[0].get_meta("carried_yaw", _walker.rotation.y)
	big.bodies[0].set_meta("carried_yaw", _walker.rotation.y)
	return before


## Each thing moves along with the hand or the teeth that hold it.
func _hold_small() -> void:
	var places := _walker.body.places()
	var grips := Limbs.grips(_walker.missing)
	for i in loot.size():
		var grip := grips[i]
		var tip := TEETH if grip == "head" else FINGERS
		var turn := Basis.IDENTITY if grip == "head" else Basis(Vector3.UP, PI / 2.0)
		var place := Transform3D(turn, tip)
		if loot[i].weapon:
			place = Transform3D(Basis.IDENTITY, tip) * (loot[i].bodies[0] as DroppedWeapon).in_hand()
		loot[i].carry_to(_walker.global_transform * places[grip] * place)


## They stick out of the top of the tank.
func _keep_in_tank() -> void:
	var chest: Transform3D = _walker.global_transform * _walker.body.places().chest
	for i in loot.size():
		loot[i].carry_to(chest * VacuumLook.slot(i))
