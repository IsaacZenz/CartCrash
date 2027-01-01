class_name LessonBook
## Remembers on this computer what you learned already, whoever's game you learned it in.

const ALL: Array[String] = ["walk", "build", "lever", "steer", "lean", "swing", "goal", "grab", "bin", "hit"]
## Who doesn't want to learn something after being told this many times isn't told again.
const TIMES := 3
## What you can only learn in some seats, so "all done" doesn't wait for it.
const SOMETIMES: Array[String] = ["steer", "lean", "swing"]

## Tests use another file.
static var path := "user://lessons.save"
## Off in tests, or they would depend on what was tested before.
static var is_on := true
## Goes up when someone wants to learn everything again.
static var edition := 0
## How often each one was told. Learned counts as TIMES.
static var _told := {}
static var _is_loaded := false


static func is_learned(id: String) -> bool:
	_load_file()
	return not is_on or _told.get(id, 0) >= TIMES


static func learn(id: String) -> void:
	_note(id, TIMES)


## They saw it, and didn't do it.
static func tell(id: String) -> void:
	_note(id, _told.get(id, 0) + 1)


static func is_finished() -> bool:
	return ALL.all(func(id: String) -> bool: return id in SOMETIMES or is_learned(id))


## For the pause menu. Turning the tips on starts them from the beginning, and the hints for keys too.
static func switch() -> void:
	var was_finished := is_finished()
	_told = {}
	if was_finished:
		KnownKeys.forget()
	else:
		for id in ALL:
			_told[id] = TIMES
	edition += 1
	_save()


static func _note(id: String, times: int) -> void:
	if is_learned(id):
		return
	_told[id] = times
	_save()


static func _load_file() -> void:
	if _is_loaded or not is_on:
		return
	_is_loaded = true
	if not FileAccess.file_exists(path):
		return
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if saved is Dictionary:
		for id in ALL:
			if saved.get(id) is float:
				_told[id] = int(saved[id])


static func _save() -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(_told))
