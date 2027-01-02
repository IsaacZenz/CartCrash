class_name TapeShelf
## The files with recordings: the last few crashes, and the ones with a star, which stay. Each is named after
## when it was made, and starts with what Tape.about says, so the list doesn't have to read all of it.

const KEPT := 10
const ENDING := ".tape"
const STARRED := ".star.tape"

static var folder := "user://replays/"
## Off in tests, so they don't throw out your replays.
static var is_on := true


## Returns the path, or "" when it couldn't be saved.
static func save(tape: Tape) -> String:
	if not is_on:
		return ""
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder.path_join(str(roundi(tape.about.when * 1000.0)) + ENDING)
	var file := FileAccess.open(path + ".new", FileAccess.WRITE)
	if not file:
		return ""
	file.store_var(tape.about)
	file.store_var(tape.pack())
	var is_whole := file.get_error() == OK
	file.close()
	if not is_whole or DirAccess.rename_absolute(path + ".new", path) != OK:
		DirAccess.remove_absolute(path + ".new")
		return ""
	_clear_out()
	return path


## Every recording, the newest first.
static func paths() -> Array[String]:
	var found: Array[String] = []
	if DirAccess.dir_exists_absolute(folder):
		for name in DirAccess.get_files_at(folder):
			if name.ends_with(ENDING):
				found.append(folder.path_join(name))
	found.sort_custom(func(one: String, other: String) -> bool: return _age(one) > _age(other))
	return found


## What Tape.about said, or nothing when the file is broken.
static func read_about(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	var about: Variant = file.get_var() if file else null
	return about if about is Dictionary else {}


## Null when it is broken, or from another version of the game.
static func read(path: String) -> Tape:
	var file := FileAccess.open(path, FileAccess.READ)
	var about: Variant = file.get_var() if file else null
	if about is not Dictionary or not Tape.is_playable(about):
		return null
	var packed: Variant = file.get_var()
	return Tape.unpack(about, packed) if packed is PackedByteArray else null


static func is_starred(path: String) -> bool:
	return path.ends_with(STARRED)


## Returns the new path, because the star is in the name.
static func switch_star(path: String) -> String:
	var bare := path.trim_suffix(STARRED if is_starred(path) else ENDING)
	var next := bare + (ENDING if is_starred(path) else STARRED)
	return next if DirAccess.rename_absolute(path, next) == OK else path


static func _clear_out() -> void:
	var plain := paths().filter(func(path: String) -> bool: return not is_starred(path))
	for path: String in plain.slice(KEPT):
		DirAccess.remove_absolute(path)


static func _age(path: String) -> int:
	return int(path.get_file().get_slice(".", 0))
