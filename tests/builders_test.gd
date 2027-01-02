class_name BuildersTest
extends OutfitTest
## Checks between three copies of the game that people see each other in the workshop, and what each one
## holds. tools/check.sh starts all three.
## The host gets --builders-host=24670, a friend gets --builders-join=127.0.0.1:24670, and the one who
## comes in later also gets --late.

const LATE_PLAYS := "june"
const SPOT := Vector3(2.2, 0, -1.5)
const NEW_PART := "barrel"
const ON_CART := "low_board"

var _is_late := false


static func from_command_line(game: Node) -> BuildersTest:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--builders-"):
			return BuildersTest.new(game)
	return null


func _init(game: Node) -> void:
	super(game)
	_is_late = "--late" in OS.get_cmdline_user_args()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--builders-join="):
			_address = arg.get_slice("=", 1)
			_is_friend = true
		elif arg.begins_with("--builders-host="):
			_game.online.connection.port = int(arg.get_slice("=", 1))


func _ready() -> void:
	RichShop.fill(_game.duel.shop)
	await _wait(30)
	if _is_late:
		await _be_late()
	elif _is_friend:
		await _be_friend()
	else:
		await _be_host()
	_finish("BUILDERS")


func _be_host() -> void:
	_game.online.host()
	_game.open_build()
	await _until(func() -> bool: return _holds(FRIEND_PLAYS, NEW_PART), "the host sees what the friend holds")
	await _until(func() -> bool: return _is_at(FRIEND_PLAYS, SPOT), "and where they stand")
	_expect(_is_on_cart(ON_CART), "the cart is whole")
	await _until(func() -> bool: return _holds(FRIEND_PLAYS, ON_CART), "the friend takes something off the cart")
	await _until(func() -> bool: return not _is_on_cart(ON_CART), "so it isn't on the host's cart")
	var place := _taken_place(FRIEND_PLAYS)
	_expect(_shop().fellows.free_to_take([place] as Array[int]).is_empty(), "and the host can't take it too")
	await _until(func() -> bool: return _holds(LATE_PLAYS, ""), "someone else comes in later")
	await _until(func() -> bool: return _fellow(FRIEND_PLAYS) == null, "the friend leaves")
	await _until(_is_on_cart.bind(ON_CART), "what they held is back on the cart")
	await _until(func() -> bool: return _game.online.connection.friends().is_empty(), "the other one leaves")


func _be_friend() -> void:
	await get_tree().create_timer(2.0).timeout
	await _get_in(FRIEND_PLAYS)
	await _until(func() -> bool: return _fellow(_host()) != null, "the friend sees the host")
	_shop()._builder.position = SPOT
	_shop()._hands.take_new(NEW_PART)
	await get_tree().create_timer(2.5).timeout
	_take_off(ON_CART)
	await _until(func() -> bool: return _holds(LATE_PLAYS, ""), "friends see each other")
	await get_tree().create_timer(3.0).timeout
	_game.online.leave()


func _be_late() -> void:
	await get_tree().create_timer(7.0).timeout
	await _get_in(LATE_PLAYS)
	await _until(func() -> bool: return _holds(FRIEND_PLAYS, ON_CART), "a newcomer sees what others already hold")
	await _until(func() -> bool: return not _is_on_cart(ON_CART), "off the cart here too")
	await _until(func() -> bool: return _fellow(_host()) != null, "and the host is there")
	await _until(func() -> bool: return _fellow(FRIEND_PLAYS) == null, "the newcomer sees someone leave")
	await _until(_is_on_cart.bind(ON_CART), "and their part come back")
	_game.online.leave()


func _get_in(person: String) -> void:
	_game.online.joined.connect(func() -> void: _game.door.pick(person))
	_game.online.join(_address)
	await _until(func() -> bool: return _game.build.is_open() and person in _cast(), person + " gets in")


func _take_off(type: String) -> void:
	var hands := _shop()._hands
	hands.put_back()
	var group := PlanTree.hanging_from(_shop().plan, PlanTree.find_type(_shop().plan, type))
	hands.held.take_from(_shop().plan, group, true)
	hands.ghost.show_parts(hands.held.parts, _game.run.context.crew)
	hands._hide_held()


func _shop() -> Workshop:
	return _game.build.workshop


func _host() -> String:
	return _game.online.casting.roster.person_of(Roster.HOST)


## Null when this person isn't there.
func _fellow(person: String) -> FellowBuilder:
	if not _game.build.is_open():
		return null
	for fellow: FellowBuilder in _shop().fellows._others.values():
		if fellow.looks[0] == person:
			return fellow
	return null


## `type` is "" for empty hands.
func _holds(person: String, type: String) -> bool:
	var fellow := _fellow(person)
	if not fellow or fellow.held.is_empty():
		return fellow != null and not type
	return fellow.held[0].type == type


func _is_at(person: String, place: Vector3) -> bool:
	var at := _fellow(person)._body.position
	return Vector2(at.x - place.x, at.z - place.z).length() < 0.1


func _taken_place(person: String) -> int:
	return PlanTree.find_id(_shop().plan, _fellow(person).held[0].id)


## Whether every part of this kind is still on it.
func _is_on_cart(type: String) -> bool:
	return _shop().cart.parts.all(func(part: CartPart) -> bool: return part.attached or part.type != type)
