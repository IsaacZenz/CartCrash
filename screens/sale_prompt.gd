class_name SalePrompt
extends CanvasLayer
## The shopkeeper's offer for the part you hold up to him.

const BACK := Color(0.13, 0.15, 0.18, 0.93)

var _question := Words.make(28)
var _answers := Words.make(20)


func _ready() -> void:
	visible = false
	var middle := CenterContainer.new()
	middle.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Above the middle, so what you look at stays visible.
	middle.anchor_bottom = 0.6
	middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(middle)
	var box := PanelContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = BACK
	style.set_corner_radius_all(10)
	style.set_content_margin_all(22)
	box.add_theme_stylebox_override("panel", style)
	middle.add_child(box)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 10)
	rows.add_child(_question)
	rows.add_child(_answers)
	box.add_child(rows)


func offer(types: Array[String], worth: Dictionary) -> void:
	var what := "the " + PartLibrary.find(types[0]).name_shown()
	if types.size() > 1:
		what += " and the %s on it" % ("part" if types.size() == 2 else "%d parts" % (types.size() - 1))
	if worth.is_empty():
		_question.text = "He gives nothing for %s, because it was free" % what
		_answers.text = "E: leave it with him     Right click: put it back"
	else:
		_question.text = "Sell %s for %s?" % [what, Materials.words(worth)]
		_answers.text = "E: sell     Right click: put it back"


func refuse(why: String) -> void:
	_question.text = "Not for sale. " + why
	_answers.text = "Right click: put it back"
