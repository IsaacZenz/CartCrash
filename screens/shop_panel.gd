class_name ShopPanel
extends CanvasLayer
## What the shopkeeper has to offer, with prices. Each family has its own page.

signal part_picked(type: String)
signal unlock_wanted(type: String)
## To sell the whole cart.
signal clear_wanted
signal closed
signal shown(is_shown: bool)

const FAMILIES := {
	PartDef.Family.WHEELS: "Wheels", PartDef.Family.STEERING: "Steering",
	PartDef.Family.BASES: "Bases", PartDef.Family.SWIVELS: "Swivels", PartDef.Family.BOOSTERS: "Gadgets",
	PartDef.Family.BUILDING: "Building", PartDef.Family.SEATS: "Seats",
	PartDef.Family.BUMPERS: "Bumpers", PartDef.Family.WEAPONS: "Weapons",
	PartDef.Family.ARMOR: "Armor", PartDef.Family.BALANCE: "Weight", PartDef.Family.JUNK: "Junk",
}
const HELP := "Click a part to take it. You pay when you stick it on. Cash unlocks new parts. E or Esc: leave"

var _box := PanelContainer.new()
var _scroll := ScrollContainer.new()
var _about := Words.make(18)
var _pile := PileRow.new()
var _pictures := PartPictures.new()
var _spares := ShopShelf.new("Yours already, free to use")
var _nothing := Words.make(20, "Nothing yet. What you unlock and what rivals lose without a scratch ends up here")
var _sale := SaleBox.new()
var _clear := Words.button("Sell my whole cart", func() -> void: clear_wanted.emit(), 17)
## One for each family.
var _branches: Array[BranchTree] = []
var _tabs := ShopTabs.new()
var _shop: Shop


func _init(shop: Shop) -> void:
	_shop = shop


func _ready() -> void:
	layer = 2
	_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	_box.visible = false
	_box.visibility_changed.connect(func() -> void: shown.emit(_box.visible))
	_box.theme = ShopLook.theme()
	_box.add_theme_stylebox_override("panel", ShopLook.box(ShopLook.WOOD, 12, ShopLook.DARK, 5))
	add_child(_box)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 7)
	var edge := MarginContainer.new()
	for side in ["left", "right"]:
		edge.add_theme_constant_override("margin_" + side, 12)
	_box.add_child(edge)
	edge.add_child(rows)
	var awning := ShopAwning.new()
	awning.add_child(KeeperWindow.new("scrap", _shop, ShopLook.CREAM))
	rows.add_child(awning)
	awning.hang(_pile)
	_put_up(_sale, rows)
	rows.add_child(_tabs)
	_fill_scroll()
	rows.add_child(_scroll)
	var bottom := HBoxContainer.new()
	_about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(_about)
	bottom.add_child(_clear)
	rows.add_child(bottom)
	# Last, because it starts on the pictures that were asked for so far.
	add_child(_pictures)


func is_open() -> bool:
	return _box.visible


func open() -> void:
	_pile.start_at(_shop.pile)
	refresh()
	_about.text = HELP
	_box.visible = true


## Shows a line where the help is.
func say(words: String) -> void:
	_about.text = words


## Someone may buy something while you are looking.
func refresh() -> void:
	_pile.show_pile(_shop.pile)
	_spares.fill(_shop.spares.keys().filter(func(type: String) -> bool: return _shop.spares[type] > 0), _pictures)
	_spares.show_prices(_shop)
	_nothing.visible = not _spares.visible
	_sale.show_sale(_shop, _pictures)
	for branch in _branches:
		branch.show_steps(_shop)
		_tabs.mark(branch, branch.has_offer())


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
	var pages := VBoxContainer.new()
	pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for family: PartDef.Family in FAMILIES:
		var branch := BranchTree.new(family, _pictures)
		branch.unlock_wanted.connect(func(type: String) -> void: unlock_wanted.emit(type))
		_branches.append(branch)
		_put_up(branch, pages)
		_tabs.add(FAMILIES[family], branch)
	var yours := VBoxContainer.new()
	yours.add_child(_nothing)
	_put_up(_spares, yours)
	pages.add_child(yours)
	_tabs.add("Yours", yours)
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.add_child(pages)


## For anything that shows parts.
func _put_up(shelf: Control, on: Control) -> void:
	shelf.picked.connect(_on_picked)
	shelf.pointed_at.connect(func(words: String) -> void: _about.text = words)
	on.add_child(shelf)


func _on_picked(type: String) -> void:
	_box.visible = false
	part_picked.emit(type)
