class_name PurseTest
extends PretendPlayer
## Checks what a crash gives and takes: how electrical the loose scrap is, and the cash that falls
## out when your Little Guy is knocked off.
## godot --headless --fixed-fps 60 -- --purse

const CASH := 203
const PIECES := 3000

var _run: CrashRun


static func from_command_line(game: Node) -> PurseTest:
	return PurseTest.new(game) if "--purse" in OS.get_cmdline_user_args() else null


func follow(run: CrashRun) -> void:
	_run = run
	run.player_pilot = AimingPilot.new(run.rival, 0.0)


func _ready() -> void:
	seed(3)
	_game.duel.rng.seed = 3
	await _wait(5)
	# Drawing only happens for pictures, see _shoot().
	RenderingServer.render_loop_enabled = false
	_check_scrap()
	_check_rival_parts()
	_game.duel.shop.pile.cash = CASH
	_game.start_over()
	_check_losing_him_early()
	await _check_crash()
	_finish("PURSE")


func _check_scrap() -> void:
	var last := 0.0
	for beaten: int in [0, 5, 10]:
		var share := RivalCarts.electrical_share(beaten)
		var found := {}
		for number in PIECES:
			var look := ScrapLooks.pick(hash(number), share)
			found[look.material] = found.get(look.material, 0) + 1
			look.model.free()
		var part: float = found.electrical / float(PIECES)
		print("after %d rivals: %s" % [beaten, found])
		_expect(part > last, "more electrical scrap after %d rivals" % beaten)
		_expect(absf(found.wood - found.metal) < PIECES * 0.06, "and as much wood as metal")
		last = part
	_expect(RivalCarts.electrical_share(50) == RivalCarts.MOST_ELECTRICAL, "it stops growing")


func _check_rival_parts() -> void:
	var electric := {0: 0, RivalCarts.ELECTRIC_PARTS_FROM: 0}
	for beaten: int in electric:
		for i in 40:
			for part: PlannedPart in RivalCarts.make(_game.duel.rng, 2, beaten).plan:
				electric[beaten] += int(part.def().cost.has("electrical"))
	_expect(electric[0] == 0, "the first rivals carry nothing electric")
	_expect(electric[RivalCarts.ELECTRIC_PARTS_FROM] > 10, "later ones do")


func _check_losing_him_early() -> void:
	_run.purse._on_rider_lost(_run.player, true, null)
	_expect(_run.purse.lost == 0 and _cash() == CASH, "nothing falls out before the crash")
	_expect(Purse.at_stake(3) == 0, "and there is no such thing as a quarter of $3")


func _check_crash() -> void:
	var spills: Array = []
	_run.purse.spilled.connect(func(_at: Vector3, amount: int, wads: Array[LooseScrap]) -> void:
		spills.append([amount, wads]))
	_game.start_ride()
	while _run.phase == CrashRun.Phase.RIDE:
		await _wait(1)
	var guy := _run.player.parts.find_custom(func(p: CartPart) -> bool: return p.is_little_guy())
	_run.player.breakage.break_off(guy, _run.player.linear_velocity, 4.0)
	await _wait(12)
	await _shoot("cash_out")
	_expect(spills.size() == 1, "knocking him off spills cash once")
	var wads: Array[LooseScrap] = spills[0][1]
	var sum: int = wads.reduce(func(total: int, wad: LooseScrap) -> int: return total + wad.worth.cash, 0)
	_expect(spills[0][0] == floori(CASH / 4.0) and sum == spills[0][0], "a quarter: $%d in %d wads" % [sum, wads.size()])
	_expect(_cash() == CASH - sum, "and it is off the pile")
	while _run.phase != CrashRun.Phase.SCAVENGE:
		await _wait(1)
	await _wait(10)
	await _shoot("scavenge")
	_expect("$%d" % sum in ResultText.bad_news(_run), "and you are told")
	_check_grabbing(wads)


func _check_grabbing(wads: Array[LooseScrap]) -> void:
	var loot := _run.scavenge.loot.all.filter(func(thing: Loot) -> bool:
		return thing.bodies[0] is LooseScrap and thing.bodies[0] in wads)
	_expect(loot.size() == wads.size(), "all of it can be picked up")
	var before := _cash()
	_run.crowd.bank("red", loot[0].bodies, loot[0].worth, "")
	_expect(_cash() == before, "what the rivals grab is gone")
	_run.crowd.bank("blue", loot[1].bodies, loot[1].worth, "")
	_expect(_cash() == before + loot[1].worth.cash, "what you bring back is yours again")


func _cash() -> int:
	return _game.duel.shop.pile.cash
