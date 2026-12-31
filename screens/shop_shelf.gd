class_name ShopShelf
extends VBoxContainer
## One row of parts at the stand, under a title.

signal picked(type: String)
signal pointed_at(words: String)

const PICTURE := 92

var _shelf := HFlowContainer.new()
var _title := Words.make(20)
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
	for type: String in _buttons:
		var button: Button = _buttons[type]
		var title := PartLibrary.find(type).name_shown()
		if shop.spares.get(type, 0) > 1:
			title += " x%d" % shop.spares[type]
		button.text = "%s\n%s" % [title, Materials.words(shop.price(type), "free")]
		button.disabled = not shop.can_take(type)


func _make_button(type: String) -> Button:
	var def := PartLibrary.find(type)
	var button := Button.new()
	button.name = type
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(PICTURE + 62, PICTURE + 54)
	button.add_theme_font_size_override("font_size", 14)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.expand_icon = true
	button.pressed.connect(func() -> void: picked.emit(type))
	button.mouse_entered.connect(func() -> void:
		var words := "%s, %s kg. %s." % [def.name_shown().capitalize(), String.num(def.mass, 1), def.about]
		pointed_at.emit(" ".join([words, def.steering_words()])))
	return button
