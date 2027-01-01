class_name PopUps
## Keeps messages from piling up. Only one shows at a time: a new one takes the place of the old one.

static var _now: Control
static var _is_big := false


## A big one, such as an offer from the shopkeeper, also clears what is at the bottom of the screen.
static func open(box: Control, is_big := false) -> void:
	if is_instance_valid(_now) and _now != box:
		_now.visible = false
	_now = box
	_is_big = is_big
	box.visible = true


static func is_open() -> bool:
	return is_instance_valid(_now) and _now.is_visible_in_tree()


static func is_big_open() -> bool:
	return is_instance_valid(_now) and _is_big and _now.is_visible_in_tree()
