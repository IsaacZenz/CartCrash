extends VanityLook
## Things that were never meant to be worn.

const ORANGE := Color("ef6a24")
const FOIL := Color("c9d0d4")


static func traffic_cone() -> Node3D:
	return group([
		Meshes.box(Vector3(0.3, 0.018, 0.3), ORANGE, Vector3(0, 0.03, 0), "rubber"),
		Meshes.cylinder(HEAD * 1.05, 0.36, ORANGE, Vector3(0, 0.2, 0), 0.025, "rubber"),
		Meshes.cylinder(0.083, 0.055, WHITE, Vector3(0, 0.17, 0), 0.071),
		Meshes.cylinder(0.058, 0.045, WHITE, Vector3(0, 0.265, 0), 0.048)])


static func party_hat() -> Node3D:
	var hat := group([
		Meshes.cylinder(0.085, 0.22, Color("3fa7c9"), Vector3(0, 0.165, 0), 0.004),
		Meshes.ball(0.026, RED, Vector3(0, 0.28, 0), "fabric")])
	for i in 14:
		var up := 0.075 + 0.17 * fmod(i * 0.618, 1.0)
		var way := Vector3.FORWARD.rotated(Vector3.UP, i * 2.4) * lerpf(0.081, 0.006, (up - 0.055) / 0.22)
		hat.add_child(Meshes.ball(0.011, [GOLD, WHITE, RED][i % 3], way + Vector3(0, up, 0)))
	for side: float in [-1.0, 1.0]:
		hat.add_child(bar(Vector3(side * 0.085, 0.06, -0.01), Vector3(side * 0.03, -0.165, -0.04), 0.002, WHITE))
	return hat


static func plunger() -> Node3D:
	return group([
		dome(HEAD * 1.02, 0.12, Color("a33327"), Vector3(0, 0.025, 0), "rubber"),
		Meshes.cylinder(HEAD * 1.1, 0.025, Color("a33327"), Vector3(0, 0.02, 0), HEAD * 1.04, "rubber"),
		Meshes.cylinder(0.035, 0.03, Color("a33327").darkened(0.2), Vector3(0, 0.15, 0), 0.025, "rubber"),
		Meshes.cylinder(0.014, 0.34, Color("c99a5b"), Vector3(0, 0.33, 0), -1.0, "wood")])


static func rubber_duck() -> Node3D:
	var yellow := Color("f7cc2e")
	var duck := group([
		blob(Vector3(0.19, 0.13, 0.25), yellow, Vector3(0, 0.15, 0.01), "ceramic"),
		bar(Vector3(0, 0.17, 0.09), Vector3(0, 0.225, 0.15), 0.04, yellow, "ceramic", 0.008),
		Meshes.ball(0.068, yellow, Vector3(0, 0.255, -0.065), "ceramic"),
		blob(Vector3(0.06, 0.022, 0.07), ORANGE, Vector3(0, 0.245, -0.135), "ceramic")])
	for side: float in [-1.0, 1.0]:
		duck.add_child(blob(Vector3(0.03, 0.075, 0.13), yellow.darkened(0.06), Vector3(side * 0.092, 0.165, 0.025),
			"ceramic"))
		duck.add_child(Meshes.ball(0.011, BLACK, Vector3(side * 0.033, 0.277, -0.119), "ceramic"))
	return group([moved(duck, Vector3(0, -0.022, 0))])


static func lampshade() -> Node3D:
	var hat := group([
		see_through(glowing(Meshes.cylinder(0.17, 0.2, Color("ecd08e"), Vector3(0, 0.08, 0), 0.1, "fabric"), 0.35), 0.94),
		Meshes.cylinder(0.172, 0.014, RED, Vector3(0, -0.015, 0), 0.17, "fabric"),
		Meshes.cylinder(0.103, 0.014, RED, Vector3(0, 0.177, 0), 0.102, "fabric")])
	for i in 20:
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 20.0) * 0.17
		hat.add_child(Meshes.cylinder(0.005, 0.03, GOLD, way + Vector3(0, -0.037, 0), 0.003))
	return hat


static func flower_pot() -> Node3D:
	var clay := Color("b9623b")
	var hat := group([
		Meshes.cylinder(0.085, 0.12, clay, Vector3(0, 0.15, 0), 0.115),
		Meshes.cylinder(0.125, 0.035, clay, Vector3(0, 0.215, 0)),
		Meshes.cylinder(0.11, 0.01, Color("3f2b1e"), Vector3(0, 0.23, 0), -1.0, "bark"),
		bar(Vector3(0, 0.23, 0), Vector3(0.015, 0.4, -0.01), 0.008, Color("4d8a3a")),
		Meshes.ball(0.03, Color("8a5a1e"), Vector3(0.015, 0.41, -0.02))])
	for i in 9:
		var way := Vector3.RIGHT.rotated(Vector3.BACK, TAU * i / 9.0) * 0.052
		hat.add_child(blob(Vector3(0.045, 0.045, 0.016), Color("f2c02c"), way + Vector3(0.015, 0.41, -0.012)))
	for side: float in [-1.0, 1.0]:
		var leaf := blob(Vector3(0.08, 0.012, 0.035), Color("4d8a3a"), Vector3(side * 0.045, 0.3 + side * 0.02, 0))
		hat.add_child(turned(leaf, Vector3(0, 0, side * 0.5)))
	return group([moved(hat, Vector3(0, -0.028, 0))])


static func foil_hat() -> Node3D:
	var hat := group([
		Meshes.cylinder(HEAD * 1.3, 0.19, FOIL, Vector3(0, 0.095, 0), 0.02, "metal"),
		Meshes.cylinder(0.165, 0.02, FOIL, Vector3(0, 0.0, 0), HEAD * 1.28, "metal"),
		bar(Vector3(0, 0.185, 0), Vector3(0.012, 0.25, 0), 0.016, FOIL, "metal", 0.004)])
	hat.get_child(0).mesh.radial_segments = 7
	hat.get_child(1).mesh.radial_segments = 9
	return hat


static func satellite_dish() -> Node3D:
	var bowl := group([
		turned(Meshes.cylinder(0.05, 0.05, WHITE, Vector3(0, 0.1, 0), 0.15, "metal"), Vector3(-1.0, 0, 0)),
		bar(Vector3(0, 0.1, 0), Vector3(0, 0.19, -0.14), 0.005, FOIL.darkened(0.4), "metal"),
		glowing(Meshes.ball(0.014, Color("e8402c"), Vector3(0, 0.19, -0.14)), 1.5)])
	return group([
		dome(HEAD, 0.11, FOIL.darkened(0.25), Vector3.ZERO, "metal"),
		Meshes.cylinder(0.02, 0.07, FOIL.darkened(0.4), Vector3(0, 0.13, 0), -1.0, "metal"),
		spinning([bowl], 0.25, Vector3(0, 0.12, 0))])


static func viking_helmet() -> Node3D:
	var hat := group([
		dome(HEAD * 1.04, 0.135, Color("8d9296"), Vector3.ZERO, "metal"),
		Meshes.cylinder(HEAD * 1.08, 0.032, GOLD, Vector3(0, 0.012, 0), HEAD * 1.06, "gold"),
		turned(Meshes.box(Vector3(0.024, 0.09, 0.012), GOLD, Vector3(0, -0.03, -0.112), "gold"), Vector3(0.1, 0, 0))])
	for side: float in [-1.0, 1.0]:
		var bends: Array[Vector3] = [Vector3(0.095, 0.06, 0), Vector3(0.165, 0.075, 0), Vector3(0.205, 0.13, -0.005),
			Vector3(0.205, 0.21, -0.015)]
		var thick := [0.034, 0.028, 0.02, 0.003]
		for i in 3:
			var from := bends[i] * Vector3(side, 1, 1)
			hat.add_child(bar(from, bends[i + 1] * Vector3(side, 1, 1), thick[i], WHITE, "ceramic", thick[i + 1]))
			hat.add_child(Meshes.ball(thick[i], WHITE, from, "ceramic"))
	return hat


static func bucket_of_paint() -> Node3D:
	var blue := Color("2f7fd0")
	var hat := group([
		Meshes.cylinder(HEAD * 1.14, 0.19, Color("a5abae"), Vector3(0, 0.07, 0), HEAD, "metal"),
		Meshes.ring(HEAD * 1.2, 0.02, Color("8b9194"), Vector3(0, -0.02, 0), "metal"),
		Meshes.cylinder(HEAD * 1.03, 0.012, blue, Vector3(0, 0.167, 0), -1.0, "ceramic")])
	for i in 9:
		var long := 0.05 + 0.08 * fmod(i * 0.618, 1.0)
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 9.0) * HEAD * 1.04
		hat.add_child(blob(Vector3(0.04, long * 1.6, 0.02), blue, way + Vector3(0, 0.165 - long * 0.55, 0), "ceramic"))
		hat.get_child(-1).rotation.y = TAU * i / 9.0
	return hat
