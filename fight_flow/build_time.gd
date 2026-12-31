class_name BuildTime
extends Node
## The part of the game between crashes, when the cart is built. Opens the workshop, and
## makes sure everyone who is building sees the same cart.

## The host is done, and this is the cart.
signal finished(plan: Array[PlannedPart])
## Someone changed the cart. Only on the host.
signal changed(plan: Array[PlannedPart])
signal cart_picked(index: int)

## Null while nobody is building.
var workshop: Workshop

var _online: Online
## Only the host has one, because the host makes the changes.
var _blueprint: Blueprint


func _init(online: Online) -> void:
	_online = online
	online.build_told.connect(_on_build_told)
	online.edit_asked.connect(_on_edit_asked)


func is_open() -> bool:
	return workshop != null


func open(plan: Array[PlannedPart]) -> void:
	close()
	_blueprint = Blueprint.new(plan)
	_blueprint.changed.connect(_on_changed)
	_open_workshop(true)
	workshop.edit_wanted.connect(func(edit: Array) -> void: _blueprint.apply(edit))
	workshop.done_pressed.connect(finish)
	workshop.cart_picked.connect(func(index: int) -> void: cart_picked.emit(index))
	_on_changed()


## Closes the workshop without keeping anything.
func close() -> void:
	if workshop:
		workshop.queue_free()
	workshop = null
	_blueprint = null


func finish() -> void:
	var plan := _blueprint.plan
	close()
	finished.emit(plan)


## The cart as it is now, for when someone joins halfway. Only for the host.
func plan_now() -> Array[PlannedPart]:
	return _blueprint.plan


func let_go() -> void:
	if workshop:
		workshop.let_go()


func _open_workshop(is_host: bool) -> void:
	workshop = Workshop.new(is_host)
	add_child(workshop)


func _on_changed() -> void:
	workshop.show_plan(_blueprint.plan)
	_online.share_build(_blueprint.plan)
	changed.emit(_blueprint.plan)


## On a friend's computer: the host opened the workshop, or something changed in it.
func _on_build_told(plan: Array[PlannedPart]) -> void:
	if not workshop:
		_open_workshop(false)
		workshop.edit_wanted.connect(_online.ask_edit)
	workshop.show_plan(plan)


func _on_edit_asked(edit: Array) -> void:
	if _blueprint:
		_blueprint.apply(edit)
