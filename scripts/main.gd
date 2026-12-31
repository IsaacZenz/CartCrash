extends Node3D
## Runs a duel: crash, patch up what is left, and go again until a Little Guy loses for good.

enum Phase { READY, RIDE, CRASH, RESULT }

const START_Z := 84.0
const START_SPEED := 6.0
const RIDE_LIMIT := 16.0
const CRASH_TIME := 5.5
## How long the ready screen looks at each cart, in seconds.
const LOOK_TIME := 3.5

## The rival is good as new each run. That is a "for now" decision, so K switches it
## while playing: on means the rival comes back as battered as you left it.
var rival_keeps_damage := false

var phase := Phase.READY
var player: Cart
var rival: Cart
var arena: Node3D
var layout_name := "Soapbox"
var rival_name := ""

var _rng := RandomNumberGenerator.new()
var _clock := 0.0
var _slow_for := 0.0
var _shake := 0.0
var _orbit := 0.0
var _rival_aim := 0.0
var _focus := Vector3.ZERO
var _watched: Ragdoll
var _build: Array[Dictionary] = []
var _rival_build: Array[Dictionary] = []
var _rival_new: Array[Dictionary] = []
var _run := 1
var _beaten := 0
var _camera := Camera3D.new()
var _hud := Hud.new()
var _sounds := Sounds.new()
## Filled in only when a test drives the game. See test_runner.gd.
var test: TestRunner


func _ready() -> void:
	_rng.randomize()
	_build_world()
	add_child(_sounds)
	add_child(_hud)
	test = TestRunner.from_command_line(self)
	if test:
		add_child(test)
		_rng.seed = test.first_seed
		seed(test.first_seed)
	_start_over()


func _build_world() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -40, 0)
	sun.light_energy = 0.85
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	add_child(sun)
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("4f9fe0")
	sky.sky_horizon_color = Color("cfe9f5")
	sky.ground_horizon_color = Color("cfe9f5")
	sky.ground_bottom_color = Color("8fc07a")
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.42
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	add_child(Hill.new())
	_camera.fov = 68.0
	_camera.far = 400.0
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_camera)


#region Rounds

## A new rival and a clean cart.
func _start_over() -> void:
	_build = PartCatalog.fresh_build(layout_name)
	_beaten = 0
	_next_rival()


func _next_rival() -> void:
	var other := PartCatalog.rival_build(_rng)
	if test and test.mirror:
		other = {name = layout_name, build = PartCatalog.fresh_build(layout_name)}
	rival_name = other.name
	_rival_build = other.build
	_rival_new = other.build
	_run = 1
	_new_run("")


## Called after a result. Broken parts stay broken, so carts get stranger every run.
func advance() -> void:
	var won := _won()
	var patched := PartCatalog.patch_up(player, true, _rng)
	_build = patched.build
	var note := "Patched with: " + ", ".join(patched.notes)
	if won:
		_beaten += 1
		_next_rival()
		_hud.set_note(note)
		return
	if rival_keeps_damage:
		_rival_build = PartCatalog.patch_up(rival, false, _rng).build
	else:
		_rival_build = _rival_new
	_run += 1
	_new_run(note)


## Losing both Little Guys in one crash counts for nobody, and is run again.
func _won() -> bool:
	return player.has_little_guy and not rival.has_little_guy


func _new_run(note: String) -> void:
	if arena:
		arena.queue_free()
	arena = Node3D.new()
	add_child(arena)
	Engine.time_scale = 1.0
	_slow_for = 0.0
	_shake = 0.0
	_watched = null
	_clock = 0.0
	player = _place(_build, 1.0, Color("3f7fe0"), Color("a8713f"))
	rival = _place(_rival_build, -1.0, Color("d5483e"), Color("8a5a86"))
	_rival_aim = _rng.randf_range(-0.9, 0.9) if not (test and test.mirror) else -test.aim
	phase = Phase.READY
	_hud.show_ready(_run, _beaten, note)
	_hud.set_rival_rule(rival_keeps_damage)
	_move_camera(1.0, true)


func _place(build: Array[Dictionary], side: float, shirt: Color, trim: Color) -> Cart:
	var cart := Cart.new(build, shirt, trim)
	var x := _rng.randf_range(-2.5, 2.5) if side < 0.0 and not (test and test.mirror) else 0.0
	var z := START_Z * side
	var slope := atan2(Hill.height(x, z + 1.0) - Hill.height(x, z - 1.0), 2.0)
	cart.position = Vector3(x, Hill.height(x, z) + 0.6, z)
	cart.basis = Basis(Vector3.RIGHT, -slope) * Basis(Vector3.UP, 0.0 if side > 0.0 else PI)
	cart.freeze = true
	cart.crashed.connect(_on_crashed)
	cart.part_broke.connect(_on_part_broke)
	cart.rider_lost.connect(_on_rider_lost)
	cart.arm_lost.connect(_on_arm_lost)
	arena.add_child(cart)
	return cart


func start_ride() -> void:
	phase = Phase.RIDE
	_clock = 0.0
	_hud.show_ride()
	for cart: Cart in [player, rival]:
		cart.freeze = false
		cart.launch(START_SPEED)
	_move_camera(1.0, true)


func _finish() -> void:
	var crashed := phase == Phase.CRASH
	phase = Phase.RESULT
	_hud.show_result(crashed, player.has_little_guy, not rival.has_little_guy, _run, player.condition())
	_sounds.play("win" if _won() else "lose", -6.0)
	if test:
		test.round_finished(crashed)

#endregion

#region Every frame

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.is_echo():
		return
	match event.physical_keycode:
		KEY_SPACE, KEY_ENTER:
			if phase == Phase.READY:
				start_ride()
			elif phase == Phase.RESULT:
				advance()
		KEY_R:
			_start_over()
		KEY_K:
			rival_keeps_damage = not rival_keeps_damage
			_hud.set_rival_rule(rival_keeps_damage)
		KEY_1, KEY_2, KEY_3:
			if phase == Phase.READY or phase == Phase.RESULT:
				layout_name = PartCatalog.LAYOUT_NAMES[event.physical_keycode - KEY_1]
				_start_over()
		KEY_F11:
			var full := get_window().mode == Window.MODE_FULLSCREEN
			get_window().mode = Window.MODE_WINDOWED if full else Window.MODE_FULLSCREEN
		KEY_ESCAPE:
			get_tree().quit()


func _physics_process(delta: float) -> void:
	_clock += delta
	if phase == Phase.READY or phase == Phase.RESULT:
		return
	if test:
		player.steer = test.steer_player(player, rival)
	else:
		var left := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
		var right := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
		player.steer = float(right) - float(left)
		player.braking = Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)
	rival.steer = steer_toward(rival, player, _rival_aim)
	if phase == Phase.RIDE and _clock > RIDE_LIMIT:
		_finish()
	elif phase == Phase.CRASH and _clock > CRASH_TIME:
		_finish()


## Steers one cart at another. `miss` shifts the aim sideways, in metres.
static func steer_toward(cart: Cart, target: Cart, miss: float) -> float:
	var to := cart.to_local(target.global_position + Vector3(miss, 0, 0))
	if to.z > -2.0:
		return 0.0
	return clampf(atan2(to.x, -to.z) * 5.0, -1.0, 1.0)


func _process(delta: float) -> void:
	var real := delta / Engine.time_scale
	if _slow_for > 0.0:
		_slow_for -= real
		# Hold the slow motion, then ease back to full speed.
		Engine.time_scale = clampf(remap(_slow_for, 0.7, 0.0, 0.16, 1.0), 0.16, 1.0)
	_shake = move_toward(_shake, 0.0, real * 1.3)
	_move_camera(real)
	_hud.set_speed(player.linear_velocity.length(), phase == Phase.RIDE)
	_sounds.set_rumble(player.linear_velocity.length() if phase == Phase.RIDE else 0.0)


func _move_camera(delta: float, snap := false) -> void:
	var from := player.get_global_transform_interpolated() if not snap else player.global_transform
	var want: Vector3
	var look: Vector3
	if phase == Phase.READY:
		_show_off_carts(delta)
		return
	if phase == Phase.RIDE:
		var ahead := -from.basis.z
		ahead.y *= 0.6
		want = from.origin - ahead.normalized() * 6.4 + Vector3.UP * 3.3
		look = from.origin + ahead * 7.0 + Vector3.UP * 0.9
		_focus = look
		_camera.position = want if snap else _camera.position.lerp(want, 1.0 - exp(-delta * 9.0))
	else:
		var target := from.origin
		var apart := player.global_position.distance_to(rival.global_position)
		if apart < 14.0:
			target = target.lerp(rival.get_global_transform_interpolated().origin, 0.5)
		var back := clampf(5.0 + apart * 0.45, 6.5, 10.0)
		if _watched and _clock > 0.5:
			back = 4.2
			if _view_blocked(target):
				_orbit += delta * 2.2
			target = _watched.torso.get_global_transform_interpolated().origin
		_focus = _focus.lerp(target, 1.0 - exp(-delta * 4.0))
		look = _focus + Vector3.UP * 0.4
		_orbit += delta * 0.22
		want = _focus + Vector3(cos(_orbit) * back, 1.0 + back * 0.32, sin(_orbit) * back)
		_camera.position = _camera.position.lerp(want, 1.0 - exp(-delta * 3.5))
	var floor_y := Hill.height(_camera.position.x, _camera.position.z) + 1.0
	_camera.position.y = maxf(_camera.position.y, floor_y)
	_camera.look_at(look)
	var jolt := _shake * _shake
	_camera.rotation += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * jolt * 0.05


## True when a cart or loose part stands between the camera and what it is watching.
func _view_blocked(target: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(_camera.position, target + Vector3.UP * 0.3, 2 | 4)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Circles your cart, then the rival's, so you can see what you are up against.
func _show_off_carts(delta: float) -> void:
	_orbit += delta * 0.5
	var mine := fmod(_clock, LOOK_TIME * 2.0) < LOOK_TIME
	var cart := player if mine else rival
	var center := cart.global_position + Vector3.UP * 0.6
	# Swings around the front corner, where the damage and the weapons are.
	var angle := cart.global_rotation.y + PI + 0.7 * sin(_orbit) + 0.35
	_camera.position = center + Vector3(sin(angle) * 5.4, 1.9, cos(angle) * 5.4)
	_camera.position.y = maxf(_camera.position.y, Hill.height(_camera.position.x, _camera.position.z) + 0.8)
	_camera.look_at(center)
	_hud.name_cart("Your cart" if mine else "Their cart", cart.condition())

#endregion

#region Crash effects

func _on_crashed(at: Vector3, strength: float) -> void:
	_shake = minf(_shake + strength * 0.06, 1.0)
	_sounds.play("boom", linear_to_db(clampf(strength / 12.0, 0.15, 1.0)))
	if phase != Phase.RIDE or strength < 2.0:
		return
	phase = Phase.CRASH
	_clock = 0.0
	_slow_for = 1.7
	Engine.time_scale = 0.16
	# Start the crash view from whichever side the camera is already nearer to.
	_orbit = 0.5 if _camera.position.x >= at.x else PI - 0.5
	_hud.show_crash()
	_burst(at, Color("efe3c8"), 46, 7.0, 0.32)


func _on_part_broke(at: Vector3, color: Color) -> void:
	_burst(at, color, 9, 5.0, 0.13)
	_sounds.play("crack%d" % randi_range(1, 3), randf_range(-9.0, -3.0))


func _on_rider_lost(cart: Cart, is_little_guy: bool, ragdoll: Ragdoll) -> void:
	if is_little_guy:
		_sounds.play("yelp", -4.0)
		if cart == player or not _watched or not _watched.is_little:
			_watched = ragdoll
		_hud.show_knockout(cart == player)
	elif not _watched:
		_watched = ragdoll


func _on_arm_lost(at: Vector3) -> void:
	_sounds.play("pop")
	_burst(at, Color("fbf7ea"), 10, 4.0, 0.09)
	_hud.show_arm()


func _burst(at: Vector3, color: Color, amount: int, speed: float, size: float) -> void:
	var puff := CPUParticles3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * size
	mesh.material = Looks.paint(color)
	puff.mesh = mesh
	puff.amount = amount
	puff.one_shot = true
	puff.explosiveness = 1.0
	puff.lifetime = 1.1
	puff.direction = Vector3.UP
	puff.spread = 85.0
	puff.initial_velocity_min = speed * 0.4
	puff.initial_velocity_max = speed
	puff.angular_velocity_max = 400.0
	puff.scale_amount_curve = Curve.new()
	puff.scale_amount_curve.add_point(Vector2(0, 1))
	puff.scale_amount_curve.add_point(Vector2(1, 0))
	puff.position = at
	puff.finished.connect(puff.queue_free)
	arena.add_child(puff)
	puff.emitting = true

#endregion
