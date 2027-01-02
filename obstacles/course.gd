class_name Course
extends Node3D
## Everything on the road during a run. What stands where follows from the level, so each run
## against the same rival has the same obstacles, and so does every computer.

## `team` is whose cart it was. `number` is for obstacle().
signal struck(number: int, at: Vector3, team: String)

## The last piece of the slope, where carts have just started, stays empty.
const AFTER_START := 30.0
## Below this there is room to pick up speed again before the carts meet.
const LAST := 60.0
const LANE := 5.5
## On the rival's side everything stands this far from the middle, out of the way.
const ASIDE := 6.4
## A pilot looks this far ahead, and steers for a gap this far beside what is there.
const LOOK_AHEAD := 26.0
const TIGHT := 2.4
const BESIDE := 3.6

## Everything that moves or can be hit.
var things: Array[Obstacle] = []
var traps: Array[Trap] = []
## Parked cars and light posts.
var roadside: Array[Smasher] = []
## Off when another computer decides.
var decides := true
## Dollars your team paid in this run.
var paid := 0

var _run: CrashRun
var _ground: Ground
## Both slopes are for people, so they get the same obstacles. Against the computer red's are out of the way.
var _is_mirrored: bool
var _rng := RandomNumberGenerator.new()


func _init(run: CrashRun) -> void:
	_run = run
	_ground = run.context.ground
	_is_mirrored = _ground.is_mirrored
	var level := _ground.level
	var names: Array[String] = []
	for kind: String in level.place.obstacles:
		for i in level.place.obstacles[kind]:
			names.append(kind)
	for side: float in [1.0, -1.0]:
		if side > 0.0 or _is_mirrored:
			_rng.seed = hash("course %d" % level.number)
		_fill(names, side, level.length)
	if level.place.has_parked_cars:
		for thing in Roadside.make(_ground):
			roadside.append(thing)
			_connect(thing, things.size() + roadside.size() - 1)


static func find(kind: String) -> ObstacleDef:
	return load("res://obstacles/data/%s.tres" % kind)


## What a number from `struck` means. First come the things that move, then those beside the road.
func obstacle(number: int) -> Obstacle:
	return things[number] if number < things.size() else roadside[number - things.size()]


## Something was hit. On a friend's computer Replay calls this.
func strike(number: int, at: Vector3, team: String) -> void:
	var bill := obstacle(number).def.bill
	if team == Teams.mine and bill and not _is_mirrored:
		paid += bill
	if number >= things.size():
		roadside[number - things.size()].smash(at)
	struck.emit(number, at, team)


## How far to the side of the road's middle a driver should aim to miss what is ahead.
func gap_beside(at: Vector3, way: float) -> float:
	var aside := at.x - _ground.road_x(at.z)
	var nearest := LOOK_AHEAD
	var aim := 0.0
	for thing in things:
		var ahead := (thing.global_position.z - at.z) * way
		var lane := thing.global_position.x - _ground.road_x(thing.global_position.z)
		if ahead > 1.0 and ahead < nearest and absf(lane) < Ground.TRACK and absf(lane - aside) < TIGHT:
			nearest = ahead
			aim = lane + (BESIDE if aside > lane or lane < -LANE + 1.0 else -BESIDE)
	return aim


## Spreads them over one slope in a random order, one in each stretch of road.
func _fill(names: Array[String], side: float, length: float) -> void:
	var order := names.duplicate()
	for i in range(order.size() - 1, 0, -1):
		var other := _rng.randi() % (i + 1)
		var kept: String = order[i]
		order[i] = order[other]
		order[other] = kept
	for i in order.size():
		var share := (i + _rng.randf_range(0.25, 0.75)) / order.size()
		_put(find(order[i]), side * lerpf(LAST, length - AFTER_START, share))


## On the rival's side it is only there to look at: rivals have no idea how to dodge.
func _put(def: ObstacleDef, z: float) -> void:
	var is_mine := z > 0.0 or _is_mirrored
	# Turned around, so that what comes from the left for one team does so for the other.
	var turn := -1.0 if z < 0.0 and _is_mirrored else 1.0
	var way := turn if _rng.randf() < 0.5 else -turn
	match def.moves:
		ObstacleDef.Moves.TRAPS:
			traps.append(Trap.new(def, _ground, z, way, _rng.randf() * def.period))
			traps[-1].is_off = not is_mine
			add_child(traps[-1])
		ObstacleDef.Moves.CROSSES:
			var runner := Crosser.new(def, _ground)
			runner.wait(z, way)
			_add(runner)
			if def.companion:
				var shopper := Shopper.new(find(def.companion), _ground)
				shopper.follow(runner)
				shopper.carts.assign([_run.blue, _run.red] if _is_mirrored else [_run.blue])
				_add(shopper)
		ObstacleDef.Moves.ROLLS:
			var roller := Roller.new(def, _ground)
			roller.wait(z, way)
			_add(roller)
		ObstacleDef.Moves.SWINGS:
			add_child(LogFrame.new(_ground, z))
			if is_mine:
				var swing := LogSwing.new(def, _ground)
				swing.hang(z, _rng.randf() * TAU)
				_add(swing)
		_:
			var thing := Obstacle.new(def, _ground)
			var x := turn * _rng.randf_range(-LANE, LANE) if is_mine else way * ASIDE
			thing.stand(_ground.road_x(z) + x, z, _rng.randf_range(-0.5, 0.5) + (PI / 2.0 * way if def.gets_up else 0.0))
			_add(thing)


func _add(thing: Obstacle) -> void:
	var number := things.size()
	things.append(thing)
	_connect(thing, number)


func _connect(thing: Obstacle, number: int) -> void:
	thing.struck.connect(func(at: Vector3, cart: Cart) -> void:
		strike(number, at, Teams.BLUE if cart == _run.blue else Teams.RED))
	if thing.position.z < 0.0 and not _is_mirrored:
		thing.add_collision_exception_with(_run.red)
	add_child(thing)


func _physics_process(delta: float) -> void:
	for trap in traps:
		trap.show_at(_run.clock, delta)
	if not decides or _run.phase not in [CrashRun.Phase.RIDE, CrashRun.Phase.CRASH, CrashRun.Phase.SCAVENGE]:
		return
	var carts: Array[Cart] = [_run.blue, _run.red]
	for thing in roadside:
		thing.step(delta, 0.0)
	for thing in things:
		var gap := _run.blue.global_position.distance_to(thing.global_position)
		if thing.global_position.z > 0.0 or _is_mirrored:
			gap = minf(gap, _run.red.global_position.distance_to(thing.global_position))
		thing.step(delta, gap)
	if _run.phase == CrashRun.Phase.RIDE:
		for trap in traps:
			for cart in carts:
				trap.hurt(cart, _run.clock)
