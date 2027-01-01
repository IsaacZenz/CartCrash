class_name LadderPairTest
extends OutfitTest
## Checks between two copies of the game that both see the ladder in the same place, and that only one
## person can hold it. tools/check.sh starts both.
## The host gets --ladder-host=24660, the friend gets --ladder-join=127.0.0.1:24660

const HOST_PUTS := Vector3(-4.0, 1.0, -4.5)
const FRIEND_PUTS := Vector3(-3.0, -1.0, -5.5)


static func from_command_line(game: Node) -> LadderPairTest:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--ladder-"):
			return LadderPairTest.new(game)
	return null


func _init(game: Node) -> void:
	super(game)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--ladder-join="):
			_address = arg.get_slice("=", 1)
			_is_friend = true
		elif arg.begins_with("--ladder-host="):
			_game.online.connection.port = int(arg.get_slice("=", 1))


func _ready() -> void:
	await _wait(30)
	if _is_friend:
		await _be_friend()
	else:
		await _be_host()
	_finish("LADDERS")


func _be_host() -> void:
	_game.online.host()
	_game.open_build()
	await _wait(10)
	# Before the friend is there, who has to hear about it later.
	_roll(HOST_PUTS, true)
	await _until(func() -> bool: return FRIEND_PLAYS in _game.duel.cast, "a friend joins")
	await get_tree().create_timer(2.0).timeout
	_expect(_pusher().is_holding(), "the host still holds it")
	_pusher()._let_go()
	await _until(func() -> bool: return _is_at(FRIEND_PUTS), "the host sees where the friend rolls it")
	_expect(_pusher()._is_taken, "and that the friend holds it")
	await _until(_is_someone_rolling, "with both hands on it")
	await _until(func() -> bool: return _game.online.connection.friends().is_empty(), "the friend leaves")
	await _wait(5)
	_expect(not _pusher()._is_taken, "which lets go of it")


func _be_friend() -> void:
	await get_tree().create_timer(2.0).timeout
	_game.online.joined.connect(func() -> void: _game.door.pick(FRIEND_PLAYS))
	_game.online.join(_address)
	await _until(func() -> bool: return _game.build.is_open(), "building starts")
	await _until(func() -> bool: return _is_at(HOST_PUTS), "a newcomer sees where the host put it")
	_expect(_pusher()._is_taken, "and that the host holds it")
	_ask()
	await get_tree().create_timer(0.5).timeout
	_expect(not _pusher().is_holding() and not _pusher()._wants, "two people can't hold it")
	await _until(func() -> bool: return not _pusher()._is_taken, "the host lets go")
	_ask()
	await _until(func() -> bool: return _pusher().is_holding(), "then the friend can take it")
	_roll(FRIEND_PUTS, false)
	await get_tree().create_timer(2.0).timeout
	_game.online.leave()


func _ask() -> void:
	_pusher()._wants = true
	_pusher().hold_wanted.emit(true, _pusher().ladder.place)


func _roll(to: Vector3, asks: bool) -> void:
	if asks:
		_ask()
	# As if you had taken hold of it over there.
	var pusher := _pusher()
	pusher._grip = pusher._stance(pusher._was_at, pusher._yaw).affine_inverse() * RollingLadder.standing(to)


func _pusher() -> LadderPusher:
	return _game.build.workshop.ladder


func _is_at(place: Vector3) -> bool:
	return _game.build.is_open() and _pusher().ladder.place.distance_to(place) < 0.02


## Whether a friend's figure reaches for the ladder.
func _is_someone_rolling() -> bool:
	var others: Array = _game.build.workshop.fellows._others.values()
	return others.any(func(fellow: FellowBuilder) -> bool: return fellow._body.pose.hold == WalkPose.Hold.BOTH_HANDS)
