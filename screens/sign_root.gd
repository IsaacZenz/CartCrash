class_name SignRoot
extends Control
## Holds the signs of one layer, and makes all of them as big as you chose in the pause menu. It never
## catches the mouse.

const SIZES := {"Normal": 1.0, "Large": 1.2, "Extra large": 1.4}
const PATH := "user://text_size.save"

static var chosen := "Normal"


static func load_choice() -> void:
	var saved := FileAccess.get_file_as_string(PATH) if FileAccess.file_exists(PATH) else ""
	chosen = saved if SIZES.has(saved) else chosen


static func choose_next() -> void:
	var names := SIZES.keys()
	chosen = names[(names.find(chosen) + 1) % names.size()]
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(chosen)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_process(0.0)


## Bigger signs have less room, so that the corners stay corners.
func _process(_delta: float) -> void:
	scale = Vector2.ONE * SIZES[chosen]
	size = get_viewport_rect().size / scale
