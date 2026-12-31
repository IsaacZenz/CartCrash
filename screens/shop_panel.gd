class_name ShopPanel
extends CanvasLayer
## What the shopkeeper has to offer, with prices. What you unlock step by step comes first.

signal part_picked(type: String)
signal unlock_wanted(type: String)
signal closed
signal shown(is_shown: bool)

const FAMILIES := {
	PartDef.Family.WHEELS: "Wheels",
	PartDef.Family.STEERING: "Steering wheels (one for each cart, on the driver's seat)",
	PartDef.Family.BASES: "Cart bases (one for each cart, and the old one is traded in)",
	PartDef.Family.BOOSTERS: "Boosters (they need the control panel, which goes on a seat)",
	PartDef.Family.BUILDING: "Building pieces",
	PartDef.Family.SEATS: "Seats", PartDef.Family.BUMPERS: "Bumpers",
	PartDef.Family.WEAPONS: "Weapons", PartDef.Family.ARMOR: "Armor",
	PartDef.Family.BALANCE: "Weight", PartDef.Family.JUNK: "Junk",
}
const HELP := "Click a part to take it. You pay when you stick it on. Cash unlocks new parts. E or Esc: leave"

var _box := PanelContainer.new()
var _scroll := ScrollContainer.new()
var _about := Words.make(20)
var _pile := PileRow.new()
var _pictures := PartPictures.new()
var _spares := ShopShelf.new("Yours already, free to use")
var _specials := ShopShelf.new("Clearance until your next run")
## Every part there is, by family.
var _shelves: Array[ShopShelf] = []
## The families that have to be unlocked step by step.
var _branches: Array[BranchShelf] = []
var _shop: Shop


func _init(shop: Shop) -> void:
	_shop = shop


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
	rows.add_child(Words.make(26, "Scrap shop"))
	rows.add_child(_pile)
	_fill_scroll()
	rows.add_child(_scroll)
	rows.add_child(_about)
	# Last, because it starts on the pictures that were asked for so far.
	add_child(_pictures)


func is_open() -> bool:
	return _box.visible


func open() -> void:
	refresh()
	_about.text = HELP
	_box.visible = true


## Someone may buy something while you are looking.
func refresh() -> void:
	_pile.show_pile(_shop.pile)
	_spares.fill(_shop.spares.keys().filter(func(type: String) -> bool: return _shop.spares[type] > 0), _pictures)
	_specials.fill(_shop.specials, _pictures)
	for shelf: ShopShelf in [_spares, _specials] + _shelves:
		shelf.show_prices(_shop)
	for branch in _branches:
		branch.show_steps(_shop)


func close() -> void:
	_box.visible = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if not _box.visible or event is not InputEventKey or not event.pressed or event.is_echo():
		return
	if event.physical_keycode in [KEY_E, KEY_TAB, KEY_ESCAPE]:
		close()
		get_viewport().set_input_as_handled()


func _fill_scroll() -> void:
	var all := VBoxContainer.new()
	all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# The branches never change size, so they stay where they are when you unlock something.
	for family: PartDef.Family in FAMILIES:
		if Branches.has(family):
			var branch := BranchShelf.new(FAMILIES[family], Branches.lines(family), _pictures)
			branch.unlock_wanted.connect(func(type: String) -> void: unlock_wanted.emit(type))
			_branches.append(branch)
			_put_up(branch, all)
	_put_up(_spares, all)
	_put_up(_specials, all)
	for family: PartDef.Family in FAMILIES:
		if not Branches.has(family):
			_shelves.append(_make_shelf(family))
			_put_up(_shelves[-1], all)
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.add_child(all)


func _make_shelf(family: PartDef.Family) -> ShopShelf:
	var shelf := ShopShelf.new(FAMILIES[family])
	shelf.fill(PartLibrary.for_building().filter(func(type: String) -> bool:
		return PartLibrary.find(type).family == family), _pictures)
	# Junk is only sold on clearance. It is here for the pictures.
	shelf.visible = family != PartDef.Family.JUNK
	return shelf


## Either kind of shelf.
func _put_up(shelf: Control, on: Control) -> void:
	shelf.picked.connect(_on_picked)
	shelf.pointed_at.connect(func(words: String) -> void: _about.text = words)
	on.add_child(shelf)


func _on_picked(type: String) -> void:
	_box.visible = false
	part_picked.emit(type)
