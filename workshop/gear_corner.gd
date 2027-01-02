class_name GearCorner
extends Node3D
## The gear shop's corner of the hilltop: the stand, its menu, and showing people on your cart with what
## they bought.

const PLACE := Vector3(-5.4, 0, 4.4)

var stand := GearStand.new()
var panel: GearPanel

var _workshop: Workshop
var _builder: Builder
## Everyone's gear when the cart was last drawn.
var _worn := {}


func _init(workshop: Workshop, builder: Builder, my_person: Callable) -> void:
	_workshop = workshop
	_builder = builder
	panel = GearPanel.new(workshop.shop, my_person, workshop.context.crew)
	stand.position = workshop.context.ground.in_workshop(PLACE)
	stand.rotation.y = atan2(-PLACE.x, -PLACE.z) + PI
	stand.keeper.watch(workshop.shop)
	add_child(stand)
	add_child(panel)
	panel.edit_wanted.connect(func(edit: Array) -> void: _workshop.edit_wanted.emit(edit))
	panel.closed.connect(_builder.take_control)


## Someone presses the shop key. Returns false when they aren't at this stand.
func use() -> bool:
	if not stand.is_close(_builder.global_position):
		return false
	_builder.release_control()
	panel.open()
	return true


## What E does where you stand, at this stand or the scrap shop's, or "".
func hint(scrap_stand: ShopStand) -> String:
	if scrap_stand.is_close(_builder.global_position):
		return "E: scrap shop"
	return "E: gear shop" if stand.is_close(_builder.global_position) else ""


## True when someone bought or sold something since the cart was drawn.
func is_new() -> bool:
	return _worn != _workshop.shop.gear


func dress_crew() -> void:
	_worn = _workshop.shop.gear.duplicate()
	var crew := _workshop.context.crew
	crew.gear = {Teams.mine: GearTrade.by_seat(_workshop.shop, crew.cast)}
