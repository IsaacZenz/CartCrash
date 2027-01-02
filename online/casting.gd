class_name Casting
extends RefCounted
## Keeps the Roster the same on every computer. The host decides who gets whom.

## Someone joined, left or picked a person. It also comes when a pick was refused, so
## whoever asked can see that they didn't get them.
signal changed

var roster := Roster.new()

var _connection: Connection
var _line: GameLine
## The person you had last, to go on with when you play alone again.
var _mine := roster.person_of(Roster.HOST)


func _init(connection: Connection, line: GameLine) -> void:
	_connection = connection
	_line = line
	line.person_asked.connect(_on_asked)
	line.roster_told.connect(_on_told)
	connection.friend_joined.connect(func(id: int) -> void:
		roster.join(id)
		_share())
	connection.friend_left.connect(func(id: int) -> void:
		roster.leave(id)
		_share())


## Asks for a person to play. Listen to `changed` to see if you got them.
func pick(person: String) -> void:
	if _connection.is_guest():
		_line.ask_person(person)
	elif roster.pick(Roster.HOST, person):
		_mine = person
		_share()


## Whoever has this seat drives from now on, and whoever drove gets this seat. Only the host calls this.
func give_wheel(seat: String, team := Teams.BLUE) -> void:
	roster.take_seat(roster.sitter_of(seat, team), Crew.DRIVER)
	_share()


## Puts someone on the other team. Only the host calls this.
func change_side(id: int) -> void:
	roster.change_side(id)
	_share()


## Two teams, or one again. Only the host calls this, before friends come in.
func play_versus(is_versus: bool) -> void:
	roster.is_versus = is_versus


## The person this computer plays now.
func my_person() -> String:
	return roster.person_of(my_number())


## The seat this computer plays. See Crew.SEATS.
func my_seat() -> String:
	return roster.seat_of(my_number())


## The side this computer plays. See Teams.
func my_team() -> String:
	return roster.team_of(my_number())


## Who else plays this person: "", "the host" or "a friend".
func taken_by(person: String) -> String:
	var owner := roster.taker_of(person, my_number())
	if not owner:
		return ""
	return "the host" if owner == Roster.HOST else "a friend"


## For when the line to the others is closed.
func be_alone() -> void:
	roster.reset(_mine)
	_tell()


## This computer's number in the roster.
func my_number() -> int:
	return _connection.multiplayer.get_unique_id() if _connection.is_guest() else Roster.HOST


func _tell() -> void:
	Teams.mine = my_team()
	changed.emit()


func _share() -> void:
	_line.tell_roster(_connection.friends(), roster.pack())
	_tell()


func _on_asked(who: int, person: String) -> void:
	roster.pick(who, person)
	_share()


## On a friend's computer: the host's list.
func _on_told(picks: Dictionary) -> void:
	roster.unpack(picks)
	_mine = my_person()
	_tell()
