class_name TapeList
extends VBoxContainer
## The part of the start menu with your recorded crashes. The star in front of one keeps it.

signal picked(path: String)
signal closed

const WIDE := 500
const TALL := 380
const MONTHS: Array[String] = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

var _about := Words.on_paper(16)
var _rows := VBoxContainer.new()
var _scroll := ScrollContainer.new()
var _back := Words.button("Back", func() -> void: closed.emit(), 28)


func _init() -> void:
	visible = false
	add_theme_constant_override("separation", 14)
	_scroll.custom_minimum_size = Vector2(WIDE, TALL)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 8)
	_scroll.add_child(_rows)
	for row: Control in [Words.title(36, "Replays"), _about, _scroll, _back]:
		add_child(row)


func open() -> void:
	visible = true
	refresh()
	_back.grab_focus()


func refresh() -> void:
	if not visible:
		return
	for row in _rows.get_children():
		_rows.remove_child(row)
		row.queue_free()
	var paths := TapeShelf.paths()
	_scroll.visible = not paths.is_empty()
	_about.text = "Your last %d crashes, and the ones with a star." % TapeShelf.KEPT
	if paths.is_empty():
		_about.text = "Every crash is recorded. Go and have one!"
	for path in paths:
		_rows.add_child(_make_row(path))


func _make_row(path: String) -> Control:
	var about := TapeShelf.read_about(path)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var star := StarButton.new(TapeShelf.is_starred(path))
	star.pressed.connect(func() -> void:
		TapeShelf.switch_star(path)
		refresh())
	row.add_child(star)
	var watch := Words.button(describe(about), func() -> void: picked.emit(path), 16)
	watch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	watch.alignment = HORIZONTAL_ALIGNMENT_LEFT
	watch.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	watch.disabled = not Tape.is_playable(about)
	row.add_child(watch)
	return row


## Such as "Farmland, round 2 of 5", and below it how it ended and when.
static func describe(about: Dictionary) -> String:
	if not about.has_all(["game", "title", "result", "when"]):
		return "This recording is broken."
	var title := "%s\n" % about.title
	if not Tape.is_playable(about):
		return title + "From version %s, so it can't play in %s. Sorry!" % [about.game, Tape.version_now()]
	return title + "%s  %s" % [about.result, _when(about.when)]


## On the clock of this computer.
static func _when(seconds: float) -> String:
	var shift: int = Time.get_time_zone_from_system().bias * 60
	var at := Time.get_datetime_dict_from_unix_time(int(seconds) + shift)
	var hour := (int(at.hour) + 11) % 12 + 1
	return "(%s %d, %d:%02d %s)" % [MONTHS[at.month - 1], at.day, hour, at.minute, "AM" if at.hour < 12 else "PM"]
