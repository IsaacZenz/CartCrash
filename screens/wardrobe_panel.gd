class_name WardrobePanel
extends CanvasLayer
## Everything you can wear, next to the mirror, so you see yourself change. What you don't have yet
## is only a dark shape.

signal closed
## You look through the things for another part of the body now.
signal turned_to(slot: Vanity.Slot)

const SIZE := Vector2(116, 106)
const COLUMNS := 4
const WIDE := 540
const DARK := Color(0.03, 0.02, 0.04, 0.85)

var _box := PanelContainer.new()
var _tabs := HBoxContainer.new()
var _pages := {}
var _buttons := {}
var _found := Words.make(18)
var _about := Words.make(18)
var _pictures := ItemPictures.new()


func _ready() -> void:
	layer = 2
	_box.visible = false
	_box.theme = ShopLook.theme()
	_box.add_theme_stylebox_override("panel", ShopLook.box(ShopLook.WOOD, 12, ShopLook.DARK, 5))
	_box.anchor_left = 1.0
	_box.anchor_right = 1.0
	_box.anchor_bottom = 1.0
	_box.offset_left = -WIDE - 24
	_box.offset_right = -24
	_box.offset_top = 24
	_box.offset_bottom = -24
	add_child(_box)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	_box.add_child(rows)
	_tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	for row: Control in [Words.title(32, "Your wardrobe", ShopLook.CREAM), _found, _tabs]:
		rows.add_child(row)
	_fill(rows)
	_about.custom_minimum_size.y = 28
	rows.add_child(_about)
	rows.add_child(Words.make(16, "Click to put on or take off     E or Esc: done"))
	Wardrobe.mine.changed.connect(refresh)
	# Last, because it starts on the pictures that were asked for so far.
	add_child(_pictures)


func is_open() -> bool:
	return _box.visible


func open() -> void:
	refresh()
	_about.text = ""
	_box.visible = true
	show_page(Vanity.Slot.HAT)


func close() -> void:
	_box.visible = false
	closed.emit()


func show_page(slot: Vanity.Slot) -> void:
	for each: Vanity.Slot in _pages:
		_pages[each].visible = each == slot
		_tabs.get_child(_pages.keys().find(each)).set_pressed_no_signal(each == slot)
	turned_to.emit(slot)


func refresh() -> void:
	var wardrobe := Wardrobe.mine
	_found.text = "%d of %d found     Fortune tokens: %d" % [wardrobe.owned.size(), _buttons.size(), wardrobe.tokens]
	for item: String in _buttons:
		var button: Button = _buttons[item]
		var is_mine := wardrobe.owned.has(item)
		button.disabled = not is_mine
		button.text = Vanity.title(item) if is_mine else "?"
		button.set_pressed_no_signal(item in wardrobe.wearing.values())


func _fill(rows: VBoxContainer) -> void:
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rows.add_child(scroll)
	var pages := VBoxContainer.new()
	pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(pages)
	for slot: Vanity.Slot in Vanity.SLOT_NAMES:
		var tab := Words.button(Vanity.SLOT_NAMES[slot], show_page.bind(slot), 20)
		tab.theme_type_variation = "Tab"
		tab.toggle_mode = true
		tab.focus_mode = Control.FOCUS_NONE
		_tabs.add_child(tab)
		var page := GridContainer.new()
		page.columns = COLUMNS
		for item: String in Vanity.in_slot(slot):
			_buttons[item] = _make_button(item)
			page.add_child(_buttons[item])
			_pictures.want_item(item, _buttons[item])
		_pages[slot] = page
		pages.add_child(page)


func _make_button(item: String) -> Button:
	var button := Words.button("", func() -> void: Wardrobe.mine.toggle(item), 12)
	button.theme_type_variation = "Tab"
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = SIZE
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.clip_text = true
	button.add_theme_color_override("icon_disabled_color", DARK)
	button.mouse_entered.connect(func() -> void: _describe(item))
	return button


func _describe(item: String) -> void:
	var rarity := Vanity.rarity(item)
	_about.modulate = Vanity.RARITY_COLORS[rarity]
	var kind: String = Vanity.RARITY_NAMES[rarity]
	if Wardrobe.mine.owned.has(item):
		_about.text = "%s (%s)" % [Vanity.title(item), kind]
	elif rarity == Vanity.Rarity.TROPHY:
		_about.text = "Only for those who beat the game"
	else:
		_about.text = "Something %s. Professor Probably has it" % kind


func _input(event: InputEvent) -> void:
	if not _box.visible or event is not InputEventKey or not event.pressed or event.is_echo():
		return
	if event.physical_keycode in [KEY_E, KEY_TAB, KEY_ESCAPE]:
		close()
		get_viewport().set_input_as_handled()
