class_name FellowBuilders
extends Node3D
## Everyone else in the workshop, and what you show them about yourself. BuildersLine passes it on.

var _workshop: Workshop
var _builder: Builder
var _hands: Hands
## {computer's number: FellowBuilder}
var _others := {}
## {computer's number: what they hold}, also for someone who can't be drawn yet.
var _loads := {}
## Parts of the cart that are off it, because they are in someone else's hands.
var _taken: Array[CartPart] = []


func _init(workshop: Workshop, builder: Builder, hands: Hands) -> void:
	_workshop = workshop
	_builder = builder
	_hands = hands


func my_pose() -> BuilderPose:
	var pose := BuilderPose.new()
	pose.at = _builder.position
	pose.yaw = _builder.camera.rotation.y
	pose.pitch = _builder.camera.rotation.x
	pose.is_low = _builder.is_low()
	pose.is_rolling = _workshop.ladder.is_holding()
	pose.part = global_transform.affine_inverse() * _hands.ghost.global_transform
	pose.tint = _hands.ghost.shown_tint
	return pose


## What you hold. It is another list each time you pick up or drop something.
func my_load() -> Array[PlannedPart]:
	return _hands.held.parts


## `seat` is from Crew.SEATS.
func show_pose(who: int, seat: String, pose: BuilderPose) -> void:
	var number := Crew.SEATS.find(seat)
	var crew := _workshop.context.crew
	if number < 0 or number >= crew.cast.size() or not crew.cast[number]:
		# They only just joined, and the list of who plays whom is still on its way.
		return
	var looks := [crew.cast[number], seat, crew.gear_of(Teams.mine, seat)]
	if not _others.has(who) or _others[who].looks != looks:
		forget(who)
		_others[who] = FellowBuilder.new(looks, crew)
		add_child(_others[who])
		_others[who].carry(_load_of(who))
	_others[who].go(pose)


func show_load(who: int, parts: Array[PlannedPart]) -> void:
	_loads[who] = parts
	if _others.has(who):
		_others[who].carry(parts)


## Takes their figure away. What they hold stays known, for when they are drawn again.
func forget(who: int) -> void:
	if _others.has(who):
		_others[who].queue_free()
		_others.erase(who)


func keep_only(whom: Array) -> void:
	for who: int in _others.keys() + _loads.keys():
		if who not in whom:
			forget(who)
			_loads.erase(who)


## These places in the plan, or none when one of them is in someone else's hands.
func free_to_take(group: Array[int]) -> Array[int]:
	var ids := _ids_taken()
	var is_free := not group.any(func(i: int) -> bool: return _workshop.plan[i].id in ids)
	return group if is_free else [] as Array[int]


func _load_of(who: int) -> Array[PlannedPart]:
	return _loads.get(who, [] as Array[PlannedPart])


func _ids_taken() -> Dictionary:
	var ids := {}
	for parts: Array[PlannedPart] in _loads.values():
		for part in parts:
			if part.id:
				ids[part.id] = true
	return ids


## The cart is drawn anew after each change, and your own hands show and hide parts too, so this
## looks again each time.
func _process(_delta: float) -> void:
	if not _workshop.cart:
		return
	var ids := _ids_taken()
	var mine := _hands.held.parts.map(func(part: PlannedPart) -> int: return part.id)
	var before := _taken
	_taken = []
	for i in _workshop.cart.parts.size():
		var part := _workshop.cart.parts[i]
		var id := _workshop.plan[i].id
		if id in ids:
			_taken.append(part)
			if part.attached:
				part.detach()
		elif part in before and id not in mine:
			part.attached = true
			part.shape.disabled = false
			part.visual.visible = true
