class_name PeopleShelf
## Keeps every person's model at hand once it is loaded. Loading one takes a tenth of a second,
## which shows as a jump when a full crew turns up right before a ride.

const FOLDER := "res://players/people"

static var _scenes := {}


## Starts loading everyone in the background.
static func fill() -> void:
	for file in ResourceLoader.list_directory(FOLDER):
		if file.get_extension() == "glb":
			ResourceLoader.load_threaded_request(FOLDER.path_join(file))


## `person` is a file name in players/people, without the ending.
static func find(person: String) -> PackedScene:
	if not _scenes.has(person):
		var path := FOLDER.path_join(person + ".glb")
		var is_coming := ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
		_scenes[person] = ResourceLoader.load_threaded_get(path) if is_coming else load(path)
	return _scenes[person]
