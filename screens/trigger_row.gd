class_name TriggerRow
extends PanelContainer
## One thing you can fire: its key, what it does, and whether it still can.

const BACK := Color(SignLook.WOOD, SignBoard.WOOD_SHOWS)
const LIT := Color(0.72, 0.36, 0.08, 0.8)
const SPENT := Color(1, 1, 1, 0.4)
const KEY_CAP := Color("f2ead6")
const INK := Color("26303d")

var _back := StyleBoxFlat.new()
var _note := SignLook.text(15, SignLook.PAPER)
var _name: String


func _init(key: String, def: PartDef) -> void:
	_name = def.name_shown().capitalize()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back.set_corner_radius_all(8)
	_back.set_content_margin_all(8)
	_back.border_color = Color(SignLook.DARK, SignBoard.WOOD_SHOWS)
	_back.set_border_width_all(2)
	add_theme_stylebox_override("panel", _back)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	row.add_child(_make_key(key))
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", -4)
	row.add_child(words)
	var title := SignLook.title(22, SignLook.PAPER, def.trigger)
	for label: Label in [title, _note]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		words.add_child(label)
	show_state(CartTriggers.State.READY, 0.0)


## `left` is how much of its time is left while it works, from 1 to 0.
func show_state(state: CartTriggers.State, left: float) -> void:
	var is_active := state == CartTriggers.State.ACTIVE
	_back.bg_color = BACK.lerp(LIT, 0.4 + left * 0.6) if is_active else BACK
	modulate = Color.WHITE if is_active or state == CartTriggers.State.READY else SPENT
	match state:
		CartTriggers.State.USED:
			_note.text = _name + ", used"
		CartTriggers.State.LOST:
			_note.text = _name + ", gone"
		_:
			_note.text = _name


## Looks like the key on the keyboard.
func _make_key(key: String) -> Control:
	var cap := PanelContainer.new()
	cap.custom_minimum_size = Vector2(42, 42)
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var face := StyleBoxFlat.new()
	face.bg_color = KEY_CAP
	face.set_corner_radius_all(7)
	face.border_color = KEY_CAP.darkened(0.35)
	face.border_width_bottom = 5
	cap.add_theme_stylebox_override("panel", face)
	var label := Label.new()
	label.text = key
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 24 if key.length() == 1 else 17)
	label.add_theme_color_override("font_color", INK)
	cap.add_child(label)
	return cap
