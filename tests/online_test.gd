class_name OnlineTest
extends Node
## Plays runs between two copies of the game. tools/check_online.py starts both and
## compares what they print.
## The host gets --online-host=24567 --runs=3, the friend gets --online-join=127.0.0.1:24567

const WAIT_BEFORE := 1.0
const WAIT_AFTER := 1.5
## Both sides build something in the workshop before each run.
const BUILD_TIME := 2.0
const PARTS_EACH := 3
const SCAVENGE_TIME := 12.0
## The friend unlocks this for the team.
const TO_UNLOCK := "tractor_tire"
## The friend picks this person, after asking for one who may be taken.
const FRIEND_PLAYS := "dolores"
## Seconds into the ride that the friend fires the first booster.
const FIRE_AT := 1.5
const SCOOP_AT := Vector3(0, 0.02, -2.05)
const SAW_AT := Vector3(0, 0.6, -2.7)

var _game: Node
var _runs: int
var _done := 0
var _join_address := ""
var _run: CrashRun
## How far the player's cart jumped between two frames of the ride, at worst.
var _worst_jump := 0.0
var _top_speed := 0.0
var _last_place := Vector3.ZERO
var _build_clock := 0.0
var _to_build := 0
var _is_built := false
var _has_unlocked := false
var _rng := RandomNumberGenerator.new()


static func from_command_line(game: Node) -> OnlineTest:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--online-"):
			return OnlineTest.new(game)
	return null


func _init(game: Node) -> void:
	process_physics_priority = -1
	_game = game
	for arg in OS.get_cmdline_user_args():
		var value := arg.get_slice("=", 1)
		if arg.begins_with("--online-join="):
			_join_address = value
		elif arg.begins_with("--online-host="):
			_game.online.connection.port = int(value)
		elif arg.begins_with("--runs="):
			_runs = int(value)
		elif arg.begins_with("--seed="):
			_game.duel.rng.seed = int(value)
			seed(int(value))
		elif arg.begins_with("--cart="):
			_game.duel.cart_name = value


func _ready() -> void:
	RichShop.fill(_game.duel.shop)
	_game.duel.shop.unlocked.erase(TO_UNLOCK)
	if _join_address:
		_game.online.join.call_deferred(_join_address)
		_game.online.joined.connect(func() -> void:
			_game.door.pick(_game.online.casting.roster.person_of(Roster.HOST))
			_game.door.pick(FRIEND_PLAYS))
		_game.online.went_home.connect(func(reason: String) -> void:
			print("ENDED ", reason)
			get_tree().quit())
		_game.online.show.disagreed.connect(func(host_says: String, i_say: String) -> void:
			print("DISAGREED host=%s friend=%s" % [host_says, i_say]))
	else:
		_game.online.host.call_deferred()
		_game.online.edit_asked.connect(func(edit: Array) -> void: print("FRIEND ASKED ", edit[0]))


func follow(run: CrashRun) -> void:
	_run = run
	_last_place = Vector3.ZERO
	run.finished.connect(_on_finished)
	# With a friend, the pause menu may not stop anything.
	run.started.connect(_game.pause.open)
	run.decided.connect(func(_crashed: bool) -> void:
		if not _game.pause.menu.visible or get_tree().paused:
			print("ERROR: the pause menu stopped the game, or closed by itself")
		_game.pause.close())
	run.player.fired.connect(func(number: int, part: CartPart) -> void: print("FIRED %d %s" % [number, part.type]))
	run.rival.sawed.connect(func(at: Vector3) -> void: print("SAWED ", at.snapped(Vector3.ONE * 0.1)))
	run.crowd.knocked.connect(func(who: int, _ragdoll: Ragdoll) -> void: print("KNOCKED ", who))
	if not _join_address:
		# Not every run ends with a saw in someone's cart.
		run.started.connect(func() -> void: run.rival.sawed.emit(run.rival.global_position))
		run.player_pilot = AimingPilot.new(run.rival, 0.0)
		run.scavenge_time = SCAVENGE_TIME
		run.scavenge.bots = ["driver"]


func _physics_process(delta: float) -> void:
	_build_something(delta)
	if _join_address:
		_watch_ride()
		_run_around()
		if _run.phase == CrashRun.Phase.RIDE and _run.clock > FIRE_AT and Engine.get_physics_frames() % 30 == 0:
			_game._triggers.press(1)
			_game._triggers.press(2)
	elif FRIEND_PLAYS in _game.duel.cast:
		_play()
	else:
		# Building only counts from when the friend is ready.
		_build_clock = 0.0


## Sticks on a few parts, a moment apart, while the workshop is open.
func _build_something(delta: float) -> void:
	if not _game.build.is_open():
		_build_clock = 0.0
		_to_build = PARTS_EACH
		return
	if _build_clock == 0.0 and not _join_address:
		_add_gadgets()
	_build_clock += delta
	if _join_address and not _has_unlocked:
		_unlock_something()
	if _to_build and _build_clock > 0.3 * (PARTS_EACH + 1 - _to_build):
		var edit := RandomBuilder.random_edit(_game.build.workshop.plan, _rng)
		if edit:
			_to_build -= 1
			_game.build.workshop.edit_wanted.emit(edit)


## Two things for the friend to fire, and a saw. Some carts are too heavy for them without a better
## base.
func _add_gadgets() -> void:
	var plan: Array[PlannedPart] = _game.build.workshop.plan
	var friend := PlanTree.find_type(plan, "passenger")
	if friend >= 0:
		_game.build.workshop.edit_wanted.emit(["add", "banana_base", Vector3.ZERO, Vector3.ZERO, plan[0].id])
		plan = _game.build.workshop.plan
		var seat := plan[plan[friend].parent].id
		_game.build.workshop.edit_wanted.emit(["add", "control_panel", Vector3.ZERO, Vector3.ZERO, seat])
		var rear := BoosterTest.REAR + Vector3.UP * 0.3 * _done
		_game.build.workshop.edit_wanted.emit(["add", "fireworks", rear, Vector3.ZERO, plan[0].id])
		if PlanTree.find_type(plan, "digger_scoop") < 0:
			_game.build.workshop.edit_wanted.emit(["add", "digger_scoop", SCOOP_AT, Vector3.ZERO, plan[1].id])
		if PlanTree.find_type(plan, "saw_blade") < 0:
			_game.build.workshop.edit_wanted.emit(["add", "saw_blade", SAW_AT, Vector3.ZERO, plan[1].id])


## Only believes it once the host says so.
func _unlock_something() -> void:
	if _game.duel.shop.is_unlocked(TO_UNLOCK):
		_has_unlocked = true
		print("UNLOCKED ", _game.duel.shop.pile.cash)
	elif _to_build == PARTS_EACH and Engine.get_physics_frames() % 12 == 0:
		_game.build.workshop.edit_wanted.emit(["unlock", TO_UNLOCK])


func _play() -> void:
	if _game.build.is_open():
		if _build_clock > BUILD_TIME:
			_is_built = true
			_game.build.finish()
	elif _run.phase == CrashRun.Phase.READY and not _is_built:
		_game.open_build()
	elif _run.phase == CrashRun.Phase.READY and _run.clock > WAIT_BEFORE:
		_is_built = false
		_game.start_ride()
	elif _run.phase == CrashRun.Phase.RESULT and _run.clock > WAIT_AFTER:
		if _done >= _runs:
			get_tree().quit()
		else:
			_game.next_run()


## The friend runs in circles, grabbing and swinging at whatever is there.
func _run_around() -> void:
	var feet: FootInput = _game._feet.input
	feet.yaw = _run.clock * 0.5
	feet.move = Vector3.FORWARD.rotated(Vector3.UP, feet.yaw)
	if Engine.get_physics_frames() % 90 == 0:
		feet.uses += 1
		feet.grabs += 1


func _watch_ride() -> void:
	if _run.phase != CrashRun.Phase.RIDE:
		return
	var place := _run.player.global_position
	if _last_place:
		_worst_jump = maxf(_worst_jump, place.distance_to(_last_place))
	_last_place = place
	_top_speed = maxf(_top_speed, Motion.speed(_run.player))


func _on_finished(_crashed: bool) -> void:
	if not _join_address and _game.duel.cast.size() < 2:
		return
	_done += 1
	print("RESULT %d %s scrap %d cast %s" % [_done, _run.outcome(), _run.cargo.spilled, ",".join(_run.setup.cast)])
	if _join_address:
		print("SMOOTH worst step %.2f m, top speed %.0f m/s" % [_worst_jump, _top_speed])
