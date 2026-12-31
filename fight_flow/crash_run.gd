class_name CrashRun
extends Node3D
## One trip down the hill: two carts, one crash. Everything that belongs to the run is a
## child of this node, so removing it cleans up the whole mess.

signal crash_started(at: Vector3)
signal finished(crashed: bool)

enum Phase { READY, RIDE, CRASH, RESULT }

const START_Z := 84.0
const START_SPEED := 6.0
const RIDE_LIMIT := 16.0
const CRASH_TIME := 5.5
## A softer touch than this (m/s) doesn't count as the crash.
const REAL_CRASH := 2.0

var phase := Phase.READY
## Seconds since this phase began.
var clock := 0.0
var player: Cart
var rival: Cart
## Scrap the rival is carrying.
var cargo: CargoLoad
var player_pilot: Pilot
var rival_pilot: Pilot


## `rival_x` is how far to the side the rival starts, in metres.
func _init(player_plan: Array[PlannedPart], rival_plan: Array[PlannedPart], rival_x: float) -> void:
	# Steering has to be decided before the carts move in the same step.
	process_physics_priority = -2
	player = Cart.new(player_plan, "blue", Color("a8713f"))
	rival = Cart.new(rival_plan, "red", Color("7d6f78"))
	_place(player, 0.0, START_Z, 0.0)
	_place(rival, rival_x, -START_Z, PI)


func start_ride() -> void:
	_enter(Phase.RIDE)
	for cart: Cart in [player, rival]:
		cart.freeze = false
		cart.launch(START_SPEED)


## Losing both Little Guys in one crash counts for nobody, and is run again.
func is_won() -> bool:
	return player.has_little_guy() and not rival.has_little_guy()


func _place(cart: Cart, x: float, z: float, facing: float) -> void:
	cart.position = Vector3(x, Hill.height(x, z) + 0.6, z)
	cart.basis = Basis(Vector3.RIGHT, Hill.slope(x, z)) * Basis(Vector3.UP, facing)
	cart.freeze = true
	cart.crashed.connect(_on_hit)
	add_child(cart)


func _enter(next: Phase) -> void:
	phase = next
	clock = 0.0


func _physics_process(delta: float) -> void:
	clock += delta
	if phase == Phase.READY or phase == Phase.RESULT:
		return
	player_pilot.drive(player)
	rival_pilot.drive(rival)
	if phase == Phase.RIDE and clock > RIDE_LIMIT:
		_finish(false)
	elif phase == Phase.CRASH and clock > CRASH_TIME:
		_finish(true)


func _finish(crashed: bool) -> void:
	_enter(Phase.RESULT)
	finished.emit(crashed)


func _on_hit(at: Vector3, strength: float) -> void:
	if phase == Phase.RIDE and strength >= REAL_CRASH:
		_enter(Phase.CRASH)
		crash_started.emit(at)
