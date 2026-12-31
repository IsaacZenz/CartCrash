class_name HeldPart
extends RefCounted
## The part in your hands and whatever hangs from it, and how you have turned it.

const SNAP_STEP := PI / 12.0
const FREE_STEP := PI / 60.0

## Placed around the first one, which is the one you hold.
var parts: Array[PlannedPart] = []
## Which part on the cart this is, or 0 for a new one.
var id := 0
var turn := Vector3.ZERO
## Where it would go, measured from the middle of the deck.
var spot := Transform3D.IDENTITY


func is_empty() -> bool:
	return parts.is_empty()


## True for a part from the stand that isn't paid for yet.
func is_new() -> bool:
	return id == 0 and not parts.is_empty()


func def() -> PartDef:
	return parts[0].def()


func drop() -> void:
	parts = []
	id = 0


func take_new(type: String) -> void:
	var part := PlannedPart.new()
	part.type = type
	parts = [part]
	id = 0
	turn = Vector3.ZERO


## Takes a part and what hangs from it off the cart, still turned the way it was.
func take_from(plan: Array[PlannedPart], group: Array[int], snapping: bool) -> void:
	parts = []
	for index in group:
		parts.append(plan[index])
	parts = PlannedPart.copy(parts)
	id = parts[0].id
	var place := parts[0].place()
	for part in parts:
		part.put(place.affine_inverse() * part.place())
	var onto := plan[plan[group[0]].parent]
	var resting := Placement.resting(def(), Vector3.FORWARD, onto, snapping)
	turn = Vector3.ZERO if def().points_out else (resting.inverse() * place.basis).get_euler()


## Copies of the held parts, where they would go on the cart.
func placed() -> Array[PlannedPart]:
	var copies := PlannedPart.copy(parts)
	for part in copies:
		part.put(spot * part.place())
	return copies


## The plan as it would be with the held part stuck to part number `onto`.
func added_to(plan: Array[PlannedPart], onto: int) -> Array[PlannedPart]:
	var after := PlannedPart.copy(plan)
	var moved := placed()
	if id == 0:
		moved[0].parent = onto
		after.append(moved[0])
		return after
	for part in moved:
		after[PlanTree.find_id(after, part.id)].put(part.place())
	after[PlanTree.find_id(after, id)].parent = onto
	return after


## Scrolling turns the part. Shift tips it forward and back, and Ctrl tips it sideways.
func rotate(event: InputEventMouseButton, snapping: bool) -> void:
	var step := SNAP_STEP if snapping else FREE_STEP
	if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		step = -step
	if event.shift_pressed:
		turn.x += step
	elif event.ctrl_pressed:
		turn.z += step
	else:
		turn.y += step
