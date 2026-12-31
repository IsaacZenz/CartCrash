class_name FootTest
extends PretendPlayer
## Crashes once, then runs around with a pretend mouse and keyboard, and checks picking up,
## the bin, fighting and lost limbs.
## godot --headless --fixed-fps 60 -- --foot

const BIN := ScrapBin.PLACES

var _run: CrashRun


static func from_command_line(game: Node) -> FootTest:
	return FootTest.new(game) if "--foot" in OS.get_cmdline_user_args() else null


func follow(run: CrashRun) -> void:
	_run = run
	run.player_pilot = AimingPilot.new(run.rival, 0.0)


func _ready() -> void:
	seed(6)
	_game.duel.rng.seed = 6
	await _wait(5)
	# Drawing only happens for pictures, see _shoot().
	RenderingServer.render_loop_enabled = false
	_game.start_ride()
	while _run.phase != CrashRun.Phase.SCAVENGE:
		await _wait(1)
	await _wait(10)
	_expect(_run.crowd.walkers.size() == 2, "both drivers are on their feet")
	_me().walker.lose([] as Array[String])
	_rival().brain = null
	_rival().walker.input = FootInput.new()
	await _wait(60)
	await _shoot("up")
	await _check_carrying()
	await _check_big()
	await _check_fighting()
	await _check_limbs()
	await _check_end()
	_finish("FOOT")


func _check_carrying() -> void:
	var small := _loot(Loot.Kind.SMALL)
	_expect(small.size() > 5, "there is scrap lying around")
	for thing: Loot in small:
		if thing.is_free() and not _me().carrying.is_full():
			await _stand_at(thing.at())
			if _me().carrying.target():
				await _click(MOUSE_BUTTON_RIGHT)
	_expect(_me().carrying.loot.size() == 2, "you can carry one thing in each hand")
	_expect(_run.crowd.loads[0].size() == 2, "and the screen shows both")
	await _shoot("carrying")
	await _key(KEY_V)
	await _shoot("first_person")
	await _key(KEY_V)
	var worth := {}
	for thing in _me().carrying.loot:
		Materials.add(worth, thing.worth)
	var before: Dictionary = _game.duel.shop.pile.duplicate()
	await _stand_at(Hill.on_ground(BIN.blue.x + 1.8, BIN.blue.y))
	await _wait(6)
	_expect(_me().carrying.loot.is_empty(), "the bin takes them")
	var gained: int = Materials.total(_game.duel.shop.pile) - Materials.total(before)
	_expect(gained == Materials.total(worth), "and your team gets the materials: %d" % gained)
	await _shoot("bin")


func _check_big() -> void:
	var chunk := Debris.new()
	var fridge := PlannedPart.from_rows([["fridge", Vector3.ZERO, 0]])[0]
	var part := CartPart.new(fridge, "red", Color.WHITE)
	chunk.add_part(part, Transform3D.IDENTITY)
	_run.add_child(chunk)
	chunk.release(Vector3.ZERO, 0.0)
	# This part was never on a cart, so nothing else cleans it up.
	part.visual.free()
	part.shape.free()
	chunk.global_position = Hill.on_ground(4, 4) + Vector3.UP
	chunk.make_perfect()
	var loot := Loot.new(Loot.Kind.BIG, [chunk], {"metal": 6}, "perfect fridge")
	loot.perfect = "fridge"
	_run.scavenge.loot.all.append(loot)
	await _wait(80)
	await _shoot("perfect")
	await _stand_at(chunk.global_position)
	_me().carrying.pick_up(loot)
	await _wait(20)
	_expect(_me().walker.burden < 0.7, "a fridge slows you down")
	_expect(chunk.global_position.y > _me().walker.global_position.y + 1.5, "it goes over your head")
	await _shoot("lifting")
	await _stand_at(Hill.on_ground(BIN.blue.x + 1.8, BIN.blue.y))
	await _wait(6)
	_expect(_game.duel.shop.spares.get("fridge", 0) == 1, "a perfect part can be used again")


func _check_fighting() -> void:
	await _face_off()
	await _click(MOUSE_BUTTON_LEFT)
	await _shoot("punch")
	await _wait(50)
	_expect(not _rival().walker.is_down and _rival().brawler.wits < 0.8, "one punch hurts")
	await _face_off()
	await _click(MOUSE_BUTTON_LEFT)
	await _wait(50)
	_expect(_rival().walker.is_down, "two punches knock someone out")
	await _wait(60)
	await _shoot("knocked_out")
	await _wait(roundi(Scavenger.OUT_TIME * 60))
	_expect(not _rival().walker.is_down, "and they get up again")
	await _shoot("getting_up")


func _check_limbs() -> void:
	for lost: Array in [["leg_l"], ["arm_r"], ["arm_l", "arm_r"], ["leg_l", "leg_r"], Limbs.ALL]:
		var missing: Array[String] = []
		missing.assign(lost)
		_me().walker.lose(missing)
		var from := Hill.on_ground(0, 20)
		await _stand_at(from)
		_hold_key(KEY_W, true)
		await _wait(45)
		await _shoot("without_" + "_".join(lost))
		_hold_key(KEY_W, false)
		var gone := _me().walker.global_position.distance_to(from)
		_expect(gone > 0.5, "you still move without %s: %.1f m" % [", ".join(lost), gone])
		if lost == ["arm_r"]:
			await _check_one_thing("one_arm")
		if "arm_l" in lost and "leg_l" not in lost:
			await _stand_at(_loot(Loot.Kind.SMALL)[0].at())
			_expect("teeth" in GrabWords.describe(_me()), "no arms means teeth")
			await _check_one_thing("teeth")


## With one arm, or only teeth, there is room for one thing.
func _check_one_thing(title: String) -> void:
	for i in 2:
		_me().carrying.pick_up(_loot(Loot.Kind.SMALL)[0])
		await _wait(20)
		_expect(_me().carrying.is_full(), title + " is full with one thing")
		if i == 0:
			await _shoot("holding_with_" + title)
			_me().carrying.put_down(Vector3.UP)
			_expect(not _me().carrying.is_full(), title + " is free again")
	_me().carrying.drop_all()


func _check_end() -> void:
	await _key(KEY_ENTER)
	await _wait(3)
	_expect(_run.phase == CrashRun.Phase.RESULT, "Enter ends it early")
	await _wait(60)
	await _shoot("result")
	await _key(KEY_SPACE)
	_expect(_game.build.is_open(), "then it's back to the hilltop")


func _me() -> Scavenger:
	return _run.scavenge.people[0]


func _rival() -> Scavenger:
	return _run.scavenge.people[1]


func _loot(kind: Loot.Kind) -> Array:
	return _run.scavenge.loot.all.filter(func(loot: Loot) -> bool: return loot.kind == kind and loot.is_free())


func _stand_at(spot: Vector3) -> void:
	_me().walker.position = Hill.on_ground(spot.x, spot.z + 0.5)
	_me().walker.velocity = Vector3.ZERO
	_me().walker.reset_physics_interpolation()
	await _wait(6)


## Right in front of the rival, looking at them.
func _face_off() -> void:
	var way := Vector3.FORWARD.rotated(Vector3.UP, _game.camera.foot.yaw())
	_rival().walker.position = Hill.on_ground(0, 24)
	_rival().walker.velocity = Vector3.ZERO
	var spot := Vector3(0, 0, 24) - way * 1.2
	_me().walker.position = Hill.on_ground(spot.x, spot.z)
	_me().walker.velocity = Vector3.ZERO
	await _wait(6)


func _hold_key(key: Key, is_down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = is_down
	Input.parse_input_event(event)
