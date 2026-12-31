extends Node3D
## Starts the game and connects its pieces. It should stay short: anything with rules of
## its own belongs in another file.

## Seconds before a result can be left, so that a last jump doesn't skip it.
const BREATHER := 0.8

var duel := Duel.new()
var run: CrashRun
var camera := CameraRig.new()
var online := Online.new(duel)
var build := BuildTime.new(online, duel.shop)

var _controls := Controls.new()
var _effects := CrashEffects.new()
var _hud := Hud.new()
var _scavenge_hud := ScavengeHud.new()
var _feet := LocalFeet.new(camera)
var _panel := OnlinePanel.new()
## Only set when a test plays the game.
var _test: Node


func _ready() -> void:
	duel.rng.randomize()
	var screens: Array[Node] = [_hud, _scavenge_hud, _panel]
	for node: Node in [Daylight.new(), Hill.new(), camera, _effects, _feet, online, _controls] + screens + [build]:
		add_child(node)
	_controls.go.connect(_on_go)
	_controls.enough.connect(_on_enough)
	_controls.start_over.connect(_on_start_over)
	_controls.build.connect(_on_build)
	build.finished.connect(_on_built)
	_controls.rival_rule_switched.connect(_on_rival_rule_switched)
	_controls.view_switched.connect(camera.switch_view)
	camera.showing.connect(_hud.name_cart)
	_connect_online()
	for kind: Script in [TestRunner, OnlineTest, WorkshopTest, RideTest, ShopTest, FootTest]:
		_test = kind.from_command_line(self) if not _test else _test
	if _test:
		add_child(_test)
	else:
		build.changed.connect(_save)
		ShopFile.load_into(duel.shop)
	start_over()
	_open_saved_cart()


## A clean cart and a new rival.
func start_over() -> void:
	duel.start_over()
	_begin_run()


## Opens the workshop for the cart you will ride next.
func open_build() -> void:
	run.player.visible = false
	_hud.visible = false
	build.open(duel.player_plan)


func next_run() -> void:
	duel.next_run(run)
	_begin_run()


func start_ride() -> void:
	run.start_ride()


func _connect_online() -> void:
	online.show.feet = _feet.input
	_controls.online_pressed.connect(_panel.toggle)
	_panel.switched.connect(func(is_open: bool) -> void:
		camera.look.pause(is_open)
		if is_open:
			build.let_go())
	_panel.host_pressed.connect(online.host)
	_panel.join_pressed.connect(online.join)
	_panel.leave_pressed.connect(online.leave)
	online.said.connect(_panel.say)
	online.crew_changed.connect(_on_crew_changed)
	online.run_ready.connect(_on_friends_run)
	online.went_home.connect(_on_went_home)


## Tests play with plain carts and build for themselves.
func _open_saved_cart() -> void:
	if not _test:
		duel.player_plan = CartFile.load_or(duel.player_plan)
		_begin_run()
		open_build()


func _begin_run() -> void:
	_show(duel.make_run())
	online.share(run, duel)


## Swaps in a run, whether it is ours or a friend's.
func _show(next: CrashRun) -> void:
	build.close()
	_hud.visible = true
	if run:
		run.queue_free()
	run = next
	add_child(run)
	run.started.connect(camera.snap)
	run.feet.driver = _feet.input
	run.crowd.banked.connect(_on_banked)
	_feet.follow(run)
	_scavenge_hud.follow(run, duel.shop, online.is_guest())
	_effects.follow(run)
	camera.follow(run, "passenger" if online.is_guest() else "driver")
	camera.take_over()
	_hud.follow(run, duel, online.is_guest())
	if _test:
		_test.follow(run)


func _on_go() -> void:
	if online.is_guest():
		return
	if run.phase == CrashRun.Phase.READY:
		start_ride()
	elif run.phase == CrashRun.Phase.RESULT and run.clock > BREATHER:
		next_run()
		open_build()


func _on_build() -> void:
	if not online.is_guest() and run.phase == CrashRun.Phase.READY:
		open_build()


func _on_built(plan: Array[PlannedPart]) -> void:
	duel.player_plan = plan
	_begin_run()


func _on_start_over() -> void:
	if not online.is_guest():
		start_over()
		open_build()


func _on_enough() -> void:
	if not online.is_guest() and run.phase == CrashRun.Phase.SCAVENGE:
		run.scavenge.finish()


func _on_banked(team: String, _bodies: Array, amount: Dictionary, perfect: String) -> void:
	if team == "blue":
		duel.shop.earn(amount, perfect)
		if not _test and not online.is_guest():
			ShopFile.save(duel.shop)


func _save(plan: Array[PlannedPart]) -> void:
	CartFile.save(plan)
	ShopFile.save(duel.shop)


func _on_rival_rule_switched() -> void:
	if not online.is_guest():
		duel.rival_keeps_damage = not duel.rival_keeps_damage
		_hud.show_rival_rule(duel.rival_keeps_damage)


## A friend who joins during a ride gets on at the next run.
func _on_crew_changed(size: int) -> void:
	duel.crew = size
	var was_building := build.is_open()
	if was_building:
		duel.player_plan = build.plan_now()
	_panel.close()
	_hud.tell_news("Your friend is in!" if size > 1 else "You're riding alone again.")
	if run.phase == CrashRun.Phase.READY:
		_begin_run()
	if was_building:
		open_build()


func _on_friends_run(friends_run: ReplayRun) -> void:
	_panel.close()
	_show(friends_run)


func _on_went_home(reason: String) -> void:
	if run is ReplayRun:
		ShopFile.load_into(duel.shop)
		start_over()
		_open_saved_cart()
	_panel.say(reason)
