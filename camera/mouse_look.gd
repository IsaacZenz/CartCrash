class_name MouseLook
extends Node
## Lets you look around with the mouse and zoom with its wheel, in the third person views.
## It only adds up what the mouse did. The views use that to place the camera.

## Radians for each pixel the mouse moves.
const TURN_SPEED := 0.0023
const LOWEST := deg_to_rad(-25.0)
const HIGHEST := deg_to_rad(50.0)
## Each wheel click multiplies the distance by this, or divides by it.
const ZOOM_CLICK := 0.88
const NEAREST := 0.5
const FARTHEST := 2.5
const ZOOM_GLIDE := 12.0

## How far you have turned away from the normal view, in radians.
var turn := 0.0
var tilt := 0.0
## 1 is the normal distance and 2 is twice as far. It stays how you left it.
var zoom := 1.0
## How far you can look up and down. A view that changes these puts them back.
var lowest := LOWEST
var highest := HIGHEST

var _wanted_zoom := 1.0
var _is_wanted := false
var _is_paused := false
var _is_on := false


## The rig says whether the view in use can look around.
func use(is_wanted: bool) -> void:
	_is_wanted = is_wanted
	_update()


## Gives the pointer back while a box on screen needs it.
func pause(is_paused: bool) -> void:
	_is_paused = is_paused
	_update()


## True while the mouse belongs to the game and not to a box on the screen.
func is_on() -> bool:
	return _is_on


func face_front() -> void:
	turn = 0.0
	tilt = 0.0


func has_turned() -> bool:
	return turn != 0.0 or tilt != 0.0


## The turn to give a view that would normally face `ahead`.
func turned(ahead: Vector3) -> Basis:
	var side := ahead.cross(Vector3.UP).normalized()
	return Basis(Vector3.UP, turn) * Basis(side, -tilt)


func glide_zoom(delta: float) -> void:
	zoom = lerpf(zoom, _wanted_zoom, CameraView.glide(ZOOM_GLIDE, delta))


func _unhandled_input(event: InputEvent) -> void:
	if not _is_on:
		return
	if event is InputEventMouseMotion:
		turn = wrapf(turn - event.screen_relative.x * TURN_SPEED, -PI, PI)
		tilt = clampf(tilt + event.screen_relative.y * TURN_SPEED, lowest, highest)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_wanted_zoom = maxf(_wanted_zoom * ZOOM_CLICK, NEAREST)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_wanted_zoom = minf(_wanted_zoom / ZOOM_CLICK, FARTHEST)


## Touches the pointer only when something changed, because other screens use it too.
func _update() -> void:
	var is_on := _is_wanted and not _is_paused
	if is_on != _is_on:
		_is_on = is_on
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if is_on else Input.MOUSE_MODE_VISIBLE
