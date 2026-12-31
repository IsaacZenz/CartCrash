extends Node3D
## Starts the game and connects its pieces. It should stay short: anything with rules of
## its own belongs in another file.

var duel := Duel.new()
var progress := Progress.new(duel)
var run: CrashRun
var camera := CameraRig.new()
var online := Online.new(duel)
var build := BuildTime.new(online, duel.shop)
var door := FrontDoor.new(online)
var pause := PauseSwitch.new(online)

## One of these takes over when its flag is on the command line.
var _tests: Array[Script] = [
	TestRunner, OnlineTest, WorkshopTest, RideTest, ShopTest, SwivelTest, HarmTest,
	UnlockTest, SpecialTest, BaseTest, PurseTest, FootTest, MenuTest, SteeringTest,
<<<<<<< HEAD
	BoosterTest, TriggerTest, SeatTest, SaveTest, JunkTest, PartTest, GadgetTest, MountTest, WeaponTest,
=======
	BoosterTest, TriggerTest, SeatTest, SaveTest, JunkTest, PartTest, GadgetTest, MountTest, CrewTest,
>>>>>>> 5dbaf01
]
var _controls := Controls.new()
var _effects := CrashEffects.new()
var _hud := Hud.new()
var _scavenge_hud := ScavengeHud.new()
var _feet := LocalFeet.new(camera)
var _triggers := TriggerKeys.new(online)
var _keys := HostKeys.new(self, _controls)
var _crew := CrewChanges.new(self, _hud)
var _earnings: Earnings
## Only set when a test plays the game.
var _test: Node


func _ready() -> void:
	duel.rng.randomize()
	var screens: Array[Node] = [_hud, _scavenge_hud, _triggers, door, pause]
	for node: Node in [Daylight.new(), Hill.new(), camera, _effects, _feet, online, _controls] + screens + [build]:
		add_child(node)
	build.changed.connect(progress.save)
	build.finished.connect(_on_built)
	build.opened.connect(func() -> void:
		run.player.visible = false
		_hud.visible = false)
	_controls.pause_pressed.connect(pause.open)
	pause.exit_pressed.connect(_on_exit)
	pause.switched.connect(_on_pause_switched)
	_controls.view_switched.connect(camera.switch_view)
	camera.showing.connect(_hud.name_cart)
	_connect_online()
	for kind: Script in _tests:
		_test = kind.from_command_line(self) if not _test else _test
	if _test:
		SaveSlot.folder = "user://test_saves/"
		door.saves = false
		add_child(_test)
		start_over()
	else:
		SaveSlot.adopt_old()
		progress.begin(SaveSlot.new(SaveSlot.SOLO), false)
		online.casting.pick(PersonFile.load_last())
		go_home()


## A clean cart and a new rival.
func start_over() -> void:
	duel.start_over()
	begin_run()


## Back to the start menu, with your last saved game behind it.
func go_home(news := "") -> void:
	build.close()
	duel.cast = online.casting.roster.cast()
	progress.reload()
	begin_run()
	door.open(news)


## Opens the workshop for the cart you will ride next.
func open_build() -> void:
	build.open(duel.player_plan)


func next_run() -> void:
	duel.next_run(run)
	begin_run()


func start_ride() -> void:
	run.start_ride()


func switch_rival_rule() -> void:
	duel.rival_keeps_damage = not duel.rival_keeps_damage
	_hud.show_rival_rule(duel.rival_keeps_damage)


func _connect_online() -> void:
	online.show.feet = _feet.input
	_controls.online_pressed.connect(door.panel.toggle)
	door.panel.switched.connect(func(is_open: bool) -> void:
		camera.look.pause(is_open)
		if is_open:
			build.let_go())
	online.casting.changed.connect(_crew.update)
	door.switched.connect(_on_door_switched)
	door.game_chosen.connect(_on_game_chosen)
	door.entered.connect(_on_entered)
	online.run_ready.connect(_on_friends_run)
	online.went_home.connect(go_home)
	online.show.compared.connect(func(same: int, runs: int) -> void:
		_hud.tell_tally(same, runs, online.connection.delay()))


## Another trip with the carts as they are now.
func begin_run() -> void:
	_show(duel.make_run())
	online.share(run, duel)


## Swaps in a run, whether it is ours or a friend's.
func _show(next: CrashRun) -> void:
	build.close()
	_hud.visible = not door.is_open()
	if run:
		run.queue_free()
	run = next
	add_child(run)
	run.started.connect(camera.snap)
	run.my_seat = online.casting.my_seat()
	run.feet.driver = _feet.input
	_earnings = Earnings.new(run, duel.shop, null if online.is_guest() else progress)
	_feet.follow(run)
	_scavenge_hud.follow(run, duel.shop, online.is_guest())
	_effects.follow(run)
	_triggers.follow(run)
	camera.follow(run)
	camera.take_over()
	_hud.follow(run, duel, online.is_guest())
	if _test:
		_test.follow(run)


func _on_built(plan: Array[PlannedPart]) -> void:
	duel.player_plan = plan
	begin_run()


func _on_door_switched(is_open: bool) -> void:
	if is_open:
		pause.close()
		build.close()
	camera.look.pause(is_open)
	build.hold_back(is_open)
	_hud.visible = not is_open and not build.is_open()


func _on_pause_switched(is_open: bool) -> void:
	camera.look.pause(is_open)
	build.hold_back(is_open)


func _on_game_chosen(slot: SaveSlot, is_new: bool) -> void:
	progress.begin(slot, is_new)
	begin_run()


func _on_entered() -> void:
	if not online.is_guest():
		open_build()
	elif run is not ReplayRun:
		_hud.wait_for_host()


func _on_exit() -> void:
	var was_guest := online.is_guest()
	online.leave()
	# A guest is sent home by leaving.
	if not was_guest:
		progress.save_after(run)
		go_home()


func _on_friends_run(friends_run: ReplayRun) -> void:
	door.panel.close()
	_show(friends_run)
