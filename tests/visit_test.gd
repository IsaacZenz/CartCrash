class_name VisitTest
extends OutfitTest
## Checks between two copies of the game that a friend can join a test game, and that nothing they win
## there is real. tools/check.sh starts both.
## The host gets --visit-host=24680, the friend gets --visit-join=127.0.0.1:24680

const REAL_TOKENS := 2


static func from_command_line(game: Node) -> VisitTest:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--visit-"):
			return VisitTest.new(game)
	return null


func _init(game: Node) -> void:
	super(game)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--visit-join="):
			_address = arg.get_slice("=", 1)
			_is_friend = true
		elif arg.begins_with("--visit-host="):
			_game.online.connection.port = int(arg.get_slice("=", 1))


func _ready() -> void:
	# Each copy needs a file of its own.
	WardrobeFile.use_test_file("user://test_wardrobe_visit_%s.save" % ("friend" if _is_friend else "host"))
	Wardrobe.mine.unpack({tokens = REAL_TOKENS, owned = ["bowler"]})
	WardrobeFile.save(Wardrobe.mine)
	await _wait(30)
	if _is_friend:
		await _be_friend()
	else:
		await _be_host()
	_finish("VISIT")


func _be_host() -> void:
	_game.door.menu.game_chosen.emit(SaveSlot.new(SaveSlot.TEST), true)
	_game.door.panel.host_pressed.emit()
	_game.open_build()
	await _until(func() -> bool: return FRIEND_PLAYS in _game.duel.cast, "a friend joins the test game")
	await _until(func() -> bool: return _game.online.connection.friends().is_empty(), "the friend leaves")


func _be_friend() -> void:
	# The host may still be starting up.
	await get_tree().create_timer(2.0).timeout
	_game.online.joined.connect(func() -> void: _game.door.pick(FRIEND_PLAYS))
	_game.online.join(_address)
	await _until(func() -> bool: return Outfits.me == FRIEND_PLAYS, "the friend gets in")
	_expect(Wardrobe.mine.tokens == TestGame.PLENTY, "with plenty of tokens")
	_expect(not Wardrobe.mine.owned.has("bowler"), "and another wardrobe")
	await _until(func() -> bool: return _game.build.is_open(), "building starts")
	_expect(_game.duel.shop.pile.get("cash", 0) == TestGame.PLENTY, "the team has plenty of cash")
	Wardrobe.mine.play(RandomNumberGenerator.new())
	Wardrobe.mine.earn_token()
	await get_tree().create_timer(1.0).timeout
	_game.online.leave()
	_expect(Wardrobe.mine.tokens == REAL_TOKENS, "the friend's own tokens are back afterwards")
	_expect(Wardrobe.mine.owned.keys() == ["bowler"], "and their own things")
