class_name BuildTime
extends Node
## The part of the game between crashes, when the cart is built. Opens the workshop, and
## makes sure everyone who is building sees the same cart.

## The workshop is on screen now, for the host or for a friend.
signal opened
## The host is done, and this is the cart.
signal finished(plan: Array[PlannedPart])
## Someone changed the cart. Only on the host.
signal changed(plan: Array[PlannedPart])

## Null while nobody is building.
var workshop: Workshop

var _online: Online
## A menu covers the game, so the mouse belongs to that.
var _is_held_back := false
var _shop: Shop
var _counter := Counter.new()
## Only the host has one, because the host makes the changes.
var _blueprint: Blueprint


func _init(online: Online, shop: Shop) -> void:
	_online = online
	_shop = shop
	online.build_told.connect(_on_build_told)
	online.edit_asked.connect(_on_edit_asked)
	online.counter_asked.connect(_on_counter_asked)
	online.lever_asked.connect(_on_lever_asked)
	online.lever_told.connect(_on_lever_told)
	online.outfits.prize_told.connect(_on_prize_won)


func is_open() -> bool:
	return workshop != null


func open(plan: Array[PlannedPart]) -> void:
	close()
	_counter = Counter.new()
	_blueprint = Blueprint.new(plan, _shop)
	_blueprint.wheel_given.connect(_online.casting.give_wheel)
	_blueprint.changed.connect(_on_changed)
	_open_workshop(true)
	workshop.edit_wanted.connect(func(edit: Array) -> void: _blueprint.apply(edit))
	workshop.lever.wanted.connect(_on_my_lever)
	workshop.lever.ran_out.connect(finish)
	workshop.counter_wanted.connect(func(wants_in: bool) -> void: _on_counter_asked(Counter.HOST, wants_in))
	_on_changed()


## Closes the workshop without keeping anything.
func close() -> void:
	if workshop:
		workshop.queue_free()
	workshop = null
	_blueprint = null


func finish() -> void:
	var plan := _blueprint.plan
	close()
	finished.emit(plan)


## Someone joined, left or plays someone else. Everyone goes on building where they were.
func change_crew(cast: Array[String]) -> void:
	var is_same := Crew.seats_of(cast) == Crew.seats_of(Crew.cast)
	Crew.cast = cast
	if not _blueprint:
		workshop.show_plan(workshop.plan)
		return
	_counter.keep_only(_online.connection.friends())
	if is_same:
		_on_changed()
	else:
		_blueprint.change_crew(Crew.seats_of(cast))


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
	workshop = Workshop.new(_shop, _online.casting.my_person)
	add_child(workshop)
	_online.ladder.follow(workshop)
	_online.builders.follow(workshop)
	workshop.invite.watch(_online.connection)
	workshop.prize_won.connect(_on_prize_won if is_host else _online.outfits.tell_prize)
	if _is_held_back:
		workshop.let_go()
	opened.emit()


func _on_changed() -> void:
	# First, because a test game fills up what was just paid.
	changed.emit(_blueprint.plan)
	workshop.show_plan(_blueprint.plan)
	workshop.serve(_counter.customer, Counter.HOST)
	_online.share_build(_blueprint.plan, _shop, _counter.customer)


## On a friend's computer: the host opened the workshop, or something changed in it.
func _on_build_told(plan: Array[PlannedPart], shop: Dictionary, customer: int) -> void:
	_shop.unpack(shop)
	if not workshop:
		_open_workshop(false)
		workshop.edit_wanted.connect(_online.ask_edit)
		workshop.counter_wanted.connect(_online.ask_counter)
		workshop.lever.wanted.connect(_online.ask_lever)
	if not workshop.shows(plan):
		workshop.show_plan(plan)
	workshop.serve(customer, multiplayer.get_unique_id())


func _on_edit_asked(edit: Array) -> void:
	if _blueprint:
		_blueprint.apply(edit)


## The fortune teller had cash or materials for the team. It may come just after building ended.
func _on_prize_won(amount: Dictionary) -> void:
	if _blueprint:
		_blueprint.earn(amount)
		_on_changed()
	else:
		_shop.earn(amount, "")


func _on_counter_asked(who: int, wants_in: bool) -> void:
	if _blueprint and _counter.ask(who, wants_in):
		workshop.serve(_counter.customer, Counter.HOST)
		_online.share_build(_blueprint.plan, _shop, _counter.customer)


func _on_my_lever(is_go: bool) -> void:
	_on_lever_asked(_online.casting.my_person(), is_go)


## On the host. Two people may pull at the same time, and only the first one counts.
func _on_lever_asked(person: String, is_go: bool) -> void:
	if _blueprint and workshop.lever.is_counting() != is_go:
		workshop.lever.count(is_go, person)
		_online.share_lever(is_go, person)


func _on_lever_told(is_go: bool, person: String) -> void:
	if workshop:
		workshop.lever.count(is_go, person)
