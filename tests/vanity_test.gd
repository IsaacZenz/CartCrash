class_name VanityTest
extends PretendBuilder
## Checks the fortune teller and the wardrobe: what you can win, that it is kept, and then the
## booth and the mirror in the workshop with a pretend keyboard.
## godot --headless --fixed-fps 60 -- --vanity

var _rng := RandomNumberGenerator.new()


static func from_command_line(game: Node) -> VanityTest:
	return VanityTest.new(game) if "--vanity" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	WardrobeFile.use_test_file("user://test_wardrobe_vanity.save")
	await _wait(5)
	_rng.seed = 4
	_check_items()
	_check_draws()
	_check_doubles()
	_check_file()
	_check_token()
	await _check_booth()
	await _check_mirror()
	await _check_leaving_early()
	_finish("VANITY")


func _check_items() -> void:
	_expect(Vanity.all().size() > 50, "there are many vanity items: %d" % Vanity.all().size())
	for item: String in Vanity.all():
		var model := Vanity.build(item)
		if not model or model.get_child_count() == 0:
			_expect(false, "%s has a model" % item)
		model.free()
	for person: String in Crew.PLAYABLE:
		_expect(Fit.EYES.has(person) and Fit.EYES_FROM_CHEST.has(person) and Fit.BACK.has(person), "hats fit " + person)
	var hat := Vanity.clean({3: "top_hat", 1: "nonsense", 2: 7})
	_expect(hat == {Vanity.Slot.HAT: "top_hat"}, "what isn't right is left out: %s" % hat)
	_expect(Vanity.clean("top_hat").is_empty(), "also when it isn't an outfit at all")


func _check_draws() -> void:
	var wardrobe := Wardrobe.new()
	_expect(wardrobe.play(_rng) == null, "no token, no prize")
	var items := 0
	var in_a_row := 0
	var worst := 0
	for i in 60:
		wardrobe.earn_token()
		var prize := wardrobe.play(_rng)
		in_a_row = 0 if prize.is_new() else in_a_row + 1
		worst = maxi(worst, in_a_row)
		items += int(prize.is_new())
		if prize.is_new() == (prize.amount.size() == 1) or (prize.amount and not Prize.is_possible(prize.amount)):
			_expect(false, "each prize is one thing: %s" % prize.words())
	_expect(wardrobe.tokens == 0 and wardrobe.owned.size() == items, "each token is one prize")
	_expect(items > 15 and items < 45, "some prizes are new items, and some aren't: %d of 60" % items)
	_expect(worst <= Prize.MOST_MISSES, "bad luck ends after %d in a row: %d" % [Prize.MOST_MISSES, worst])
	_expect(not Prize.is_possible({"cash": 5000}) and not Prize.is_possible({"gold": 1}), "nobody can send in riches")


func _check_doubles() -> void:
	var wardrobe := Wardrobe.new()
	for item: String in Vanity.all():
		wardrobe.owned[item] = true
	wardrobe.misses = 10
	var doubles := 0
	for i in 40:
		wardrobe.tokens = 1
		var prize := wardrobe.play(_rng)
		doubles += int(prize.is_double and prize.amount.cash > 0)
		if prize.is_new():
			_expect(false, "nothing is new when you have it all")
	_expect(doubles > 5, "an item you already have turns into cash: %d of 40" % doubles)


func _check_file() -> void:
	var wardrobe := Wardrobe.new()
	wardrobe.owned = {"top_hat": true, "monocle": true, "bowler": true}
	for item: String in ["top_hat", "monocle", "bowler", "halo"]:
		wardrobe.toggle(item)
	_expect(wardrobe.wearing == {Vanity.Slot.HAT: "bowler", Vanity.Slot.FACE: "monocle"},
		"one thing in each place, and only yours")
	wardrobe.earn_token()
	var again := WardrobeFile.read()
	_expect(again.pack() == wardrobe.pack(), "it all comes back from the file")
	again.unpack({tokens = -4, owned = ["top_hat", "from_the_future", 3], wearing = ["bowler"]})
	_expect(again.tokens == 0 and again.owned.keys() == ["top_hat"] and again.wearing.is_empty(),
		"a damaged file does no harm")


func _check_token() -> void:
	var mine := Wardrobe.mine
	mine.unpack({})
	var run: CrashRun = _game.run
	var guy := run.rival.parts.filter(func(part: CartPart) -> bool: return part.type == "little_guy")
	guy[0].attached = false
	_expect(run.is_won(), "the rival's Little Guy is out")
	run.decided.emit(true)
	_expect(mine.tokens == 1, "that is worth one token")
	_game.start_over()
	_expect(mine.tokens == 1, "starting over doesn't take it away")


func _check_booth() -> void:
	var mine := Wardrobe.mine
	_game.open_build()
	if _shots:
		# Only long enough to take the little pictures for the wardrobe.
		get_viewport().disable_3d = true
		await _wait(400)
		get_viewport().disable_3d = false
	RenderingServer.render_loop_enabled = false
	await _wait(10)
	var corner := _shop()._corner
	await _stand_at(corner._booth, Vector3(0, 0, -2.2))
	await _shoot("booth")
	mine.misses = Prize.MOST_MISSES
	await _key(KEY_E)
	_expect(corner._booth.is_busy() and mine.tokens == 0 and mine.owned.size() == 1, "E pays with a token")
	await _key(KEY_E)
	await _wait(60)
	await _shoot("vision")
	await _wait(150)
	_expect(corner._card._paper.visible and corner._card._fortune.text != "", "and he tells your fortune")
	await _shoot("prize")
	await _key(KEY_E)
	_expect(not corner._booth.is_busy(), "without a token he does nothing")
	corner._coming = Prize.new()
	corner._coming.amount = {"wood": 9}
	var edit := ["add", "wood_wheel", Vector3(0, 1, 0), Vector3.ZERO, _plan()[0].id]
	_shop().edit_wanted.emit(edit)
	var wood: int = _game.duel.shop.pile.wood
	corner._on_revealed()
	_expect(_game.duel.shop.pile.wood == wood + 9, "materials go to the team")
	_shop().edit_wanted.emit(["undo"])
	_expect(_game.duel.shop.pile.wood == wood + 9, "and undo leaves them there")


func _check_mirror() -> void:
	var mine := Wardrobe.mine
	var corner := _shop()._corner
	Outfits.me = _game.duel.cast[0]
	for item: String in ["top_hat", "viking_helmet", "wizard_hat", "star_shades", "long_beard", "flower_lei",
		"angel_wings", "burger", "halo"]:
		mine.owned[item] = true
	await _stand_at(corner._mirror, Vector3(0.3, 0, 1.8))
	await _shoot("mirror")
	_expect(corner._mirror._view.render_target_update_mode == SubViewport.UPDATE_DISABLED, "until then it only shines")
	await _key(KEY_E)
	_expect(corner.is_open() and not _shop()._builder.has_control, "E at the mirror opens your wardrobe")
	var helmet: Button = corner._panel._buttons.viking_helmet
	corner._panel.find_children("*", "ScrollContainer", true, false)[0].ensure_control_visible(helmet)
	await _wait(3)
	await _click_on(helmet)
	_expect(mine.wearing.get(Vanity.Slot.HAT) == "viking_helmet", "a click puts something on")
	corner._panel.show_page(Vanity.Slot.FACE)
	await _wait(3)
	await _click_on(corner._panel._buttons.star_shades)
	await _click_on(corner._panel._buttons.monocle)
	_expect(mine.wearing.get(Vanity.Slot.FACE) == "star_shades", "but not what you don't have")
	var clothes := get_tree().get_nodes_in_group(Clothes.group_of(Outfits.me))
	_game.online.outfits._share_mine()
	_expect(clothes.size() >= 2 and clothes.all(func(each: Clothes) -> bool:
		return each._worn.get(Vanity.Slot.HAT) == "viking_helmet"), "you wear it on the cart and in the mirror")
	corner._panel.show_page(Vanity.Slot.HAT)
	await _wait(60)
	await _shoot("wardrobe")
	corner._panel.show_page(Vanity.Slot.BACK)
	mine.toggle("angel_wings")
	await _wait(90)
	await _shoot("wardrobe_back")
	await _key(KEY_ESCAPE)
	_expect(not corner.is_open() and _shop()._builder.has_control, "Esc goes back to building")


## Building can end while the professor is thinking.
func _check_leaving_early() -> void:
	Wardrobe.mine.tokens = 1
	await _stand_at(_shop()._corner._booth, Vector3(0, 0, -1.8))
	await _key(KEY_E)
	_shop()._corner._coming.item = ""
	_shop()._corner._coming.amount = {"metal": 7}
	var metal: int = _game.duel.shop.pile.metal
	_game.build.finish()
	await _wait(3)
	_expect(_game.duel.shop.pile.metal == metal + 7, "the team still gets it when building is over")


## Stands somewhere near the booth or the mirror and looks at it.
func _stand_at(thing: Node3D, from: Vector3) -> void:
	var builder := _shop()._builder
	builder.position = _shop().to_local(thing.to_global(from))
	builder.velocity = Vector3.ZERO
	builder.reset_physics_interpolation()
	builder.face(_shop().to_local(thing.to_global(Vector3(0, 1.3, 0))))
	await _wait(12)
