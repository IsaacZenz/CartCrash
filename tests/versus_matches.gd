class_name VersusMatches
extends Node
## Plays whole versus matches between pretend people, to see who wins.
## godot --headless --fixed-fps 60 -- --versus-matches=3 --teams=1v2 --drivers=good,beginner --seed=1
## `--place=-1` is another place each round, `--shopping=0` leaves the carts as they are, `--scavenge=0` skips
## that, and `--no-marshal` leaves out the help to meet. See HumanPilot.KINDS for the drivers.

## Parts they try to stick on each round. Most don't fit, or cost too much.
const TRIES := 60

var _game: Node
var _run: CrashRun
var _matches: int
var _drivers: PackedStringArray
var _sizes: PackedStringArray
var _seed: int
var _place: int
var _shopping: int
var _scavenge: float
var _has_marshal: bool
var _tally := {
	matches = 0, rides = 0, met = 0, both_off = 0, both_on = 0, won = {Teams.BLUE: 0, Teams.RED: 0},
	rounds = {"": 0, Teams.BLUE: 0, Teams.RED: 0}, scrap = {Teams.BLUE: 0, Teams.RED: 0}}


static func from_command_line(game: Node) -> VersusMatches:
	var options := {}
	for arg in OS.get_cmdline_user_args():
		options[arg.trim_prefix("--").get_slice("=", 0)] = arg.get_slice("=", 1)
	return VersusMatches.new(game, options) if options.has("versus-matches") else null


func _init(game: Node, options: Dictionary) -> void:
	process_physics_priority = -1
	_game = game
	_matches = int(options["versus-matches"])
	_drivers = options.get("drivers", "good,good").split(",")
	_sizes = options.get("teams", "1v1").split("v")
	_seed = int(options.get("seed", "1"))
	_place = int(options.get("place", "0"))
	_shopping = int(options.get("shopping", str(TRIES)))
	_scavenge = float(options.get("scavenge", "60"))
	_has_marshal = not options.has("no-marshal")
	seed(_seed)


func _ready() -> void:
	MatchFile.path = "user://test_matches_%d.save" % OS.get_process_id()
	# Not call_deferred(): that would come in the middle of loading the people.
	await get_tree().process_frame
	_game.versus.start()
	# These people aren't really in, so nobody may look whether they left.
	_game.online.casting.changed.disconnect(_game._crew.update)
	_game.versus.bout.rng.seed = _seed
	_begin()


func _begin() -> void:
	var bout: Bout = _game.versus.bout
	bout.place = _place
	var people := Crew.PLAYABLE.keys()
	bout.casts[Teams.BLUE].assign(people.slice(0, int(_sizes[0])))
	bout.casts[Teams.RED].assign(people.slice(3, 3 + int(_sizes[1])))
	_game.versus.start_match(true)


func follow(run: CrashRun) -> void:
	_run = run
	if not _game.versus.bout.is_playing or run.setup.is_party:
		return
	var number: int = _seed * 1000 + _tally.rides * 2
	run.pilots.blue = HumanPilot.new(run.red, _drivers[0], number)
	run.pilots.red = HumanPilot.new(run.blue, _drivers[1], number + 1)
	run.feet = {Teams.BLUE: {}, Teams.RED: {}}
	run.scavenge_time = _scavenge
	run.scavenge.bots = Crew.SEATS
	run.crash_started.connect(func(_at: Vector3) -> void: _tally.met += 1)
	run.finished.connect(_on_finished.bind(run))
	if not _has_marshal:
		run.get_node("Marshal").free()


func _physics_process(_delta: float) -> void:
	if _game.build.is_open():
		_shop()
		_game.build.finish()
	elif _run and _run.setup.is_party:
		_end_match()
	elif _run and _run.phase == CrashRun.Phase.RESULT:
		_game.versus.next_round()


func _shop() -> void:
	var luck: RandomNumberGenerator = _game.versus.bout.rng
	for team: String in Teams.BOTH:
		var blueprint: Blueprint = _game.build._blueprints[team]
		if _shopping and CartCheck.of(blueprint.plan).warnings:
			blueprint.plan.assign(StarterCarts.plan(Bout.CART))
			blueprint.change_crew(Crew.seats_of(_run.context.crew.casts[team]))
		for i in _shopping:
			var edit := RandomBuilder.random_edit(blueprint.plan, luck)
			if edit and _is_wise(blueprint.plan, edit):
				blueprint.apply(edit)


## People don't ride with something that drags on the road, or a cart that falls over.
func _is_wise(plan: Array[PlannedPart], edit: Array) -> bool:
	var draft := Blueprint.new(plan)
	# With the same numbers on the parts.
	draft.plan = PlannedPart.copy(plan)
	draft.apply(edit)
	return CartCheck.of(draft.plan).warnings.is_empty()


func _on_finished(crashed: bool, run: CrashRun) -> void:
	_tally.rides += 1
	if not crashed:
		return
	var winner := Standings.winner(run)
	_tally.rounds[winner] += 1
	if winner == "":
		_tally["both_on" if run.blue.has_little_guy() else "both_off"] += 1
	for team: String in Teams.BOTH:
		_tally.scrap[team] += Materials.total(run.crowd.earned[team])


func _end_match() -> void:
	_tally.matches += 1
	_tally.won[Bout.champion(_game.versus.bout.score)] += 1
	if _tally.matches < _matches:
		_game.versus._back_to_lobby("")
		_begin()
		return
	MatchFile.clear()
	set_physics_process(false)
	print("VERSUS %s, %s: %s" % ["v".join(_sizes), " against ".join(_drivers), JSON.stringify(_tally)])
	get_tree().quit()
