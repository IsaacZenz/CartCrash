class_name LadderTest
extends PretendBuilder
## Rolls the ladder to the cart, climbs it, and builds from above.
## godot --headless --fixed-fps 60 -- --ladder

static func from_command_line(game: Node) -> LadderTest:
	return LadderTest.new(game) if "--ladder" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	RichShop.fill(_game.duel.shop)
	# Only drawn for pictures, which needs --fixed-fps.
	RenderingServer.render_loop_enabled = false
	_game.open_build()
	await _wait(10)
	await _shoot("start")
	await _check_holding()
	await _check_rolling()
	await _check_climbing()
	await _check_building()
	await _check_everywhere()
	_finish("LADDER")


func _check_holding() -> void:
	_expect(_ladder().fits(RollingLadder.PARKED, _me()), "it has room where it is parked")
	await _stand(Vector3(0, 0, 3.0), Vector3(0, 1.0, -3.0))
	await _key(KEY_E)
	_expect(not _pusher().is_holding(), "you can't take hold from far away")
	await _stand(Vector3(0, 0, 2.0), Vector3(0, 0.6, 0))
	await _shoot("looking")
	await _key(KEY_E)
	_expect(_pusher().is_holding(), "E takes hold of it")
	await _key(KEY_E)
	_expect(not _pusher().is_holding(), "and E sets it down")
	await _click(MOUSE_BUTTON_RIGHT)
	_expect(_pusher().is_holding(), "a right click picks it up too")
	await _click(MOUSE_BUTTON_LEFT)
	_expect(not _pusher().is_holding() and _me().burden == 1.0, "and a click sets it down")


func _check_rolling() -> void:
	# Out in the open, with room to turn.
	_ladder().put(Vector3(-3.3, -2.4, -3.6))
	var before := _ladder().place
	# From its front, so that walking backwards pulls it along.
	await _stand(Vector3(0, 0, 2.0), Vector3(0, 0.6, 0))
	await _key(KEY_E)
	await _walk(KEY_S, 40)
	_expect(_ladder().place.distance_to(before) > 0.5, "it comes along when you walk")
	var turn := _ladder().place.y
	_me().camera.rotation.y += 0.8
	await _wait(60)
	_expect(absf(angle_difference(turn, _ladder().place.y) - 0.8) < 0.05, "and it turns with you")
	await _shoot("rolling")
	await _key(KEY_E)
	await _push_at_cart()


## Its front towards the cart's left side, with you behind the steps.
func _push_at_cart() -> void:
	_ladder().put(Vector3(-3.4, -PI / 2.0, -0.2))
	await _stand(Vector3(0, 0, 1.7), Vector3(0, 0.6, 0))
	await _key(KEY_E)
	_expect(_pusher().is_holding(), "you can hold it by the steps")
	await _walk(KEY_W, 200)
	var gap := _ladder().place.x + LadderShape.HALF
	_expect(gap < -0.6 and gap > -2.2, "it stops at the cart, at %.2f" % gap)
	_expect(_ladder().fits(_ladder().place, _me()), "without going into it")
	_expect(absf(_ladder().to_local(_me().global_position).z - 1.7) < 0.1, "and you stop with it")
	await _key(KEY_E)


func _check_climbing() -> void:
	await _stand(Vector3(0, 0, 1.7), Vector3(0, 1.6, -1.0))
	await _walk(KEY_W, 100)
	var feet := _ladder().to_local(_me().global_position)
	_expect(absf(feet.y - LadderShape.TOP) < 0.06, "you walk up to the top, at %.2f" % feet.y)
	_expect(feet.z > -LadderShape.HALF, "and the rail keeps you there")
	await _key(KEY_E)
	_expect(not _pusher().is_holding(), "you can't roll what you stand on")
	await _wait(60)
	_expect(_ladder().to_local(_me().global_position).distance_to(feet) < 0.1, "you stand still up there")


func _check_building() -> void:
	var before := _plan().size()
	var from := _me().position
	_shop()._on_part_picked("crate")
	await _look(from, Vector3(0, 0.1, -1.2))
	await _shoot("from_above")
	_expect(_hands()._aim.normal.y > 0.9, "you look down on the top of the cart")

	if _hands().problem == "":
		await _click(MOUSE_BUTTON_LEFT)
	_expect(_plan().size() == before + 1, "and can build there")
	_hands().put_back()
	# A friend rolls it with you on top.
	var at := _ladder().to_local(_me().global_position)
	_pusher().hear(_ladder().place + Vector3(-1.0, 0.5, 0), false, true)
	await _wait(80)
	_expect(_ladder().to_local(_me().global_position).distance_to(at) < 0.15, "you ride along when a friend rolls it")
	await _key(KEY_E)
	_expect(not _pusher().is_holding(), "and can't take it from them")
	_pusher().hear(_ladder().place, false, false)
	_me().camera.global_rotation = Vector3(0, _ladder().global_rotation.y, 0)
	await _walk(KEY_S, 100)
	_expect(_ladder().to_local(_me().global_position).y < 0.2, "you walk down again backwards")


## It can't be rolled out of reach, or through the other things on the hilltop.
func _check_everywhere() -> void:
	for spot: Vector3 in [Workshop.STAND, GearCorner.PLACE, FortuneCorner.BOOTH, Vector3(4.9, 0, -2.4), Vector3.ZERO]:
		_expect(not _ladder().fits(Vector3(spot.x, 0, spot.z), _me()), "no room at %s" % spot)
	_expect(not _ladder().fits(Vector3(0, 0, -RollingLadder.ROOM - 1.0), _me()), "it stays near the cart")
	_ladder().put(Vector3(0.0, PI / 2.0, -7.2))
	await _stand(Vector3(0, 0, 1.6), Vector3(0, 0.6, 0))
	await _key(KEY_E)
	_expect(_shop().lever.lever.is_close(_me().global_position) and _pusher().is_holding(), "you hold it at the lever")
	await _key(KEY_E)
	_expect(not _pusher().is_holding() and not _shop().lever.is_counting(), "where setting it down doesn't pull that")
	_game.build.close()
	_game.open_build()
	await _wait(5)
	_expect(_ladder().place == RollingLadder.PARKED, "and the next time it is parked again")


func _pusher() -> LadderPusher:
	return _shop().ladder


func _ladder() -> RollingLadder:
	return _pusher().ladder


func _me() -> Builder:
	return _shop()._builder


## Stands somewhere and looks at a spot, both as seen from the ladder.
func _stand(from: Vector3, at: Vector3) -> void:
	await _wait(2)
	_me().position = _shop().to_local(_ladder().to_global(from))
	_me().velocity = Vector3.ZERO
	_me().reset_physics_interpolation()
	await _wait(3)
	_me().camera.look_at(_ladder().to_global(at))
	await _wait(3)


func _walk(key: Key, frames: int) -> void:
	_hold_key(key, true)
	await _wait(frames)
	_hold_key(key, false)
	await _wait(10)
