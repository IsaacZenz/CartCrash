class_name CartFile
## Writes a cart to a file and reads it back. SaveSlot knows which file.


static func save(plan: Array[PlannedPart], path: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_var(PlannedPart.to_rows(plan))


## Returns `otherwise` when there is no saved cart, or it doesn't fit this version.
static func load_or(otherwise: Array[PlannedPart], path: String) -> Array[PlannedPart]:
	if not FileAccess.file_exists(path):
		return otherwise
	var rows: Variant = FileAccess.open(path, FileAccess.READ).get_var()
	if not PlannedPart.are_rows(rows):
		return otherwise
	var plan := PlannedPart.from_rows(rows)
	return plan if PlanTree.is_sound(plan) else otherwise
