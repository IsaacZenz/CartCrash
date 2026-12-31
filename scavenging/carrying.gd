class_name Carrying
extends RefCounted
## What someone has in their hands, or between their teeth. Runs on the host.

const REACH := 2.1
## Things this close can be picked up without facing them, in metres.
const UNDERFOOT := 0.8
const EACH_SLOWS := 0.04
## A big piece of this many kilograms slows you as much as anything can.
const HEAVIEST := 70.0

var loot: Array[Loot] = []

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
	return has_big() or loot.size() >= Limbs.room(_walker.missing)


## The thing that a left click uses.
func top() -> Loot:
	return loot[-1] if loot else null


## What a right click would pick up, or null.
func target() -> Loot:
	if is_full():
		return null
	return _list.nearest(_walker.global_position, REACH, _suits)


func update() -> void:
	if _walker.input.grabs != _grabs_seen:
		_grabs_seen = _walker.input.grabs
		var wanted := target()
		if wanted:
			pick_up(wanted)
		elif loot:
			put_down(Vector3.UP)
	if loot and _crowd.bins[_walker.team].is_close(_walker.global_position):
		_empty_into_bin()
	_hold()


func pick_up(wanted: Loot) -> void:
	wanted.take(_walker)
	loot.append(wanted)
	_crowd.grab(wanted.at())


## Lets go of the last thing.
func put_down(push: Vector3) -> Loot:
	var gone: Loot = loot.pop_back()
	gone.let_go(_walker.velocity + _walker.facing() * 1.5 + push, 3.0)
	return gone


func drop_all() -> void:
	while loot:
		put_down(Vector3(randf_range(-2, 2), 3, randf_range(-2, 2)))
	_hold()


func _suits(wanted: Loot) -> bool:
	if wanted.kind == Loot.Kind.BIG and loot:
		return false
	var to := wanted.at() - _walker.global_position
	to.y = 0.0
	return to.length() < UNDERFOOT or to.normalized().dot(_walker.facing()) > 0.3


func _empty_into_bin() -> void:
	for thing in loot:
		thing.is_gone = true
		var amount := {} if thing.perfect else thing.worth
		_crowd.bank(_walker.team, thing.bodies, amount, thing.perfect)
	loot.clear()


func _hold() -> void:
	var way := WalkPose.Hold.PILE if loot else WalkPose.Hold.NOTHING
	if has_big():
		way = WalkPose.Hold.OVERHEAD if _can_lift() else WalkPose.Hold.NOTHING
	_crowd.hold(_crowd.walkers.find(_walker), way)
	_walker.burden = 1.0 - EACH_SLOWS * loot.size()
	if has_big():
		_walker.burden = lerpf(0.75, 0.35, clampf(loot[0].mass() / HEAVIEST, 0.0, 1.0))
		_walker.burden *= 0.75 if Limbs.arms(_walker.missing) < 2 else 1.0
		_hold_big()
	else:
		for i in loot.size():
			loot[i].carry_to(_walker.global_transform * _small_place(i))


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


func _small_place(index: int) -> Transform3D:
	var across := Basis(Vector3.UP, 0.25 * (index - 1))
	if Limbs.legs(_walker.missing) == 0:
		return Transform3D(across, Vector3(0, 0.25 + 0.1 * index, -0.75))
	if Limbs.arms(_walker.missing) == 0:
		return Transform3D(across, Vector3(0, 1.5, -0.26))
	return Transform3D(across, Vector3(0, 0.98 + 0.09 * index, -0.44))
