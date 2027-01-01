class_name CeremonyPairTest
extends OutfitTest
## Checks between two copies of the game that everyone gets the trophies for beating the last boss, and
## that both see the same party. tools/check.sh starts both.
## The host gets --party-host=24700, the friend gets --party-join=127.0.0.1:24700


static func from_command_line(game: Node) -> CeremonyPairTest:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--party-"):
			return CeremonyPairTest.new(game)
	return null


func _init(game: Node) -> void:
	super(game)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--party-join="):
			_address = arg.get_slice("=", 1)
			_is_friend = true
		elif arg.begins_with("--party-host="):
			_game.online.connection.port = int(arg.get_slice("=", 1))


func _ready() -> void:
	# Each copy needs a file of its own.
	WardrobeFile.use_test_file("user://test_wardrobe_party_%s.save" % ("friend" if _is_friend else "host"))
	await _wait(30)
	if _is_friend:
		await _be_friend()
	else:
		await _be_host()
	_finish("PARTY")


func _be_host() -> void:
	_game.online.host()
	await _until(func() -> bool: return FRIEND_PLAYS in _game.duel.cast, "a friend joins")
	_game.duel.go_to(CeremonyTest.FINAL)
	_game.begin_run()
	await get_tree().create_timer(1.0).timeout
	_game.start_ride()
	_knock_off_their_little_guy()
	_game.run.start_scavenge()
	await get_tree().create_timer(1.0).timeout
	_game.run.finish(true)
	await get_tree().create_timer(HostKeys.BREATHER + 0.5).timeout
	await _key(KEY_SPACE)
	_expect(_game.ceremony.is_on(), "the party starts for the host")
	await _until(func() -> bool: return Outfits.of(FRIEND_PLAYS).size() == 3, "the friend is dressed as a champion")
	await _until(_game.ceremony.can_end, "the party lasts a while")
	await _key(KEY_SPACE)
	_expect(_game.build.is_open(), "then the host goes on to building")
	await _until(func() -> bool: return _game.online.connection.friends().is_empty(), "the friend leaves")


func _be_friend() -> void:
	# The host may still be starting up.
	await get_tree().create_timer(2.0).timeout
	_game.online.joined.connect(func() -> void: _game.door.pick(FRIEND_PLAYS))
	_game.online.join(_address)
	await _until(func() -> bool: return Wardrobe.mine.owned.size() == 3, "the friend wins the trophies too")
	_expect(WardrobeFile.read().owned.size() == 3, "on their own computer")
	await _until(_game.ceremony.is_on, "the party starts for the friend")
	var host: String = _game.online.casting.roster.person_of(Roster.HOST)
	await _until(func() -> bool: return Outfits.of(host).size() == 3, "the host is dressed as a champion")
	_expect(_game.ceremony._stage.winners.size() == 3, "both are on the podium with the Little Guy")
	await _key(KEY_SPACE)
	_expect(_game.ceremony.is_on(), "only the host can end it")
	await _until(_game.build.is_open, "the host goes on to building")
	_expect(not _game.ceremony.is_on(), "and that ends the party")
	_game.online.leave()


func _knock_off_their_little_guy() -> void:
	var rival: Cart = _game.run.rival
	for part in rival.parts:
		if part.is_little_guy():
			part.detach()
			rival.riders.release(part, rival.global_transform.translated_local(part.at), Vector3.ZERO)
