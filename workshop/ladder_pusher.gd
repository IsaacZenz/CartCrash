class_name LadderPusher
extends Node3D
## Rolling the ladder around. You take hold of it, it stays in front of you while you walk and turn,
## and then you let go. Only one person can hold it, and the host says who.

## You want to take hold, or let go. `place` is where the ladder is now. See RollingLadder.
signal hold_wanted(wants: bool, place: Vector3)
## You rolled it here.
signal rolled(place: Vector3)

## How close it has to be to take hold, in metres.
const REACH := 2.3
## How fast you walk with it, and how fast it turns with you, in radians per second.
const PACE := 0.6
const TURN := 2.6

var ladder := RollingLadder.new()

var _builder: Builder
var _hands: Hands
var _hint := LadderHint.new()
var _noise := AudioStreamPlayer.new()
## Set from asking until you let go, because the host's answer takes a moment.
var _wants := false
var _is_holding := false
var _is_taken := false
## Where the ladder is as seen from you, which way you face with it, and where you were.
var _grip := Transform3D.IDENTITY
var _yaw := 0.0
var _was_at := Vector3.ZERO


func _init(builder: Builder, hands: Hands) -> void:
	_builder = builder
	_hands = hands
	for node: Node in [ladder, _hint, _noise]:
		add_child(node)


func is_holding() -> bool:
	return _is_holding


## E was pressed, or the mouse clicked. Returns false when it has nothing to do with the ladder.
func use() -> bool:
	if _wants:
		_let_go()
	elif _can_take():
		_wants = true
		hold_wanted.emit(true, ladder.place)
	else:
		return false
	return true


## A right click picks it up, like a part, and any click sets it down.
func is_called_by(event: InputEvent) -> bool:
	if event is not InputEventMouseButton or not event.pressed:
		return false
	if event.button_index not in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		return false
	return _wants or (event.button_index == MOUSE_BUTTON_RIGHT and _hands.held.is_empty() and _can_take())


## The host says who holds it, and where it is. `is_first` is for when you only just came in.
func hear(place: Vector3, is_mine: bool, is_taken: bool, is_first := false) -> void:
	_is_taken = is_taken and not is_mine
	if is_mine and _wants:
		if not _is_holding:
			_take_hold()
		return
	if is_taken and not is_mine:
		_wants = false
	_stop_holding()
	if is_first:
		ladder.put(place)
	else:
		ladder.glide_to(place)


func _take_hold() -> void:
	_is_holding = true
	# It may still be gliding to where a friend left it.
	ladder.put(ladder.place)
	rolled.emit(ladder.place)
	_builder.burden = PACE
	_builder.add_collision_exception_with(ladder)
	_yaw = _builder.camera.rotation.y
	_was_at = _builder.position
	_grip = _stance(_was_at, _yaw).affine_inverse() * ladder.transform
	_play("grab")


func _let_go() -> void:
	_wants = false
	_stop_holding()
	hold_wanted.emit(false, ladder.place)


func _stop_holding() -> void:
	if not _is_holding:
		return
	_is_holding = false
	_builder.burden = 1.0
	_builder.remove_collision_exception_with(ladder)
	_play("thud")


func _physics_process(delta: float) -> void:
	_hint.say(_words())
	if _is_holding:
		_roll(delta)
	elif ladder.carries(_builder.global_position):
		_ride_along.call_deferred(ladder.transform)


## You and the ladder move as one, so what stops the ladder stops you. Each way is tried by itself,
## and then it slides along the cart instead of sticking to it.
func _roll(delta: float) -> void:
	var before := ladder.place
	var is_stuck := not ladder.fits(before, _builder)
	var turned := rotate_toward(_yaw, _builder.camera.rotation.y, TURN * delta)
	if is_stuck or ladder.fits(_place_for(_was_at, turned), _builder):
		_yaw = turned
	var to := _builder.position
	for way: Vector3 in [to, Vector3(to.x, to.y, _was_at.z), Vector3(_was_at.x, to.y, to.z), _was_at]:
		if is_stuck or ladder.fits(_place_for(way, _yaw), _builder):
			to = way
			break
		to = _was_at
	_builder.position = Vector3(to.x, _builder.position.y, to.z)
	_was_at = _builder.position
	var place := _place_for(to, _yaw)
	if not place.is_equal_approx(before) and RollingLadder.makes_sense(place):
		ladder.put(place)
		rolled.emit(place)


## When a friend rolls the ladder with you on it, you come along.
func _ride_along(from: Transform3D) -> void:
	if not ladder.transform.is_equal_approx(from):
		_builder.position = ladder.transform * (from.affine_inverse() * _builder.position)


func _place_for(at: Vector3, yaw: float) -> Vector3:
	var there := _stance(at, yaw) * _grip
	return Vector3(there.origin.x, there.basis.get_euler().y, there.origin.z)


func _stance(at: Vector3, yaw: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), at)


## You have to look at it, from the ground.
func _can_take() -> bool:
	if _is_taken or not _builder.has_control or ladder.carries(_builder.global_position):
		return false
	var camera := _builder.camera
	var from := camera.global_position
	var to := from - camera.global_basis.z * REACH
	var query := PhysicsRayQueryParameters3D.create(from, to, Layers.CARTS | Layers.WALKERS, [_builder.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(query).get("collider") == ladder


func _words() -> String:
	if not _builder.has_control:
		return ""
	if _is_holding:
		return "Walk and turn to roll it     E or click: set it down"
	return "E or right click: roll the ladder     Walk up the steps to reach higher" if _can_take() else ""


func _play(sound: String) -> void:
	_noise.stream = load("res://sounds/%s.wav" % sound)
	_noise.volume_db = -10.0
	_noise.play()
