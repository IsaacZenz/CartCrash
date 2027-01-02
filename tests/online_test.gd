class_name OnlineTest
extends Node
## Plays runs between two to four copies of the game. tools/check_online.py starts them and
## compares what they print.
## The host gets --online-host=24567 (or "far", for a code) --runs=3 --friends=1, a friend gets
## --online-join=127.0.0.1:24567 --plays=dolores, and --quits-in=2 to leave during the second ride.

const WAIT_AFTER := 1.5
## Both sides build something in the workshop before each run.
const BUILD_TIME := 2.0
const PARTS_EACH := 3
const SCAVENGE_TIME := 12.0
## The friend unlocks this for the team.
const TO_UNLOCK := "tractor_tire"
## Seconds into the ride that the friend fires the first booster.
const FIRE_AT := 1.5

var _game: Node
var _runs: int
var _done := 0
var _join_address := ""
## Whom a friend picks, after asking for the host's person.
var _plays := "dolores"
var _quits_in := 0
var _friends := 1
## Everyone has been in the game at the same time.
var _was_full := false
var _run: CrashRun
var _watch := RideWatch.new()
var _build_clock := 0.0
var _to_build := 0
var _lever := OnlineLever.new()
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
	var options := {}
	for arg in OS.get_cmdline_user_args():
		options[arg.trim_prefix("--").get_slice("=", 0)] = arg.get_slice("=", 1)
	_join_address = options.get("online-join", "")
	_plays = options.get("plays", _plays)
	_quits_in = int(options.get("quits-in", "0"))
	_friends = int(options.get("friends", "1"))
	_runs = int(options.get("runs", "0"))
	_game.duel.cart_name = options.get("cart", _game.duel.cart_name)
	if options.has("online-host"):
		_game.online.connection.port = int(options["online-host"])
	if options.has("seed"):
		_game.duel.rng.seed = int(options.seed)
		seed(int(options.seed))


func _ready() -> void:
	RichShop.fill(_game.duel.shop)
	_game.duel.shop.unlocked.erase(TO_UNLOCK)
	if _join_address:
		_game.online.join.call_deferred(_join_address)
		_game.online.joined.connect(func() -> void:
			_game.door.pick(_game.online.casting.roster.person_of(Roster.HOST))
			_game.door.pick(_plays))
		_game.online.went_home.connect(func(reason: String) -> void:
			print("ENDED ", reason)
			get_tree().quit())
		_game.online.show.disagreed.connect(func(host_says: String, i_say: String) -> void:
			print("DISAGREED host=%s friend=%s" % [host_says, i_say]))
	else:
		_game.online.meeting.invited.connect(func(code: String) -> void: print("CODE ", code))
		_game.online.host.call_deferred()
		_game.online.edit_asked.connect(func(_friend: int, edit: Array) -> void: print("FRIEND ASKED ", edit[0]))


func follow(run: CrashRun) -> void:
	_run = run
	run.finished.connect(_on_finished)
	OnlineGear.follow(run)
	# With a friend, the pause menu may not stop anything.
	run.started.connect(_game.pause.open)
	run.decided.connect(func(_crashed: bool) -> void:
		if not _game.pause.menu.visible or get_tree().paused:
			print("ERROR: the pause menu stopped the game, or closed by itself")
		_game.pause.close())
	run.blue.fired.connect(func(number: int, part: CartPart) -> void: print("FIRED %d %s" % [number, part.type]))
	run.red.sawed.connect(func(at: Vector3) -> void: print("SAWED ", at.snapped(Vector3.ONE * 0.1)))
	run.finished.connect(func(_crashed: bool) -> void: _print_platform(run.blue))
	run.finished.connect(func(_crashed: bool) -> void: OnlineCart.print_arm(run.blue))
	OnlineRivals.watch(run, not _join_address)
	OnlineCart.watch_for_tipping(run, FIRE_AT + 0.5)
	if not _join_address:
		# Not every run ends with a saw in someone's cart, or with cash on the road.
		run.started.connect(func() -> void:
			run.red.sawed.emit(run.red.global_position)
			run.helpers.blue = SwingPilot.new(run)
			run.purse.spill(run.blue.global_position))
		run.pilots.blue = AimingPilot.new(run.red, 0.0)
		run.scavenge_time = SCAVENGE_TIME
		run.scavenge.bots = ["driver"]


func _physics_process(delta: float) -> void:
	_build_something(delta)
	if _join_address:
		_watch.look(_run)
		_run_around()
		if _run.phase == CrashRun.Phase.RIDE and _run.clock > FIRE_AT and Engine.get_physics_frames() % 30 == 0:
			_game._triggers.press(1)
			_game._triggers.press(2)
			_game._triggers.press(_run.blue.triggers.loaded_gun(_run.my_seat))
		if _run.phase == CrashRun.Phase.RIDE and _done + 1 == _quits_in and _run.clock > FIRE_AT * 2.0:
			get_tree().quit()
	elif _is_full() or _friends > 1:
		# One friend joins before the workshop opens. More of them join while the host is building.
		_play()


## Building only counts from when everyone has picked who they play.
func _is_full() -> bool:
	var roster: Roster = _game.online.casting.roster
	var ready: Array = _game.online.connection.friends().filter(func(id: int) -> bool: return roster.has_chosen(id))
	_was_full = _was_full or ready.size() == _friends
	return _was_full


## Sticks on a few parts, a moment apart, while the workshop is open.
func _build_something(delta: float) -> void:
	if not _game.build.is_open() or (not _join_address and not _is_full()):
		_build_clock = 0.0
		_to_build = PARTS_EACH
		return
	if Engine.get_physics_frames() % 30 == 0:
		OnlineGear.shop(_game)
	if _build_clock == 0.0 and not _join_address:
		OnlineCart.add_gadgets(_game.build.workshop, _done, _game.duel.cart_name)
	_build_clock += delta
	_lever.look(_game.build.workshop, _done, _plays if _join_address else "", not _join_address, _build_clock > BUILD_TIME)
	if _join_address and not _has_unlocked:
		_unlock_something()
	if _to_build and _build_clock > 0.3 * (PARTS_EACH + 1 - _to_build):
		var edit := RandomBuilder.random_edit(_game.build.workshop.plan, _rng)
		if edit and not PartLibrary.find(edit[1]).is_steering():  # The host has to stay the driver.
			_to_build -= 1
			_game.build.workshop.edit_wanted.emit(edit)


## Only believes it once the host says so.
func _unlock_something() -> void:
	if _game.duel.shop.is_unlocked(TO_UNLOCK):
		_has_unlocked = true
		print("UNLOCKED ", _game.duel.shop.pile.cash)
	elif _to_build == PARTS_EACH and Engine.get_physics_frames() % 12 == 0:
		_game.build.workshop.edit_wanted.emit(["unlock", TO_UNLOCK])


func _play() -> void:
	if _game.build.is_open():
		return
	if _run.phase == CrashRun.Phase.READY and not SetOff.is_on(_run):
		OnlineRivals.board(_game.duel)
		_game.open_build()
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
		feet.gadgets += 1
		feet.grabs += 1


## Both computers should have turned it the same way.
func _print_platform(cart: Cart) -> void:
	for part in cart.parts:
		if part.def.is_swivel():
			print("PLATFORM %s %.2f" % ["on" if part.attached else "off", part.tilt.y])


func _on_finished(_crashed: bool) -> void:
	_done += 1
	print("RESULT %d %s scrap %d dropped $%d owns %s deals %s cast %s" % [_done, Standings.outcome(_run),
		_run.cargo.spilled, _run.purse.lost,
		Materials.words(_game.duel.shop.pile), _game.duel.shop.deals, ",".join(_run.setup.casts.blue)])
	if _join_address:
		print("SMOOTH ", _watch.describe())
