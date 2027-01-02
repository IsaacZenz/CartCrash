class_name CeremonyTest
extends PretendPlayer
## Checks what happens when you beat the last boss: the trophies, the party, and going on after it.
## godot --headless --fixed-fps 60 -- --ceremony
## With a screen, --shots=/some/folder saves pictures of it, and --people=4 has more people in them.

const FINAL := 34

var _people := 1


static func from_command_line(game: Node) -> CeremonyTest:
	return CeremonyTest.new(game) if "--ceremony" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--people="):
			_people = int(arg.get_slice("=", 1))
	WardrobeFile.use_test_file("user://test_wardrobe_ceremony.save")
	await _wait(5)
	_game.duel.cast.assign(Crew.PLAYABLE.keys().slice(0, _people))
	Outfits.me = _game.duel.cast[0]
	RenderingServer.render_loop_enabled = false
	_check_booth()
	await _check_other_boss()
	await _check_winning()
	await _check_party()
	await _check_going_on()
	await _check_test_game()
	_finish("CEREMONY")


func _check_booth() -> void:
	_expect(Vanity.trophies().size() == 3, "there are three trophies")
	var slots := {}
	for item: String in Vanity.trophies():
		slots[Vanity.slot(item)] = true
	_expect(slots.size() == 3, "and you can wear them all at once")
	var wardrobe := Wardrobe.new()
	var rng := RandomNumberGenerator.new()
	for item: String in Vanity.prizes():
		wardrobe.owned[item] = true
	wardrobe.misses = 10
	_expect(wardrobe.missing().is_empty(), "the fortune teller has nothing left for someone without trophies")
	for i in 300:
		if Prize.draw(wardrobe, rng).is_new():
			_expect(false, "and never gives one away")


func _check_other_boss() -> void:
	_win_against(4)
	_expect(Wardrobe.mine.owned.is_empty(), "another boss gives no trophies")
	_game.next_run()
	_expect(not _game.ceremony.is_on(), "and no party")
	await _wait(2)


func _check_winning() -> void:
	Wardrobe.mine.owned["hero_cape"] = true
	Wardrobe.mine.toggle("hero_cape")
	_game.duel.go_to(FINAL)
	_game.begin_run()
	_expect(not Ceremony.is_earned(_game.run), "you have to win first")
	_win_against(FINAL)
	_expect(Wardrobe.mine.owned.size() == 4 and Wardrobe.mine.wearing.size() == 1, "the last boss gives three trophies")
	_expect("award ceremony" in ResultText.describe(_game.run, true, 1)[2], "the result says what comes next")
	_game.run.finish(true)
	await _key(KEY_R)
	_expect(_game.duel.rivals_beaten == FINAL and Ceremony.is_earned(_game.run), "R doesn't throw the win away")
	await _wait(60)
	await _key(KEY_SPACE)


func _check_party() -> void:
	_expect(_game.ceremony.is_on() and not _game.build.is_open(), "Space goes to the ceremony")
	_expect(_ground().level.place == Level.new(0).place, "on the hill where it all started")
	_expect(Wardrobe.mine.wearing.size() == 4, "you wear all three, and keep your cape on")
	_expect(not _game._hud.visible, "nothing else is on the screen")
	_expect(WardrobeFile.read().owned.size() == 4, "and they are in your wardrobe file")
	await _key(KEY_SPACE)
	_expect(_game.ceremony.is_on() and _game.run.phase == CrashRun.Phase.READY, "an early Space doesn't skip it")
	for person: String in _game.duel.cast:
		# Online, everyone does this on their own computer.
		Outfits.dress(person, Wardrobe.mine.wearing)
	for picture in 12 if _shots else 0:
		await _shoot("party_%02d" % picture)
		await _wait(110)
	_game.begin_run()
	_expect(_game.ceremony.is_on(), "it goes on when a friend comes or goes")
	await _wait(300)


func _check_going_on() -> void:
	await _key(KEY_SPACE)
	_expect(_game.build.is_open() and not _game.ceremony.is_on(), "then Space goes on to building")
	_expect(_game.duel.rivals_beaten == FINAL + 1, "with the next rival")
	_game.build.finish()
	_expect(not _game.ceremony.is_on() and _game._hud.visible, "and the next ride has no party")
	await _wait(2)


func _check_test_game() -> void:
	_game.duel.go_to(FINAL - 2)
	_game.begin_run()
	await _key(KEY_N)
	_expect(not _game.ceremony.is_on(), "skipping the last place wins nothing")
	_game.progress.begin(SaveSlot.new(SaveSlot.TEST), true)
	_expect(not Wardrobe.mine.owned.has("hero_cape"), "a test game has its own wardrobe")
	# It may still be full from the last time this ran.
	Wardrobe.mine.unpack({})
	_game.duel.go_to(FINAL - 2)
	_game.begin_run()
	await _key(KEY_N)
	_expect(_game.ceremony.is_on() and Wardrobe.mine.wearing.size() == 3, "but there it shows the ceremony")
	_game.go_home()
	_expect(not _game.ceremony.is_on(), "going home ends it")


## Knocks their Little Guy off without a crash.
func _win_against(number: int) -> void:
	_game.duel.go_to(number)
	_game.begin_run()
	for part: CartPart in _game.run.red.parts:
		if part.is_little_guy():
			part.attached = false
	_game.run.decided.emit(true)
