class_name BranchTree
extends Control
## A family of parts that you unlock step by step, drawn as a tree from left to right. Where a
## branch splits, you pick which way to go first by what you see further on.

signal picked(type: String)
signal unlock_wanted(type: String)
signal pointed_at(words: String)

## From one part to the next: along a path, and from row to row.
const STEP := Vector2(PartButton.SIZE.x + 44.0, PartButton.SIZE.y + 8.0)
const LINE := 4.0

var _buttons := {}
var _shop: Shop


func _init(family: PartDef.Family, pictures: PartPictures) -> void:
	var places := Branches.places(family)
	for type: String in places:
		var button := PartButton.new(type)
		button.position = places[type] * STEP
		button.pressed.connect(_on_pressed.bind(type))
		button.pointed_at.connect(func(words: String) -> void: pointed_at.emit(words))
		pictures.want(type, button)
		add_child(button)
		_buttons[type] = button
		custom_minimum_size = custom_minimum_size.max(button.position + PartButton.SIZE)


func show_steps(shop: Shop) -> void:
	_shop = shop
	for button: PartButton in _buttons.values():
		button.show_step(shop)
	queue_redraw()


## True when you can pay for a step here.
func has_offer() -> bool:
	return _buttons.keys().any(_shop.can_unlock)


func button_of(type: String) -> PartButton:
	return _buttons.get(type)


## A line from each part to what comes after it. It lights up once you can go that way.
func _draw() -> void:
	for type: String in _buttons:
		var before: String = PartLibrary.find(type).comes_after
		if not before:
			continue
		var from: Vector2 = _buttons[before].position + Vector2(PartButton.SIZE.x, PartButton.SIZE.y / 2.0)
		var to: Vector2 = _buttons[type].position + Vector2(0, PartButton.SIZE.y / 2.0)
		var middle := (from.x + to.x) / 2.0
		var is_open := _shop and _shop.is_unlocked(before)
		var color := ShopLook.CREAM if is_open else ShopLook.CARD
		draw_polyline([from, Vector2(middle, from.y), Vector2(middle, to.y), to], color, LINE)


func _on_pressed(type: String) -> void:
	if _shop.is_unlocked(type):
		picked.emit(type)
	else:
		unlock_wanted.emit(type)
