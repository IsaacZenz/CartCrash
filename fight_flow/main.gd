extends Node3D
## Starts the game and connects its pieces. It should stay short: anything with rules of
## its own belongs in another file.

var duel := Duel.new()
var run: CrashRun

var _controls := Controls.new()
var _camera := CameraRig.new()
var _effects := CrashEffects.new()
var _hud := Hud.new()
## Only set when a test plays the game.
var _test: TestRunner


func _ready() -> void:
	duel.rng.randomize()
	for node: Node in [Daylight.new(), Hill.new(), _camera, _effects, _hud, _controls]:
		add_child(node)
	_controls.go.connect(_on_go)
	_controls.start_over.connect(start_over)
	_controls.cart_picked.connect(_on_cart_picked)
	_controls.rival_rule_switched.connect(_on_rival_rule_switched)
	_controls.view_switched.connect(_camera.switch_view)
	_camera.showing.connect(_hud.name_cart)
	_test = TestRunner.from_command_line(self)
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
	_camera.snap()


func _begin_run() -> void:
	if run:
		run.queue_free()
	run = duel.make_run()
	add_child(run)
	_effects.follow(run)
	_camera.follow(run)
	_hud.follow(run, duel)
	if _test:
		_test.follow(run)


func _on_go() -> void:
	if run.phase == CrashRun.Phase.READY:
		start_ride()
	elif run.phase == CrashRun.Phase.RESULT:
		next_run()


func _on_cart_picked(index: int) -> void:
	if run.phase == CrashRun.Phase.READY or run.phase == CrashRun.Phase.RESULT:
		duel.cart_name = StarterCarts.NAMES[index]
		start_over()


func _on_rival_rule_switched() -> void:
	duel.rival_keeps_damage = not duel.rival_keeps_damage
	_hud.show_rival_rule(duel.rival_keeps_damage)
