class_name HandsBox
extends HBoxContainer
## Bottom left while grabbing scrap: one box for each hand you have left, with what it holds.

const NAMES := {"hand_l": "Left hand", "hand_r": "Right hand", "head": "Teeth"}
const WIDTH := 124
const ICON := 32.0
const EMPTY := Color(1, 1, 1, 0.6)

## What is on the screen now, so it is only made again when that changes.
var _shown := []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 8)


## `things` is what Crowd.loads has for this person.
## `tank` is how many a vacuum cleaner holds instead of their hands, or 0.
func show_load(missing: Array[String], things: Array, tank := 0) -> void:
	if _shown == [missing, things, tank]:
		return
	_shown = [missing.duplicate(), things.duplicate(), tank]
	for child in get_children():
		child.queue_free()
	var has_big: bool = things and things[0][2]
	if tank and Limbs.arms(missing) == 2 and not has_big:
		add_child(_make_box("Tank", _all_of(things, tank)))
		return
	var grips := Limbs.grips(missing)
	if has_big:
		add_child(_make_box("Both hands" if grips.size() > 1 else NAMES[grips[0]], things[0]))
		return
	# The left hand goes on the left, though the right hand is filled first.
	for i in range(grips.size() - 1, -1, -1):
		if i < things.size():
			add_child(_make_box(NAMES[grips[i]], things[i]))


## The whole tank in one box, or a full one would cover the materials in the middle.
func _all_of(things: Array, tank: int) -> Array:
	var kinds := []
	for thing: Array in things:
		kinds.append_array(thing[1])
	return ["%d of %d" % [things.size(), tank], kinds] if things else []


## `thing` is what Loot.label() says about it, or empty.
func _make_box(title: String, thing: Array) -> Control:
	var box := SignBoard.new(true, 6)
	box.custom_minimum_size.x = WIDTH
	var rows := VBoxContainer.new()
	box.add_child(rows)
	rows.add_child(_line(13, title))
	var icons := HBoxContainer.new()
	icons.alignment = BoxContainer.ALIGNMENT_CENTER
	icons.custom_minimum_size.y = ICON
	rows.add_child(icons)
	# A weapon isn't made of anything you can use.
	icons.visible = not thing or not thing[1].is_empty()
	if thing:
		for kind: String in thing[1]:
			icons.add_child(MaterialIcon.new(kind, ICON))
		rows.add_child(_line(16, thing[0].capitalize()))
	else:
		rows.add_child(_line(16, "Empty"))
		box.modulate = EMPTY
	return box


func _line(size_shown: int, words: String) -> Label:
	var label := SignLook.text(size_shown, SignLook.PAPER, words)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label
