class_name WeaponTest
extends PretendPlayer
## Crashes once, then checks weapons, thrown purses and lasers between the two drivers.
## godot --headless --fixed-fps 60 -- --weapons

const SPOT := Vector2(0, 24)

var _run: CrashRun


static func from_command_line(game: Node) -> WeaponTest:
	return WeaponTest.new(game) if "--weapons" in OS.get_cmdline_user_args() else null


func follow(run: CrashRun) -> void:
	_run = run
	run.pilots.blue = AimingPilot.new(run.red, 0.0)


func _ready() -> void:
	seed(6)
	_game.duel.rng.seed = 6
	await _wait(5)
	RenderingServer.render_loop_enabled = false
	_game.start_ride()
	while _run.phase != CrashRun.Phase.SCAVENGE:
		await _wait(1)
	await _wait(5)
	for person in _run.scavenge.people:
		person.brain = null
		person.walker.input = FootInput.new()
	await _check_sword()
	await _check_scrap_in_hands()
	await _check_shots()
	_finish("WEAPONS")


func _check_sword() -> void:
	var sword := Weapon.find("sword")
	var cuts := 0
	for i in 2000:
		cuts += int(not sword.roll_limbs(_run.luck).is_empty())
	_expect(absf(cuts / 2000.0 - sword.limb_chance) < 0.05, "a sword takes a limb now and then: %d of 2000" % cuts)
	_me().walker.arm("sword")
	await _face_off(1.5)
	_me().walker.input.uses += 1
	await _wait(12)
	await _shoot("sword")
	await _wait(40)
	_expect(is_equal_approx(_foe().brawler.wits, 0.25) or _foe().brawler.wits < 0.4, "one blow hurts badly")
	_expect(not _foe().walker.is_down, "but isn't a knockout")
	var all: Array[String] = ["leg_l"]
	_foe().brawler.take_hit(1.0, Vector3.FORWARD, _me(), all)
	_expect("leg_l" in _run.crowd.fallen[_foe().number].missing, "the limb comes off in the knockout")
	await _wait(roundi(Scavenger.OUT_TIME * 60) + 10)
	_expect("leg_l" in _foe().walker.missing, "and stays off")
	_foe().walker.lose([] as Array[String])


func _check_scrap_in_hands() -> void:
	var small := _run.scavenge.loot.all.filter(func(loot: Loot) -> bool:
		return loot.kind == Loot.Kind.SMALL and loot.is_free())
	_me().carrying.pick_up(small[0])
	_me().carrying.pick_up(small[1])
	await _wait(5)
	await _shoot("sword_on_back")
	await _face_off(1.5)
	_me().walker.input.uses += 1
	await _wait(30)
	_expect(_foe().brawler.wits < 0.4, "a sword works with both hands full")
	_me().carrying.drop_all()


func _check_shots() -> void:
	for kind: String in ["purse", "laser"]:
		await _face_off(5.0)
		_run.scavenge.shots.fire(_me(), kind, 0.0, _foe().walker.middle())
		var shot: Shot = _run.crowd.shots.all[-1]
		await _wait(8)
		await _shoot(kind)
		await _wait(80)
		_expect(_foe().brawler.wits < 0.7 and not shot.is_live, "a %s hits someone 5 m away" % kind)
		_expect(shot.visible == shot.kind.stays, "and only a purse stays on the ground")
	await _face_off(5.0)
	_run.scavenge.shots.fire(_me(), "laser")
	await _wait(14)
	_foe().walker.input.jumps += 1
	await _wait(50)
	_expect(_foe().brawler.wits == 1.0, "you can jump over a laser")


## Puts them this far apart, awake and looking at each other.
func _face_off(gap: float) -> void:
	for person: Scavenger in [_me(), _foe()]:
		var z := SPOT.y + (gap if person == _me() else 0.0)
		person.walker.position = _ground().on_ground(SPOT.x, z)
		person.walker.velocity = Vector3.ZERO
		person.walker.input.yaw = 0.0 if person == _me() else PI
		person.brawler.recover()
	await _wait(25)


func _me() -> Scavenger:
	return _run.scavenge.people[0]


func _foe() -> Scavenger:
	return _run.scavenge.people[1]
