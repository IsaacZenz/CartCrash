class_name PileRow
extends SignBoard
## Your team's cash and materials on a wooden sign: a picture and a number for each.
## A number jumps when it changes, and the change hangs under it for a moment.

const NOTHING := 0.45

var _numbers := {}
var _tags := {}
## What it showed last. Empty before the first time, when nothing changed yet.
var _shown := {}


func _init() -> void:
	super(true, 7)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	add_child(row)
	for kind in Materials.KINDS:
		var pair := HBoxContainer.new()
		pair.add_theme_constant_override("separation", 6)
		pair.add_child(MaterialIcon.new(kind, 26.0))
		_numbers[kind] = SignLook.title(25 if kind == "cash" else 22)
		pair.add_child(_numbers[kind])
		_tags[kind] = ChangeTag.new()
		_numbers[kind].add_child(_tags[kind])
		row.add_child(pair)
	show_pile({})
	_shown = {}


## Shows this without making a fuss, for when you weren't looking while it changed.
func start_at(pile: Dictionary) -> void:
	_shown = {}
	show_pile(pile)


func show_pile(pile: Dictionary) -> void:
	for kind: String in _numbers:
		var amount: int = pile.get(kind, 0)
		_numbers[kind].text = ("$%d" if kind == "cash" else "%d") % amount
		_numbers[kind].self_modulate.a = 1.0 if amount else NOTHING
		_numbers[kind].get_parent().get_child(0).modulate.a = 1.0 if amount else NOTHING
		var change: int = amount - _shown.get(kind, amount)
		_shown[kind] = amount
		if change:
			Pop.jump(_numbers[kind])
			_tags[kind].add(change)
