class_name CameraRig
extends Node3D
## Owns the camera, picks the view for the moment, and adds the shake.

signal showing(cart: Cart, is_mine: bool)

const SHAKE_FADE := 1.3
const MOST_SHAKE := 0.05

## V switches this. It stays how you left it from run to run.
var is_first_person := false
var look := MouseLook.new()
var foot := FootView.new(look)

var _run: CrashRun
var _shake := 0.0
var _camera := Camera3D.new()
var _showcase := ShowcaseView.new()
var _chase := ChaseView.new(look)
var _crash := CrashView.new(look)
var _first_person := FirstPersonView.new()
var _seat := "driver"
var _view: CameraView = _showcase


func _ready() -> void:
	_camera.near = 0.05
	_camera.far = 400.0
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_camera)
	add_child(look)
	_showcase.showing.connect(func(cart: Cart, is_mine: bool) -> void: showing.emit(cart, is_mine))


## `seat` is the kind of rider you are: "driver" or "passenger".
func follow(run: CrashRun, seat: String) -> void:
	_run = run
	_shake = 0.0
	_seat = seat
	_first_person.start_run(seat)
	run.crash_started.connect(func(at: Vector3) -> void: _crash.start(_camera, at))
	for cart: Cart in [run.player, run.rival]:
		cart.crashed.connect(_on_hit)
		cart.rider_lost.connect(_on_rider_lost)
	snap()


func switch_view() -> void:
	is_first_person = not is_first_person
	snap()


## Takes the screen back after another camera had it.
func take_over() -> void:
	_camera.make_current()
	snap()


## Jumps straight to where the camera should be.
func snap() -> void:
	_move(1.0, true)


func _process(delta: float) -> void:
	var real := delta / Engine.time_scale
	_shake = move_toward(_shake, 0.0, real * SHAKE_FADE)
	_move(real, false)


func _move(delta: float, snapping: bool) -> void:
	var next := _pick_view()
	if next != _view:
		_view.leave()
		_view = next
	look.use(_view in [_chase, _crash, foot])
	look.glide_zoom(delta)
	_camera.fov = FirstPersonView.NORMAL_FIELD
	_view.move(_camera, _run, delta, snapping)
	if _run.phase != CrashRun.Phase.READY:
		var jolt := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1))
		_camera.rotation += jolt * _shake * _shake * MOST_SHAKE


func _pick_view() -> CameraView:
	if _run.phase == CrashRun.Phase.READY:
		return _showcase
	if _run.phase == CrashRun.Phase.SCAVENGE:
		var me := _run.crowd.find("blue", _seat)
		if me:
			foot.is_first_person = is_first_person
			foot.watch(me, _run.crowd.fallen[_run.crowd.walkers.find(me)])
			return foot
	if is_first_person and not _first_person.is_over():
		return _first_person
	return _chase if _run.phase == CrashRun.Phase.RIDE else _crash


func _on_hit(_at: Vector3, strength: float) -> void:
	_shake = minf(_shake + strength * 0.06, 1.0)


func _on_rider_lost(cart: Cart, _is_little_guy: bool, ragdoll: Ragdoll) -> void:
	var is_mine := cart == _run.player
	_crash.consider(ragdoll, is_mine)
	if is_mine:
		_first_person.thrown(ragdoll)
