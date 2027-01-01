class_name Course
extends Node3D
## Everything on the road during a run. What stands where follows from the level, so each run
## against the same rival has the same obstacles, and so does every computer.

## `is_mine` when it was your cart. `number` counts in `things`.
signal struck(number: int, at: Vector3, is_mine: bool)

## The last piece of the slope, where carts have just started, stays empty.
const AFTER_START := 30.0
## Below this there is room to pick up speed again before the carts meet.
const LAST := 60.0
const LANE := 5.5
## A pilot looks this far ahead, and steers for a gap this far beside what is there.
const LOOK_AHEAD := 26.0
const TIGHT := 2.4
const BESIDE := 3.6

## Everything that moves or can be hit.
var things: Array[Obstacle] = []
var traps: Array[Trap] = []
## Off when another computer decides.
var decides := true
## Dollars your team paid in this run.
var paid := 0

var _run: CrashRun
var _rng := RandomNumberGenerator.new()


func _init(run: CrashRun, level: Level) -> void:
	_run = run
	_rng.seed = hash("course %d" % level.number)
	var names: Array[String] = []
	for kind: String in level.place.obstacles:
		for i in level.place.obstacles[kind]:
			names.append(kind)
	for side: float in [1.0, -1.0]:
		_fill(names, side, level.length)


static func find(kind: String) -> ObstacleDef:
	return load("res://obstacles/data/%s.tres" % kind)


## Something was hit. On a friend's computer Replay calls this.
func strike(number: int, at: Vector3, is_mine: bool) -> void:
	var bill := things[number].def.bill
	if is_mine and bill:
		paid += bill
	struck.emit(number, at, is_mine)


## How far to the side of the road's middle a driver should aim to miss what is ahead.
func gap_beside(at: Vector3, way: float) -> float:
	var aside := at.x - Hill.road_x(at.z)
	var nearest := LOOK_AHEAD
	var aim := 0.0
	for thing in things:
		var ahead := (thing.global_position.z - at.z) * way
		var lane := thing.global_position.x - Hill.road_x(thing.global_position.z)
		if ahead > 1.0 and ahead < nearest and absf(lane) < Hill.TRACK and absf(lane - aside) < TIGHT:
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


func _put(def: ObstacleDef, z: float) -> void:
	var way := 1.0 if _rng.randf() < 0.5 else -1.0
	match def.moves:
		ObstacleDef.Moves.TRAPS:
			traps.append(Trap.new(def, z, way, _rng.randf() * def.period))
			add_child(traps[-1])
		ObstacleDef.Moves.CROSSES:
			var runner := Crosser.new(def)
			runner.wait(z, way)
			_add(runner)
			if def.companion:
				var shopper := Shopper.new(find(def.companion))
				shopper.follow(runner)
				shopper.carts = [_run.player, _run.rival]
				_add(shopper)
		ObstacleDef.Moves.ROLLS:
			var roller := Roller.new(def)
			roller.wait(z, way)
			_add(roller)
		ObstacleDef.Moves.SWINGS:
			var swing := LogSwing.new(def)
			swing.hang(z, _rng.randf() * TAU)
			_add(swing)
			add_child(LogFrame.new(z))
		_:
			var thing := Obstacle.new(def)
			var x := _rng.randf_range(-LANE, LANE)
			thing.stand(Hill.road_x(z) + x, z, _rng.randf_range(-0.5, 0.5) + (PI / 2.0 * way if def.gets_up else 0.0))
			_add(thing)


func _add(thing: Obstacle) -> void:
	var number := things.size()
	things.append(thing)
	thing.struck.connect(func(at: Vector3, cart: Cart) -> void: strike(number, at, cart == _run.player))
	add_child(thing)


func _physics_process(delta: float) -> void:
	for trap in traps:
		trap.show_at(_run.clock, delta)
	if not decides or _run.phase not in [CrashRun.Phase.RIDE, CrashRun.Phase.CRASH, CrashRun.Phase.SCAVENGE]:
		return
	var carts: Array[Cart] = [_run.player, _run.rival]
	for thing in things:
		var gap := INF
		for cart in carts:
			gap = minf(gap, cart.global_position.distance_to(thing.global_position))
		thing.step(delta, gap)
	if _run.phase == CrashRun.Phase.RIDE:
		for trap in traps:
			for cart in carts:
				trap.hurt(cart, _run.clock)
