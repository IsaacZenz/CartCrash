class_name HudPictures
extends PretendBuilder
## Takes pictures of the words on the screen at each moment of a game, to look at.
## xvfb-run godot --resolution 1920x1080 --fixed-fps 60 -- --hud-pictures --shots=/tmp/pictures


static func from_command_line(game: Node) -> HudPictures:
	return HudPictures.new(game) if "--hud-pictures" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	seed(6)
	_game.duel.rng.seed = 6
	await _wait(5)
	RenderingServer.render_loop_enabled = false
	await _show_workshop()
	await _show_ride()
	await _show_scavenging()
	get_tree().quit()


func _show_workshop() -> void:
	_game.duel.shop.pile = {"cash": 80, "wood": 23, "metal": 10}
	_game.open_build()
	await _wait(10)
	await _look(Vector3(-2.6, 0, 3.4), Vector3(0.6, 0.2, -0.4))
	await _shoot("1_workshop")
	_shop()._on_part_picked("tractor_tire")
	await _look(Vector3(3.2, 0, 0.6), Vector3(0.8, 0.0, 0.0))
	await _shoot("2_holding")
	_hold_key(KEY_TAB, true)
	await _wait(3)
	await _shoot("2_tab")
	_hold_key(KEY_TAB, false)
	await _key(KEY_X)
	await _look(Vector3(2.7, 0, 2.2), Workshop.STAND + Vector3(0, 0.3, 0))
	await _shoot("3_stand")
	await _add_boosters()
	await _key(KEY_F)
	_shop()._on_part_picked("fridge")
	await _look(Vector3(3.2, 0, 2.6), Vector3(0.95, 0.0, 0.9))
	await _shoot("3_trouble")
	await _key(KEY_F)
	await _shoot("3_trouble_closed")
	await _key(KEY_F)
	SignRoot.chosen = "Extra large"
	await _shoot("3_trouble_extra_large")
	SignRoot.chosen = "Normal"
	await _key(KEY_F)
	_hands().put_back()
	_game.build.finish()


func _add_boosters() -> void:
	RichShop.fill(_game.duel.shop)
	_shop().edit_wanted.emit(["add", "stool", BoosterTest.STOOL_AT, Vector3.ZERO, _plan()[0].id])
	await _wait(4)
	_shop()._on_part_picked("control_panel")
	await _look(Vector3(2.6, 0, 0.8), BoosterTest.STOOL_AT + Vector3.UP * 0.15)
	await _click(MOUSE_BUTTON_LEFT)
	for i in 2:
		var spot := BoosterTest.REAR + Vector3(i * 0.7 - 0.35, 0, 0)
		_shop().edit_wanted.emit(["add", BoosterTest.KINDS[i], spot, Vector3.ZERO, _plan()[2].id])
	await _wait(4)
	_game.duel.shop.pile = {"cash": 60, "wood": 23, "metal": 10, "electrical": 3}


func _show_ride() -> void:
	await _wait(20)
	await _shoot("4_ready")
	_game.run.pilots.blue = AimingPilot.new(_game.run.red, 0.0)
	_game.start_ride()
	await _wait(150)
	await _key(KEY_1)
	await _wait(25)
	await _shoot("5_ride")
	while _game.run.phase != CrashRun.Phase.CRASH:
		await _wait(1)
	await _wait(70)
	await _shoot("5_zcrash")


func _show_scavenging() -> void:
	var run: CrashRun = _game.run
	while run.phase != CrashRun.Phase.SCAVENGE:
		await _wait(1)
	await _wait(10)
	var me: Scavenger = run.scavenge.people[0]
	me.walker.lose([] as Array[String])
	await _wait(400)
	var small: Array = run.scavenge.loot.all.filter(func(loot: Loot) -> bool:
		return loot.kind == Loot.Kind.SMALL and loot.is_free())
	await _stand_by(me, small[0].at())
	await _click(MOUSE_BUTTON_RIGHT)
	await _wait(20)
	await _stand_by(me, small[3].at())
	await _shoot("6_scavenging")
	await _stand_by(me, _ground().on_ground(ScrapBin.PLACES.blue.x + 1.8, ScrapBin.PLACES.blue.y))
	await _wait(10)
	await _shoot("7_bin")
	await _key(KEY_ENTER)
	await _wait(30)
	await _shoot("8_result")


func _stand_by(me: Scavenger, spot: Vector3) -> void:
	me.walker.position = _ground().on_ground(spot.x, spot.z + 0.5)
	me.walker.velocity = Vector3.ZERO
	me.walker.reset_physics_interpolation()
	await _wait(6)
