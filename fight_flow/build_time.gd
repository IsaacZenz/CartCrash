class_name BuildTime
extends Node
## The part of the game between crashes, when the cart is built. Opens the workshop, and
## makes sure everyone who is building sees the same cart. In a versus match the host keeps a cart for each team,
## and nobody sees the other one.

## The workshop is on screen now, for the host or for a friend.
signal opened
## The host is done, and this is the cart.
signal finished(plan: Array[PlannedPart])
## Someone changed the cart. Only on the host.
signal changed(plan: Array[PlannedPart])
## In a versus match: someone pulled their team's lever, or wants to wait. Only on the host. See BuildClock.
signal lever_pulled(person: String, is_go: bool)

## Null while nobody is building.
var workshop: Workshop
## Of the run that waits behind the workshop.
var context: RunContext

var _online: Online
## A menu covers the game, so the mouse belongs to that.
var _is_held_back := false
## What each team owns, by team.
var _shops: Dictionary
## By team. Only the host has any, because the host makes the changes.
var _blueprints := {}
var _plans := {}


func _init(online: Online, shops: Dictionary) -> void:
	_online = online
	_shops = shops
	online.build_told.connect(_on_build_told)
	online.edit_asked.connect(_on_edit_asked)
	online.edit_refused.connect(_on_edit_refused)
	online.lever_asked.connect(_on_lever_asked)
	online.lever_told.connect(_on_lever_told)
	online.outfits.prize_told.connect(_on_prize_won)


func is_open() -> bool:
	return workshop != null


## `plans` has a cart for each team that builds.
func open(plans: Dictionary) -> void:
	close()
	for team: String in plans:
		_blueprints[team] = Blueprint.new(plans[team], _shops[team])
		_blueprints[team].wheel_given.connect(_online.casting.give_wheel.bind(team))
		_blueprints[team].changed.connect(_on_changed.bind(team))
	_open_workshop(true)
	workshop.edit_wanted.connect(func(edit: Array) -> void: _blueprints[Teams.mine].apply(edit))
	workshop.lever.wanted.connect(_on_my_lever)
	workshop.lever.ran_out.connect(finish)
	for team: String in plans:
		_on_changed(team)


## Closes the workshop without keeping anything.
func close() -> void:
	if workshop:
		workshop.queue_free()
	workshop = null
	_blueprints.clear()


func finish() -> void:
	var plan: Array[PlannedPart] = _blueprints[Teams.BLUE].plan
	plans_now()
	close()
	finished.emit(plan)


## The carts as they are now, by team. After building it still has the last ones.
func plans_now() -> Dictionary:
	for team: String in _blueprints:
		_plans[team] = _blueprints[team].plan
	return _plans


## Someone joined, left or plays someone else. Everyone goes on building where they were.
func change_crew(cast: Array[String]) -> void:
	if _blueprints:
		change_team(Teams.mine, cast)
	else:
		context.crew.cast = cast
		workshop.show_plan(workshop.plan)


## On the host, for either team.
func change_team(team: String, cast: Array[String]) -> void:
	var is_same := Crew.seats_of(cast) == Crew.seats_of(context.crew.casts[team])
	context.crew.casts[team] = cast
	if is_same:
		_on_changed(team)
	else:
		_blueprints[team].change_crew(Crew.seats_of(cast))


func let_go() -> void:
	if workshop:
		workshop.let_go()


## Keeps the workshop from using the mouse while a menu is open, and gives it back after.
func hold_back(is_held: bool) -> void:
	_is_held_back = is_held
	if is_held:
		let_go()
	elif workshop:
		workshop.take_back()


func _open_workshop(is_host: bool) -> void:
	workshop = Workshop.new(_shop(), _online.casting.my_person, context)
	add_child(workshop)
	_online.ladder.follow(workshop)
	_online.builders.follow(workshop)
	workshop.invite.watch(_online.connection)
	workshop.prize_won.connect(_on_prize_won if is_host else _online.outfits.tell_prize)
	if _is_held_back:
		workshop.let_go()
	opened.emit()


## Your own team's. A friend's computer only has one shop, whatever team they are on.
func _shop() -> Shop:
	return _shops[Teams.BLUE]


func _on_changed(team: String) -> void:
	var plan: Array[PlannedPart] = _blueprints[team].plan
	if team == Teams.mine:
		# First, because a test game fills up what was just paid.
		changed.emit(plan)
		workshop.show_plan(plan)
		workshop.show_shop()
	_online.share_build(plan, _shops[team], team)


## On a friend's computer: the host opened the workshop, or something changed in it.
func _on_build_told(plan: Array[PlannedPart], shop: Dictionary) -> void:
	_shop().unpack(shop)
	if not workshop:
		_open_workshop(false)
		workshop.edit_wanted.connect(_online.ask_edit)
		workshop.lever.wanted.connect(_online.ask_lever)
	if not workshop.shows(plan):
		workshop.show_plan(plan)
	workshop.show_shop()


func _on_edit_asked(friend: int, edit: Array) -> void:
	var team := _online.casting.roster.team_of(friend)
	if _blueprints.has(team) and not _blueprints[team].apply(edit):
		_online.refuse_edit(friend, TooLate.words(_shops[team], edit))


func _on_edit_refused(why: String) -> void:
	if workshop:
		workshop.tell(why)


## The fortune teller had cash or materials for the team. It may come just after building ended.
func _on_prize_won(amount: Dictionary) -> void:
	if _blueprints:
		_blueprints[Teams.BLUE].earn(amount)
		_on_changed(Teams.BLUE)
	else:
		_shop().earn(amount, "")


func _on_my_lever(is_go: bool) -> void:
	_on_lever_asked(_online.casting.my_person(), is_go)


## On the host. Two people may pull at the same time, and only the first one counts.
func _on_lever_asked(person: String, is_go: bool) -> void:
	if _blueprints.size() > 1:
		lever_pulled.emit(person, is_go)
	elif _blueprints and workshop.lever.is_counting() != is_go:
		workshop.lever.count(is_go, person)
		_online.share_lever(is_go, person)


func _on_lever_told(is_go: bool, person: String) -> void:
	if workshop:
		workshop.lever.count(is_go, person)
