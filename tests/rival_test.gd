class_name RivalTest
extends PretendPlayer
## Crashes once into a full crew, then checks how big crews are and what each kind of rival does.
## godot --headless --fixed-fps 60 -- --rivals

const SPOT := Vector2(0, 24)
## Four players, so the crew may have four too.
const CREW: Array[String] = ["police/0", "granny/1", "pirate/0", "trooper/0"]

var _run: CrashRun


static func from_command_line(game: Node) -> RivalTest:
	return RivalTest.new(game) if "--rivals" in OS.get_cmdline_user_args() else null


func follow(run: CrashRun) -> void:
	_run = run
	run.player_pilot = AimingPilot.new(run.rival, 0.0)


func _ready() -> void:
	seed(6)
	_game.duel.rng.seed = 6
	await _wait(5)
	RenderingServer.render_loop_enabled = false
	_check_crews()
	_game.duel.rivals.assign(CREW)
	_game.duel.rival_plan = RivalCarts.make(_game.duel.rng, CREW.size(), 10).plan
	_game.begin_run()
	await _wait(10)
	_expect(_run.setup.rivals == CREW, "the crew you set is the crew that comes")
	await _shoot("before")
	_game.start_ride()
	while _run.phase in [CrashRun.Phase.RIDE, CrashRun.Phase.CRASH]:
		await _wait(1)
	_expect(_run.phase == CrashRun.Phase.SCAVENGE, "the carts met")
	await _wait(60)
	await _shoot("on_foot")
	_run.crowd.time_left = 1000.0
	_check_people()
	await _check_habits()
	await _check_helmet()
	await SpoilsTries.new(self, _run).all()
	_finish("RIVALS")


func _check_crews() -> void:
	var sizes := [0, 1, 4, 5, 9, 10, 40].map(func(beaten: int) -> int: return RivalCast.crew_size(beaten, 4))
	_expect(sizes == [1, 2, 2, 3, 3, 4, 4], "crews grow from 1 to 4: %s" % [sizes])
	_expect(RivalCast.crew_size(40, 1) == 3, "playing alone you face three at most")
	var rng := RandomNumberGenerator.new()
	var kinds: Array[String] = ["townsfolk", "granny", "police"]
	for i in 50:
		var crew := RivalCast.make(rng, 2, kinds)
		if not crew.any(func(member: String) -> bool: return member.begins_with("police/")):
			_expect(false, "the newest kind is always aboard")
	for kind in RivalCast.ORDER:
		for number in RivalCast.VARIETY:
			var model := RivalKind.model_of("%s/%d" % [kind, number], 0.95)
			model.free()
	_expect(Level.new(4).kinds().all(func(kind: String) -> bool: return kind in RivalCast.ORDER), "levels know the kinds")
	_expect(RivalCast.describe(CREW.slice(0, 2)) == "a police officer and a granny", "the screen says who comes")


func _check_people() -> void:
	var theirs := _run.crowd.walkers.filter(func(walker: Walker) -> bool: return not walker.is_mine())
	_expect(theirs.size() == 4, "all four are on their feet")
	_expect(theirs.map(func(walker: Walker) -> String: return walker.weapon) == ["baton", "purse", "sword", "laser_gun"],
		"with their own weapons")
	_expect(theirs[0].pace > theirs[2].pace, "a pirate with a peg leg hobbles")
	# From here on there is one of each side, and the rest stay out of it.
	for person: Scavenger in _run.scavenge.people.slice(2):
		_run.scavenge.people.erase(person)
		person.brain = null
		person.brawler = null


func _check_habits() -> void:
	_expect(await _hits_within("police", 6.0, 260), "police come after you from 6 m")
	_expect(not await _hits_within("townsfolk", 6.0, 260), "locals don't")
	_expect(not await _hits_within("prisoner", 1.5, 100), "prisoners leave you alone")
	_expect(await _hits_within("farmer", 2.2, 100), "farmers hit from 2 m away")
	var before := _run.crowd.shots.all.size()
	await _hits_within("granny", 6.0, 400)
	_expect(_run.crowd.shots.all.size() > before, "grannies throw purses")
	before = _run.crowd.shots.all.size()
	await _hits_within("trooper", 9.0, 400)
	_expect(_run.crowd.shots.all.size() > before, "troopers fire lasers")
	_become("prisoner")
	var cash := LooseScrap.new(ScrapLooks.cash(), 8)
	_run.add_child(cash)
	cash.global_position = Hill.on_ground(8, 30) + Vector3.UP
	_run.scavenge.loot.all.append(Loot.new(Loot.Kind.SMALL, [cash], cash.worth, cash.title))
	await _wait(3)
	_expect(_foe().brain._find_loot().worth.has("cash"), "prisoners go for cash first")


func _check_helmet() -> void:
	_become("builder")
	_foe().brain = null
	_foe().walker.input = FootInput.new()
	_foe().brawler.recover()
	_foe().brawler.take_hit(1.0, Vector3.FORWARD, _me())
	_expect(not _foe().walker.is_down, "a helmet stops what would be a knockout")
	_foe().brawler.take_hit(1.2, Vector3.FORWARD, _me())
	_expect(_foe().walker.is_down and not _foe().walker.has_hat, "until it flies off")
	await _wait(roundi(Scavenger.OUT_TIME * 60) + 10)
	_foe().brawler.take_hit(1.0, Vector3.FORWARD, _me())
	_expect(_foe().walker.is_down, "and then they are like anyone else")


## Whether a rival of this kind hurts you before this many frames are over.
func _hits_within(kind: String, gap: float, frames: int) -> bool:
	_become(kind)
	# Nothing to pick up, so only you are interesting.
	for person: Scavenger in [_me(), _foe()]:
		person.carrying.drop_all()
	_run.scavenge.loot.all.clear()
	for person: Scavenger in [_me(), _foe()]:
		person.walker.position = Hill.on_ground(SPOT.x, SPOT.y + (gap if person == _me() else 0.0))
		person.walker.velocity = Vector3.ZERO
		person.brawler.recover()
	for i in frames:
		await _wait(1)
		if _me().brawler.wits < 0.9:
			await _shoot(kind)
			return true
	return false


func _become(kind_name: String) -> void:
	var kind := RivalKind.find(kind_name)
	_foe().walker.arm(kind.weapon_of(0))
	_foe().brawler.toughness = kind.toughness
	_foe().brain = ScavengerBrain.new(_foe(), _run.scavenge, kind)


func _me() -> Scavenger:
	return _run.scavenge.people[0]


func _foe() -> Scavenger:
	return _run.scavenge.people[1]
