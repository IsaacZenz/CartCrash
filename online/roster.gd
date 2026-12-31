class_name Roster
extends RefCounted
## Who plays which person. Nobody can pick someone who is taken. The host keeps the real
## list, and friends get a copy. It works for any number of players up to Crew.PLAYABLE.

## The host's computer always has this number.
const HOST := 1

## {computer's number: person}, in the order they joined.
var _picks := {}


func _init() -> void:
	join(HOST)


## Gives a newcomer the first person who is free, until they pick for themselves.
func join(id: int) -> void:
	for person: String in Crew.PLAYABLE:
		if not _picks.has(id) and is_free(person):
			_picks[id] = person


func leave(id: int) -> void:
	_picks.erase(id)


## Back to playing alone, as this person.
func reset(person: String) -> void:
	_picks = {HOST: person}


## Returns false when that person is taken or doesn't exist.
func pick(id: int, person: String) -> bool:
	if not _picks.has(id) or not Crew.PLAYABLE.has(person) or owner_of(person) not in [0, id]:
		return false
	_picks[id] = person
	return true


func is_free(person: String) -> bool:
	return owner_of(person) == 0


## The number of the computer that plays this person, or 0.
func owner_of(person: String) -> int:
	var id: Variant = _picks.find_key(person)
	return id if id else 0


func person_of(id: int) -> String:
	return _picks.get(id, "")


## Everyone who plays, host first. See Crew.cast.
func cast() -> Array[String]:
	var people: Array[String] = []
	people.assign(_picks.values())
	return people


func pack() -> Dictionary:
	return _picks.duplicate()


func unpack(picks: Dictionary) -> void:
	_picks = picks
