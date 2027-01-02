class_name HarmTest
extends PretendPlayer
## Checks that whatever does damage does it to everyone: your own cart and people, and people as
## well as parts.
## godot --headless --fixed-fps 60 -- --harm

const HEAD_HEIGHT := 0.95


static func from_command_line(game: Node) -> HarmTest:
	return HarmTest.new(game) if "--harm" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	seed(1)
	await _wait(5)
	RenderingServer.render_loop_enabled = false
	await _check_own_swing()
	await _check_seated()
	await _check_thrown()
	_finish("HARM")


## A pole that is swung all the way around meets the people behind it.
func _check_own_swing() -> void:
	var plan := StarterCarts.plan("Box")
	CrewSeats.fit(plan, 2)
	var cart := _put(SwivelTest.add_turret(plan), Vector3.ZERO)
	var pole := cart.parts[PlanTree.find_type(plan, "little_guy")]
	for part in cart.parts:
		pole = part if part.type == SwivelTest.POLE else pole
	var bumps := []
	cart.bumped.connect(func(_at: Vector3, speed: float) -> void: bumps.append([absf(pole.tilt.y), speed]))
	cart.crashed.connect(func(_at: Vector3, _speed: float) -> void: _expect(false, "this isn't a crash"))
	cart.lean_all(1.0)
	await _wait(25)
	_expect(bumps.is_empty() and absf(pole.tilt.y) > 0.9, "the way to the side is free: %.2f" % pole.tilt.y)
	for i in 8:
		cart.lean_all(1.0 if i % 2 == 0 else -1.0)
		await _wait(60 if i % 2 == 0 else 25)
	print("bumps at [angle, m/s]: ", bumps)
	_expect(bumps.size() > 0 and bumps[0][0] > PI / 2.0, "further around it hits our own cart")
	_expect(not cart.has_little_guy() or not cart.has_driver(), "and in the end someone of ours is off")
	_clear_road([cart])


## A saw at the height of a driver's back.
func _check_seated() -> void:
	for kind: String in ["pole", "saw_blade"]:
		var plan := StarterCarts.plan("Box")
		plan.append_array(PlannedPart.from_rows([[kind, Vector3(0, HEAD_HEIGHT, -2.6), 1]]))
		var target := _put(StarterCarts.plan("Box"), Vector3(0, 0, -4.2 - PartLibrary.find(kind).size.z / 2.0))
		var cart := _put(plan, Vector3.ZERO)
		var is_saw := kind == "saw_blade"
		for i in 60:
			cart.apply_central_force(Vector3(0, 0, -500))
			await _wait(1)
		_expect(target.has_driver() != is_saw, "%s: their driver is %s" % [kind, "on" if target.has_driver() else "off"])
		_expect(target.arms_off.is_empty() != is_saw, "arms gone: %s" % [target.arms_off])
		_clear_road([target, cart])
		await _wait(2)


## Someone lies against our own saw.
func _check_thrown() -> void:
	var plan := StarterCarts.plan("Box")
	plan.append_array(PlannedPart.from_rows([["big_saw", Vector3(0, 0.5, -2.4), 1]]))
	var cart := _put(plan, Vector3.ZERO)
	var ragdoll := Ragdoll.new(PartLibrary.find("driver"), "blue", false, _game.run.context.crew)
	_game.add_child(ragdoll)
	ragdoll.throw(cart.global_transform.translated_local(Vector3(0, 2.0, -2.4)), Vector3.ZERO)
	await _wait(120)
	_expect(ragdoll.missing.size() > 0, "a saw takes limbs off our own people too: %s" % [ragdoll.missing])
	_clear_road([cart])


func _put(plan: Array[PlannedPart], at: Vector3) -> Cart:
	var cart := Cart.new(plan, "blue", Teams.BLUE_TRIM, _game.run.context)
	cart.position = Vector3(at.x, _ground().height(at.x, at.z) + CrashRun.DROP - CartCheck.of(plan).lowest, at.z)
	_game.add_child(cart)
	return cart
