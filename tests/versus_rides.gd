class_name VersusRides
extends Node
## Plays versus rounds between two pretend people, to see how often their carts meet and who wins.
## godot --headless --fixed-fps 60 -- --versus-rides=40 --drivers=good,beginner --cart=1 --seed=1
## `--no-marshal` leaves out the help, to compare. See HumanPilot.KINDS for the drivers.

var _game: Node
var _run: CrashRun
var _rides: int
var _drivers: PackedStringArray
var _cart: int
var _red_cart: int
var _seed: int
var _has_marshal: bool
var _done := 0
var _met := 0
var _wins := {"": 0, Teams.BLUE: 0, Teams.RED: 0}
var _both_off := 0
## How far beside each other the carts were when they met, added up.
var _aside := 0.0


static func from_command_line(game: Node) -> VersusRides:
	var options := {}
	for arg in OS.get_cmdline_user_args():
		options[arg.trim_prefix("--").get_slice("=", 0)] = arg.get_slice("=", 1)
	return VersusRides.new(game, options) if options.has("versus-rides") else null


func _init(game: Node, options: Dictionary) -> void:
	process_physics_priority = -1
	_game = game
	_rides = int(options["versus-rides"])
	_drivers = options.get("drivers", "beginner,beginner").split(",")
	_cart = int(options.get("cart", "0"))
	_red_cart = int(options.get("red-cart", str(_cart)))
	_seed = int(options.get("seed", "1"))
	_has_marshal = not options.has("no-marshal")
	seed(_seed)


func _ready() -> void:
	# Not call_deferred(): that would come in the middle of loading the people.
	await get_tree().process_frame
	var bout: Bout = _game.versus.bout
	bout.start()
	bout.casts = {Teams.BLUE: ["hank"] as Array[String], Teams.RED: ["dolores"] as Array[String]}
	bout.rng.seed = _seed
	bout.carts = {Teams.BLUE: _cart, Teams.RED: _red_cart}
	_game.begin_run()


func follow(run: CrashRun) -> void:
	_run = run
	if not run.setup.versus:
		return
	var number := _seed * 1000 + _done * 2
	run.pilots.blue = HumanPilot.new(run.red, _drivers[0], number)
	run.pilots.red = HumanPilot.new(run.blue, _drivers[1], number + 1)
	run.crash_started.connect(func(_at: Vector3) -> void:
		_met += 1
		_aside += absf(run.blue.global_position.x - run.red.global_position.x))
	run.finished.connect(_on_finished)
	if not _has_marshal:
		run.get_node("Marshal").free()


func _physics_process(_delta: float) -> void:
	if _run.setup.versus and _run.phase == CrashRun.Phase.READY and _run.clock > 0.2:
		_game.start_ride()


func _next() -> void:
	_game.versus.next_round()


func _on_finished(crashed: bool) -> void:
	_done += 1
	var winner := Standings.winner(_run)
	if crashed:
		_wins[winner] += 1
		_both_off += int(winner == "" and not _run.blue.has_little_guy())
	if _done < _rides:
		_next.call_deferred()
		return
	print("VERSUS %s carts %d and %d: met %d of %d, %.1f m aside, blue won %d, red won %d, both off %d, both on %d" % [
		" against ".join(_drivers), _cart, _red_cart, _met, _done, _aside / maxi(_met, 1), _wins[Teams.BLUE],
		_wins[Teams.RED], _both_off, _wins[""] - _both_off])
	get_tree().quit()
