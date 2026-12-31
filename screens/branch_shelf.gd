class_name BranchShelf
extends VBoxContainer
## A family of parts that you unlock step by step, drawn as a path from left to right. A side
## path gets its own row under it.

signal picked(type: String)
signal unlock_wanted(type: String)
signal pointed_at(words: String)

const GAP := 4

var _buttons: Array[PartButton] = []
var _shop: Shop


## `lines` comes from Branches.lines().
func _init(lines: Array[Array], pictures: PartPictures) -> void:
	for line in lines:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", GAP)
		add_child(row)
		for type: String in line:
			var after := PartLibrary.find(type).comes_after
			if type == line[0] and after:
				row.add_child(Words.make(16, "After the %s" % PartLibrary.find(after).name_shown()))
			if after:
				row.add_child(Words.make(26, ">"))
			row.add_child(_make_button(type, pictures))


func show_steps(shop: Shop) -> void:
	_shop = shop
	for button in _buttons:
		button.show_step(shop)


## True when you can pay for a step here.
func has_offer() -> bool:
	return _buttons.any(func(button: PartButton) -> bool: return _shop.can_unlock(button.type))


func _make_button(type: String, pictures: PartPictures) -> PartButton:
	var button := PartButton.new(type)
	button.pressed.connect(_on_pressed.bind(type))
	button.pointed_at.connect(func(words: String) -> void: pointed_at.emit(words))
	pictures.want(type, button)
	_buttons.append(button)
	return button


func _on_pressed(type: String) -> void:
	if _shop.is_unlocked(type):
		picked.emit(type)
	else:
		unlock_wanted.emit(type)
