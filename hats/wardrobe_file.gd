class_name WardrobeFile
## Writes your wardrobe to a file of its own, apart from the saved games.

const REAL := "user://wardrobe.save"
const TEST := "user://test_wardrobe.save"

static var _path := REAL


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


## From here on nothing touches your real wardrobe. Starts with an empty one.
static func use_test_file() -> void:
	_path = TEST
	Wardrobe.mine.unpack({})
