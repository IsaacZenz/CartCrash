class_name OutfitTest
extends PretendPlayer
## Checks between two copies of the game that friends see each other's vanity items, and that a
## friend's prize reaches the team. tools/check.sh starts both.
## The host gets --outfits-host=24650, the friend gets --outfits-join=127.0.0.1:24650

const FRIEND_PLAYS := "dolores"
const PRIZE := {"bone": 4}

## Seconds to wait for something before giving up on it.
var _patience := 15.0
var _address := ""
var _is_friend := false


static func from_command_line(game: Node) -> OutfitTest:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--outfits-"):
			return OutfitTest.new(game)
	return null


func _init(game: Node) -> void:
	super(game)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--outfits-join="):
			_address = arg.get_slice("=", 1)
			_is_friend = true
		elif arg.begins_with("--outfits-host="):
			_game.online.connection.port = int(arg.get_slice("=", 1))


func _ready() -> void:
	# Both copies share one test file, so only what is in memory counts here.
	Wardrobe.mine.owned = {"top_hat": true, "monocle": true, "hero_cape": true}
	Wardrobe.mine.wearing = {Vanity.Slot.BACK: "hero_cape"} if _is_friend else {Vanity.Slot.HAT: "top_hat"}
	await _wait(30)
	if _is_friend:
		await _be_friend()
	else:
		await _be_host()
	_finish("OUTFITS")


func _be_host() -> void:
	_game.online.host()
	await _until(func() -> bool: return FRIEND_PLAYS in _game.duel.cast, "a friend joins")
	await _until(func() -> bool: return Outfits.of(FRIEND_PLAYS) == {Vanity.Slot.BACK: "hero_cape"},
		"the host sees the friend's cape")
	_game.open_build()
	await _until(func() -> bool: return _game.duel.shop.pile.get("bone", 0) == PRIZE.bone,
		"the friend's prize reaches the team")
	Wardrobe.mine.toggle("monocle")
	await _until(func() -> bool: return Outfits.of(FRIEND_PLAYS).is_empty(), "the friend takes the cape off")
	await _until(func() -> bool: return _game.online.connection.friends().is_empty(), "the friend leaves")
	_expect(Outfits.of(Outfits.me).has(Vanity.Slot.HAT), "and the host still wears a hat")


func _be_friend() -> void:
	# The host may still be starting up.
	await get_tree().create_timer(2.0).timeout
	_game.online.joined.connect(func() -> void: _game.door.pick(FRIEND_PLAYS))
	_game.online.join(_address)
	await _until(func() -> bool: return Outfits.me == FRIEND_PLAYS, "the friend gets in")
	var host: String = _game.online.casting.roster.person_of(Roster.HOST)
	await _until(func() -> bool: return Outfits.of(host) == {Vanity.Slot.HAT: "top_hat"}, "the friend sees the host's hat")
	await _until(func() -> bool: return _game.build.is_open(), "building starts")
	_game.build.workshop.prize_won.emit(PRIZE)
	await _until(func() -> bool: return _game.duel.shop.pile.get("bone", 0) == PRIZE.bone,
		"the prize shows for the friend too")
	await _until(func() -> bool: return Outfits.of(host).has(Vanity.Slot.FACE), "the host puts on a monocle")
	Wardrobe.mine.toggle("hero_cape")
	_expect(Outfits.of(FRIEND_PLAYS).is_empty(), "your own clothes change right away")
	await get_tree().create_timer(1.0).timeout
	_game.online.leave()


## Gives up on everything else once something doesn't happen in time.
func _until(is_so: Callable, what: String) -> void:
	if _failed:
		return
	var started := Time.get_ticks_msec()
	while not is_so.call() and Time.get_ticks_msec() - started < _patience * 1000.0:
		await get_tree().process_frame
	_expect(is_so.call(), what)
