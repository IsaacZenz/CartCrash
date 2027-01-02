class_name PretendPlayer
extends Node
## A pretend mouse and keyboard for tests, and a way to say what was wrong.
## With a screen, --shots=/some/folder also saves pictures.

var _game: Node
var _shots := ""
var _failed := 0


func _init(game: Node) -> void:
	_game = game
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			_shots = arg.get_slice("=", 1)


func follow(_run: CrashRun) -> void:
	pass


## Who is on your cart.
func _cast() -> Array[String]:
	return _game.run.context.crew.cast


## Of the run that is on now.
func _ground() -> Ground:
	return _game.run.context.ground


func _finish(title: String) -> void:
	print(title + " " + ("%d checks failed" % _failed if _failed else "all good"))
	get_tree().quit(mini(_failed, 1))


func _expect(is_true: bool, what: String) -> void:
	print(("ok      " if is_true else "FAILED  ") + what)
	_failed += int(not is_true)


func _click(button: MouseButton) -> void:
	await _press_and_release(InputEventMouseButton.new(), "button_index", button)


func _key(key: Key) -> void:
	await _press_and_release(InputEventKey.new(), "physical_keycode", key)


func _hold_key(key: Key, is_down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = is_down
	Input.parse_input_event(event)


func _wheel(steps: int) -> void:
	for i in steps:
		await _click(MOUSE_BUTTON_WHEEL_UP)


## Clicks a button on the screen.
func _click_on(button: Button) -> void:
	for is_down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = button.get_global_rect().get_center()
		event.global_position = event.position
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = is_down
		get_viewport().push_input(event, true)
	await _wait(4)


func _press_and_release(event: InputEvent, what: String, value: int) -> void:
	event.set(what, value)
	for is_down: bool in [true, false]:
		event = event.duplicate()
		event.pressed = is_down
		get_viewport().push_input(event)
	await _wait(4)


## Removes a cart, and whoever and whatever came off, so the next one starts on an empty road.
func _clear_road(carts: Array) -> void:
	for node in _game.get_children():
		if node in carts or node is Debris or node is LimpBody:
			node.queue_free()


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame
		await get_tree().process_frame


func _shoot(title: String) -> void:
	if not _shots:
		return
	# Drawing is off in between, which is much faster without a graphics card. It needs --fixed-fps.
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_shots.path_join(title + ".png"))
	RenderingServer.render_loop_enabled = false
