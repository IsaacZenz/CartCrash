class_name PartLibrary
## Finds a part by name. The name is its file name in parts/data.

static var _loaded := {}


static func find(part_name: String) -> PartDef:
	if not _loaded.has(part_name):
		_loaded[part_name] = load("res://parts/data/%s.tres" % part_name)
	return _loaded[part_name]
