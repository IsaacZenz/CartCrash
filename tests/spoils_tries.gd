class_name SpoilsTries
extends RefCounted
## The part of RivalTest about what rivals lose in a knockout: pitchforks, hoes and briefcases.

const SPOT := Vector2(0, 24)

var _test: RivalTest
var _run: CrashRun


func _init(test: RivalTest, run: CrashRun) -> void:
	_test = test
	_run = run


func all() -> void:
	await _burst_briefcase()
	await _take_pitchfork()
	await _fight_with_it()
	await _bring_scrap_along()
	await _lose_it()


func _burst_briefcase() -> void:
	await _knock_out("businessman", 0)
	var wads := _lying(Loot.Kind.SMALL)
	_test._expect(wads.size() == 3 and wads[0].worth == {"cash": 8}, "a briefcase bursts into 3 wads of cash")
	_test._expect(_foe().walker.weapon == "", "and is gone")
	await _test._wait(12)
	await _test._shoot("briefcase")
	await _get_up()
	_foe().brawler.take_hit(2.0, Vector3.FORWARD, _me())
	_test._expect(_lying(Loot.Kind.SMALL).size() == 3, "the next knockout gives nothing")


func _take_pitchfork() -> void:
	await _get_up()
	# The crash may have taken an arm, and this needs both.
	_me().walker.lose([] as Array[String])
	await _knock_out("farmer", 0)
	var forks := _lying(Loot.Kind.WEAPON)
	_test._expect(forks.size() == 1, "a farmer loses the pitchfork")
	await _test._wait(90)
	await _test._shoot("pitchfork_down")
	_foe().carrying.takes_weapons = false
	_foe().walker.position = forks[0].at()
	_test._expect(_foe().carrying.target() == null, "rivals leave it alone")
	_stand(forks[0].at())
	await _test._wait(4)
	_test._expect("pick up the pitchfork" in _run.crowd.hints[0], "the screen offers it: " + _run.crowd.hints[0])
	_me().walker.input.grabs += 1
	await _test._wait(20)
	_test._expect(_me().carrying.loot == forks, "you can pick it up")
	_test._expect("swing the pitchfork" in _run.crowd.hints[0], "and the screen says what it does: " + _run.crowd.hints[0])
	await _test._shoot("pitchfork_held")


func _fight_with_it() -> void:
	# Your own weapon stays on your back meanwhile.
	_me().walker.arm("sword")
	await _get_up()
	_foe().walker.position = _me().walker.position + _me().walker.facing() * 2.1
	_me().walker.input.uses += 1
	await _test._wait(22)
	await _test._shoot("pitchfork_swing")
	await _test._wait(30)
	var hurt := snappedf(1.0 - _foe().brawler.wits, 0.1)
	_test._expect(is_equal_approx(hurt, 0.7), "it hits as hard as a farmer's, from 2.1 m")
	_me().walker.arm("")


func _bring_scrap_along() -> void:
	var fork := _me().carrying.loot[0]
	var wad := LooseScrap.new(ScrapLooks.cash(), ScrapValue.CASH)
	_run.add_child(wad)
	_run.scavenge.loot.add_spoils(0, [wad] as Array[LooseScrap])
	_me().carrying.pick_up(_lying(Loot.Kind.SMALL)[0])
	await _test._wait(3)
	_test._expect("Take the wad of cash to your bin" in _run.crowd.hints[0], "the other hand is free for scrap")
	_stand(_run.crowd.bins.blue.global_position)
	await _test._wait(6)
	_test._expect(_me().carrying.loot == [fork], "the bin takes the cash and leaves you the pitchfork")
	await _get_up()


func _lose_it() -> void:
	_me().brawler.take_hit(2.0, Vector3.FORWARD, _foe())
	_test._expect(_me().walker.is_down and _lying(Loot.Kind.WEAPON).size() == 1, "a knockout makes you drop it")
	await _test._wait(roundi(Scavenger.OUT_TIME * 60) + 10)
	_me().walker.lose(["arm_l", "arm_r"] as Array[String])
	_stand(_lying(Loot.Kind.WEAPON)[0].at())
	await _test._wait(2)
	_test._expect(_me().carrying.target() == null, "and you can't take it with your teeth")


func _knock_out(kind: String, number: int) -> void:
	_run.scavenge.loot.all.clear()
	_foe().brain = null
	_foe().walker.input = FootInput.new()
	_foe().brawler.toughness = 1.0
	_foe().walker.arm(RivalKind.find(kind).weapon_of(number))
	_foe().walker.position = _run.context.ground.on_ground(SPOT.x, SPOT.y)
	_stand(_run.context.ground.on_ground(SPOT.x, SPOT.y - 2.5))
	await _test._wait(10)
	_foe().brawler.take_hit(2.0, Vector3.FORWARD * 3.0, _me())


func _get_up() -> void:
	while _foe().walker.is_down:
		await _test._wait(5)
	_foe().brawler.recover()


func _stand(at: Vector3) -> void:
	_me().walker.position = at
	_me().walker.velocity = Vector3.ZERO


func _lying(kind: Loot.Kind) -> Array:
	return _run.scavenge.loot.all.filter(func(loot: Loot) -> bool: return loot.kind == kind and loot.is_free())


func _me() -> Scavenger:
	return _run.scavenge.people[0]


func _foe() -> Scavenger:
	return _run.scavenge.people[1]
