class_name VersusLobby
extends Node
## The time before a versus match, when everyone picks a team and the host picks a place. TeamScreen shows it,
## and this keeps it the same on every computer. VersusGame runs what comes after.

## `is_new` is false to go on with the match that was saved.
signal start_wanted(is_new: bool)

## Why everyone is back here, or "".
var news := ""
var screen: TeamScreen

var _game: Node
var _bout: Bout
## The last that the host said: {place, news, saved}. Empty while a match goes on.
var _now := {}


## `game` is fight_flow/main.gd.
func _init(game: Node, bout: Bout) -> void:
	_game = game
	_bout = bout
	screen = TeamScreen.new(game.online.casting.roster)


func _ready() -> void:
	add_child(screen)
	_game.online.versus.asked.connect(_on_asked)
	_game.online.versus.told.connect(_on_told)
	_game.online.meeting.invited.connect(screen.invite.offer)
	_game.door.switched.connect(func(_is_open: bool) -> void: show_now())
	screen.side_wanted.connect(func(who: int) -> void: _game.online.versus.ask(["side", who]))
	screen.place_wanted.connect(_on_place_wanted)
	screen.start_wanted.connect(start_wanted.emit)
	screen.leave_wanted.connect(func() -> void: _game.leave_game())


## The host tells everyone how things are.
func tell() -> void:
	_now = {} if _bout.is_playing else {place = _bout.place, news = news, saved = _saved_words()}
	_game.online.versus.tell({lobby = _now})
	show_now()


func close() -> void:
	_now = {}
	show_now()


## It waits until you chose who to be.
func show_now() -> void:
	var was := screen.visible
	screen.visible = not _now.is_empty() and not _game.door.is_open()
	if screen.visible:
		screen.show_lobby(_now, _game.online.casting.my_number())
	if screen.visible:
		# It comes back with the next run.
		_game._hud.visible = false
	if was != screen.visible:
		_game.camera.look.pause(screen.visible or _game.door.is_open())


func _on_place_wanted(step: int) -> void:
	# ANYWHERE comes before the first.
	_bout.place = posmod(_bout.place + 1 + step, Level.ORDER.size() + 1) - 1
	tell()


## On the host. Everyone may move themselves, and the host anyone.
func _on_asked(who: int, what: Array) -> void:
	if not _bout.is_on or _bout.is_playing or what.size() != 2 or what[0] != "side" or what[1] is not int:
		return
	if who in [what[1], Roster.HOST]:
		_game.online.casting.change_side(what[1])


func _on_told(said: Dictionary) -> void:
	if said.has("lobby"):
		_now = said.lobby
		show_now()


func _saved_words() -> String:
	var saved := MatchFile.read()
	return "Go on with the last match, blue %d : %d red" % [saved.score.blue, saved.score.red] if saved else ""
