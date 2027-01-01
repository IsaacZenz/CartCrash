class_name KeyList
extends Control
## Every key there is, while you hold Tab. Otherwise only a reminder in the corner.

const COLUMN := 9
## Seconds that the reminder shows after you start the game. By then you know.
const REMIND_TIME := 40.0
const REMINDER := "Tab: all keys"

static var _reminded := 0.0

## Whether the reminder shows. It would only distract during a ride.
var reminds := true

var _small := KeyHints.new()
var _big := SignBoard.new(false, 22).solid()
var _columns := HBoxContainer.new()


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_small.say(REMINDER)
	_small.modulate.a = 0.85
	Spots.put(self, _small, Control.PRESET_BOTTOM_RIGHT)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 14)
	rows.add_child(SignLook.title(32, SignLook.INK, "All keys"))
	_columns.add_theme_constant_override("separation", 44)
	rows.add_child(_columns)
	_big.add_child(rows)
	Spots.put(self, _big, Control.PRESET_CENTER)
	_process(0.0)


func fill(keys: Array[String]) -> void:
	for column in _columns.get_children():
		column.queue_free()
	for from in range(0, keys.size(), COLUMN):
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 8)
		for words in keys.slice(from, from + COLUMN):
			column.add_child(KeyHints.make_hint(words))
		_columns.add_child(column)


func is_open() -> bool:
	return _big.visible


func _process(delta: float) -> void:
	_big.visible = Input.is_physical_key_pressed(KEY_TAB)
	_small.say(REMINDER)
	_small.visible = _small.visible and reminds and not _big.visible and _reminded < REMIND_TIME
	if _small.is_visible_in_tree():
		_reminded += delta
