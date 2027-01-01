class_name SalePrompt
extends CanvasLayer
## The shopkeeper's offer for the part you hold up to him.

var _question := Words.on_paper(24)
var _answers := KeyHints.new()


func _ready() -> void:
	visible = false
	var rows := VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_theme_constant_override("separation", 8)
	var slip := SignBoard.new(false, 14)
	slip.add_child(_question)
	_question.autowrap_mode = TextServer.AUTOWRAP_OFF
	for thing: Control in [slip, _answers]:
		thing.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		rows.add_child(thing)
	var root := Words.layer()
	add_child(root)
	# Above the middle, so what you look at stays visible.
	Spots.put(root, rows, Control.PRESET_CENTER, Vector2(0, -130))


func offer(types: Array[String], worth: Dictionary) -> void:
	var what := "the " + PartLibrary.find(types[0]).name_shown()
	if types.size() > 1:
		what += " and the %s on it" % ("part" if types.size() == 2 else "%d parts" % (types.size() - 1))
	if worth.is_empty():
		_question.text = "He gives nothing for %s, because it was free" % what
		_answers.say("E: leave it with him     Right click: put it back")
	else:
		_question.text = "Sell %s for %s?" % [what, Materials.words(worth)]
		_answers.say("E: sell     Right click: put it back")


func refuse(why: String) -> void:
	_question.text = "Not for sale. " + why
	_answers.say("Right click: put it back")
