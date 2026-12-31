class_name PartsPanel
extends CanvasLayer
## The list of parts to build with. A stand-in for the shop: everything is free.

signal part_picked(type: String)
signal cart_picked(index: int)
signal closed
signal shown(is_shown: bool)

const FAMILIES := {
	PartDef.Family.BUILDING: "Building pieces", PartDef.Family.WHEELS: "Wheels",
	PartDef.Family.SEATS: "Seats", PartDef.Family.BUMPERS: "Bumpers",
	PartDef.Family.WEAPONS: "Weapons", PartDef.Family.ARMOR: "Armor",
	PartDef.Family.BALANCE: "Weight and steering", PartDef.Family.JUNK: "Junk",
}
const PICTURE := 92

var _box := PanelContainer.new()
var _about := Words.make(20)
var _pictures := PartPictures.new()


func _ready() -> void:
	layer = 2
	_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 50)
	_box.visible = false
	_box.visibility_changed.connect(func() -> void: shown.emit(_box.visible))
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.13, 0.15, 0.18, 0.93)
	back.set_corner_radius_all(10)
	_box.add_theme_stylebox_override("panel", back)
	add_child(_box)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	var edge := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		edge.add_theme_constant_override("margin_" + side, 16)
	_box.add_child(edge)
	edge.add_child(rows)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(_make_shelves())
	rows.add_child(Words.make(26, "Parts"))
	rows.add_child(scroll)
	rows.add_child(_about)
	# Last, because it starts on the pictures that were asked for so far.
	add_child(_pictures)


## Only the host may swap the whole cart.
func start(is_host: bool) -> void:
	if not is_host:
		return
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(Words.make(18, "Start over with: "))
	for i in StarterCarts.NAMES.size():
		var button := Button.new()
		button.text = StarterCarts.NAMES[i]
		button.pressed.connect(func() -> void: cart_picked.emit(i))
		row.add_child(button)
	_about.get_parent().add_child(row)


func open() -> void:
	_about.text = "Click a part to take it. E or Esc: close"
	_box.visible = true


func close() -> void:
	_box.visible = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if not _box.visible or event is not InputEventKey or not event.pressed or event.is_echo():
		return
	if event.physical_keycode in [KEY_E, KEY_TAB, KEY_ESCAPE]:
		close()
		get_viewport().set_input_as_handled()


func _make_shelves() -> Control:
	var shelves := VBoxContainer.new()
	shelves.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var shelf: HFlowContainer
	var family := PartDef.Family.NONE
	for type in PartLibrary.for_building():
		var def := PartLibrary.find(type)
		if def.family != family:
			family = def.family
			var title := Words.make(20, FAMILIES[family])
			title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			shelves.add_child(title)
			shelf = HFlowContainer.new()
			shelves.add_child(shelf)
		shelf.add_child(_make_button(type, def))
	return shelves


func _make_button(type: String, def: PartDef) -> Button:
	var button := Button.new()
	button.text = def.name_shown()
	button.name = type
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(PICTURE + 44, PICTURE + 34)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.expand_icon = true
	button.pressed.connect(func() -> void:
		_box.visible = false
		part_picked.emit(type))
	button.mouse_entered.connect(func() -> void:
		_about.text = "%s, %s kg. %s." % [def.name_shown().capitalize(), String.num(def.mass, 1), def.about])
	_pictures.want(type, button)
	return button
