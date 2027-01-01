class_name PileRow
extends SignBoard
## Your team's cash and materials on a wooden sign: a picture and a number for each.

const NOTHING := 0.45

var _numbers := {}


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
		row.add_child(pair)
	show_pile({})


func show_pile(pile: Dictionary) -> void:
	for kind: String in _numbers:
		var amount: int = pile.get(kind, 0)
		_numbers[kind].text = ("$%d" if kind == "cash" else "%d") % amount
		_numbers[kind].get_parent().modulate.a = 1.0 if amount else NOTHING
