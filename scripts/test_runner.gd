class_name TestRunner
extends Node
## Plays runs without a person, for checking and tuning.
## godot --headless --fixed-fps 60 -- --rounds=20 --seed=1 --cart=Soapbox --aim=0

var first_seed := 1
var rounds := 1
var aim := 0.0
## Gives both sides the same cart and start, to check neither side has an edge.
var mirror := false
var _game: Node
var _done := 0
var _parts_before: Array[int] = []
var _top_speed := 0.0


static func from_command_line(game: Node) -> TestRunner:
	var options := {}
	for arg in OS.get_cmdline_user_args():
		var pair := arg.trim_prefix("--").split("=")
		options[pair[0]] = pair[1] if pair.size() > 1 else ""
	if not options.has("rounds"):
		return null
	var runner := TestRunner.new()
	runner._game = game
	runner.rounds = int(options.rounds)
	runner.first_seed = int(options.get("seed", "1"))
	runner.aim = float(options.get("aim", "0"))
	runner.mirror = options.has("mirror")
	game.rival_keeps_damage = options.has("worn-rival")
	game.layout_name = options.get("cart", "Soapbox")
	return runner


func _physics_process(_delta: float) -> void:
	if _game.phase == _game.Phase.READY and _game._clock > 0.5:
		_parts_before = [_game.player.attached_count(), _game.rival.attached_count()]
		_top_speed = 0.0
		_game.start_ride()
	elif _game.phase == _game.Phase.RIDE:
		_top_speed = maxf(_top_speed, _game.player.linear_velocity.length())
	elif _game.phase == _game.Phase.RESULT and _game._clock > 1.5 + _game.CRASH_TIME:
		if _done >= rounds:
			get_tree().quit()
		else:
			_game.advance()


func steer_player(player: Cart, rival: Cart) -> float:
	return _game.steer_toward(player, rival, aim)


func round_finished(crashed: bool) -> void:
	_done += 1
	var p: Cart = _game.player
	var r: Cart = _game.rival
	print("ROUND run=%d arms=%d cond=%.2f/%.2f %s vs %s crash=%s top=%.1f hit=%.1f/%.1f lost=%d/%d %d/%d little=%s/%s driver=%s/%s at=%s,%s speed=%.1f/%.1f" % [
		_game._run, _arms(), p.condition(), r.condition(),
		_game.layout_name, _game.rival_name, crashed, _top_speed, p.hardest_hit, r.hardest_hit,
		_parts_before[0] - p.attached_count(), _parts_before[0], _parts_before[1] - r.attached_count(), _parts_before[1],
		p.has_little_guy, r.has_little_guy, p.has_driver, r.has_driver,
		p.global_position.snapped(Vector3.ONE * 0.1), r.global_position.snapped(Vector3.ONE * 0.1),
		p.linear_velocity.length(), r.linear_velocity.length()])


func _arms() -> int:
	var lost: int = _game.player.arms_off.size() + _game.rival.arms_off.size()
	for node in _game.arena.get_children():
		if node is Ragdoll:
			lost += node.arms_lost
	return lost
