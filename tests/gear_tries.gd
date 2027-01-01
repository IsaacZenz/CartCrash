class_name GearTries
extends RefCounted
## The part of GearTest that is on foot: puts one thing after another in your slot and uses it.

const SPOT := Vector2(0, 24)

var _test: GearTest
var _run: CrashRun


func _init(test: GearTest) -> void:
	_test = test
	_run = test._run


func all() -> void:
	await _test._wait(5)
	_me().walker.lose([] as Array[String])
	_foe().brain = null
	_foe().walker.input = FootInput.new()
	_foe().brawler.toughness = 1.0
	_test._expect(_me().walker.weapon == "bat", "you have your bat on foot")
	await _try_bat()
	await _try_shoes()
	await _try_pads()
	await _try_horn()
	await _try_magnet()
	await _try_vacuum()
	await _try_crossbow()


func _try_bat() -> void:
	await _face_off(1.4)
	await _test._shoot("bat")
	await _test._click(MOUSE_BUTTON_LEFT)
	await _test._wait(14)
	await _test._shoot("bat_swing")
	await _test._wait(30)
	_test._expect(_foe().walker.is_down, "one swing of the bat is a knockout")
	await _foe_up()


func _try_shoes() -> void:
	var speeds := []
	for gear: String in ["", "running_shoes"]:
		await _equip(gear)
		_me().walker.position = Hill.on_ground(8, 20)
		await _test._wait(10)
		_test._hold_key(KEY_W, true)
		await _test._wait(60)
		speeds.append(Vector2(_me().walker.velocity.x, _me().walker.velocity.z).length())
		await _test._shoot("run_" + gear)
		_test._hold_key(KEY_W, false)
	_test._expect(absf(speeds[1] / speeds[0] - 1.2) < 0.03, "running shoes are a fifth faster: %s" % [speeds])


func _try_pads() -> void:
	await _equip("hockey_pads")
	await _face_off(3.0)
	await _test._shoot("pads")
	_me().brawler.take_hit(1.5, Vector3.BACK, _foe())
	_test._expect(not _me().walker.is_down, "pads take the first knockout")
	await _test._wait(5)
	await _test._shoot("pads_broken")
	_me().brawler.take_hit(1.5, Vector3.BACK, _foe())
	_test._expect(_me().walker.is_down, "but not the second")
	await _test._wait(roundi(Scavenger.OUT_TIME * 60) + 60)


func _try_horn() -> void:
	await _equip("air_horn")
	await _face_off(3.0)
	_foe().brain = ScavengerBrain.new(_foe(), _run.scavenge, RivalKind.find("townsfolk"))
	_foe().carrying.pick_up(_scrap()[0])
	_foe().carrying.pick_up(_scrap()[0])
	await _test._shoot("horn")
	await _test._key(KEY_F)
	_test._expect(_foe().carrying.loot.is_empty() and _foe().brain.is_panicking(), "the horn makes a rival drop it all")
	_foe().carrying.pick_up(_scrap()[0])
	await _test._key(KEY_F)
	_test._expect(not _foe().carrying.loot.is_empty(), "only once")
	_foe().carrying.drop_all()
	_foe().brain = null
	_foe().walker.input = FootInput.new()


func _try_magnet() -> void:
	await _equip("magnet_glove")
	var things := _lay_out("metal", 4.0) + _lay_out("wood", 3.0)
	await _test._wait(6)
	await _test._shoot("magnet")
	await _test._wait(100)
	var held: Array = _me().carrying.loot
	_test._expect(held.size() == 2, "the magnet fills both hands: %d" % held.size())
	_test._expect(held.all(func(loot: Loot) -> bool: return loot.worth.has("metal")), "with metal")
	_test._expect(things.all(func(loot: Loot) -> bool: return loot.worth.has("metal") or loot.is_free()), "and no wood")
	await _test._click(MOUSE_BUTTON_RIGHT)
	await _test._wait(30)
	_test._expect(held.size() == 1, "you can still put something down")


func _try_vacuum() -> void:
	await _equip("vacuum")
	_lay_out("wood", 2.5)
	_lay_out("metal", 3.0)
	await _test._wait(110)
	_test._expect(_me().carrying.loot.size() == 4, "the vacuum cleaner holds four: %d" % _me().carrying.loot.size())
	_test._expect(_run.crowd.loads[0].size() == 4, "and the screen shows them")
	await _test._shoot("vacuum")
	_me().walker.rotation.y += PI
	var big := Loot.new(Loot.Kind.BIG, [], {}, "")
	_test._expect(_me().carrying.target() == null and big.kind == Loot.Kind.BIG, "both hands are busy")
	_me().walker.position = Hill.on_ground(ScrapBin.PLACES.blue.x + 1.8, ScrapBin.PLACES.blue.y)
	await _test._wait(6)
	_test._expect(_me().carrying.loot.is_empty(), "the bin takes all of it")


func _try_crossbow() -> void:
	await _equip("crossbow")
	_foe().brawler.toughness = 1.6
	await _face_off(9.0)
	await _test._shoot("crossbow")
	await _test._key(KEY_F)
	await _test._shoot("crossbow_shot")
	await _test._wait(40)
	var bolt := _run.crowd.bolts[0]
	_test._expect(_foe().walker.is_down, "a bolt is a knockout, helmet or not")
	await _test._wait(60)
	_test._expect(bolt.state == Bolt.State.LYING and bolt.visible, "then it lies there")
	await _test._shoot("crossbow_bolt")
	_test._expect("Fetch" in _me().gear.words(), "you have to fetch it")
	_me().walker.position = Hill.on_ground(bolt.position.x, bolt.position.z)
	await _test._wait(6)
	_test._expect(bolt.state == Bolt.State.LOADED and not bolt.visible, "walking over it picks it up")
	await _test._key(KEY_F)
	_test._expect(bolt.state == Bolt.State.LOADED, "winding up takes time: " + _me().gear.words())
	_me().gear._left = 0.05
	await _test._wait(10)
	await _test._key(KEY_F)
	_test._expect(bolt.state == Bolt.State.FLYING, "then you can shoot again")
	await _test._wait(200)
	_test._expect(bolt.state == Bolt.State.LYING, "a miss lands somewhere")


## Puts something else in your slot, as if this run had started with it.
func _equip(gear: String) -> void:
	_me().carrying.drop_all()
	_me().carrying.tank = 0
	var walker := _me().walker
	GearLook.undress(walker.body.model)
	walker.arm("")
	walker.fleetness = 1.0
	Crew.gear = {"blue": {"driver": gear}}
	_run.crowd.bolts[0] = GearEvents.equip(walker, _run.crowd)
	GearLook.dress(walker.body.model, "blue", "driver")
	_me().gear = GearUse.of(_me(), _run.scavenge)
	_run.crowd.time_left = 60.0
	await _test._wait(2)


## Two things of this material, a little in front of you.
func _lay_out(material: String, away: float) -> Array:
	var things := _scrap().filter(func(loot: Loot) -> bool: return loot.worth.has(material)).slice(0, 2)
	_test._expect(things.size() == 2, "there is %s to try it on" % material)
	for i in things.size():
		var at := _me().walker.global_position + _me().walker.facing().rotated(Vector3.UP, 0.3 * i - 0.15) * away
		things[i].bodies[0].global_position = Hill.on_ground(at.x, at.z) + Vector3.UP * 0.2
		things[i].bodies[0].linear_velocity = Vector3.ZERO
	return things


func _scrap() -> Array:
	return _run.scavenge.loot.all.filter(func(loot: Loot) -> bool:
		return loot.kind == Loot.Kind.SMALL and loot.is_free())


func _me() -> Scavenger:
	return _run.scavenge.people[0]


func _foe() -> Scavenger:
	return _run.scavenge.people[1]


func _foe_up() -> void:
	await _test._wait(roundi(Scavenger.OUT_TIME * 60) + 30)


## The rival stands this far in front of you.
func _face_off(gap: float) -> void:
	var way := Vector3.FORWARD.rotated(Vector3.UP, _test._game.camera.foot.yaw())
	_foe().walker.position = Hill.on_ground(SPOT.x, SPOT.y)
	_foe().walker.velocity = Vector3.ZERO
	var spot := Vector3(SPOT.x, 0, SPOT.y) - way * gap
	_me().walker.position = Hill.on_ground(spot.x, spot.z)
	_me().walker.velocity = Vector3.ZERO
	_foe().walker.lose([] as Array[String])
	await _test._wait(8)
