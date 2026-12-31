class_name Words
## Labels that stay readable on top of the game, and plain buttons.


static func make(size: int, text := "") -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_outline_color", Color("26303d"))
	label.add_theme_constant_override("outline_size", maxi(8, size / 5))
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
