extends VanityLook
## Things that belong on a plate.

const BREAD := Color("d79a4c")
const CAKE := Color("f4b9c9")


static func pancakes() -> Node3D:
	var hat := group([
		Meshes.box(Vector3(0.045, 0.02, 0.045), Color("f7e07a"), Vector3(0.01, 0.195, 0), "plain", 0.006),
		blob(Vector3(0.19, 0.012, 0.17), Color("8a4a17"), Vector3(0, 0.184, 0), "ceramic")])
	for i in 5:
		var at := Vector3(sin(i * 2.1) * 0.012, 0.085 + i * 0.022, cos(i * 1.7) * 0.012)
		hat.add_child(blob(Vector3(0.29, 0.026, 0.28), Color("e0aa5c").darkened(0.07 * (i % 2)), at))
	for i in 4:
		var way := Vector3.FORWARD.rotated(Vector3.UP, i * 1.7 + 0.3) * 0.13
		hat.add_child(blob(Vector3(0.022, 0.08, 0.022), Color("8a4a17"), way + Vector3(0, 0.15, 0), "ceramic"))
	return hat


static func fried_egg() -> Node3D:
	var hat := group([dome(0.042, 0.032, Color("f6a81c"), Vector3(0.01, 0.112, -0.02), "ceramic")])
	for spot: Vector3 in [Vector3(0, 0.2, 0), Vector3(0.06, 0.16, 0.05), Vector3(-0.07, 0.15, 0.03), Vector3(-0.02, 0.17,
		-0.07),
			Vector3(0.05, 0.13, -0.08)]:
		hat.add_child(blob(Vector3(spot.y, 0.024, spot.y), WHITE, Vector3(spot.x, 0.102, spot.z), "ceramic"))
	return group([moved(hat, Vector3(0, -0.018, 0))])


static func burger() -> Node3D:
	var hat := group([
		Meshes.cylinder(0.13, 0.045, BREAD, Vector3(0, 0.055, 0), 0.142),
		Meshes.cylinder(0.146, 0.035, Color("6b3a20"), Vector3(0, 0.095, 0), -1.0, "bark"),
		turned(Meshes.box(Vector3(0.23, 0.008, 0.23), Color("f3b62f"), Vector3(0, 0.117, 0), "plain", 0.003), Vector3(0,
			0.6, 0)),
		Meshes.cylinder(0.135, 0.016, RED, Vector3(0, 0.127, 0)),
		dome(0.142, 0.09, BREAD, Vector3(0, 0.14, 0))])
	for i in 9:
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 9.0) * 0.14
		hat.add_child(blob(Vector3(0.08, 0.016, 0.06), Color("67a63a"), way + Vector3(0, 0.138, 0)))
	for i in 14:
		var out := 0.03 + 0.075 * fmod(i * 0.618, 1.0)
		var up := 0.09 * sqrt(1.0 - pow(out / 0.142, 2.0))
		var way := Vector3.FORWARD.rotated(Vector3.UP, i * 2.4) * out
		hat.add_child(blob(Vector3(0.009, 0.005, 0.014), WHITE, way + Vector3(0, 0.141 + up, 0)))
	return hat


static func birthday_cake() -> Node3D:
	var hat := group([
		Meshes.cylinder(0.17, 0.01, WHITE, Vector3(0, 0.05, 0), -1.0, "ceramic"),
		Meshes.cylinder(0.14, 0.075, CAKE, Vector3(0, 0.092, 0)),
		Meshes.cylinder(0.095, 0.06, WHITE, Vector3(0, 0.16, 0))])
	for i in 12:
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 12.0)
		hat.add_child(Meshes.ball(0.018, WHITE, way * 0.136 + Vector3(0, 0.13, 0)))
	for i in 5:
		var at := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 5.0) * 0.065 + Vector3(0, 0.215, 0)
		hat.add_child(Meshes.cylinder(0.006, 0.055, [RED, Color("4aa3d8"), GOLD][i % 3], at))
		var flame := glowing(Meshes.ball(0.009, Color("ffb52e"), at + Vector3(0, 0.038, 0)), 2.0)
		flame.scale.y = 1.8
		hat.add_child(flame)
	return hat


static func fresh_fish() -> Node3D:
	var skin := Color("7fa3b5")
	var fish := group([
		blob(Vector3(0.1, 0.12, 0.34), skin, Vector3.ZERO, "ceramic"),
		blob(Vector3(0.085, 0.08, 0.3), WHITE, Vector3(0, -0.022, -0.005), "ceramic"),
		blob(Vector3(0.05, 0.022, 0.03), Color("a34d4d"), Vector3(0, -0.012, -0.163))])
	var tail := plate(PackedVector2Array([Vector2(0, 0.0), Vector2(0.1, 0.09), Vector2(0.07, 0), Vector2(0.1, -0.09)]),
		0.012, skin.darkened(0.2), Vector3(0, 0, 0.15))
	fish.add_child(turned(tail, Vector3(0, -PI / 2.0, 0)))
	var fin := PackedVector2Array([Vector2(-0.07, 0), Vector2(0.06, 0), Vector2(0.08, 0.06)])
	fish.add_child(turned(plate(fin, 0.01, skin.darkened(0.2), Vector3(0, 0.05, 0)), Vector3(0, -PI / 2.0, 0)))
	for side: float in [-1.0, 1.0]:
		fish.add_child(Meshes.ball(0.017, WHITE, Vector3(side * 0.036, 0.022, -0.112), "ceramic"))
		fish.add_child(Meshes.ball(0.009, BLACK, Vector3(side * 0.047, 0.024, -0.12), "ceramic"))
	fish.position = Vector3(0, 0.122, 0)
	fish.rotation.y = 0.5
	return group([fish])


static func banana_peel() -> Node3D:
	var yellow := Color("f2cf3b")
	var hat := group([
		bar(Vector3(0, 0.1, 0), Vector3(0.02, 0.2, 0.01), 0.032, yellow, "plain", 0.012),
		Meshes.cylinder(0.013, 0.02, Color("6b5522"), Vector3(0.022, 0.206, 0.011))])
	for i in 4:
		var turn := TAU * i / 4.0 + 0.5
		var out := Vector3.FORWARD.rotated(Vector3.UP, turn)
		var flap := group([
			turned(blob(Vector3(0.075, 0.016, 0.13), yellow, Vector3(0, 0.103, -0.06)), Vector3(-0.35, 0, 0)),
			turned(blob(Vector3(0.062, 0.014, 0.13), yellow, Vector3(0, 0.045, -0.135)), Vector3(-1.05, 0, 0))])
		flap.rotation.y = atan2(-out.x, -out.z)
		hat.add_child(flap)
	return hat


static func pineapple() -> Node3D:
	var hat := group([blob(Vector3(0.2, 0.25, 0.2), Color("d99a2b"), Vector3(0, 0.17, 0))])
	for row in 6:
		for i in 9:
			var up := -0.95 + row * 0.36
			var way := Vector3(cos(up), 0, 0).rotated(Vector3.UP, TAU * (i + 0.5 * (row % 2)) / 9.0)
			hat.add_child(Meshes.ball(0.013, Color("9c6417"), way * 0.1 + Vector3(0, 0.17 + sin(up) * 0.123, 0)))
	for i in 10:
		var way := Vector3.FORWARD.rotated(Vector3.UP, i * 2.4) * (0.03 + 0.008 * i)
		hat.add_child(bar(Vector3(0, 0.27, 0) + way * 0.2, Vector3(0, 0.45 - i * 0.012, 0) + way, 0.018,
			Color("4d8a3a").darkened(0.04 * (i % 3)), "plain", 0.001))
	return hat
