class_name PartLibrary
## Finds a part by name. The name is its file name in parts/data.

static var _loaded := {}


static func has(part_name: String) -> bool:
	return part_name.is_valid_identifier() and ResourceLoader.exists("res://parts/data/%s.tres" % part_name)


## Names of every part a player can build with, by family.
static func for_building() -> Array[String]:
	var names: Array[String] = []
	for file in ResourceLoader.list_directory("res://parts/data"):
		if find(file.get_basename()).family != PartDef.Family.NONE:
			names.append(file.get_basename())
	names.sort_custom(func(a: String, b: String) -> bool:
		return [find(a).family, find(a).mass, a] < [find(b).family, find(b).mass, b])
	return names


static func find(part_name: String) -> PartDef:
	if not _loaded.has(part_name):
		_loaded[part_name] = load("res://parts/data/%s.tres" % part_name)
	return _loaded[part_name]
