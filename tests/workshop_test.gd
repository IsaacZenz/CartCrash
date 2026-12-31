class_name WorkshopTest
extends Node
## Builds with a pretend mouse and keyboard, and checks what came of it.
## godot --headless --fixed-fps 60 -- --workshop
## With a screen, --shots=/some/folder also saves pictures.

var _game: Node
var _shots := ""
var _failed := 0


static func from_command_line(game: Node) -> WorkshopTest:
	return WorkshopTest.new(game) if "--workshop" in OS.get_cmdline_user_args() else null


func _init(game: Node) -> void:
	_game = game
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			_shots = arg.get_slice("=", 1)


func follow(_run: CrashRun) -> void:
	pass


func _ready() -> void:
	await _wait(5)
	_game.open_build()
	# With a screen, this is also when the parts list gets its pictures.
	await _wait(80 if _shots else 10)
	RenderingServer.render_loop_enabled = false
	await _shoot("start")
	await _check_parts_list()
	await _check_keys()
	await _check_placing()
	await _check_moving()
	await _check_warnings()
	await _check_done()
	print("WORKSHOP " + ("%d checks failed" % _failed if _failed else "all good"))
	get_tree().quit(mini(_failed, 1))


func _check_parts_list() -> void:
	await _key(KEY_E)
	await _shoot("parts")
	_expect(not _shop()._builder.has_control, "E opens the parts list")
	await _key(KEY_ESCAPE)
	_expect(_shop()._builder.has_control, "Esc closes the parts list")


func _check_keys() -> void:
	await _key(KEY_SPACE)
	await _key(KEY_R)
	_expect(_game.run.phase == CrashRun.Phase.READY and _game.build.is_open(), "ride keys do nothing here")
	await _key(KEY_ESCAPE)
	_expect(not _shop()._builder.has_control, "Esc frees the mouse")
	await _click(MOUSE_BUTTON_LEFT)
	_expect(_shop()._builder.has_control, "a click takes it back")


func _check_placing() -> void:
	var before := _plan().size()
	_shop()._on_part_picked("tractor_tire")
	await _look(Vector3(3.2, 0, 0.6), Vector3(0.8, 0.0, 0.0))
	await _shoot("holding_wheel")
	_expect(_hands().problem == "", "a wheel fits on the side: " + _hands().problem)
	await _click(MOUSE_BUTTON_LEFT)
	_expect(_plan().size() == before + 1, "left click sticks it on")
	_expect(is_equal_approx(_plan()[-1].at.x, 1.01 - Placement.SINK), "it touches the side")
	await _key(KEY_Z)
	_expect(_plan().size() == before, "Z takes it off again")
	_shop()._on_part_picked("spike")
	await _look(Vector3(0.6, 0, -4.2), Vector3(0.3, 0.26, -1.66))
	await _click(MOUSE_BUTTON_LEFT)
	_expect((Basis.from_euler(_plan()[-1].tilt).z - Vector3.BACK).length() < 0.1, "a spike points away")
	await _click(MOUSE_BUTTON_RIGHT)
	_expect(_hands().held.is_empty(), "right click empties your hands")
	await _shoot("spiked")
	await _click(MOUSE_BUTTON_RIGHT)
	_expect(not _hands().held.is_empty(), "right click picks a part up")
	await _key(KEY_X)
	_expect(_plan().size() == before, "X throws it away")


func _check_moving() -> void:
	var guy := PlanTree.find_type(_plan(), "little_guy")
	var before := _plan()[guy].at
	await _look(Vector3(2.4, 0, 0.4), before)
	await _click(MOUSE_BUTTON_RIGHT)
	_expect(_hands().held.parts.size() == 2, "a seat is picked up with whoever sits on it")
	await _look(Vector3(2.4, 0, -1.6), Vector3(0.0, 0.11, -1.0))
	await _wheel(6)
	await _shoot("moving_seat")
	_expect(_hands().problem == "", "the seat fits in front: " + _hands().problem)
	await _click(MOUSE_BUTTON_LEFT)
	guy = PlanTree.find_type(_plan(), "little_guy")
	_expect(_plan()[guy].at.z < before.z - 0.5, "the Little Guy moved with his seat")
	_expect(absf(_plan()[guy].tilt.y - PI / 2.0) < 0.01, "scrolling turned him sideways")
	var size := _plan().size()
	await _look(Vector3(2.4, 0, -1.6), _plan()[guy].at)
	await _key(KEY_X)
	_expect(_plan().size() == size, "nobody can be thrown away")


func _check_warnings() -> void:
	_expect(not CartCheck.of(_plan()).is_unbalanced, "the starting cart is balanced")
	_shop()._on_part_picked("pole")
	await _look(Vector3(0.5, 0, -4.4), Vector3(0.0, 0.0, -1.65))
	await _click(MOUSE_BUTTON_LEFT)
	var tip := _plan()[-1].at + Vector3(0, 0.07, -0.9)
	_shop()._on_part_picked("counterweight")
	await _look(Vector3(2.0, 0, -4.4), tip)
	await _shoot("overloading")
	for i in 3:
		await _look(Vector3(2.0, 0, -4.4), tip + Vector3(0, 0, i * 0.5))
		await _click(MOUSE_BUTTON_LEFT)
	await _click(MOUSE_BUTTON_RIGHT)
	var check := CartCheck.of(_plan())
	_expect(check.is_unbalanced and "Front-heavy" in check.warnings[0], "weight on a long pole is front-heavy")
	_expect(not check.overloaded.is_empty(), "the pole is overloaded")
	await _look(Vector3(4.0, 0, -4.0), Vector3(0, 0, -1.5))
	await _shoot("front_heavy")


func _check_done() -> void:
	var size := _plan().size()
	await _key(KEY_ENTER)
	await _wait(3)
	_expect(not _game.build.is_open() and _game.run.player.parts.size() == size, "Enter puts the cart on the hill")
	await _wait(60)
	await _shoot("ready")


func _shop() -> Workshop:
	return _game.build.workshop


func _hands() -> Hands:
	return _shop()._hands


func _plan() -> Array[PlannedPart]:
	return _shop().plan


func _expect(is_true: bool, what: String) -> void:
	print(("ok      " if is_true else "FAILED  ") + what)
	_failed += int(not is_true)


## Stands somewhere and looks at a spot on the cart, measured from the middle of the deck.
func _look(from: Vector3, at: Vector3) -> void:
	_shop()._builder.position = from
	_shop()._builder.velocity = Vector3.ZERO
	_shop()._builder.reset_physics_interpolation()
	await _wait(2)
	var camera := _shop()._builder.camera
	camera.look_at(_shop().cart.to_global(at))
	await _wait(3)


func _click(button: MouseButton) -> void:
	await _press_and_release(InputEventMouseButton.new(), "button_index", button)


func _key(key: Key) -> void:
	await _press_and_release(InputEventKey.new(), "physical_keycode", key)


func _wheel(steps: int) -> void:
	for i in steps:
		await _click(MOUSE_BUTTON_WHEEL_UP)


func _press_and_release(event: InputEvent, what: String, value: int) -> void:
	event.set(what, value)
	for is_down: bool in [true, false]:
		event = event.duplicate()
		event.pressed = is_down
		get_viewport().push_input(event)
	await _wait(4)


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
