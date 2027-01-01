class_name Blueprint
extends RefCounted
## The cart being built. Every change is one small edit, applied here in order, so several
## people can build at once. Only the host has one of these.
##
## Edits: ["add", type, at, tilt, onto id], ["move", id, at, tilt, onto id],
## ["remove", id], ["sell", id], ["sell_all", person], ["unlock", type], ["buy_gear", gear, person],
## ["sell_gear", person], ["take", type] and ["undo"]. EditCheck has their exact form.
## Taking a part changes nothing yet, because you pay when it goes on. Only the shopkeeper reacts.
## Moving, removing or selling a part takes along what hangs from it. A steering wheel or a
## control panel only goes on a seat: see DriverSeat and ControlSeat. Those, a base and a seat on
## a seat take the place of what is there: see Swaps.

signal changed
## The friend in this seat got the steering wheel. It comes just before `changed`.
signal wheel_given(seat: String)

## The first rows of a plan. They stay put, because everything else hangs from them.
const DECK_PIECES := 3
const MOST_PARTS := 70
const REACH := Vector3(3.5, 4.0, 5.0)  ## How far from the middle of the deck a part may be.
const MOST_UNDO := 40

var plan: Array[PlannedPart]
var _shop: Shop  ## Every part has to be paid here. Null makes everything free.
var _next_id := 1
## What undo goes back to: each is {plan, shop, seat}. `seat` is who got the steering wheel after it, or "".
var _before: Array[Dictionary] = []


func _init(from: Array[PlannedPart], shop: Shop = null) -> void:
	_shop = shop
	plan = PlannedPart.copy(from)
	for type in DriverSeat.settle(plan):
		if _shop:
			_shop.sell(type)
	for type in PartLimit.settle(plan):
		if _shop:
			_shop.earn({}, type)
	for part in plan:
		part.id = _new_id()


## Returns false when the edit can't be done, for example because someone else just
## removed the part it is about.
func apply(edit: Array) -> bool:
	if not EditCheck.makes_sense(edit):
		return false
	if edit[0] == "take":
		Deals.note(_shop, edit)
		return true
	var before := {plan = PlannedPart.copy(plan), shop = _shop.pack() if _shop else {}}
	# Undoing it is the same trade once more.
	before.seat = _before.back().seat if edit[0] == "undo" and _before else DriverSeat.friend_taking_over(plan, edit)
	var done := _do(edit)
	if done and edit[0] != "undo":
		if SwivelPlatform.problem(before.plan, plan):
			_go_back(before)
			return false
		Deals.note(_shop, edit)
		_before.append(before)
		if _before.size() > MOST_UNDO:
			_before.pop_front()
	if done:
		_number_new_parts()
		if before.seat:
			wheel_given.emit(before.seat)
		changed.emit()
	return done


## Someone joined or left, and these seats are taken now. Undo can't go back to before that.
func change_crew(seats: Array[String]) -> void:
	CrewSeats.fit_seats(plan, seats)
	_before.clear()
	_number_new_parts()
	changed.emit()


func _do(edit: Array) -> bool:
	var done := false
	match edit[0]:
		"add":
			done = _add(edit[1], EditCheck.place(edit), PlanTree.find_id(plan, edit[4]))
		"move":
			done = _move(PlanTree.find_id(plan, edit[1]), EditCheck.place(edit), PlanTree.find_id(plan, edit[4]))
		"remove", "sell":
			done = _take_off(PlanTree.find_id(plan, edit[1]), edit[0] == "sell")
		"sell_all":
			done = BlankCart.sell(plan, _shop)
		"unlock":
			done = _unlock(edit[1])
		"buy_gear":
			done = _shop != null and GearTrade.buy(_shop, edit[1], edit[2])
		"sell_gear":
			done = _shop != null and GearTrade.sell(_shop, edit[1])
		"undo":
			done = not _before.is_empty()
			if done:
				_go_back(_before.pop_back())
	return done


static func is_in_reach(at: Vector3) -> bool:
	return at.abs() == at.abs().min(REACH)


## Something the team got while building. Undo doesn't take it away again.
func earn(amount: Dictionary) -> void:
	_shop.earn(amount, "")
	for before in _before:
		Materials.add(before.shop.pile, amount)


func _add(type: String, place: Transform3D, onto: int) -> bool:
	if onto < 0 or not is_in_reach(place.origin) or not _is_allowed(type, onto):
		return false
	if Swaps.is_swap(plan, type, onto):
		return Swaps.make(plan, _shop, type, onto)
	if plan.size() >= MOST_PARTS or plan[onto].def().role == PartDef.Role.RIDER:
		return false
	if _shop:
		_shop.take(type)
	var part := PlannedPart.new()
	part.type = type
	part.put(place)
	part.parent = onto
	plan.append(part)
	SwivelPlatform.welcome(plan, plan.size() - 1)
	return true


## Whether you can get this part and the cart can hold it.
func _is_allowed(type: String, onto: int) -> bool:
	if not PartLibrary.has(type) or PartLibrary.find(type).family == PartDef.Family.NONE:
		return false
	if _shop and not _shop.can_take(type):
		return false
	if WheelMount.problem(plan, PartLibrary.find(type), onto):
		return false
	return not (WeightLimit.problem(plan, type, onto) + Triggers.problem(plan, type) + PartLimit.problem(plan, type))


func _move(index: int, place: Transform3D, onto: int) -> bool:
	if index < DECK_PIECES or onto < 0 or not is_in_reach(place.origin):
		return false
	if plan[index].def().is_steering():
		if not DriverSeat.can_hold(plan, onto):
			return false
		DriverSeat.attach(plan, onto)
		return true
	if plan[index].def().is_control_panel:
		return Swaps.put_panel(plan, onto)
	var is_loop := onto in PlanTree.hanging_from(plan, index)
	if is_loop or plan[onto].def().role == PartDef.Role.RIDER or WheelMount.problem(plan, plan[index].def(), onto):
		return false
	PlanTree.move(plan, index, place, onto)
	SwivelPlatform.welcome(plan, index)
	return true


## Throwing a part away gives nothing, and selling it gives some materials back. Without a
## steering wheel you couldn't drive, so the free one takes the place of a better one.
func _take_off(index: int, is_sold: bool) -> bool:
	if Sale.problem(plan, index):
		return false
	var going := Sale.types(plan, index)
	if plan[index].def().is_steering():
		Swaps.put_steering(plan, DriverSeat.FREE, plan[index].parent)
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


func _go_back(before: Dictionary) -> void:
	plan.assign(before.plan)
	if _shop:
		_shop.unpack(before.shop)


func _number_new_parts() -> void:
	for part in plan:
		if part.id == 0:
			part.id = _new_id()


func _new_id() -> int:
	_next_id += 1
	return _next_id - 1
