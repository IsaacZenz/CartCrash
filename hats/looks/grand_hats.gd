extends VanityLook
## The rarest hats, and others that show off.


static func bigger_crown() -> Node3D:
	var hat := group([
		Meshes.cylinder(HEAD * 1.05, 0.05, GOLD, Vector3(0, 0.02, 0), HEAD * 1.1, "gold"),
		dome(HEAD, 0.13, RED, Vector3.ZERO, "fabric")])
	for i in 9:
		var turn := TAU * i / 9.0
		var at := Vector3(0, 0.1, -HEAD * 1.1).rotated(Vector3.UP, turn)
		hat.add_child(Meshes.cylinder(0.034, 0.13, GOLD, at, 0.004, "gold"))
		hat.add_child(Meshes.ball(0.017, GOLD, at + Vector3(0, 0.075, 0), "gold"))
		var jewel := Meshes.ball(0.014, [RED, Color("2f7fd0"), Color("2f9b5a")][i % 3],
			Vector3(0, 0.02, -HEAD * 1.09).rotated(Vector3.UP, turn), "ceramic")
		hat.add_child(jewel)
	return hat


static func wizard_hat() -> Node3D:
	var cloth := Color("4a3a92")
	var hat := group([
		Meshes.cylinder(0.2, 0.012, cloth, Vector3.ZERO, -1.0, "fabric"),
		Meshes.cylinder(HEAD * 1.04, 0.17, cloth, Vector3(0, 0.085, 0), 0.068, "fabric"),
		bar(Vector3(0, 0.165, 0), Vector3(0, 0.29, 0.03), 0.069, cloth, "fabric", 0.035),
		bar(Vector3(0, 0.285, 0.028), Vector3(0.03, 0.35, 0.1), 0.036, cloth, "fabric", 0.004),
		Meshes.cylinder(HEAD * 1.05, 0.03, GOLD, Vector3(0, 0.022, 0), 0.105, "fabric")])
	for spot: Vector3 in [Vector3(-0.04, 0.075, 0), Vector3(0.035, 0.13, 0), Vector3(-0.01, 0.2, 0)]:
		var wide := lerpf(0.111, 0.06, spot.y / 0.2)
		var out := -sqrt(wide * wide - spot.x * spot.x) - 0.003
		var shape := plate(star(5, 0.024, 0.01), 0.004, GOLD, spot + Vector3(0, 0, out))
		hat.add_child(turned(glowing(shape, 0.6), Vector3(-0.2, -spot.x * 9.0, 0)))
	return hat


static func jester_hat() -> Node3D:
	var hat := group([Meshes.cylinder(HEAD * 1.03, 0.03, GOLD, Vector3(0, 0.008, 0), -1.0, "fabric"),
		dome(HEAD, 0.12, Color("6d3a92"), Vector3.ZERO, "fabric")])
	for i in 3:
		var color: Color = [RED, Color("2f9b5a"), Color("e0b12f")][i]
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + 0.5) / 3.0)
		var bends: Array[Vector3] = [
			out * 0.045 + Vector3(0, 0.085, 0), out * 0.12 + Vector3(0, 0.185, 0), out * 0.2 + Vector3(0, 0.17, 0),
			out * 0.235 + Vector3(0, 0.09, 0)]
		var thick := [0.066, 0.045, 0.028, 0.008]
		for j in 3:
			hat.add_child(bar(bends[j], bends[j + 1], thick[j], color, "fabric", thick[j + 1]))
			hat.add_child(Meshes.ball(thick[j], color, bends[j], "fabric"))
		hat.add_child(Meshes.ball(0.021, GOLD, bends[3] + Vector3(0, -0.01, 0), "gold"))
	return hat


static func halo() -> Node3D:
	return group([
		turned(glowing(Meshes.ring(0.115, 0.022, Color("ffe07a"), Vector3(0, 0.2, 0.01)), 1.6), Vector3(-0.15, 0, 0)),
		see_through(Meshes.cylinder(0.003, 0.16, WHITE, Vector3(0, 0.11, 0.115), -1.0, "metal"), 0.5)])


static func disco_ball() -> Node3D:
	var ball: Node3D = load("res://parts/looks/disco_ball.gd").build(Vector3.ONE, Color("dfe6ea"), "metal")
	ball.scale = Vector3.ONE * 0.24
	return group([
		Meshes.cylinder(HEAD * 0.8, 0.02, GOLD, Vector3(0, 0.085, 0), HEAD * 0.6, "gold"),
		spinning([ball], 0.4, Vector3(0, 0.215, 0))])


static func roosting_chicken() -> Node3D:
	var hat := group([moved(ChickenModel.new(), Vector3(0, 0.05, 0.01))])
	for i in 16:
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0)
		var straw := bar(way * 0.12 + Vector3(0, 0.075, 0), way.rotated(Vector3.UP, 0.9) * 0.135 + Vector3(0, 0.1, 0),
			0.008, Color("d6b255").darkened(0.1 * (i % 3)))
		hat.add_child(straw)
	hat.add_child(Meshes.ring(0.145, 0.05, Color("b8923f"), Vector3(0, 0.08, 0), "bark"))
	return hat


static func traffic_light() -> Node3D:
	var hat := group([
		Meshes.cylinder(0.05, 0.03, BLACK, Vector3(0, 0.1, 0), 0.03, "metal"),
		Meshes.box(Vector3(0.12, 0.31, 0.1), Color("2f3a34"), Vector3(0, 0.27, 0), "metal", 0.02)])
	for i in 3:
		var lamp := Meshes.ball(0.036, [Color("38d35c"), Color("ffc531"), Color("ff4433")][i], Vector3(0, 0.18 + i * 0.09,
			-0.045))
		hat.add_child(Blinker.new(glowing(lamp), i, 3))
		hat.add_child(blob(Vector3(0.09, 0.012, 0.06), BLACK, Vector3(0, 0.222 + i * 0.09, -0.07)))
	return hat


static func tiny_cart() -> Node3D:
	var wood := Color("a8713f")
	var cart := group([
		Meshes.box(Vector3(0.16, 0.016, 0.26), wood, Vector3(0, 0.125, 0), "wood"),
		Meshes.box(Vector3(0.05, 0.05, 0.02), Color("6b4d33"), Vector3(0, 0.155, 0.08), "wood"),
		blob(Vector3(0.05, 0.07, 0.04), Color("2d66b1"), Vector3(0, 0.17, 0.045), "fabric"),
		Meshes.ball(0.024, Color("d9a07c"), Vector3(0, 0.225, 0.04)),
		Meshes.cylinder(0.017, 0.016, GOLD, Vector3(0, 0.25, 0.04), 0.02, "gold"),
		bar(Vector3(0, 0.15, -0.08), Vector3(0.02, 0.17, -0.25), 0.01, wood.darkened(0.3), "wood", 0.003)])
	for side: float in [-1.0, 1.0]:
		cart.add_child(Meshes.box(Vector3(0.012, 0.04, 0.24), wood.darkened(0.15), Vector3(side * 0.077, 0.15, 0), "wood"))
		for z: float in [-0.085, 0.085]:
			var wheel := Spinner.new(0.7)
			wheel.position = Vector3(side * 0.1, 0.115, z)
			wheel.add_child(as_wheel(Meshes.cylinder(0.042, 0.018, wood.darkened(0.45), Vector3.ZERO, -1.0, "wood")))
			wheel.add_child(Meshes.box(Vector3(0.022, 0.07, 0.01), WHITE))
			cart.add_child(wheel)
	return cart


## For beating the game. Too big for any head.
static func champion_crown() -> Node3D:
	var hat := group([
		Meshes.cylinder(HEAD * 1.06, 0.06, GOLD, Vector3(0, 0.02, 0), HEAD * 1.16, "gold"),
		Meshes.ring(HEAD * 1.2, 0.03, WHITE, Vector3(0, -0.005, 0), "fabric"),
		Meshes.cylinder(HEAD * 1.1, 0.13, GOLD, Vector3(0, 0.11, 0), HEAD * 1.55, "gold"),
		dome(HEAD * 1.5, 0.15, Color("7d1fa0"), Vector3(0, 0.17, 0), "fabric")])
	var jewels := [RED, Color("2f7fd0"), Color("2f9b5a")]
	for i in 8:
		var turn := TAU * i / 8.0
		var out := Vector3.FORWARD.rotated(Vector3.UP, turn)
		hat.add_child(Meshes.cylinder(0.042, 0.17, GOLD, out * HEAD * 1.62 + Vector3(0, 0.245, 0), 0.004, "gold"))
		hat.add_child(Meshes.ball(0.026, WHITE, out * HEAD * 1.62 + Vector3(0, 0.34, 0), "ceramic"))
		hat.add_child(Meshes.ball(0.023, jewels[i % 3], out * HEAD * 1.36 + Vector3(0, 0.12, 0), "ceramic"))
		if i % 2 == 0:
			hat.add_child(bar(out * HEAD * 1.5 + Vector3(0, 0.18, 0), Vector3(0, 0.35, 0), 0.013, GOLD, "gold"))
	hat.add_child(Meshes.ball(0.04, GOLD, Vector3(0, 0.37, 0), "gold"))
	hat.add_child(Meshes.box(Vector3(0.02, 0.1, 0.02), GOLD, Vector3(0, 0.445, 0), "gold", 0.004))
	hat.add_child(Meshes.box(Vector3(0.07, 0.02, 0.02), GOLD, Vector3(0, 0.455, 0), "gold", 0.004))
	return hat
