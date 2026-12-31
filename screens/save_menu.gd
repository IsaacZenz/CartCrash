class_name SaveMenu
extends VBoxContainer
## The part of the start menu where you go on with a saved game or start a new one. It asks
## before a new game takes the place of an old one.

signal chosen(slot: SaveSlot, is_new: bool)
signal closed

const TITLES := {SaveSlot.SOLO: "Play alone", SaveSlot.HOSTED: "Host a game"}

var _slot: SaveSlot
var _title := Words.make(40)
var _about := Words.make(20)
var _continue := Words.button("Continue", func() -> void: chosen.emit(_slot, false), 28)
var _new := Words.button("New Game", _on_new, 28)
var _erase := Words.button("Erase it and start new", func() -> void: chosen.emit(_slot, true), 28)
var _keep := Words.button("Keep my saved game", func() -> void: open(_slot), 28)
var _back := Words.button("Back", func() -> void: closed.emit(), 28)


func _init() -> void:
	visible = false
	add_theme_constant_override("separation", 14)
	_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for row: Control in [_title, _about, _continue, _new, _keep, _erase, _back]:
		add_child(row)


func open(slot: SaveSlot) -> void:
	_slot = slot
	visible = true
	var has_save := slot.exists()
	_title.text = TITLES[slot.kind]
	_about.text = "Saved game: " + slot.describe() if has_save else "No saved game yet"
	_continue.disabled = not has_save
	_ask(false)
	(_continue if has_save else _new).grab_focus()


## Esc goes back one step.
func go_back() -> void:
	if _erase.visible:
		open(_slot)
	else:
		closed.emit()


func _on_new() -> void:
	if not _slot.exists():
		chosen.emit(_slot, true)
		return
	_about.text = "A new game erases this one for good: %s, and your cart." % _slot.describe()
	_ask(true)
	_keep.grab_focus()


func _ask(is_asking: bool) -> void:
	for button: Button in [_continue, _new, _back]:
		button.visible = not is_asking
	for button: Button in [_erase, _keep]:
		button.visible = is_asking
