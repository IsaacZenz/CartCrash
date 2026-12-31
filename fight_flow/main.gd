extends Node3D
## Starts the game and connects its pieces. It should stay short: anything with rules of
## its own belongs in another file.

var duel := Duel.new()
var run: CrashRun
var camera := CameraRig.new()
var online := Online.new(duel)

var _controls := Controls.new()
var _effects := CrashEffects.new()
var _hud := Hud.new()
var _panel := OnlinePanel.new()
## Only set when a test plays the game.
var _test: Node


func _ready() -> void:
	duel.rng.randomize()
	for node: Node in [Daylight.new(), Hill.new(), camera, _effects, _hud, online, _controls, _panel]:
		add_child(node)
	_controls.go.connect(_on_go)
	_controls.start_over.connect(_on_start_over)
	_controls.cart_picked.connect(_on_cart_picked)
	_controls.rival_rule_switched.connect(_on_rival_rule_switched)
	_controls.view_switched.connect(camera.switch_view)
	camera.showing.connect(_hud.name_cart)
	_connect_online()
	_test = TestRunner.from_command_line(self)
	if not _test:
		_test = OnlineTest.from_command_line(self)
	if _test:
		add_child(_test)
	start_over()


func start_over() -> void:
	duel.start_over()
	_begin_run()


func next_run() -> void:
	duel.next_run(run)
	_begin_run()


func start_ride() -> void:
	run.start_ride()


func _connect_online() -> void:
	_controls.online_pressed.connect(_panel.toggle)
	_panel.switched.connect(camera.look.pause)
	_panel.host_pressed.connect(online.host)
	_panel.join_pressed.connect(online.join)
	_panel.leave_pressed.connect(online.leave)
	online.said.connect(_panel.say)
	online.crew_changed.connect(_on_crew_changed)
	online.run_ready.connect(_on_friends_run)
	online.went_home.connect(_on_went_home)


func _begin_run() -> void:
	_show(duel.make_run())
	online.share(run, duel)


## Swaps in a run, whether it is ours or a friend's.
func _show(next: CrashRun) -> void:
	if run:
		run.queue_free()
	run = next
	add_child(run)
	run.started.connect(camera.snap)
	_effects.follow(run)
	camera.follow(run, "passenger" if online.is_guest() else "driver")
	_hud.follow(run, duel, online.is_guest())
	if _test:
		_test.follow(run)


func _on_go() -> void:
	if online.is_guest():
		return
	if run.phase == CrashRun.Phase.READY:
		start_ride()
	elif run.phase == CrashRun.Phase.RESULT:
		next_run()


func _on_start_over() -> void:
	if not online.is_guest():
		start_over()


func _on_cart_picked(index: int) -> void:
	if online.is_guest():
		return
	if run.phase == CrashRun.Phase.READY or run.phase == CrashRun.Phase.RESULT:
		duel.cart_name = StarterCarts.NAMES[index]
		start_over()


func _on_rival_rule_switched() -> void:
	if not online.is_guest():
		duel.rival_keeps_damage = not duel.rival_keeps_damage
		_hud.show_rival_rule(duel.rival_keeps_damage)


## A friend who joins during a ride gets on at the next run.
func _on_crew_changed(size: int) -> void:
	duel.crew = size
	_panel.close()
	_hud.tell_news("Your friend is in!" if size > 1 else "You're riding alone again.")
	if run.phase == CrashRun.Phase.READY:
		_begin_run()


func _on_friends_run(friends_run: ReplayRun) -> void:
	_panel.close()
	_show(friends_run)


func _on_went_home(reason: String) -> void:
	_panel.say(reason)
	if run is ReplayRun:
		start_over()
