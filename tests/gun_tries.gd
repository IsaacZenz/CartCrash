class_name GunTries
extends RefCounted
## The part of GunTest about what hangs from a rope or a chain.

var _test: GunTest


func _init(test: GunTest) -> void:
	_test = test


## The other cart drives away with a harpoon in it.
func check_rope() -> void:
	for kind: String in ["Box", "Brick"]:
		var target := _test._put(StarterCarts.plan(kind), Vector3(0, 0, -6), PI)
		var cart := _test._put(GunTest.armed("harpoon_gun"), Vector3(0, 0, 4), 0.0)
		var guns := _test._guns(cart, target)
		await _test._wait(10)
		_test._watch(Vector3(8, 3.5, 2))
		cart.triggers.pull(1)
		await _test._wait(20)
		var rope: RopePull = (guns.get_children().filter(func(n: Node) -> bool: return n is Shell)[0] as Shell)._rope
		_test._expect(rope.holds() != null, kind + ": the harpoon sticks")
		target.linear_velocity = Vector3(0, 0, -14)
		target.damage.expect(target.linear_velocity)
		var fastest := 0.0
		for i in 90:
			await _test._wait(1)
			fastest = maxf(fastest, -cart.linear_velocity.z)
			if i in [10, 30, 60]:
				await _test._shoot("rope_%s_%d" % [kind, i])
		print("%s: we get dragged at %.1f m/s, they still go %.1f, it holds %s, %d parts off" % [kind, fastest,
			target.linear_velocity.length(), rope.holds(), target.parts.size() - target.attached_count()])
		var has_torn := target.attached_count() < target.parts.size()
		_test._expect(fastest > 2.0 or has_torn, "it pulls us along, or something comes off")
		_test._expect(target.linear_velocity.length() < 13.0, "and it slows them down")
		_test._expect(cart.global_position.is_finite() and cart.linear_velocity.length() < 25.0, "without going wild")
		guns.free()
		_test._clear_road([target, cart])
		await _test._wait(3)


## Two carts side by side, and a friend who swings the crane round.
func check_ball() -> void:
	var target := _test._put(StarterCarts.plan("Soapbox"), Vector3(2.9, 0, -1.2), 0.0)
	var cart := _test._put(GunTest.armed("ball_crane"), Vector3.ZERO, 0.0)
	var guns := _test._guns(cart, target)
	target.braking = true
	cart.braking = true
	var hits := [0, 0]
	target.crashed.connect(func(_at: Vector3, _speed: float) -> void: hits[0] += 1)
	cart.bumped.connect(func(_at: Vector3, _speed: float) -> void: hits[1] += 1)
	await _test._wait(40)
	_test._watch(Vector3(-4.0, 1.8, -4.0), Vector3(0, 1.2, -1.2))
	await _test._shoot("crane_ready")
	_test._watch(Vector3(-3.5, 4.0, -7.5))
	_test._expect(hits == [0, 0] and guns.balls[0].velocity.length() < 1.0, "a hanging ball does nothing: %s" % [hits])
	var farthest := 0.0
	for i in 240:
		cart.lean_all(1.0 if i % 120 < 60 else -1.0)
		await _test._wait(1)
		farthest = maxf(farthest, guns.balls[0].global_position.distance_to(cart.global_position))
		if i in [15, 30, 90]:
			await _test._shoot("crane_%d" % i)
	print("crane: hit them %d times and us %d times, %d of their parts off" % [hits[0], hits[1],
		target.parts.size() - target.attached_count()])
	_test._expect(hits[0] > 0, "swinging it hits them")
	_test._expect(farthest < 6.0, "and the ball stays on its chain: %.1f m" % farthest)
	for i in 400:
		cart.lean_all(1.0)
		await _test._wait(1)
	_test._expect(hits[1] > 0, "all the way around it hits us")
	_test._expect(cart.global_basis.y.y > 0.6, "nobody is launched into the sky")
	guns.free()
	_test._clear_road([target, cart])
