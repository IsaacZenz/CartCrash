class_name Words
## Centered lines and plain buttons. The colors and letters come from SignLook.


## Cream letters, for on wood.
static func make(size: int, text := "") -> Label:
	return _center(SignLook.text(size, SignLook.PAPER, text))


## Dark letters, for on paper. They go on to the next line when they don't fit.
static func on_paper(size: int, text := "") -> Label:
	var label := _center(SignLook.text(size, SignLook.INK, text))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


## A name in chunky letters.
static func title(size: int, text := "", color := SignLook.INK) -> Label:
	return _center(SignLook.title(size, color, text))


static func _center(label: Label) -> Label:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


## Stretches a label across the screen. `anchor_y` is 0 for the top and 1 for the bottom,
## and `top` and `bottom` are counted from there.
static func put(root: Control, label: Label, anchor_y: float, top: int, bottom: int) -> void:
	label.anchor_right = 1.0
	label.anchor_top = anchor_y
	label.anchor_bottom = anchor_y
	label.offset_left = 30
	label.offset_right = -30
	label.offset_top = top
	label.offset_bottom = bottom
	root.add_child(label)


## Covers the whole screen without catching the mouse.
static func layer() -> Control:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return root


static func button(text: String, action: Callable, size := 22) -> Button:
	var made := Button.new()
	made.text = text
	made.add_theme_font_size_override("font_size", size)
	made.pressed.connect(action)
	return made
