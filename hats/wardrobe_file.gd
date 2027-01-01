class_name WardrobeFile
## Writes your wardrobe to a file of its own, apart from the saved games.

const REAL := "user://wardrobe.save"
const TEST := "user://test_wardrobe.save"
const SPARE := ".spare"

static var _path := REAL
static var _is_spare := false


static func save(wardrobe: Wardrobe) -> void:
	# First next to the old one, so a crash halfway never costs anyone their hats.
	var file := FileAccess.open(_path + ".new", FileAccess.WRITE)
	if not file:
		return
	file.store_var(wardrobe.pack())
	file.close()
	DirAccess.rename_absolute(_path + ".new", _path)


static func read() -> Wardrobe:
	var wardrobe := Wardrobe.new()
	if FileAccess.file_exists(_path):
		wardrobe.unpack(FileAccess.open(_path, FileAccess.READ).get_var())
	return wardrobe


## Swaps your wardrobe for another one, which a test game can do anything with, or back again.
static func use_spare(is_spare: bool) -> void:
	if is_spare == _is_spare:
		return
	_is_spare = is_spare
	_path = _path + SPARE if is_spare else _path.trim_suffix(SPARE)
	Wardrobe.mine.unpack(read().pack())
	Wardrobe.mine.changed.emit()


static func is_spare() -> bool:
	return _is_spare


## From here on nothing touches your real wardrobe. Starts with an empty one.
## Tests run side by side, so one that reads it back needs a file of its own.
static func use_test_file(path := TEST) -> void:
	_path = path
	Wardrobe.mine.unpack({})
