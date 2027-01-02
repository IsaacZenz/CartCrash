class_name Theatre
extends CanvasLayer
## Shows a recording over the whole screen, with keys to stop it, slow it down and look from somewhere else.

signal closed
## You want to keep this one, or not any more.
signal star_pressed

const PACES: Array[float] = [0.125, 0.25, 0.5, 1.0, 2.0, 4.0]
const PACE_NAMES: Array[String] = ["1/8 speed", "1/4 speed", "1/2 speed", "", "2x speed", "4x speed"]
const NORMAL := 3
const KEYS: Array[String] = ["Space: pause", "R: from the start", "Left: slower", "Right: faster", "C: other camera",
	"F: star, so it stays", "Mouse: look around", "Wheel: zoom", "W A S D: fly the free camera",
	"E and Q: fly up and down", "Shift: fly faster", "H: hide the words", "Esc: leave"]

var _projector: Projector
var _length := 0
var _views := {}
var _view := ""
var _pace := NORMAL
var _is_over := false
var _is_starred := false
## Every word on the screen.
var _words := Words.layer()
var _screen := SubViewportContainer.new()
var _title := SignLook.title(24)
var _time := SignLook.title(20)
var _hints := KeyHints.new()
var _news := NewsSlip.new()
var _keys := KeyList.new()


func _init() -> void:
	# Over the menus.
	layer = 4
	visible = false


func _ready() -> void:
	set_process_input(false)
	set_process(false)
	_screen.stretch = true
	_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_screen)
	add_child(_words)
	var board := SignBoard.new(true, 4)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 0)
	rows.add_child(_title)
	rows.add_child(_time)
	board.add_child(rows)
	Spots.put(_words, board, Control.PRESET_TOP_LEFT)
	Spots.put(_words, _news, Control.PRESET_CENTER_TOP)
	Spots.put(_words, _hints, Control.PRESET_CENTER_BOTTOM)
	_words.add_child(_keys)
	_keys.fill(KEYS)


func open(tape: Tape, is_starred: bool) -> void:
	_length = tape.about.length
	_title.text = tape.about.title
	_pace = NORMAL
	_is_over = false
	_projector = Projector.new(tape)
	_projector.ended.connect(_on_ended)
	_screen.add_child(_projector)
	_views = _projector.views()
	_view = _views.keys()[0]
	_words.visible = true
	visible = true
	set_process_input(true)
	set_process(true)
	show_star(is_starred)


func close() -> void:
	if not visible:
		return
	visible = false
	set_process_input(false)
	set_process(false)
	# Gives the pointer back.
	_projector.rig.look.use(false)
	_projector.set_pace(1.0)
	Engine.time_scale = 1.0
	_screen.remove_child(_projector)
	_projector.queue_free()
	_projector = null
	closed.emit()


func show_star(is_starred: bool) -> void:
	_is_starred = is_starred
	_say_keys()


func tell(words: String) -> void:
	_news.tell(words, 2.5 * Engine.time_scale)


func _process(_delta: float) -> void:
	var now := "%s / %s" % [_clock_words(_projector.player.clock), _clock_words(_length)]
	var state := "The end" if _is_over else "Paused" if _projector.is_paused else PACE_NAMES[_pace]
	_time.text = now + ("     " + state if state else "")


## Nothing behind it gets the keys or the mouse, but F11 still works, and Tab is only looked at.
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.physical_keycode == KEY_F11:
		return
	get_viewport().set_input_as_handled()
	if event is InputEventMouse:
		_projector.push_input(event)
	elif event is InputEventKey and event.pressed and not event.is_echo():
		_press(event.physical_keycode)


func _press(key: Key) -> void:
	match key:
		KEY_SPACE:
			if _is_over:
				_rewind()
			else:
				_projector.pause(not _projector.is_paused)
		KEY_R:
			_rewind()
		KEY_LEFT:
			_set_pace(_pace - 1)
		KEY_RIGHT:
			_set_pace(_pace + 1)
		KEY_C:
			_next_view()
		KEY_F:
			star_pressed.emit()
		KEY_H:
			_words.visible = not _words.visible
		KEY_ESCAPE:
			# Without this the rest of this press would go on in a theatre that is gone.
			close.call_deferred()
	_say_keys()


func _rewind() -> void:
	_is_over = false
	_projector.rewind()


func _set_pace(number: int) -> void:
	_pace = clampi(number, 0, PACES.size() - 1)
	_projector.set_pace(PACES[_pace])


func _next_view() -> void:
	var names := _views.keys()
	_view = names[(names.find(_view) + 1) % names.size()]
	_projector.rig.chosen = _views[_view]


func _on_ended() -> void:
	_is_over = true
	_say_keys()


func _say_keys() -> void:
	var still := _is_over or _projector.is_paused
	var play := "Space: watch again" if _is_over else "Space: play" if still else "Space: pause"
	var star := "F: take the star off" if _is_starred else "F: star it"
	var first: Array[String] = [play, "R: from the start", "Left: slower", "Right: faster"]
	var second: Array[String] = ["C: camera (%s)" % _view, star, "Esc: leave"]
	if _view == "free":
		second.insert(1, "W A S D: fly")
	_hints.say(KeyHints.GAP.join(first) + "\n" + KeyHints.GAP.join(second))


static func _clock_words(milliseconds: float) -> String:
	var seconds := int(milliseconds / 1000.0)
	return "%d:%02d" % [seconds / 60, seconds % 60]
