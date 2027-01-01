class_name CountdownBox
extends CanvasLayer
## The big 3, 2, 1 after someone pulls the start lever, who that was, and how to stop it.

const NEWS_TIME := 3.0

var _hint := Words.make(24)
var _number := Words.make(110)
var _who := Words.make(28)
var _stop := Words.make(24, "E: wait, not yet!")
var _news_for := 0.0


func _ready() -> void:
	# Above the shops.
	layer = 3
	var root := Words.layer()
	add_child(root)
	Words.put(root, _hint, 0.5, 96, 130)
	Words.put(root, _who, 0.0, 180, 216)
	Words.put(root, _number, 0.0, 210, 340)
	Words.put(root, _stop, 0.0, 344, 376)
	_stop.visible = false


## What E does here, or "".
func hint(words: String) -> void:
	_hint.text = words


func start(person: String) -> void:
	_tell("%s pulled the lever!" % person.capitalize())
	_stop.visible = true


func stop(person: String) -> void:
	_tell("%s isn't ready yet" % person.capitalize())
	_number.text = ""
	_stop.visible = false


func show_number(number: int) -> void:
	_number.text = str(number) if number else "Go!"


func _tell(words: String) -> void:
	_who.text = words
	_news_for = NEWS_TIME


func _process(delta: float) -> void:
	_news_for -= delta
	if _news_for < 0.0:
		_who.text = ""
