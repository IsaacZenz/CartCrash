class_name OutfitLine
extends Node
## Lets everyone see each other's vanity items, and hands the host what a friend won for the team.
## The items themselves stay on each player's own computer.

## A friend drew cash or materials at the fortune teller.
signal prize_told(amount: Dictionary)

var _connection: Connection
var _casting: Casting
## {computer's number: outfit}. The host has everyone's, and shares them.
var _outfits := {}


func _init(connection: Connection, casting: Casting) -> void:
	_connection = connection
	_casting = casting
	connection.joined.connect(_share_mine)
	connection.friend_left.connect(func(id: int) -> void: _outfits.erase(id))
	casting.changed.connect(_dress_everyone)
	Wardrobe.mine.changed.connect(_share_mine)


## On a friend's computer.
func tell_prize(amount: Dictionary) -> void:
	if _connection.is_guest():
		_hear_prize.rpc_id(Roster.HOST, amount)


func _share_mine() -> void:
	if _connection.is_guest():
		_hear_mine.rpc_id(Roster.HOST, Wardrobe.mine.wearing)
	elif _connection.is_hosting():
		_share_all()
	_dress_everyone()


func _share_all() -> void:
	var all := _outfits.duplicate()
	all[Roster.HOST] = Wardrobe.mine.wearing
	for id in _connection.friends():
		_hear_all.rpc_id(id, all)


## Your own clothes never wait for the host.
func _dress_everyone() -> void:
	Outfits.me = _casting.my_person()
	for person: String in Crew.PLAYABLE:
		if person == Outfits.me:
			Outfits.dress(person, Wardrobe.mine.wearing)
		else:
			Outfits.dress(person, _outfits.get(_casting.roster.owner_of(person), {}))


@rpc("any_peer", "reliable")
func _hear_mine(outfit: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	if id not in _connection.friends():
		return
	_outfits[id] = Vanity.clean(outfit)
	_share_all()
	_dress_everyone()


@rpc("authority", "reliable")
func _hear_all(outfits: Dictionary) -> void:
	_outfits.clear()
	for id: Variant in outfits:
		_outfits[id] = Vanity.clean(outfits[id])
	_dress_everyone()


@rpc("any_peer", "reliable")
func _hear_prize(amount: Dictionary) -> void:
	if multiplayer.get_remote_sender_id() in _connection.friends() and Prize.is_possible(amount):
		prize_told.emit(amount)
