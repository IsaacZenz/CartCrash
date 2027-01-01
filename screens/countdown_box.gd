class_name CountdownBox
extends CanvasLayer
## The big 3, 2, 1 after someone pulls the start lever, who that was, and how to stop it.

const NEWS_TIME := 3.0

var _number_sign := SignBoard.new(true, 4, -0.02)
var _number := Words.title(96, "", SignLook.PAPER)
var _who := NewsSlip.new()
var _stop := KeyHints.new()


func _ready() -> void:
	# Above the shops.
	layer = 3
	var root := Words.layer()
	add_child(root)
	var rows := VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_theme_constant_override("separation", 10)
	_number_sign.custom_minimum_size.x = 150
	_number_sign.visible = false
	_number_sign.add_child(_number)
	_stop.say("E: wait, not yet!")
	_stop.visible = false
	for thing: Control in [_who, _number_sign, _stop]:
		thing.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		rows.add_child(thing)
	Spots.put(root, rows, Control.PRESET_CENTER_TOP, Vector2(0, 100))


func start(person: String) -> void:
	_who.tell("%s pulled the lever!" % person.capitalize(), NEWS_TIME)
	_stop.visible = true


func stop(person: String) -> void:
	_who.tell("%s isn't ready yet" % person.capitalize(), NEWS_TIME)
	_number_sign.visible = false
	_stop.visible = false


func show_number(number: int) -> void:
	_number.text = str(number) if number else "Go!"
	_number_sign.visible = true
