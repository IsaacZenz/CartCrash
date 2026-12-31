class_name OnlineTest
extends Node
## Plays runs between two copies of the game. tools/check_online.py starts both and
## compares what they print.
## The host gets --online-host=24567 --runs=3, the friend gets --online-join=127.0.0.1:24567

const WAIT_BEFORE := 1.0
const WAIT_AFTER := 1.5

var _game: Node
var _runs: int
var _done := 0
var _join_address := ""
var _run: CrashRun
## How far the player's cart jumped between two frames of the ride, at worst.
var _worst_jump := 0.0
var _top_speed := 0.0
var _last_place := Vector3.ZERO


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
	if _join_address:
		_game.online.join.call_deferred(_join_address)
		_game.online.went_home.connect(func(reason: String) -> void:
			print("ENDED ", reason)
			get_tree().quit())
		_game.online.show.disagreed.connect(func(host_says: String, i_say: String) -> void:
			print("DISAGREED host=%s friend=%s" % [host_says, i_say]))
	else:
		_game.online.host.call_deferred()


func follow(run: CrashRun) -> void:
	_run = run
	_last_place = Vector3.ZERO
	run.finished.connect(_on_finished)
	if not _join_address:
		run.player_pilot = AimingPilot.new(run.rival, 0.0)


func _physics_process(_delta: float) -> void:
	if _join_address:
		_watch_ride()
	elif _game.duel.crew > 1:
		_play()


func _play() -> void:
	if _run.phase == CrashRun.Phase.READY and _run.clock > WAIT_BEFORE:
		_game.start_ride()
	elif _run.phase == CrashRun.Phase.RESULT and _run.clock > WAIT_AFTER:
		if _done >= _runs:
			get_tree().quit()
		else:
			_game.next_run()


func _watch_ride() -> void:
	if _run.phase != CrashRun.Phase.RIDE:
		return
	var place := _run.player.global_position
	if _last_place:
		_worst_jump = maxf(_worst_jump, place.distance_to(_last_place))
	_last_place = place
	_top_speed = maxf(_top_speed, Motion.speed(_run.player))


func _on_finished(_crashed: bool) -> void:
	if not _join_address and _game.duel.crew < 2:
		return
	_done += 1
	print("RESULT %d %s scrap %d" % [_done, _run.outcome(), _run.cargo.spilled])
	if _join_address:
		print("SMOOTH worst step %.2f m, top speed %.0f m/s" % [_worst_jump, _top_speed])
