class_name Hands
extends Node3D
## What you do with your hands. Right mouse picks up or puts back, left mouse sticks the
## held part on.

signal edit_wanted(edit: Array)
## You hold something else, or point somewhere else.
signal changed

const REACH := 5.5
## Where a held part floats while you don't point at the cart, seen from your eyes.
const IN_FRONT := Vector3(0.35, -0.35, -1.7)

var snapping := true
## Why the held part can't go here, or "" if it can.
var problem := ""
var held := HeldPart.new()

var _workshop: Workshop
var _builder: Builder
var _aim := Aim.new()
var _ghost := GhostPart.new()
var _paint := PartPaint.new()


func _init(workshop: Workshop, builder: Builder) -> void:
	_workshop = workshop
	_builder = builder
	add_child(_ghost)


func pointed_part() -> PlannedPart:
	return _workshop.plan[_aim.part] if _aim.part >= 0 else null


func take_new(type: String) -> void:
	put_back()
	held.take_new(type)
	_ghost.show_parts(held.parts)
	changed.emit()


## Empties your hands. A part from the cart goes back where it was.
func put_back() -> void:
	held.drop()
	_ghost.clear()
	_paint.show_all(_workshop.cart)
	changed.emit()


## The cart was changed by you or a friend, so everything has to be found again.
func on_new_cart() -> void:
	_aim.clear()
	_paint.forget()
	if held.id and PlanTree.find_id(_workshop.plan, held.id) < 0:
		put_back()
	if held.is_new() and not _workshop.shop.can_take(held.parts[0].type):
		# That was the last one you could pay for.
		put_back()
	_hide_held()


## The plan as it would be if you put the held part down now.
func plan_with_held() -> Array[PlannedPart]:
	if held.is_empty() or _aim.part < 0 or problem:
		return _workshop.plan
	return held.added_to(_workshop.plan, _aim.part)


func color_overloaded(indexes: Array[int]) -> void:
	_paint.mark_overloaded(_workshop.cart, indexes)


func use(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		if event.pressed:
			_use_mouse(event)
		return true
	if event is not InputEventKey or not event.pressed or event.is_echo():
		return false
	match event.physical_keycode:
		KEY_Q:
			snapping = not snapping
		KEY_T:
			held.turn = Vector3.ZERO
		KEY_X, KEY_DELETE:
			_throw_away()
		KEY_Z:
			put_back()
			edit_wanted.emit(["undo"])
		_:
			return false
	changed.emit()
	return true


func _use_mouse(event: InputEventMouseButton) -> void:
	match event.button_index:
		MOUSE_BUTTON_LEFT:
			_stick_on()
		MOUSE_BUTTON_RIGHT:
			if held.is_empty():
				_pick_up()
			else:
				put_back()
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			held.rotate(event, snapping)


func _physics_process(_delta: float) -> void:
	if not _workshop.cart:
		return
	var before := [_aim.part, problem, held.spot]
	_aim.point(_builder.camera, _workshop.cart, REACH)
	if held.id and _aim.part in _held_on_cart():
		# A part that was only just picked up can still be hit for a moment.
		_aim.clear()
	if held.is_empty():
		problem = ""
		_paint.highlight(_workshop.cart, _group_pointed_at())
	else:
		_paint.highlight(_workshop.cart, [])
		_move_ghost()
	if before != [_aim.part, problem, held.spot]:
		changed.emit()


func _move_ghost() -> void:
	if _aim.part < 0:
		problem = "Point at the cart"
		var eyes := _builder.camera.global_transform
		var basis := Basis(Vector3.UP, eyes.basis.get_euler().y) * Basis.from_euler(held.turn)
		_ghost.global_transform = Transform3D(basis, eyes * IN_FRONT)
		_ghost.tint(GhostPart.Tint.NONE)
		return
	var onto := pointed_part()
	held.spot = Placement.work_out(held.def(), _aim.at, _aim.normal, onto, held.turn, snapping)
	if onto.def().role == PartDef.Role.RIDER:
		problem = "People don't hold parts"
	else:
		problem = FitRules.problem(_workshop.plan, held.placed())
	_ghost.global_transform = _workshop.cart.global_transform * held.spot
	_ghost.tint(GhostPart.Tint.BAD if problem else GhostPart.Tint.GOOD)


func _pick_up() -> void:
	var group := _group_pointed_at()
	if group:
		held.take_from(_workshop.plan, group, snapping)
		_ghost.show_parts(held.parts)
		_hide_held()
		_aim.clear()
		changed.emit()


func _stick_on() -> void:
	if held.is_empty() or _aim.part < 0 or problem:
		return
	var onto := pointed_part().id
	var at := held.spot.origin
	var tilt := held.spot.basis.get_euler()
	if held.id:
		var id := held.id
		put_back()
		edit_wanted.emit(["move", id, at, tilt, onto])
	else:
		# Your hands stay full while you can pay for another, so a row goes quickly.
		edit_wanted.emit(["add", held.parts[0].type, at, tilt, onto])


func _throw_away() -> void:
	var id := held.id
	if held.is_empty():
		var group := _group_pointed_at()
		id = _workshop.plan[group[0]].id if group else 0
	put_back()
	if id:
		edit_wanted.emit(["remove", id])


## Pointing at a person means their seat. The deck can't be picked up.
func _group_pointed_at() -> Array[int]:
	var index := _aim.part
	if index >= 0 and _workshop.plan[index].def().role == PartDef.Role.RIDER:
		index = _workshop.plan[index].parent
	if index < Blueprint.DECK_PIECES:
		return []
	return PlanTree.hanging_from(_workshop.plan, index)


func _hide_held() -> void:
	if held.id:
		_paint.hide(_workshop.cart, _held_on_cart())


func _held_on_cart() -> Array[int]:
	return PlanTree.hanging_from(_workshop.plan, PlanTree.find_id(_workshop.plan, held.id))
