class_name CartFile
## Keeps your cart between sessions, so quitting doesn't lose what you built.

const PATH := "user://cart.save"


static func save(plan: Array[PlannedPart]) -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_var(PlannedPart.to_rows(plan))


## Returns `otherwise` when there is no saved cart, or it doesn't fit this version.
static func load_or(otherwise: Array[PlannedPart]) -> Array[PlannedPart]:
	if not FileAccess.file_exists(PATH):
		return otherwise
	var rows: Variant = FileAccess.open(PATH, FileAccess.READ).get_var()
	if not PlannedPart.are_rows(rows):
		return otherwise
	var plan := PlannedPart.from_rows(rows)
	return plan if PlanTree.is_sound(plan) else otherwise
