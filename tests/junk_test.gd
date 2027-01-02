class_name JunkTest
extends PretendPlayer
## Crashes with a garden gnome on the front, one behind the seats and a caged chicken, and checks
## that the first shatters, the second pays and the chicken gets into everyone's way.
## godot --headless --fixed-fps 60 -- --junk

const FRONT := Vector3(0, 0.3, -1.85)
const CAGE := Vector3(0.5, 0.37, -0.6)

var _run: CrashRun


static func from_command_line(game: Node) -> JunkTest:
	return JunkTest.new(game) if "--junk" in OS.get_cmdline_user_args() else null


func follow(run: CrashRun) -> void:
	_run = run
	run.pilots.blue = AimingPilot.new(run.red, 0.0)


func _ready() -> void:
	# The gnome only shatters when the carts meet head-on, which they do 2 or 3 times out of 4. With this seed they do.
	seed(5)
	_game.duel.rng.seed = 5
	await _wait(5)
	# Drawing only happens for pictures, see _shoot().
	RenderingServer.render_loop_enabled = false
	_check_gnome()
	_check_only_one()
	# The very first rival has nothing in front that reaches the gnome.
	_game.duel.rival_plan = StarterCarts.plan("Brick")
	_game.build.finished.emit(_make_plan())
	var lost: Array[String] = []
	_run.blue.shattered.connect(func(index: int) -> void: lost.append(_run.blue.parts[index].type))
	var chickens: Array[Chicken] = []
	_run.coop.let_out.connect(func(_cart: Cart, _index: int, bird: Chicken) -> void: chickens.append(bird))
	_game.start_ride()
	while _run.phase == CrashRun.Phase.RIDE:
		await _wait(1)
	await _wait(12)
	await _shoot("chicken_out")
	_expect(lost.has("garden_gnome"), "a gnome in front shatters")
	_expect(not _run.scavenge.loot.all.any(func(loot: Loot) -> bool: return "gnome" in loot.title), "with nothing left")
	_expect(chickens.size() == 1, "the crash opens the cage once")
	_expect(_find(_run.blue, "chicken_cage").is_open, "and the cage is empty")
	await _check_havoc(chickens[0])
	_finish("JUNK")


func _make_plan() -> Array[PlannedPart]:
	var blueprint := Blueprint.new(StarterCarts.plan("Box"))
	for row: Array in [["garden_gnome", FRONT, 1], ["chicken_cage", CAGE, 0]]:
		_expect(blueprint.apply(["add", row[0], row[1], Vector3.ZERO, blueprint.plan[row[2]].id]), row[0] + " goes on")
	return blueprint.plan


func _check_gnome() -> void:
	var cart := Cart.new(_make_plan(), "blue", Color.WHITE, _game.run.context)
	var gnome := _find(cart, "garden_gnome")
	_expect(not gnome.wear(gnome.strength * 0.5), "a gnome survives a bump")
	var real := _run.blue
	_run.blue = cart
	var cash: int = _game.duel.shop.pile.cash
	_run.decided.emit(false)
	_expect(_game.duel.shop.pile.cash == cash, "missing each other pays nothing")
	_run.decided.emit(true)
	_expect(_game.duel.shop.pile.cash == cash + gnome.def.survival_bonus, "coming through a crash whole does")
	_expect("garden gnome made it" in ResultText.good_news(_run), "and you are told")
	_expect(gnome.wear(gnome.strength), "a knock is too much for it")
	gnome.detach()
	_run.decided.emit(true)
	_expect(_game.duel.shop.pile.cash == cash + gnome.def.survival_bonus, "then it pays nothing")
	_run.blue = real
	cart.free()


func _check_only_one() -> void:
	var plan := _make_plan()
	var extra := PlannedPart.copy(plan)[PlanTree.find_type(plan, "garden_gnome")]
	plan.append(extra)
	var shop := Shop.new()
	shop.pile = {"wood": 20, "metal": 20}
	shop.spares = {"garden_gnome": 1}
	# A cart from before the limit has two.
	var blueprint := Blueprint.new(plan, shop)
	_expect(blueprint.plan.size() == plan.size() - 1, "an old cart keeps one gnome")
	_expect(shop.spares.garden_gnome == 2, "and you get the other one back")
	var again := ["add", "garden_gnome", FRONT + Vector3.RIGHT * 0.5, Vector3.ZERO, blueprint.plan[1].id]
	_expect(not blueprint.apply(again), "a second gnome doesn't go on")
	_expect("Only 1 garden gnome" in PartLimit.problem(blueprint.plan, "garden_gnome"), "and you are told why")
	var gnome := blueprint.plan[PlanTree.find_type(blueprint.plan, "garden_gnome")]
	_expect(blueprint.apply(["remove", gnome.id]), "it comes off")
	_expect(blueprint.apply(again), "and then another one fits")


func _check_havoc(chicken: Chicken) -> void:
	while _run.phase != CrashRun.Phase.SCAVENGE:
		await _wait(1)
	await _wait(2)
	var rival: Scavenger = _run.scavenge.people.filter(func(person: Scavenger) -> bool:
		return not person.walker.is_mine())[0]
	var small := _run.scavenge.loot.all.filter(func(loot: Loot) -> bool:
		return loot.kind == Loot.Kind.SMALL and loot.is_free())
	rival.carrying.pick_up(small[0])
	var pecks := [0]
	_run.coop.pecked.connect(func(_at: Vector3) -> void:
		pecks[0] += 1
		if pecks[0] == 1:
			_expect(rival.carrying.loot.is_empty(), "a pecked rival drops everything"))
	for i in 60 * 25:
		await _wait(1)
		if pecks[0] == 1 and rival.brain.is_panicking() and rival.brain._panic_for < 2.0 and rival.brain._panic_for > 1.96:
			await _shoot("panic")
	print("%d pecks" % pecks[0])
	_expect(pecks[0] >= 2 and pecks[0] <= 8, "the chicken gets to them a few times")
	_expect(chicken.fury <= 0.0 and not rival.brain.is_panicking(), "and then it calms down")


func _find(cart: Cart, type: String) -> CartPart:
	return cart.parts[cart.parts.find_custom(func(p: CartPart) -> bool: return p.type == type)]
