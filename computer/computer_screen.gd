class_name ComputerScreen
extends SubViewport
## What the old computer shows: a saver until someone sits down, and then the next rival's cart, with
## WARNING and a red picture of what is dangerous about it.

const PICTURE := Vector2i(640, 480)
const DESKTOP := Color("0a7a7a")
const GREY := Color("c3c3c3")
const LIGHT := Color("ffffff")
const SHADOW := Color("6e6e6e")
const TITLE := Color("10107e")
const SAVER_SPEED := Vector2(70, 52)
## Seconds of loading, and how often WARNING blinks each second.
const LOADING := 0.7
const BLINKS := 1.6
const BLOCKS := 12

var stage := RivalStage.new()

var _saver := ColorRect.new()
var _saver_words := _words("WHO IS NEXT?", 38, Color("4be36a"))
var _desk := ColorRect.new()
var _loading := HBoxContainer.new()
var _view := TextureRect.new()
var _warning := _words("", 30, DangerIcon.RED)
var _icon := DangerIcon.new(150)
## Below the other one, when a roof covers the Little Guy.
var _roof := DangerIcon.new(84)
var _is_on := false
var _clock := 0.0
var _way := Vector2.ONE


func _init() -> void:
	size = PICTURE
	disable_3d = true
	add_child(stage)
	_add_desk()
	_saver.color = Color.BLACK
	_saver.size = PICTURE
	_saver.add_child(_saver_words)
	_saver_words.position = Vector2(90, 120)
	add_child(_saver)


## `trick` is from LevelCarts.
func show_rival(plan: Array[PlannedPart], trick: String, context: RunContext) -> void:
	stage.show_cart(plan, context)
	_icon.show_trick(trick)
	_roof.show_trick("roof" if trick != "roof" and CartCover.has_roof(plan) else "none")
	_warning.text = "WARNING" if trick else "CLEAR"
	_warning.add_theme_color_override("font_color", DangerIcon.RED if trick else DangerIcon.SAFE)


func switch_on(is_on: bool) -> void:
	_is_on = is_on
	_clock = 0.0
	_saver.visible = not is_on
	stage.run(is_on)


## Draws nothing when nobody is near.
func rest(is_resting: bool) -> void:
	render_target_update_mode = SubViewport.UPDATE_DISABLED if is_resting else SubViewport.UPDATE_ALWAYS


func _process(delta: float) -> void:
	_clock += delta
	if not _is_on:
		_bounce(delta)
		return
	var is_loading := _clock < LOADING
	_loading.visible = is_loading
	for i in BLOCKS:
		_loading.get_child(i).modulate.a = float(_clock / LOADING * BLOCKS > i)
	_view.visible = not is_loading
	# The word blinks. The picture stays, so you can always see what it is.
	_warning.visible = not is_loading and (not _is_warning() or fmod(_clock * BLINKS, 1.0) < 0.7)
	_icon.visible = not is_loading
	_roof.visible = not is_loading


func _is_warning() -> bool:
	return _warning.text == "WARNING"


func _bounce(delta: float) -> void:
	var at := _saver_words.position + SAVER_SPEED * _way * delta
	var room := Vector2(PICTURE) - _saver_words.size
	for axis in 2:
		if at[axis] < 0.0 or at[axis] > room[axis]:
			_way[axis] = -_way[axis]
	_saver_words.position = at.clamp(Vector2.ZERO, room)


func _add_desk() -> void:
	_desk.color = DESKTOP
	_desk.size = PICTURE
	add_child(_desk)
	var window := _panel(Rect2(14, 14, 612, 412), true)
	_desk.add_child(window)
	var bar := ColorRect.new()
	bar.color = TITLE
	bar.position = Vector2(5, 5)
	bar.size = Vector2(602, 30)
	window.add_child(bar)
	var title := _words("RIVAL.EXE", 20, LIGHT)
	title.position = Vector2(8, 2)
	bar.add_child(title)
	for i in 3:
		var button := _panel(Rect2(524 + i * 25, 4, 23, 22), true)
		bar.add_child(button)
		var sign := _words(["_", "o", "x"][i], 16, Color.BLACK)
		sign.position = Vector2(6, -2)
		button.add_child(sign)
	_add_view(window)
	_add_warning(window)
	_add_bar()


func _add_view(window: Control) -> void:
	var frame := _panel(Rect2(12, 44, 408, 356), false)
	window.add_child(frame)
	var back := ColorRect.new()
	back.color = RivalStage.BACK
	back.position = Vector2(4, 4)
	back.size = Vector2(400, 348)
	frame.add_child(back)
	_view.texture = stage.get_texture()
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_view.position = Vector2(0, 6)
	_view.size = Vector2(RivalStage.PICTURE * 2)
	back.add_child(_view)
	_loading.position = Vector2(106, 160)
	_loading.add_theme_constant_override("separation", 4)
	for i in BLOCKS:
		var block := ColorRect.new()
		block.color = Color("3a5bd9")
		block.custom_minimum_size = Vector2(12, 22)
		_loading.add_child(block)
	back.add_child(_loading)


func _add_warning(window: Control) -> void:
	var frame := _panel(Rect2(430, 44, 170, 356), false)
	window.add_child(frame)
	var back := ColorRect.new()
	back.color = Color.BLACK
	back.position = Vector2(4, 4)
	back.size = Vector2(162, 348)
	frame.add_child(back)
	_warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_warning.position = Vector2(0, 28)
	_warning.size = Vector2(162, 40)
	back.add_child(_warning)
	for icon: Array in [[_icon, Vector2(6, 78)], [_roof, Vector2(39, 246)]]:
		icon[0].position = icon[1]
		back.add_child(icon[0])


func _add_bar() -> void:
	var bar := _panel(Rect2(-3, 440, 646, 44), true)
	_desk.add_child(bar)
	var start := _panel(Rect2(8, 6, 96, 29), true)
	bar.add_child(start)
	var words := _words("CRASH", 18, Color.BLACK)
	words.position = Vector2(17, 1)
	start.add_child(words)
	var time := _panel(Rect2(548, 6, 84, 29), false)
	bar.add_child(time)
	var clock := _words("4:59 PM", 15, Color.BLACK)
	clock.position = Vector2(10, 3)
	time.add_child(clock)


## A grey box that stands out, or is pressed in.
func _panel(where: Rect2, is_raised: bool) -> Control:
	var box := ColorRect.new()
	box.color = GREY
	box.position = where.position
	box.size = where.size
	var far := where.size - Vector2.ONE * 2.0
	for edge: Array in [[Rect2(0, 0, where.size.x, 2), true], [Rect2(0, 0, 2, where.size.y), true],
			[Rect2(0, far.y, where.size.x, 2), false], [Rect2(far.x, 0, 2, where.size.y), false]]:
		var line := ColorRect.new()
		line.color = LIGHT if edge[1] == is_raised else SHADOW
		line.position = edge[0].position
		line.size = edge[0].size
		box.add_child(line)
	return box


static func _words(text: String, letters: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", SignLook.text_font())
	label.add_theme_font_size_override("font_size", letters)
	label.add_theme_color_override("font_color", color)
	return label
