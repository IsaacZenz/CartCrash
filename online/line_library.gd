class_name LineLibrary
## Loads the add-on that connects homes. Godot can only load it from a file of its own, which people lose when
## they unpack or send the game. So the game has a copy inside, and puts it in its own folder when it is missing.

const MAIN_CLASS := &"IrohServer"
const FILES := {"Windows": "godot_iroh.dll", "Linux": "godot_iroh.so"}
const INSIDE := "res://addons/godot_iroh/"
const OUTSIDE := "user://godot_iroh/"
const RECIPE := "[configuration]\nentry_symbol = \"gdext_rust_init\"\ncompatibility_minimum = 4.1\n\n" \
		+ "[libraries]\n%s.x86_64 = \"%s\"\n"

static var _has_tried := false


## Returns false when codes can't work on this computer.
static func is_ready() -> bool:
	if not ClassDB.class_exists(MAIN_CLASS) and not _has_tried:
		_has_tried = true
		_load_own_copy()
	return ClassDB.class_exists(MAIN_CLASS)


static func _load_own_copy() -> void:
	var file: String = FILES.get(OS.get_name(), "")
	if not file or not FileAccess.file_exists(INSIDE + file) or not _unpack(file):
		return
	var recipe := FileAccess.open(OUTSIDE + "godot_iroh.gdextension", FileAccess.WRITE)
	if not recipe:
		return
	recipe.store_string(RECIPE % [OS.get_name().to_lower(), file])
	recipe.close()
	GDExtensionManager.load_extension(OUTSIDE + "godot_iroh.gdextension")


## Leaves a good copy alone, because another game on this computer may be using it.
static func _unpack(file: String) -> bool:
	if FileAccess.file_exists(OUTSIDE + file) and FileAccess.get_md5(OUTSIDE + file) == FileAccess.get_md5(INSIDE + file):
		return true
	DirAccess.make_dir_recursive_absolute(OUTSIDE)
	var copy := FileAccess.open(OUTSIDE + file, FileAccess.WRITE)
	return copy != null and copy.store_buffer(FileAccess.get_file_as_bytes(INSIDE + file))
