class_name Blueprint
extends RefCounted
## The cart being built. Every change is one small edit, applied here in order, so several
## people can build at once. Only the host has one of these.
##
## Edits: ["add", type, at, tilt, onto id], ["move", id, at, tilt, onto id],
## ["remove", id], ["sell", id], ["unlock", type] and ["undo"]. EditCheck has their exact form.
## Moving, removing or selling a part takes along what hangs from it. A steering wheel or a
## control panel only goes on a seat: see DriverSeat and ControlSeat. A base goes under it all.

signal changed

## The first rows of a plan. They stay put, because everything else hangs from them.
const DECK_PIECES := 3
const MOST_PARTS := 70
## How far from the middle of the deck a part may be.
const REACH := Vector3(3.5, 4.0, 5.0)
const MOST_UNDO := 40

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
			_shop.sell(type)
	for part in plan:
		part.id = _new_id()


## Returns false when the edit can't be done, for example because someone else just
## removed the part it is about.
func apply(edit: Array) -> bool:
	if not EditCheck.makes_sense(edit):
		return false
	var before := {plan = PlannedPart.copy(plan), shop = _shop.pack() if _shop else {}}
	var done := false
	match edit[0]:
		"add":
			done = _add(edit[1], _place(edit), PlanTree.find_id(plan, edit[4]))
		"move":
			done = _move(PlanTree.find_id(plan, edit[1]), _place(edit), PlanTree.find_id(plan, edit[4]))
		"remove":
			done = _take_off(PlanTree.find_id(plan, edit[1]), false)
		"sell":
			done = _take_off(PlanTree.find_id(plan, edit[1]), true)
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
	if onto < 0 or not is_in_reach(place.origin) or not _is_allowed(type):
		return false
	var def := PartLibrary.find(type)
	if def.is_base():
		return _swap_base(type)
	if def.is_steering():
		return _swap_steering(type, onto)
	if def.is_control_panel:
		return _put_panel(onto)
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


## Whether you can get this part and the cart can hold it.
func _is_allowed(type: String) -> bool:
	if not PartLibrary.has(type) or PartLibrary.find(type).family == PartDef.Family.NONE:
		return false
	if _shop and not _shop.can_take(type):
		return false
	return WeightLimit.problem(plan, type) == "" and Triggers.problem(plan, type) == ""


## There is only one steering wheel on a cart, so the old one is traded in for the new one.
func _swap_steering(type: String, seat: int) -> bool:
	if not DriverSeat.can_hold(plan, seat):
		return false
	_trade(plan[DriverSeat.find_wheel(plan)].type, type)
	_put_steering(type, seat)
	return true


func _put_steering(type: String, seat: int) -> void:
	plan[DriverSeat.find_wheel(plan)].id = _new_id()
	DriverSeat.change(plan, type, seat)


## A cart has one control panel at most, so another one only moves it. It is free.
func _put_panel(seat: int) -> bool:
	if ControlSeat.problem(plan, seat):
		return false
	if ControlSeat.find(plan) < 0:
		plan.append(PlannedPart.from_rows([[ControlSeat.TYPE, Vector3.ZERO, seat]])[0])
		plan[-1].id = _new_id()
	ControlSeat.attach(plan, seat)
	return true


## The same goes for the base.
func _swap_base(type: String) -> bool:
	if CartBase.problem(plan, type):
		return false
	_trade(plan[0].type, type)
	CartBase.change(plan, type)
	return true


## You have to be able to pay before the old one is sold.
func _trade(old: String, new: String) -> void:
	if _shop:
		_shop.take(new)
		_shop.sell(old)


func _move(index: int, place: Transform3D, onto: int) -> bool:
	if index < DECK_PIECES or onto < 0 or not is_in_reach(place.origin):
		return false
	if plan[index].def().is_steering():
		if not DriverSeat.can_hold(plan, onto):
			return false
		DriverSeat.attach(plan, onto)
		return true
	if plan[index].def().is_control_panel:
		return _put_panel(onto)
	if onto in PlanTree.hanging_from(plan, index) or plan[onto].def().role == PartDef.Role.RIDER:
		return false
	PlanTree.move(plan, index, place, onto)
	return true


## Throwing a part away gives nothing, and selling it gives some materials back. Without a
## steering wheel you couldn't drive, so the free one takes the place of a better one.
func _take_off(index: int, is_sold: bool) -> bool:
	if Sale.problem(plan, index):
		return false
	var going := Sale.types(plan, index)
	if plan[index].def().is_steering():
		_put_steering(DriverSeat.FREE, plan[index].parent)
	else:
		PlanTree.take_out(plan, index)
	if is_sold and _shop:
		for type in going:
			_shop.sell(type)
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


func _new_id() -> int:
	_next_id += 1
	return _next_id - 1


func _place(edit: Array) -> Transform3D:
	return Transform3D(Basis.from_euler(edit[3]), edit[2])
