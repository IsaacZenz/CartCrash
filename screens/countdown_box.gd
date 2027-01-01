class_name CountdownBox
extends CanvasLayer
## The big 3, 2, 1 after someone pulls the start lever, who that was, and how to stop it.

const NEWS_TIME := 3.0

var _board := SignBoard.new(true, 8).firm()
var _who := Words.make(20)
var _number := Words.title(84, "", SignLook.PAPER)
var _stop := KeyHints.make_hint("E: wait, not yet!", SignLook.PAPER)
## Seconds until it goes away after someone stopped it.
var _left := 0.0


func _ready() -> void:
	# Above the shops.
	layer = 3
	var root := Words.layer()
	add_child(root)
	var rows := VBoxContainer.new()
	_stop.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for thing: Control in [_who, _number, _stop]:
		rows.add_child(thing)
	_board.add_child(rows)
	_board.visible = false
	Spots.put(root, _board, Control.PRESET_CENTER_TOP, Vector2(0, 70))


func start(person: String) -> void:
	_show("%s pulled the lever!" % person.capitalize(), true)
	_left = 0.0


func stop(person: String) -> void:
	_show("%s isn't ready yet" % person.capitalize(), false)
	_left = NEWS_TIME


func show_number(number: int) -> void:
	var was := _number.text
	_number.text = str(number) if number else "Go!"
	if _number.text != was:
		Pop.jump(_number)


func _show(words: String, is_counting: bool) -> void:
	_who.text = words
	_number.text = ""
	_number.visible = is_counting
	_stop.visible = is_counting
	PopUps.open(_board, is_counting)


func _process(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			_board.visible = false
