class_name LevelTest
extends Node
## Checks the order of places and bosses, that every hill can be ridden, that obstacles do what they
## should, and that a saved game remembers how far you got.
## godot --headless --fixed-fps 60 -- --levels

const FOLDER := "user://test_saves/levels/"

var _game: Node
var _failed := 0


static func from_command_line(game: Node) -> LevelTest:
	return LevelTest.new(game) if "--levels" in OS.get_cmdline_user_args() else null


func _init(game: Node) -> void:
	_game = game


func follow(_run: CrashRun) -> void:
	pass


func _ground() -> Ground:
	return _game.run.context.ground


func _ready() -> void:
	await get_tree().process_frame
	_check_order()
	_check_kinds()
	for name in Level.ORDER:
		_check_place(name)
	await _check_cow()
	await _check_shopper()
	_check_trap()
	_check_saving()
	print("LEVELS " + ("%d checks failed" % _failed if _failed else "all good"))
	get_tree().quit(mini(_failed, 1))


func _check_order() -> void:
	_expect(not Level.new(0).is_boss and Level.new(4).is_boss, "the fifth rival is a boss")
	_expect(Level.new(1).round_words() == "Round 2 of 5", "the sign counts the rounds of a place")
	_expect(Level.new(5).place != Level.new(4).place, "and then comes another place")
	var last := Level.ORDER.size() * Level.RIVALS_EACH - 1
	_expect(Level.new(last).is_final() and not Level.new(4).is_final(), "one boss is the last")
	_expect(Level.new(last + 1).place == Level.new(0).place and Level.new(last + 1).lap == 1, "then it all starts again")
	for i in Level.ORDER.size() - 1:
		var here := Level.new(i * Level.RIVALS_EACH)
		var next := Level.new((i + 1) * Level.RIVALS_EACH)
		_expect(next.place.length > here.place.length, "%s is longer than %s" % [next.place.title, here.place.title])
	_expect(Level.new(0).place.obstacles.is_empty(), "nothing is in the way on the first hill")


func _check_kinds() -> void:
	_expect(Level.new(0).kinds() == ["townsfolk"], "you meet ordinary people first")
	var kinds := Level.new(7).kinds()
	_expect(kinds[-1] == "farmer" and "granny" in kinds, "later kinds mix with the ones you know")
	_expect("pirate" not in kinds, "and nobody shows up early")
	_expect(Level.new(9).kinds() == ["farmer"], "a boss brings its own kind")


func _check_place(name: String) -> void:
	_game.duel.go_to(Level.ORDER.find(name) * Level.RIVALS_EACH + Level.RIVALS_EACH - 1)
	_game.begin_run()
	var level := _ground().level
	_expect(level.is_boss and _game.duel.rival_name == level.place.boss, name + " has a boss")
	var plan: Array[PlannedPart] = _game.duel.rival_plan
	_expect(PlanTree.find_type(plan, level.place.boss_weapon) >= 0, "with a " + level.place.boss_weapon)
	var ground := _ground().height(0, _ground().workshop_z())
	_expect(absf(ground - level.place.top) < 1.0, "the workshop in %s is on top: %.1f" % [name, ground])
	var steepest := 0.0
	for z in range(0, int(level.length)):
		steepest = maxf(steepest, absf(_ground().slope(_ground().road_x(z), z)))
	_expect(steepest < 0.75, "nothing on the road is too steep: %.2f" % steepest)
	for thing: Obstacle in _game.run.course.things:
		_expect(absf(thing.position.z) > Ground.STRAIGHT, "%s leaves room for the crash" % thing.def.title)


## Rolls your cart into a cow.
func _check_cow() -> void:
	_go("farmland")
	var run: CrashRun = _game.run
	var cow := _find(run, "cow")
	_expect(absf(cow.basis.y.y) > 0.99, "the cow stands")
	for thing in run.course.things:
		if thing != cow:
			thing.position.y += 50.0
	run.start_ride()
	var cash: int = _game.duel.shop.pile.cash
	_aim(run.blue, cow)
	await _wait(50)
	var gone: int = cash - _game.duel.shop.pile.cash
	_expect(run.course.paid == cow.def.bill and gone == cow.def.bill, "a cow costs you $%d: %d" % [run.course.paid, gone])
	_expect(cow.basis.y.y < 0.9 or cow._since_hit < 1.0, "and knocks it over")
	run.blue.linear_velocity = Vector3.ZERO
	run.blue.position = _ground().on_ground(0, 0) + Vector3.UP
	await _wait(int((cow.def.gets_up + 2.5) * 120))
	_expect(cow.basis.y.y > 0.9, "but it gets up again: %.2f" % cow.basis.y.y)


func _check_shopper() -> void:
	_go("city")
	var run: CrashRun = _game.run
	run.start_ride()
	var stroller: Crosser = _find(run, "stroller")
	var shopper: Shopper = _find(run, "shopper")
	var before := shopper.position
	run.red.position = _ground().on_ground(0, 0) + Vector3.UP
	run.blue.freeze = true
	run.blue.position = _ground().on_ground(0, stroller.position.z + 25.0 * signf(stroller.position.z)) + Vector3.UP
	await _wait(150)
	_expect(shopper.position.distance_to(before) > 1.0, "somebody crosses with a stroller")
	run.blue.freeze = false
	_aim(run.blue, stroller)
	await _wait(60)
	_expect(shopper._jumped < INF, "and jumps clear of a cart")
	_expect(shopper.collision_layer == 0, "so nobody can hit them")


func _check_trap() -> void:
	_go("spaceship")
	var trap: Trap = _game.run.course.traps[0]
	var cart: Cart = _game.run.blue
	var on := 0
	for i in 100:
		on += int(trap.is_on(i * trap.def.period / 100.0))
	_expect(absi(on - roundi(trap.def.share * 100)) < 3, "a laser goes on and off")
	cart.transform = trap.global_transform.translated_local(Vector3(0, 0.6, 0))
	var health := cart.condition()
	for i in 200:
		trap.hurt(cart, i * 0.1)
	_expect(cart.condition() < health, "and it hurts")


func _check_saving() -> void:
	SaveSlot.folder = FOLDER
	var slot := SaveSlot.new(SaveSlot.SOLO)
	_expect(slot.load_beaten() == 0, "an old save starts in the first place")
	var duel := Duel.new()
	var progress := Progress.new(duel)
	progress.begin(slot, true)
	duel.go_to(7)
	progress.save_journey()
	progress.save(duel.player_plan)
	progress.begin(slot, false)
	_expect(duel.rivals_beaten == 6, "quitting drops you to an easier rival")
	progress.reload()
	_expect(duel.rivals_beaten == 6, "but only once")
	slot.save_beaten(5)
	progress.reload()
	_expect(duel.rivals_beaten == 5, "and never out of the place you reached")
	progress.begin(slot, true)
	progress.save(duel.player_plan)
	_expect(slot.load_beaten() == 0, "a new game starts at the first place")
	for file in DirAccess.get_files_at(FOLDER):
		DirAccess.remove_absolute(FOLDER + file)
	DirAccess.remove_absolute(FOLDER)


func _go(name: String) -> void:
	_game.duel.go_to(Level.ORDER.find(name) * Level.RIVALS_EACH)
	_game.begin_run()


func _find(run: CrashRun, look: String) -> Obstacle:
	return run.course.things[run.course.things.find_custom(func(thing: Obstacle) -> bool: return thing.def.look == look)]


## Puts a cart a few metres above something, on its way down to it.
func _aim(cart: Cart, at: Obstacle) -> void:
	var z := at.position.z + 6.0 * signf(at.position.z)
	cart.position = _ground().on_ground(at.position.x, z) + Vector3.UP * 0.7
	cart.basis = Basis(Vector3.RIGHT, _ground().slope(at.position.x, z)) * Basis(Vector3.UP, 0.0 if z > 0.0 else PI)
	cart.launch(14.0)


func _wait(steps: int) -> void:
	for i in steps:
		await get_tree().physics_frame


func _expect(is_right: bool, what: String) -> void:
	if not is_right:
		_failed += 1
		print("FAILED ", what)
