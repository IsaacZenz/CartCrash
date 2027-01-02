class_name Roster
extends RefCounted
## Who plays which person, on which team, and which seat they have. The host keeps the real list, and friends get
## a copy. You keep your seat for as long as you are in, also when someone else leaves.

## The host's computer always has this number.
const HOST := 1


class Player:
	var team := Teams.BLUE
	## Its place in Crew.SEATS.
	var seat: int
	var person: String
	## Until someone has chosen, others may still take their person. Otherwise a full game would
	## leave nothing to choose from.
	var has_chosen := false


## Players are on two teams. The versus mode sets it on the host, and the host always plays blue.
var is_versus := false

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
	if is_versus and on_team(Teams.RED).size() < on_team(Teams.BLUE).size():
		player.team = Teams.RED
	_sit(player)
	_players[id] = player


## Someone always has to drive, so when the driver leaves, whoever is in longest takes over. With the host
## on the team, that is the host.
func leave(id: int) -> void:
	var team := team_of(id)
	_players.erase(id)
	_find_driver(team)


## Changes sides, and takes the first free seat there. The host stays on blue.
func change_side(id: int) -> void:
	if not is_versus or id == HOST or not _players.has(id):
		return
	var player: Player = _players[id]
	_players.erase(id)
	_find_driver(player.team)
	player.team = Teams.other(player.team)
	_sit(player)
	_players[id] = player


## The numbers of everyone on this team.
func on_team(team: String) -> Array:
	return _players.keys().filter(func(id: int) -> bool: return _players[id].team == team)


## The same without the host.
func friends_on(team: String) -> Array[int]:
	var friends: Array[int] = []
	friends.assign(on_team(team).filter(func(id: int) -> bool: return id != HOST))
	return friends


func _sit(player: Player) -> void:
	player.seat = 0
	while _players.values().any(func(other: Player) -> bool:
			return other.team == player.team and other.seat == player.seat):
		player.seat += 1


func _find_driver(team: String) -> void:
	var left := on_team(team)
	if left and not sitter_of(Crew.DRIVER, team):
		take_seat(left.min(), Crew.DRIVER)


## Gives someone this seat on their own cart. Whoever had it gets theirs.
func take_seat(id: int, seat: String) -> void:
	var wanted := Crew.SEATS.find(seat)
	if not _players.has(id) or wanted < 0:
		return
	for other: Player in _players.values():
		if other.seat == wanted and other.team == _players[id].team:
			other.seat = _players[id].seat
	_players[id].seat = wanted


## Back to playing alone, as this person.
func reset(person: String) -> void:
	_players = {HOST: _players[HOST] if _players.has(HOST) else Player.new()}
	_players[HOST].seat = 0
	_players[HOST].team = Teams.BLUE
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


## "" for someone who isn't in.
func team_of(id: int) -> String:
	return _players[id].team if _players.has(id) else ""


## The number of the computer that has this seat, or 0.
func sitter_of(seat: String, team := Teams.BLUE) -> int:
	for id: int in _players:
		if seat_of(id) == seat and team_of(id) == team:
			return id
	return 0


## Who plays each seat on this team's cart. See Crew.casts.
func cast(team := Teams.BLUE) -> Array[String]:
	var people: Array[String] = []
	for player: Player in _players.values():
		if player.team != team:
			continue
		if people.size() <= player.seat:
			people.resize(player.seat + 1)
		people[player.seat] = player.person
	return people


func pack() -> Dictionary:
	var packed := {}
	for id: int in _players:
		packed[id] = [_players[id].seat, _players[id].person, _players[id].has_chosen, _players[id].team]
	return packed


func unpack(packed: Dictionary) -> void:
	_players = {}
	for id: int in packed:
		var player := Player.new()
		player.seat = packed[id][0]
		player.person = packed[id][1]
		player.has_chosen = packed[id][2]
		player.team = packed[id][3]
		_players[id] = player
