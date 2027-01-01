class_name KeyHints
extends SignBoard
## A slip of paper that says what you can do right now, with a picture of each key.
## It takes words such as "E: shop     Right click: pick up", and a new line starts a new row.

const GAP := "     "

var _rows := VBoxContainer.new()
var _shown := ""
## The keys that are on the slip now, and what each does.
var _actions := {}


func _init(is_wood := false) -> void:
	super(is_wood, 7)
	_rows.alignment = BoxContainer.ALIGNMENT_CENTER
	_rows.add_theme_constant_override("separation", 6)
	add_child(_rows)
	visible = false


## For on another sign, without a slip of its own.
func bare() -> KeyHints:
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	return self


func say(words: String) -> void:
	words = _without_known(words)
	visible = words != ""
	if words == _shown:
		return
	_shown = words
	_actions.clear()
	for row in _rows.get_children():
		_rows.remove_child(row)
		row.queue_free()
	for line in words.split("\n", false):
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 18)
		_rows.add_child(row)
		for bit in line.split(GAP, false):
			row.add_child(make_hint(bit))
			if ": " in bit:
				_actions[bit.get_slice(": ", 0)] = bit.get_slice(": ", 1)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or event is InputEventMouseMotion:
		return
	for key: String in _actions:
		if KeyMatch.is_press(event, key):
			KnownKeys.use(_actions[key])


static func _without_known(words: String) -> String:
	var rows: Array[String] = []
	for line in words.strip_edges().split("\n", false):
		var bits := Array(line.split(GAP, false)).filter(func(bit: String) -> bool:
			return not KnownKeys.is_known(bit.get_slice(": ", 1)))
		if bits:
			rows.append(GAP.join(bits))
	return "\n".join(rows)


## One key and what it does, or just words when there is no key in them.
static func make_hint(words: String, color := SignLook.INK) -> Control:
	var key := words.get_slice(": ", 0)
	if key == words or key.length() > 14:
		return SignLook.text(18, color, words)
	var hint := HBoxContainer.new()
	hint.add_theme_constant_override("separation", 7)
	hint.add_child(KeyCap.new(key))
	hint.add_child(SignLook.text(18, color, words.trim_prefix(key + ": ")))
	return hint
