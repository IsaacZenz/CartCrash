class_name SaleBox
extends PanelContainer
## The two special buys, in a loud box at the top of the shop.

signal picked(type: String)
signal unlock_wanted(type: String)
signal pointed_at(words: String)

var _row := HBoxContainer.new()
var _buttons: Array[PartButton] = []


func _init() -> void:
	add_theme_stylebox_override("panel", ShopLook.box(ShopLook.SALE, 12, ShopLook.RED, 5))
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_row.add_theme_constant_override("separation", 12)
	add_child(_row)
	_row.add_child(SaleBurst.new())


func show_sale(shop: Shop, pictures: PartPictures) -> void:
	visible = not shop.specials.is_empty()
	if _buttons.map(func(button: PartButton) -> String: return button.type) != Array(shop.specials):
		for button in _buttons:
			button.queue_free()
		_buttons.clear()
		for type in shop.specials:
			_add_button(type, shop, pictures)
	for button in _buttons:
		button.show_sale(shop)


func _add_button(type: String, shop: Shop, pictures: PartPictures) -> void:
	var button := PartButton.new(type, true)
	button.pressed.connect(func() -> void:
		if shop.is_unlocked(type):
			picked.emit(type)
		else:
			unlock_wanted.emit(type))
	button.pointed_at.connect(func(words: String) -> void: pointed_at.emit(words))
	_buttons.append(button)
	_row.add_child(button)
	pictures.want(type, button)
