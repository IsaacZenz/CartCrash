class_name GearLibrary
## Finds gear by name. The name is its file name in gear/data.

const FOLDER := "res://gear/data"

static var _loaded := {}


## Also false for anything that isn't a name, for example from a damaged save.
static func has(gear: Variant) -> bool:
	return gear is String and gear.is_valid_identifier() and ResourceLoader.exists("%s/%s.tres" % [FOLDER, gear])


static func find(gear: String) -> GearDef:
	if not _loaded.has(gear):
		_loaded[gear] = load("%s/%s.tres" % [FOLDER, gear])
	return _loaded[gear]


## Everything the gear shop sells, from cheap to expensive.
static func for_sale() -> Array[String]:
	var names: Array[String] = []
	for file in ResourceLoader.list_directory(FOLDER):
		names.append(file.get_basename())
	names.sort_custom(func(a: String, b: String) -> bool: return [find(a).price, a] < [find(b).price, b])
	return names
