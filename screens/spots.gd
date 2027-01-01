class_name Spots
## Puts something in a corner, at an edge or in the middle, where it can grow without leaving the screen.

const MARGIN := 18


## `shift` moves it from there, in pixels.
static func put(root: Control, thing: Control, where: Control.LayoutPreset, shift := Vector2.ZERO) -> void:
	root.add_child(thing)
	thing.set_anchors_and_offsets_preset(where, Control.PRESET_MODE_MINSIZE, MARGIN)
	thing.grow_horizontal = _growth(thing.anchor_left)
	thing.grow_vertical = _growth(thing.anchor_top)
	thing.offset_left += shift.x
	thing.offset_right += shift.x
	thing.offset_top += shift.y
	thing.offset_bottom += shift.y


static func _growth(anchor: float) -> Control.GrowDirection:
	if anchor == 0.5:
		return Control.GROW_DIRECTION_BOTH
	return Control.GROW_DIRECTION_BEGIN if anchor == 1.0 else Control.GROW_DIRECTION_END
