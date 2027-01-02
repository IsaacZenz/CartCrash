class_name TriggerTest
extends PretendBuilder
## Puts a control panel and boosters on a cart with a pretend mouse, and fires them with the
## number keys.
## godot --headless --fixed-fps 60 -- --triggers

const STOOL_AT := BoosterTest.STOOL_AT
const REAR := BoosterTest.REAR
const KINDS := BoosterTest.KINDS


static func from_command_line(game: Node) -> TriggerTest:
	return TriggerTest.new(game) if "--triggers" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	await _check_workshop()
	await _check_ride()
	_finish("TRIGGERS")


func _check_workshop() -> void:
	RichShop.fill(_game.duel.shop)
	_game.duel.player_plan = StarterCarts.plan("Box")
	_game.open_build()
	await _wait(160 if _shots else 10)
	RenderingServer.render_loop_enabled = false
	var panel := _shop()._panel
	panel.open()
	panel._tabs.open(panel._branches[ShopPanel.FAMILIES.keys().find(PartDef.Family.BOOSTERS)])
	await _wait(4)
	await _shoot("boosters_in_shop")
	panel.close()
	_shop().edit_wanted.emit(["add", "stool", STOOL_AT, Vector3.ZERO, _plan()[0].id])
	await _wait(4)
	_shop()._on_part_picked("control_panel")
	await _look(Vector3(2.6, 0, 0.8), Vector3(0, 0.05, 0.2))
	_expect("seat" in _hands().problem, "pointing at the floor says it needs a seat: " + _hands().problem)
	# Over the side board, at the edge of the stool.
	await _look(Vector3(2.6, 0, 0.8), STOOL_AT + Vector3.UP * 0.15)
	_expect(_hands().problem == "", "the stool will do: " + _hands().problem)
	await _click(MOUSE_BUTTON_LEFT)
	_expect(ControlSeat.find(_plan()) >= 0 and _hands().held.is_empty(), "a click puts it there")
	await _shoot("panel")
	_shop()._on_part_picked("rocket_engine")
	await _look(Vector3(0.6, 0, 4.2), Vector3(0, 0.0, 1.66))
	_expect(_hands().problem == "" or "Too heavy" in _hands().problem, "a rocket on the rear: " + _hands().problem)
	await _shoot("rocket_in_hand")
	_hands().put_back()
	for kind in KINDS:
		_shop()._on_part_picked(kind)
		await _look(Vector3(2.6, 0, 3.0), Vector3(3.6, 0.2, -3))
		await _shoot("holding_" + kind)
		_hands().put_back()
	for i in 2:
		_shop().edit_wanted.emit(["add", KINDS[i], REAR + Vector3(i * 0.7 - 0.35, 0, 0), Vector3.ZERO, _plan()[2].id])
	await _look(Vector3(2.6, 0, 4.2), Vector3(0, 0.3, 0.9))
	await _shoot("on_the_rear")


func _check_ride() -> void:
	_game.build.finish()
	await _wait(5)
	var run: CrashRun = _game.run
	var list: TriggerList = _game._triggers._list
	_expect(list.visible and list._rows.get_child_count() == 2, "the list shows both")
	await _key(KEY_1)
	_expect(run.blue.triggers.state(run.blue.triggers.all()[0]) == CartTriggers.State.READY, "nothing fires too early")
	await _shoot("ready")
	_game.start_ride()
	await _wait(60)
	await _key(KEY_1)
	_expect(run.blue.boosters.left(run.blue.triggers.all()[0]) > 0.0, "1 fires the first")
	await _wait(12)
	await _shoot("firing")
	await _key(KEY_KP_2)
	_expect(run.blue.boosters.left(run.blue.triggers.all()[1]) > 0.0, "and 2 on the number pad the second")
	await _wait(30)
	await _shoot("second")
	_expect(not run.fire(Teams.BLUE, "passenger", 1) and not run.fire(Teams.BLUE, "driver", 99), "nonsense does nothing")
