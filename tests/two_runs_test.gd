class_name TwoRunsTest
extends PretendPlayer
## Plays two runs on different levels at the same time, each in a world of its own, and checks that both go
## exactly as they do alone. So nothing that decides a run may be shared by the whole game.
## godot --headless --fixed-fps 60 -- --two-runs

## Rivals beaten before each run. One is in the snow, with ice, and the other in the jungle.
const LEVELS: Array[int] = [7, 22]
const SEED := 5
## Physics ticks, at 120 a second. Long enough for the ride, the crash and a fight.
const TICKS := 1800
const SCAVENGE := 5.0
## Where the ground and the patches are compared, in metres.
const ACROSS := 20
const ALONG := 90


static func from_command_line(game: Node) -> TwoRunsTest:
	return TwoRunsTest.new(game) if "--two-runs" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	_check_making()
	await _check_playing()
	_finish("TWO RUNS")


## Making a run, or changing who is in it, leaves the one before it alone.
func _check_making() -> void:
	var first := _make_run(LEVELS[0])
	var before := _describe(first.context)
	var second := _make_run(LEVELS[1])
	_expect(_describe(first.context) == before, "making a second run doesn't change the first")
	var after := _describe(second.context)
	for what: String in before:
		_expect(before[what] != after[what], "they differ in their " + what)
	second.context.crew.cast = ["mabel"] as Array[String]
	second.context.crew.gear[Teams.BLUE] = {"driver": "bat"}
	second.context.crew.rivals.clear()
	_expect(_describe(first.context) == before, "nor does changing who is in the second")
	first.free()
	second.free()


func _check_playing() -> void:
	var alone: Array[Array] = []
	for level in LEVELS:
		alone.append((await _play([level]))[0])
	var together := await _play(LEVELS)
	for i in LEVELS.size():
		var tick := _first_difference(alone[i], together[i])
		_expect(tick < 0, "level %d goes the same next to another run%s" % [
			LEVELS[i], "" if tick < 0 else ", until tick %d" % tick])
	_expect(alone[0] != alone[1], "and the two aren't the same run")


## Everything in a RunContext that could leak into another one.
func _describe(context: RunContext) -> Dictionary:
	var heights := []
	var grips := []
	for x in range(-ACROSS, ACROSS, 2):
		for z in range(-ALONG, ALONG):
			heights.append(context.ground.height(x, z))
			grips.append(context.patches.under(Vector3(x, 0, z)).get("grip", 1.0))
	return {
		level = context.ground.level.number, ground = heights, patches = grips, rivals = context.crew.rivals.duplicate(),
		people = context.crew.casts.duplicate(true), gear = context.crew.gear.duplicate(true),
	}


## Each level has other people on your cart, with other gear.
func _make_run(level: int) -> CrashRun:
	var duel := Duel.new()
	duel.rng.seed = SEED + level
	duel.first_rival = level
	duel.cast.assign(Crew.PLAYABLE.keys().slice(1, 3) if level == LEVELS[0] else ["hank"])
	duel.shop.gear = {duel.cast[0]: "running_shoes" if level == LEVELS[0] else "air_horn"}
	duel.start_over()
	var run := duel.make_run()
	run.pilots.blue = AimingPilot.new(run.red, 0.0)
	run.pilots.blue.course = run.course
	run.scavenge_time = SCAVENGE
	run.scavenge.bots = Crew.SEATS
	return run


## Returns where everything was at each tick, for each of these runs. They all go at the same time.
func _play(levels: Array[int]) -> Array[Array]:
	var worlds: Array[SubViewport] = []
	var runs: Array[CrashRun] = []
	var tracks: Array[Array] = []
	for level in levels:
		var world := SubViewport.new()
		world.own_world_3d = true
		world.render_target_update_mode = SubViewport.UPDATE_DISABLED
		var run := _make_run(level)
		world.add_child(Hill.new(run.context))
		world.add_child(run)
		add_child(world)
		worlds.append(world)
		runs.append(run)
		tracks.append([])
	await _wait(5)
	for run in runs:
		run.start_ride()
	for tick in TICKS:
		await _wait(1)
		for i in runs.size():
			tracks[i].append(_places(runs[i]))
	for run in runs:
		_expect(run.phase == CrashRun.Phase.RESULT, "level %d is played to the end" % run.context.ground.level.number)
	for world in worlds:
		world.queue_free()
	await _wait(5)
	return tracks


func _places(run: CrashRun) -> int:
	var places := []
	for thing: Node3D in run.find_children("*", "CollisionObject3D", true, false):
		places.append(thing.global_transform)
	return hash(var_to_bytes(places))


## The first tick where these aren't the same, or -1.
func _first_difference(one: Array, two: Array) -> int:
	for tick in one.size():
		if one[tick] != two[tick]:
			return tick
	return -1
