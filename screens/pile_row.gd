class_name PileRow
extends HBoxContainer
## Your team's cash and materials in a row, each in its own color.

var _labels := {}


func _init() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 26)
	for kind in Materials.KINDS:
		_labels[kind] = Words.make(22)
		_labels[kind].modulate = Materials.COLORS[kind]
		add_child(_labels[kind])
	show_pile({})


func show_pile(pile: Dictionary) -> void:
	for kind: String in _labels:
		var amount := "$%d" if kind == "cash" else "%d"
		_labels[kind].text = Materials.WORDS[kind].capitalize() + " " + amount % pile.get(kind, 0)
