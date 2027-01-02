class_name MatchFile
## Keeps the versus match you hosted last, so it can go on after someone had to leave.

const PATH := "user://versus.save"
## Tests write here, so they never touch a real match.
const TEST_PATH := "user://test_versus.save"

static var path := PATH


static func save(bout: Bout) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_var(bout.pack())


static func clear() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


## What was saved, or an empty dictionary when there is nothing that fits this version.
static func read() -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var saved: Variant = FileAccess.open(path, FileAccess.READ).get_var()
	return saved if _is_sound(saved) else {}


static func _is_sound(saved: Variant) -> bool:
	if saved is not Dictionary or not saved.has_all(
			["score", "round_number", "draws", "place", "here", "blue", "red", "shops"]):
		return false
	if saved.score is not Dictionary or not saved.score.has_all(Teams.BOTH):
		return false
	if saved.shops is not Array or saved.shops.size() != 2:
		return false
	return Teams.BOTH.all(func(team: String) -> bool:
		return PlannedPart.are_rows(saved[team]) and PlanTree.is_sound(PlannedPart.from_rows(saved[team])))
