class_name ItemPictures
extends PartPictures
## The same as PartPictures, but of vanity items.

const MARK := "vanity/"


func want_item(item: String, button: Button) -> void:
	want(MARK + item, button)


func _build(type: String) -> Node3D:
	return Vanity.build(type.trim_prefix(MARK))


## Nothing is known about its size beforehand.
func _box_of(_type: String) -> AABB:
	return AABB()


func _show_on(button: Control, pictures: Array) -> void:
	button.icon = pictures[0]
