class_name PersonFile
## Remembers who you played last time.

const PATH := "user://person.save"


static func save(person: String) -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(person)


## The first person in the list when nobody was saved, or they are gone from the game.
static func load_last() -> String:
	var person := FileAccess.get_file_as_string(PATH) if FileAccess.file_exists(PATH) else ""
	return person if Crew.PLAYABLE.has(person) else Crew.PLAYABLE.keys()[0]
