class_name Roster
extends RefCounted
## Who plays which person, and which seat they have. The host keeps the real list, and friends get
## a copy. You keep your seat for as long as you are in, also when someone else leaves.

## The host's computer always has this number.
const HOST := 1


class Player:
	## Its place in Crew.SEATS.
	var seat: int
	var person: String
	## Until someone has chosen, others may still take their person. Otherwise a full game would
	## leave nothing to choose from.
	var has_chosen := false


## {computer's number: Player}
var _players := {}


func _init() -> void:
	join(HOST)
	_players[HOST].has_chosen = true


## Gives a newcomer the first seat and the first person that are free.
func join(id: int) -> void:
	if _players.has(id):
		return
	var player := Player.new()
	player.person = Crew.PLAYABLE.keys().filter(is_free)[0]
	while _players.values().any(func(other: Player) -> bool: return other.seat == player.seat):
		player.seat += 1
	_players[id] = player


## Someone always has to drive, so the host takes over from a driver who leaves.
func leave(id: int) -> void:
	var was_driver := seat_of(id) == Crew.DRIVER
	_players.erase(id)
	if was_driver and _players.has(HOST):
		take_seat(HOST, Crew.DRIVER)


## Gives someone this seat. Whoever had it gets theirs.
func take_seat(id: int, seat: String) -> void:
	var wanted := Crew.SEATS.find(seat)
	if not _players.has(id) or wanted < 0:
		return
	for other: Player in _players.values():
		if other.seat == wanted:
			other.seat = _players[id].seat
	_players[id].seat = wanted


## Back to playing alone, as this person.
func reset(person: String) -> void:
	_players = {HOST: _players[HOST] if _players.has(HOST) else Player.new()}
	_players[HOST].seat = 0
	_players[HOST].person = person
	_players[HOST].has_chosen = true


## Returns false when that person is taken or doesn't exist.
func pick(id: int, person: String) -> bool:
	if not _players.has(id) or not Crew.PLAYABLE.has(person) or taker_of(person, id):
		return false
	var owner := owner_of(person)
	if owner:
		_players[owner].person = _players[id].person
	_players[id].person = person
	_players[id].has_chosen = true
	return true


func ids() -> Array:
	return _players.keys()


func is_free(person: String) -> bool:
	return owner_of(person) == 0


## The number of the computer that plays this person, or 0.
func owner_of(person: String) -> int:
	for id: int in _players:
		if _players[id].person == person:
			return id
	return 0


## The number of whoever keeps you from picking this person, or 0.
func taker_of(person: String, me: int) -> int:
	var owner := owner_of(person)
	return owner if owner not in [0, me] and _players[owner].has_chosen else 0


func person_of(id: int) -> String:
	return _players[id].person if _players.has(id) else ""


func has_chosen(id: int) -> bool:
	return _players.has(id) and _players[id].has_chosen


## A name from Crew.SEATS, or "".
func seat_of(id: int) -> String:
	return Crew.SEATS[_players[id].seat] if _players.has(id) else ""


## The number of the computer that has this seat, or 0.
func sitter_of(seat: String) -> int:
	for id: int in _players:
		if seat_of(id) == seat:
			return id
	return 0


## Who plays each seat. See Crew.cast.
func cast() -> Array[String]:
	var people: Array[String] = []
	for player: Player in _players.values():
		if people.size() <= player.seat:
			people.resize(player.seat + 1)
		people[player.seat] = player.person
	return people


func pack() -> Dictionary:
	var packed := {}
	for id: int in _players:
		packed[id] = [_players[id].seat, _players[id].person, _players[id].has_chosen]
	return packed


func unpack(packed: Dictionary) -> void:
	_players = {}
	for id: int in packed:
		var player := Player.new()
		player.seat = packed[id][0]
		player.person = packed[id][1]
		player.has_chosen = packed[id][2]
		_players[id] = player
