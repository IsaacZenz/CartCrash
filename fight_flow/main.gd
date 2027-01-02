extends Node3D
## Starts the game and connects its pieces. Anything with rules of its own belongs in another file.

var duel := Duel.new()
var progress := Progress.new(duel)
var run: CrashRun
var surroundings := Surroundings.new()
var camera := CameraRig.new()
var online := Online.new(duel)
var build := BuildTime.new(online, duel.shops)
var door := FrontDoor.new(online)
var pause := PauseSwitch.new(online)
var ceremony := Ceremony.new(duel, build)
var versus: VersusGame

var _controls := Controls.new()
var _effects := CrashEffects.new()
var _hud := Hud.new()
var _scavenge_hud := ScavengeHud.new()
var _feet := LocalFeet.new(camera)
var _triggers := TriggerKeys.new(online)
var _keys := HostKeys.new(self, _controls)
var _replays := BoxOffice.new(self, _controls)
var _crew := CrewChanges.new(self, _hud)
var _teacher := Teacher.new(build)
var _earnings: Earnings
## Only set when a test plays the game.
var _test: Node


func _ready() -> void:
	versus = VersusGame.new(self, _controls)
	PeopleShelf.fill()
	duel.rng.randomize()
	var screens: Array[Node] = [_hud, _scavenge_hud, _triggers, _teacher, door, pause, _replays]
	for node: Node in [surroundings, camera, _effects, _feet, online, _controls] + screens + [build, ceremony, versus]:
		add_child(node)
	build.changed.connect(func(plan: Array[PlannedPart]) -> void:
		if not versus.is_on():
			progress.save(plan))
	build.finished.connect(_on_built)
	build.opened.connect(func() -> void:
		run.mine().visible = false
		build.workshop.computer.show_rival(run)
		_hud.visible = false)
	_controls.pause_pressed.connect(pause.open)
	pause.exit_pressed.connect(leave_game)
	pause.switched.connect(_on_pause_switched)
	_controls.view_switched.connect(camera.switch_view)
	_connect_online()
	_test = AllTests.from_command_line(self)
	if _test:
		SaveSlot.use_test_files()
		door.saves = false
		add_child(_test)
		start_over()
	else:
		SaveSlot.adopt_old()
		KnownKeys.load_file()
		SignRoot.load_choice()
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
	versus.stop()
	duel.cast = online.casting.roster.cast()
	progress.reload()
	begin_run()
	door.open(news)


## Opens the workshop for the cart you will ride next.
func open_build() -> void:
	build.open({Teams.BLUE: duel.player_plan})


func next_run() -> void:
	duel.next_run(run)
	progress.save_journey()
	begin_run()


func start_ride() -> void:
	run.start_ride()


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
	door.versus_chosen.connect(func() -> void:
		versus.start()
		begin_run())
	door.entered.connect(_on_entered)
	online.run_ready.connect(_on_friends_run)
	online.went_home.connect(go_home)
	online.show.compared.connect(func(same: int, runs: int) -> void:
		_hud.tell_tally(same, runs, online.connection.delay()))


## Another trip with the carts as they are now.
func begin_run() -> void:
	_show(versus.bout.make_run() if versus.bout.is_on else duel.make_run())
	online.share(run, duel)


## Swaps in a run, whether it is ours or a friend's.
func _show(next: CrashRun) -> void:
	build.close()
	_hud.visible = not door.is_open()
	if run:
		run.queue_free()
	run = next
	surroundings.refresh(run.context)
	build.context = run.context
	add_child(run)
	run.started.connect(camera.snap)
	run.my_seat = online.casting.my_seat()
	run.feet[Teams.mine][run.my_seat] = _feet.input
	var saves_to := null if online.is_guest() or run.setup.versus else progress
	_earnings = Earnings.new(run, duel.shop, saves_to, Teams.mine)
	_scavenge_hud.follow(run, duel.shop, online.is_guest())
	for each: Node in [_replays, _feet, _effects, _triggers, _teacher, camera]:
		each.follow(run)
	camera.take_over()
	versus.follow(run)
	_hud.follow(run, duel, online.is_guest())
	if ceremony.follow(run, online.is_guest()):
		_hud.visible = false
	if _test:
		_test.follow(run)


func _on_built(plan: Array[PlannedPart]) -> void:
	if versus.bout.is_on:
		versus.bout.plans = build.plans_now().duplicate()
	else:
		duel.player_plan = plan
	begin_run()
	run.add_child(SetOff.new(run))


func _on_door_switched(is_open: bool) -> void:
	if is_open:
		pause.close()
		build.close()
	camera.look.pause(is_open)
	build.hold_back(is_open)
	_hud.visible = not is_open and not build.is_open() and not ceremony.is_on()


func _on_pause_switched(is_open: bool) -> void:
	camera.look.pause(is_open)
	build.hold_back(is_open)


func _on_game_chosen(slot: SaveSlot, is_new: bool) -> void:
	versus.stop()
	progress.begin(slot, is_new)
	begin_run()


func _on_entered() -> void:
	if not online.is_guest():
		if not versus.is_on():
			open_build()
	elif run is not ReplayRun:
		_hud.wait_for_host()


## Back to the menu from inside a game, alone or with friends.
func leave_game() -> void:
	var was_guest := online.is_guest()
	online.leave()
	# A guest is sent home by leaving.
	if not was_guest:
		if not versus.is_on():
			progress.save_after(run)
		go_home()


func _on_friends_run(friends_run: ReplayRun) -> void:
	door.panel.close()
	_show(friends_run)
