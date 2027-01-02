class_name TestRunner
extends Node
## Plays runs without a person, for checking and tuning.
## godot --headless --fixed-fps 60 -- --rounds=20 --seed=1 --cart=Soapbox --aim=0 --build=6 --scavenge=60

const WAIT_BEFORE := 0.5
const WAIT_AFTER := 1.5
## Seconds into the ride that boosters fire.
const BOOST_AT := 1.0
## Seconds after the carts meet that a scoop fires, about how quick a person is in slow motion.
const SCOOP_AFTER := 0.08

var _game: Node
var _run: CrashRun
var _rounds: int
var _aim: float
## Only set to play with another base than the wooden box.
var _base: String
## The same for what your people sit on.
var _seat: String
## And for the steering wheel.
var _steering: String
## Only set to put this booster on the rear before each run, and fire it.
var _boost: String
## Only set to put this part on the front before each run. A scoop fires when the carts meet.
var _front: String
## Only set to put a friend on this platform with a pole before each run. They swing it when the
## carts meet.
var _swivel: String
## Only set to ride with this big weapon and a friend on its platform. They fire it when the carts are close,
## or swing it. `--still` keeps them from doing anything, to compare.
var _gun: String
## How many random parts to stick on before each run.
var _build: int
## Seconds of grabbing scrap after each crash. Your side is played by a rival's brain.
var _scavenge: float
var _done := 0
var _is_built := false
var _report: RunReport
## Only set to write down where everything is, see TrackLog.
var _track: TrackLog


static func from_command_line(game: Node) -> TestRunner:
	var options := {}
	for arg in OS.get_cmdline_user_args():
		var pair := arg.trim_prefix("--").split("=")
		options[pair[0]] = pair[1] if pair.size() > 1 else ""
	return TestRunner.new(game, options) if options.has("rounds") else null


func _init(game: Node, options: Dictionary) -> void:
	# After the run's clock, before the carts move.
	process_physics_priority = -1
	_game = game
	_rounds = int(options.rounds)
	_aim = float(options.get("aim", "0"))
	_base = options.get("base", "")
	_seat = options.get("seat", "")
	_steering = options.get("wheel", "")
	_boost = options.get("boost", "")
	_front = options.get("front", "")
	if _front == ArmTest.KIND and options.has("still"):
		PartLibrary.find(_front).arm_power = 0.0
	_swivel = options.get("turret", "")
	_gun = options.get("gun", "")
	game.duel.rival_kinds.assign(options.get("kinds", "").split(",", false))
	game.duel.cast.assign(Crew.PLAYABLE.keys().slice(0, int(options.get("people", "2" if _swivel or _gun else "1"))))
	game.duel.only_rival = options.get("rival", "").replace("_", " ")
	_build = int(options.get("build", "0"))
	_scavenge = float(options.get("scavenge", "6"))
	game.duel.cart_name = options.get("cart", "Soapbox")
	game.duel.is_mirrored = options.has("mirror")
	game.duel.rival_keeps_damage = options.has("worn-rival")
	game.camera.is_first_person = options.has("first-person")
	game.duel.first_rival = int(options.get("level", "0"))
	game.duel.rng.seed = int(options.get("seed", "1"))
	seed(int(options.get("seed", "1")))
	if options.has("track"):
		_track = TrackLog.new(options.track)
		add_child(_track)


func follow(run: CrashRun) -> void:
	_run = run
	_report = RunReport.new(run, _game.duel)
	if _track:
		_track.follow(run)
	run.pilots.blue = AimingPilot.new(run.red, _aim)
	run.pilots.blue.course = run.course
	if _game.duel.is_mirrored:
		run.pilots.red = AimingPilot.new(run.blue, -_aim)
	if _swivel or _gun in ["ball_crane", "battle_axe"]:
		run.helpers.blue = SwingPilot.new(run)
	elif _gun:
		run.helpers.blue = GunnerPilot.new(run)
	run.scavenge_time = _scavenge
	run.scavenge.bots = Crew.SEATS
	run.finished.connect(_on_finished)


func _physics_process(_delta: float) -> void:
	match _run.phase:
		CrashRun.Phase.READY:
			if _run.clock > WAIT_BEFORE:
				_start()
		CrashRun.Phase.RIDE:
			_report.note_speed()
			if _boost and _run.clock > BOOST_AT:
				_run.fire(Teams.BLUE, "driver", 1)
		CrashRun.Phase.CRASH:
			_report.note_tipping()
			if _front and _run.clock > SCOOP_AFTER:
				_run.fire(Teams.BLUE, "driver", 1)
		CrashRun.Phase.RESULT:
			if _run.clock > WAIT_AFTER:
				_finish_round()


## Each run is set up again after something was built, like after the workshop.
func _start() -> void:
	if _base and _game.duel.player_plan[0].type != _base:
		CartBase.change(_game.duel.player_plan, _base)
		_game.build.finished.emit(_game.duel.player_plan)
	elif _seat and _game.duel.player_plan.any(_is_other_seat):
		var plan: Array[PlannedPart] = _game.duel.player_plan
		for i in plan.size():
			if _is_other_seat(plan[i]):
				SeatSwap.change(plan, i, _seat)
		_game.build.finished.emit(plan)
	elif _steering and PlanTree.find_type(_game.duel.player_plan, _steering) < 0:
		var plan: Array[PlannedPart] = _game.duel.player_plan
		for part in plan.filter(func(p: PlannedPart) -> bool: return p.def().is_steering()):
			part.type = _steering
		_game.build.finished.emit(plan)
	elif _boost and PlanTree.find_type(_game.duel.player_plan, _boost) < 0:
		_game.build.finished.emit(BoosterTest.add_booster(_game.duel.player_plan, _boost))
	elif _front and PlanTree.find_type(_game.duel.player_plan, _front) < 0:
		_game.build.finished.emit(GadgetTest.add_front(_game.duel.player_plan, _front))
	elif _swivel and PlanTree.find_type(_game.duel.player_plan, _swivel) < 0:
		_game.build.finished.emit(SwivelTest.add_turret(_game.duel.player_plan, _swivel))
	elif _gun and PlanTree.find_type(_game.duel.player_plan, _gun) < 0:
		_game.build.finished.emit(GunTest.armed(_gun))
	elif _build and not _is_built:
		_is_built = true
		var plan := RandomBuilder.add_parts(_game.duel.player_plan, _build, _game.duel.rng)
		_game.build.finished.emit(plan)
	else:
		_is_built = false
		_game.start_ride()


func _is_other_seat(part: PlannedPart) -> bool:
	return part.def().is_seat and part.type != _seat


func _finish_round() -> void:
	if _done >= _rounds:
		get_tree().quit()
	else:
		_game.next_run()


func _on_finished(crashed: bool) -> void:
	_done += 1
	print(_report.line(crashed))
