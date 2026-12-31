class_name HeldPart
extends RefCounted
## The part in your hands and whatever hangs from it, and how you have turned it.

const SNAP_STEP := PI / 12.0
const FREE_STEP := PI / 60.0
## Where a held part floats while you don't point at the cart, seen from your eyes. A base is
## long, so it goes across and further away.
const IN_FRONT := Vector3(0.35, -0.35, -1.7)
const BASE_IN_FRONT := Vector3(0, -0.9, -3.4)

## Placed around the first one, which is the one you hold.
var parts: Array[PlannedPart] = []
## Which part on the cart this is, or 0 for a new one.
var id := 0
var turn := Vector3.ZERO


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
	if def().is_base():
		parts = CartBase.pieces(type)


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


func floating(eyes: Transform3D) -> Transform3D:
	var facing := Basis(Vector3.UP, eyes.basis.get_euler().y)
	if def().is_base():
		return Transform3D(facing * Basis(Vector3.UP, PI / 2.0), eyes * BASE_IN_FRONT)
	return Transform3D(facing * Basis.from_euler(turn), eyes * IN_FRONT)


## Copies of the held parts, with the first one at this spot on the cart.
func placed(spot: Transform3D) -> Array[PlannedPart]:
	var copies := PlannedPart.copy(parts)
	for part in copies:
		part.put(spot * part.place())
	return copies


## The plan as it would be with the held part at this spot, stuck to part number `onto`.
func added_to(plan: Array[PlannedPart], onto: int, spot: Transform3D) -> Array[PlannedPart]:
	var after := PlannedPart.copy(plan)
	if def().is_steering():
		DriverSeat.change(after, parts[0].type, onto)
		return after
	if def().is_control_panel:
		if ControlSeat.find(after) < 0:
			after.append(PlannedPart.copy(parts)[0])
		ControlSeat.attach(after, onto)
		return after
	if def().is_base():
		CartBase.change(after, parts[0].type)
		return after
	if id == 0 and SeatSwap.is_swap(after, parts[0].type, onto):
		SeatSwap.change(after, onto, parts[0].type)
		return after
	var moved := placed(spot)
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
