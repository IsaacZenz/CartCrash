extends GearUse
## Air horn: rivals close by drop what they hold and run. Works once a run.

const REACH := 9.0

var _is_full := true


func update(_delta: float) -> void:
	if _is_pressed() and _is_full:
		_is_full = false
		_scavenge.crowd.use_gear(_me.number, "honk")
		for person in _scavenge.people:
			if _hears(person):
				_scare(person)


func words() -> String:
	return "F: honk the air horn, once" if _is_full else "The air horn is empty"


func _hears(person: Scavenger) -> bool:
	return (person.walker.team != _me.walker.team and not person.walker.is_down
		and person.walker.global_position.distance_to(_me.walker.global_position) < REACH)


func _scare(person: Scavenger) -> void:
	if person.brain:
		person.brain.get_scared(_me.walker)
	else:
		person.carrying.drop_all()
