class_name TeamScreen
extends CanvasLayer
## The lobby of a versus match: who is on which team, where it happens, and the button to start. Everyone
## sees it, and everyone can change their own side. The host can move the others too, and starts.

## A player's number in the roster wants to be on the other team.
signal side_wanted(who: int)
## The host picks another place, one further or one back.
signal place_wanted(step: int)
## `is_new` is false to go on with the match that was saved.
signal start_wanted(is_new: bool)
signal leave_wanted

const WIDTH := 330
const COLORS := {Teams.BLUE: Color("2f62a8"), Teams.RED: Color("a8362f")}
const TITLES := {Teams.BLUE: "Blue team", Teams.RED: "Red team"}

var invite := InviteButton.new()

var _roster: Roster
var _people := {}
var _place := Words.title(24)
var _back := Words.button("<", func() -> void: place_wanted.emit(-1), 24)
var _on := Words.button(">", func() -> void: place_wanted.emit(1), 24)
var _news := Words.on_paper(18)
var _go_on := Words.button("", func() -> void: start_wanted.emit(false), 24)
var _start := Words.button("Start the match", func() -> void: start_wanted.emit(true), 28)


func _init(roster: Roster) -> void:
	_roster = roster
	layer = 2
	visible = false
	var root := Words.layer()
	root.theme = ShopLook.theme()
	add_child(root)
	var page := SignBoard.new(false, 24).solid()
	page.mouse_filter = Control.MOUSE_FILTER_STOP
	Spots.put(root, page, Control.PRESET_CENTER)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 14)
	page.add_child(rows)
	var teams := HBoxContainer.new()
	teams.add_theme_constant_override("separation", 18)
	for team: String in Teams.BOTH:
		teams.add_child(_make_side(team))
	var place := HBoxContainer.new()
	place.alignment = BoxContainer.ALIGNMENT_CENTER
	_place.custom_minimum_size.x = 430
	for thing: Control in [_back, _place, _on]:
		place.add_child(thing)
	var leave := Words.button("Leave", func() -> void: leave_wanted.emit(), 18)
	for row: Control in [Words.title(34, "Pick your teams"), teams, place, _news, invite, _go_on, _start, leave]:
		rows.add_child(row)


func _make_side(team: String) -> Control:
	var side := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = COLORS[team]
	style.set_corner_radius_all(6)
	style.set_content_margin_all(14)
	side.add_theme_stylebox_override("panel", style)
	side.custom_minimum_size = Vector2(WIDTH, 250)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	side.add_child(rows)
	rows.add_child(Words.title(26, TITLES[team], SignLook.PAPER))
	_people[team] = VBoxContainer.new()
	rows.add_child(_people[team])
	return side


## `lobby` has {place, saved, news}, see VersusGame. `me` is your own number in the roster.
func show_lobby(lobby: Dictionary, me: int) -> void:
	var is_host := me == Roster.HOST
	for team: String in Teams.BOTH:
		for row in _people[team].get_children():
			row.queue_free()
		for id: int in _roster.on_team(team):
			_people[team].add_child(_make_row(id, me))
		if _roster.on_team(team).is_empty():
			_people[team].add_child(Words.make(20, "Nobody yet"))
	_place.text = "Another place each round" if lobby.place == Bout.ANYWHERE else place_title(lobby.place)
	_back.visible = is_host
	_on.visible = is_host
	var is_full := Teams.BOTH.all(func(team: String) -> bool: return not _roster.on_team(team).is_empty())
	_news.text = lobby.news
	if not lobby.news:
		_news.text = _what_now(is_host, is_full)
	_go_on.visible = is_host and lobby.saved != ""
	_go_on.text = lobby.saved
	_start.visible = is_host
	_start.text = "Start a new match" if lobby.saved else "Start the match"
	_start.disabled = not is_full
	_go_on.disabled = not is_full


static func place_title(number: int) -> String:
	return Level.new(number * Level.RIVALS_EACH).place.title


func _what_now(is_host: bool, is_full: bool) -> String:
	if not is_full:
		return "Every team needs at least one player."
	return "Any sizes go. A smaller team gets more for its scrap." if is_host else "The host starts the match."


## The host's own name has no button, because the host is always on blue.
func _make_row(id: int, me: int) -> Control:
	var words := _roster.person_of(id).capitalize()
	if id == me:
		words += " (you)"
	elif not _roster.has_chosen(id):
		words = "Someone is choosing..."
	var row := HBoxContainer.new()
	var name_label := Words.make(22, words)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.add_child(name_label)
	if id != Roster.HOST and (id == me or me == Roster.HOST):
		row.add_child(Words.button("Switch", func() -> void: side_wanted.emit(id), 17))
	return row


## The run behind it doesn't get any keys but these.
func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.physical_keycode not in [KEY_O, KEY_F11, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
