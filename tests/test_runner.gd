class_name TestRunner
extends Node
## Plays runs without a person, for checking and tuning.
## godot --headless --fixed-fps 60 -- --rounds=20 --seed=1 --cart=Soapbox --aim=0

const WAIT_BEFORE := 0.5
const WAIT_AFTER := 1.5

var _game: Node
var _run: CrashRun
var _rounds: int
var _aim: float
var _done := 0
var _report: RunReport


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
	game.duel.cart_name = options.get("cart", "Soapbox")
	game.duel.is_mirrored = options.has("mirror")
	game.duel.rival_keeps_damage = options.has("worn-rival")
	game.camera.is_first_person = options.has("first-person")
	game.duel.rng.seed = int(options.get("seed", "1"))
	seed(int(options.get("seed", "1")))


func follow(run: CrashRun) -> void:
	_run = run
	_report = RunReport.new(run, _game.duel)
	run.player_pilot = AimingPilot.new(run.rival, _aim)
	if _game.duel.is_mirrored:
		run.rival_pilot = AimingPilot.new(run.player, -_aim)
	run.finished.connect(_on_finished)


func _physics_process(_delta: float) -> void:
	match _run.phase:
		CrashRun.Phase.READY:
			if _run.clock > WAIT_BEFORE:
				_game.start_ride()
		CrashRun.Phase.RIDE:
			_report.note_speed()
		CrashRun.Phase.RESULT:
			if _run.clock > WAIT_AFTER:
				_finish_round()


func _finish_round() -> void:
	if _done >= _rounds:
		get_tree().quit()
	else:
		_game.next_run()


func _on_finished(crashed: bool) -> void:
	_done += 1
	print(_report.line(crashed))
