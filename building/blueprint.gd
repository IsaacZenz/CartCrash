class_name Blueprint
extends RefCounted
## The cart being built. Every change is one small edit, applied here in order, so several
## people can build at once. Only the host has one of these.
##
## Edits: ["add", type, at, tilt, onto id], ["move", id, at, tilt, onto id],
## ["remove", id], ["unlock", type] and ["undo"]. Moving or removing a part takes along what hangs from it.
## A steering wheel only goes on a seat, and DriverSeat decides where exactly.

signal changed

## The first rows of a plan. They stay put, because everything else hangs from them.
const DECK_PIECES := 3
const MOST_PARTS := 70
## How far from the middle of the deck a part may be.
const REACH := Vector3(3.5, 4.0, 5.0)
const MOST_UNDO := 40

const SHAPES := {
	"add": [TYPE_STRING, TYPE_STRING, TYPE_VECTOR3, TYPE_VECTOR3, TYPE_INT],
	"move": [TYPE_STRING, TYPE_INT, TYPE_VECTOR3, TYPE_VECTOR3, TYPE_INT],
	"remove": [TYPE_STRING, TYPE_INT],
	"unlock": [TYPE_STRING, TYPE_STRING],
	"undo": [TYPE_STRING],
}

var plan: Array[PlannedPart]
## Every part has to be paid here. Null makes everything free.
var _shop: Shop
var _next_id := 1
## What undo goes back to: each is {plan, shop}.
var _before: Array[Dictionary] = []


func _init(from: Array[PlannedPart], shop: Shop = null) -> void:
	_shop = shop
	plan = PlannedPart.copy(from)
	for type in DriverSeat.settle(plan):
		if _shop:
			_shop.scrap(type)
	for part in plan:
		part.id = _new_id()


## Returns false when the edit can't be done, for example because someone else just
## removed the part it is about.
func apply(edit: Array) -> bool:
	if not _makes_sense(edit):
		return false
	var before := {plan = PlannedPart.copy(plan), shop = _shop.pack() if _shop else {}}
	var done := false
	match edit[0]:
		"add":
			done = _add(edit[1], _place(edit), PlanTree.find_id(plan, edit[4]))
		"move":
			done = _move(PlanTree.find_id(plan, edit[1]), _place(edit), PlanTree.find_id(plan, edit[4]))
		"remove":
			done = _remove(PlanTree.find_id(plan, edit[1]))
		"unlock":
			done = _unlock(edit[1])
		"undo":
			done = _undo()
	if done and edit[0] != "undo":
		_before.append(before)
		if _before.size() > MOST_UNDO:
			_before.pop_front()
	if done:
		changed.emit()
	return done


static func is_in_reach(at: Vector3) -> bool:
	return at.abs() == at.abs().min(REACH)


func _add(type: String, place: Transform3D, onto: int) -> bool:
	if onto < 0 or not is_in_reach(place.origin) or not PartLibrary.has(type):
		return false
	if PartLibrary.find(type).family == PartDef.Family.NONE or (_shop and not _shop.can_take(type)):
		return false
	if PartLibrary.find(type).is_steering():
		return _swap_steering(type, onto)
	if plan.size() >= MOST_PARTS or plan[onto].def().role == PartDef.Role.RIDER:
		return false
	if _shop:
		_shop.take(type)
	var part := PlannedPart.new()
	part.type = type
	part.put(place)
	part.parent = onto
	part.id = _new_id()
	plan.append(part)
	return true


## There is only one steering wheel on a cart, so a new one replaces the old one.
func _swap_steering(type: String, seat: int) -> bool:
	if not DriverSeat.can_hold(plan, seat):
		return false
	var wheel := plan[DriverSeat.find_wheel(plan)]
	if _shop:
		_shop.take(type)
		_shop.scrap(wheel.type)
	wheel.id = _new_id()
	DriverSeat.change(plan, type, seat)
	return true


func _move(index: int, place: Transform3D, onto: int) -> bool:
	if index < DECK_PIECES or onto < 0 or not is_in_reach(place.origin):
		return false
	if plan[index].def().is_steering():
		if not DriverSeat.can_hold(plan, onto):
			return false
		DriverSeat.attach(plan, onto)
		return true
	if onto in PlanTree.hanging_from(plan, index) or plan[onto].def().role == PartDef.Role.RIDER:
		return false
	PlanTree.move(plan, index, place, onto)
	return true


## Nobody can be thrown out along with their seat. Without a steering wheel you couldn't
## drive, so the free one takes the place of a better one.
func _remove(index: int) -> bool:
	if index < DECK_PIECES or carries_rider(plan, index):
		return false
	if plan[index].def().is_steering():
		return plan[index].type != DriverSeat.FREE and _swap_steering(DriverSeat.FREE, plan[index].parent)
	if _shop:
		for i in PlanTree.hanging_from(plan, index):
			_shop.scrap(plan[i].type)
	PlanTree.take_out(plan, index)
	return true


## Not a change to the cart, but it goes through here so that undo and friends work the same.
func _unlock(type: String) -> bool:
	if not _shop or not PartLibrary.has(type) or not _shop.can_unlock(type):
		return false
	_shop.unlock(type)
	return true


func _undo() -> bool:
	if _before.is_empty():
		return false
	var before: Dictionary = _before.pop_back()
	plan.assign(before.plan)
	if _shop:
		_shop.unpack(before.shop)
	return true


static func carries_rider(some_plan: Array[PlannedPart], index: int) -> bool:
	return PlanTree.hanging_from(some_plan, index).any(func(i: int) -> bool:
		return some_plan[i].def().role == PartDef.Role.RIDER)


func _new_id() -> int:
	_next_id += 1
	return _next_id - 1


func _place(edit: Array) -> Transform3D:
	return Transform3D(Basis.from_euler(edit[3]), edit[2])


## Edits also come from friends' computers, so nothing about them is taken for granted.
func _makes_sense(edit: Array) -> bool:
	if edit.is_empty() or edit[0] is not String or not SHAPES.has(edit[0]):
		return false
	var shape: Array = SHAPES[edit[0]]
	if edit.size() != shape.size():
		return false
	for i in edit.size():
		if typeof(edit[i]) != shape[i]:
			return false
		if edit[i] is Vector3 and not edit[i].is_finite():
			return false
	return true
