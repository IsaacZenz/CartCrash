class_name GearPanel
extends CanvasLayer
## The menu of the gear shop: everything it sells, and what you and your friends have.

signal edit_wanted(edit: Array)
signal closed

const COLUMNS := 4
const HELP := (
	"One thing for each person, for the fight after the crash. You never lose it. "
	+ "To swap, sell yours first, for half.     E or Esc: leave")

var cards: Array[GearCard] = []

var _shop: Shop
var _crew: Crew
## Returns the name of who you play.
var _my_person: Callable
var _box := PanelContainer.new()
var _pile := PileRow.new()
var _team := Words.make(20)
var _pictures := GearPictures.new()
## What is on the screen now, so it only changes when something did.
var _shown := []


func _init(shop: Shop, my_person: Callable, crew: Crew) -> void:
	_crew = crew
	_shop = shop
	_my_person = my_person


func _ready() -> void:
	layer = 2
	visible = false
	# This also keeps clicks away from the workshop behind it.
	_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_box.theme = ShopLook.theme()
	_box.add_theme_stylebox_override("panel", ShopLook.box(ShopLook.WOOD, 0, ShopLook.DARK, 5))
	add_child(_box)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	_box.add_child(rows)
	var awning := ShopAwning.new("GEAR SHOP", GearStand.STRIPED)
	awning.add_child(KeeperWindow.new("gear", _shop, ShopLook.CREAM))
	rows.add_child(awning)
	awning.hang(_pile)
	# Tall enough for the window that hangs down beside it.
	_team.custom_minimum_size.y = 62
	_team.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rows.add_child(_team)
	rows.add_child(_make_cards())
	rows.add_child(Words.make(18, HELP))
	# Last, because it starts on the pictures that were asked for so far.
	add_child(_pictures)


func is_open() -> bool:
	return visible


func open() -> void:
	_pile.start_at(_shop.pile)
	_refresh()
	visible = true


func close() -> void:
	visible = false
	closed.emit()


## A friend may spend the cash you were looking at.
func _process(_delta: float) -> void:
	if visible and _shown != _what_shows():
		_refresh()


func _what_shows() -> Array:
	return [_my_person.call(), _crew.cast.duplicate(), _shop.gear.duplicate(), _shop.pile.duplicate()]


func _refresh() -> void:
	_shown = _what_shows()
	_pile.show_pile(_shop.pile)
	_team.text = _describe_team()
	for card in cards:
		card.show_offer(_shop, _my_person.call())


func _describe_team() -> String:
	var me: String = _my_person.call()
	var words := ["%s (you): %s" % [me.capitalize(), _name_of(me)]]
	for person: String in Crew.PLAYABLE:
		if person != me and (person in _crew.cast or _shop.gear.has(person)):
			words.append("%s: %s" % [person.capitalize(), _name_of(person)])
	return "          ".join(words)


func _name_of(person: String) -> String:
	return GearLibrary.find(_shop.gear[person]).name_shown() if _shop.gear.has(person) else "nothing yet"


func _make_cards() -> Control:
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for gear in GearLibrary.for_sale():
		var card := GearCard.new(gear)
		card.edit_wanted.connect(func(edit: Array) -> void: edit_wanted.emit(edit))
		_pictures.want(gear, card)
		cards.append(card)
		grid.add_child(card)
	return grid


## Keys belong to this menu while it is open.
func _input(event: InputEvent) -> void:
	if not visible or event is not InputEventKey or not event.pressed or event.physical_keycode == KEY_F11:
		return
	if event.physical_keycode in [KEY_E, KEY_TAB, KEY_ESCAPE] and not event.is_echo():
		close()
	get_viewport().set_input_as_handled()
