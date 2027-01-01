class_name KnownKeys
## Remembers which keys you have used often enough, so that the hints for those can go. Tab still
## lists every key.

const PATH := "user://known_keys.save"
## How often you use a key before its hint goes. What isn't here keeps its hint, for example because
## it also says what you are pointing at.
const TIMES := {
	"pick up": 6, "throw away": 3, "stick it on": 6, "turn": 6, "empty your hands": 4, "put it back": 4,
	"put it down": 4, "put one down": 4, "punch": 6, "headbutt": 6, "swing": 6, "all keys": 2,
}

## Off in tests, or the hints would depend on what was tested before.
static var is_on := false
static var _used := {}


static func load_file() -> void:
	is_on = true
	_used = {}
	var saved: Variant = null
	if FileAccess.file_exists(PATH):
		saved = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if saved is Dictionary:
		for action: String in TIMES:
			if saved.get(action) is float:
				_used[action] = int(saved[action])


## Every hint comes back.
static func forget() -> void:
	_used = {}
	if is_on and FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)


static func is_known(action: String) -> bool:
	var kind := _kind(action)
	return is_on and kind != "" and _used.get(kind, 0) >= TIMES[kind]


## You did this while its hint was on the screen.
static func use(action: String) -> void:
	var kind := _kind(action)
	if not is_on or kind == "" or is_known(kind):
		return
	_used[kind] = _used.get(kind, 0) + 1
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(_used))


## What you swing differs, but the key is the same. Returns "" for what always keeps its hint.
static func _kind(action: String) -> String:
	var kind := "swing" if action.begins_with("swing ") else action
	return kind if TIMES.has(kind) else ""
