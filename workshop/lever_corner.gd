class_name LeverCorner
extends Node3D
## Where building ends: anyone pulls the lever, and after a short countdown the cart is off. Anyone
## can stop that again. The host decides, so a friend's lever only moves once the host says so.

## Someone at this computer pulls the lever, or wants everyone to wait.
signal wanted(is_go: bool)
## The countdown started or stopped, because of this person.
signal counted(is_go: bool, person: String)
## The countdown ran out. Only the host listens to this.
signal ran_out

## Parts reach up to 7 metres in front of the middle of the cart. This is beyond the longest of them.
const PLACE := Vector3(2.0, 0, -8.4)
## Seconds from pulling the lever until building is over.
const COUNTDOWN := 3.0

var lever := StartLever.new()

var _builder: Builder
var _box := CountdownBox.new()
var _noise := AudioStreamPlayer.new()
var _is_counting := false
## In a versus match: your team is ready, and the other one isn't.
var _is_waiting := false
var _left := 0.0


func _init(builder: Builder) -> void:
	_builder = builder
	var here := Workshop.place_z()
	lever.position = PLACE + Vector3.UP * (Hill.height(PLACE.x, here + PLACE.z) - Hill.height(0, here))
	for node: Node in [lever, _box, _noise]:
		add_child(node)


## What E does here, or "".
func hint() -> String:
	var can_pull := _builder.has_control and not _is_counting and lever.is_close(_builder.global_position)
	if can_pull and _is_waiting:
		return "E: not ready after all"
	return "E: pull the lever to start" if can_pull else ""


func is_counting() -> bool:
	return _is_counting


## E was pressed. Returns false when you are nowhere near.
func use() -> bool:
	if not lever.is_close(_builder.global_position):
		return false
	wanted.emit(not _is_waiting)
	return true


## The lever stays down until the other team is ready too, or comes up again.
func wait(is_waiting: bool) -> void:
	if is_waiting != _is_waiting:
		_is_waiting = is_waiting
		lever.is_pulled = is_waiting
		lever.light(0)
		_play("thud" if is_waiting else "click")


## The host says that the countdown starts or stops, because of this person.
func count(is_go: bool, person: String) -> void:
	_is_counting = is_go
	_left = COUNTDOWN
	lever.is_pulled = is_go or _is_waiting
	lever.light(0)
	if is_go:
		_box.start(person)
		_play("thud")
	else:
		_box.stop(person)
		_play("click")
	counted.emit(is_go, person)


## Anyone can stop it from anywhere, also with a shop open. That is why this comes before all
## other keys.
func _input(event: InputEvent) -> void:
	if not _is_counting or event is not InputEventKey or not event.pressed or event.is_echo():
		return
	if event.physical_keycode == KEY_E and get_viewport().gui_get_focus_owner() is not LineEdit:
		wanted.emit(false)
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not _is_counting or _left <= 0.0:
		return
	var before := ceili(_left)
	_left -= delta
	var now := maxi(ceili(_left), 0)
	_box.show_number(now)
	lever.light(StartLever.LAMPS - now + 1)
	if now < before:
		_play("click")
	if _left <= 0.0:
		ran_out.emit()


func _play(sound: String) -> void:
	_noise.stream = load("res://sounds/%s.wav" % sound)
	_noise.play()
