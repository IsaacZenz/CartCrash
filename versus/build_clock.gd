class_name BuildClock
extends Node
## While both teams build in a versus match: how long they still have, and who is ready. Once both are, or
## when the time is up, building ends for everyone. The host decides, and shows friends the same.

## Seconds to build, for the first round and the others.
const FIRST := 300.0
const LATER := 180.0
## Friends hear the time again every so many seconds.
const AGAIN := 5.0

var left := 0.0
## Who pulled their team's lever, by team.
var ready_teams := {}

var _build: BuildTime
var _online: Online
var _sign := BuildClockSign.new()
## The person whose lever started the countdown for both teams, or "".
var _going := ""
var _since := 0.0


func _init(build: BuildTime, online: Online) -> void:
	_build = build
	_online = online


func _ready() -> void:
	add_child(_sign)
	_build.lever_pulled.connect(_on_lever_pulled)
	_online.versus.told.connect(_on_told)
	set_process(false)


func start(seconds: float) -> void:
	left = seconds
	ready_teams.clear()
	_going = ""
	set_process(true)
	share()


## Tells everyone how things are. Also for someone who just came in.
func share() -> void:
	var news := {left = left, ready = ready_teams, going = _going}
	_online.versus.tell({clock = news})
	_show()


func _on_told(news: Dictionary) -> void:
	if not news.has("clock"):
		return
	left = news.clock.left
	ready_teams = news.clock.ready
	_going = news.clock.going
	set_process(true)
	_show()


func _on_lever_pulled(person: String, is_go: bool) -> void:
	var roster := _online.casting.roster
	var team := roster.team_of(roster.owner_of(person))
	if team == "" or ready_teams.has(team) == is_go:
		return
	if is_go:
		ready_teams[team] = person
	else:
		ready_teams.erase(team)
	_going = person if ready_teams.size() == Teams.BOTH.size() else ""
	share()


func _show() -> void:
	if not _build.is_open():
		return
	var lever := _build.workshop.lever
	lever.wait(ready_teams.has(Teams.mine))
	if lever.is_counting() != (_going != ""):
		# The other team's driver may have been the one to change their mind.
		lever.count(_going != "", _going if _going else _who_waits())


func _who_waits() -> String:
	for team: String in Teams.BOTH:
		if not ready_teams.has(team):
			return _build.context.crew.casts[team][0]
	return ""


func _process(delta: float) -> void:
	_sign.visible = _build.is_open()
	if not _build.is_open():
		# On a friend's computer the workshop may open a little after the clock.
		if not _online.is_guest():
			set_process(false)
		return
	if not _going:
		left = maxf(left - delta, 0.0)
	_sign.show_time(left, ready_teams)
	if _online.is_guest():
		_show()
		return
	_since += delta
	if _since > AGAIN:
		_since = 0.0
		share()
	if left <= 0.0:
		_build.finish()
