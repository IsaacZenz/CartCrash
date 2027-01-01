class_name SalePrompt
extends CanvasLayer
## The shopkeeper's offer for the part you hold up to him.

var _slip := KeyHints.new()


func _ready() -> void:
	visible = false
	var root := Words.layer()
	add_child(root)
	# Above the middle, so what you look at stays visible.
	Spots.put(root, _slip, Control.PRESET_CENTER, Vector2(0, -130))


func offer(types: Array[String], worth: Dictionary) -> void:
	var what := "the " + PartLibrary.find(types[0]).name_shown()
	if types.size() > 1:
		what += " and the %s on it" % ("part" if types.size() == 2 else "%d parts" % (types.size() - 1))
	if worth.is_empty():
		_say("He gives nothing for %s, because it was free" % what, "E: leave it with him     Right click: put it back")
	else:
		_say("Sell %s for %s?" % [what, Materials.words(worth)], "E: sell     Right click: put it back")


func refuse(why: String) -> void:
	_say("Not for sale. " + why, "Right click: put it back")


func _say(question: String, answers: String) -> void:
	_slip.say(question + "\n" + answers)
	PopUps.open(_slip, true)
