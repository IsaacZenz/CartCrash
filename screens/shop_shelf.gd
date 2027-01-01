class_name ShopShelf
extends VBoxContainer
## One row of parts at the stand, under a title.

signal picked(type: String)
signal pointed_at(words: String)

var _shelf := HFlowContainer.new()
var _title := Words.title(20, "", ShopLook.CREAM)
var _buttons := {}
var _words := ""


func _init(title: String) -> void:
	_words = title
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(_title)
	add_child(_shelf)


## Shows exactly these parts, and nothing at all when there are none.
func fill(types: Array, pictures: PartPictures) -> void:
	_title.text = _words
	visible = not types.is_empty()
	if types == _buttons.keys():
		return
	for button: Button in _buttons.values():
		button.queue_free()
	_buttons.clear()
	for type: String in types:
		_buttons[type] = _make_button(type)
		_shelf.add_child(_buttons[type])
		pictures.want(type, _buttons[type])


func show_prices(shop: Shop) -> void:
	for button: PartButton in _buttons.values():
		button.show_yours(shop)


func _make_button(type: String) -> PartButton:
	var button := PartButton.new(type)
	button.pressed.connect(func() -> void: picked.emit(type))
	button.pointed_at.connect(func(words: String) -> void: pointed_at.emit(words))
	return button
