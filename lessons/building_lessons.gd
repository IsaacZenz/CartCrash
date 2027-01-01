class_name BuildingLessons
extends LessonSet
## In the workshop: walk, stick one part on your cart, and pull the lever.

var _workshop: Workshop
var _builder: Builder
var _hands: Hands
var _stand: ShopStand
var _has_added := false
var _has_pulled := false


func _init(workshop: Workshop, builder: Builder, hands: Hands, stand: ShopStand) -> void:
	_workshop = workshop
	_builder = builder
	_hands = hands
	_stand = stand
	_add_walking()
	lessons.append(Lesson.new("build", _say_build, _point_build, func() -> bool: return _has_added))
	lessons.append(Lesson.new("lever", _say_lever, _point_lever, func() -> bool: return _has_pulled))
	workshop.edit_wanted.connect(func(edit: Array) -> void: _has_added = _has_added or edit[0] == "add")
	workshop.lever.counted.connect(func(is_go: bool, _person: String) -> void: _has_pulled = _has_pulled or is_go)


func watch(_delta: float) -> void:
	_follow_steps(_builder.global_position)


func is_alive() -> bool:
	return is_instance_valid(_workshop)


func can_teach() -> bool:
	return _builder.has_control and not _workshop.lever.is_counting()


func _is_holding() -> bool:
	return _hands.held.is_new()


func _say_build() -> String:
	return "Now stick it on your cart" if _is_holding() else "Get a part from the scrap shop"


func _point_build() -> Vector3:
	return _workshop.cart.global_position + Vector3.UP * 1.3 if _is_holding() else _stand.to_global(Vector3.UP * 1.9)


func _say_lever() -> String:
	return "Done building? Pull the lever"


func _point_lever() -> Vector3:
	return _workshop.lever.lever.to_global(Vector3.UP * 1.7)
