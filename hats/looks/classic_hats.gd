extends VanityLook
## Hats that someone might really have worn, once.

const FELT := Color("8a5a34")
const STRAW := Color("d9b767")


static func top_hat() -> Node3D:
	return group([
		Meshes.cylinder(0.165, 0.012, BLACK, Vector3.ZERO, -1.0, "fabric"),
		Meshes.cylinder(HEAD, 0.2, BLACK, Vector3(0, 0.1, 0), HEAD * 1.1, "fabric"),
		Meshes.cylinder(HEAD * 1.02, 0.04, RED, Vector3(0, 0.026, 0), HEAD * 1.04, "fabric")])


static func bowler() -> Node3D:
	return group([
		Meshes.cylinder(0.145, 0.01, BLACK, Vector3.ZERO, 0.15, "fabric"),
		dome(HEAD, 0.125, BLACK, Vector3.ZERO, "fabric"),
		Meshes.cylinder(HEAD * 1.02, 0.026, Color("5b5450"), Vector3(0, 0.016, 0), HEAD, "fabric")])


static func cowboy_hat() -> Node3D:
	var hat := group([
		dome(HEAD * 1.02, 0.14, FELT, Vector3.ZERO, "fabric"),
		Meshes.cylinder(HEAD * 1.03, 0.022, FELT.darkened(0.5), Vector3(0, 0.014, 0), -1.0, "fabric"),
		blob(Vector3(0.26, 0.016, 0.36), FELT, Vector3.ZERO, "fabric")])
	for side: float in [-1.0, 1.0]:
		var brim := blob(Vector3(0.15, 0.02, 0.3), FELT, Vector3(side * 0.155, 0.032, 0), "fabric")
		hat.add_child(turned(brim, Vector3(0, 0, side * 0.6)))
		hat.add_child(blob(Vector3(0.085, 0.05, 0.19), FELT, Vector3(side * 0.035, 0.118, 0), "fabric"))
	return hat


static func bobble_hat() -> Node3D:
	var hat := group([dome(HEAD, 0.14, Color("2f6f8f"), Vector3(0, 0.01, 0), "fabric")])
	for i in 3:
		var size := HEAD * [1.06, 0.99, 0.79][i] as float
		hat.add_child(Meshes.cylinder(size, 0.024, WHITE if i else RED, Vector3(0, 0.012 + i * 0.045, 0), size * 0.96,
			"fabric"))
	hat.add_child(Meshes.ball(0.045, WHITE, Vector3(0, 0.165, 0), "fabric"))
	return hat


static func chef_hat() -> Node3D:
	var hat := group([Meshes.cylinder(HEAD, 0.12, WHITE, Vector3(0, 0.055, 0), HEAD * 1.04, "fabric")])
	for i in 7:
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 7.0) * 0.085
		hat.add_child(Meshes.ball(0.068, WHITE, way + Vector3(0, 0.15, 0), "fabric"))
	hat.add_child(Meshes.ball(0.1, WHITE, Vector3(0, 0.17, 0), "fabric"))
	return hat


static func propeller_cap() -> Node3D:
	var hat := group([
		dome(HEAD, 0.115, Color("2d66b1"), Vector3.ZERO, "fabric"),
		blob(Vector3(0.17, 0.014, 0.15), RED, Vector3(0, 0.005, -0.125), "fabric"),
		Meshes.cylinder(0.006, 0.05, GOLD, Vector3(0, 0.135, 0), -1.0, "metal")])
	for i in 4:
		var stripe := dome(HEAD * 1.012, 0.117, Color("f0c53a"), Vector3.ZERO, "fabric")
		stripe.scale.x = 0.16
		hat.add_child(turned(stripe, Vector3(0, PI * i / 4.0, 0)))
	var blades: Array = [Meshes.ball(0.014, GOLD, Vector3.ZERO, "metal")]
	for side: float in [-1.0, 1.0]:
		var blade := Meshes.box(Vector3(0.12, 0.006, 0.034), RED if side > 0.0 else GOLD, Vector3(side * 0.07, 0, 0))
		blades.append(turned(blade, Vector3(side * 0.5, 0, 0)))
	hat.add_child(spinning(blades, 1.6, Vector3(0, 0.165, 0)))
	return hat


static func graduation_cap() -> Node3D:
	return group([
		Meshes.cylinder(HEAD, 0.09, BLACK, Vector3(0, 0.045, 0), -1.0, "fabric"),
		turned(Meshes.box(Vector3(0.27, 0.012, 0.27), BLACK, Vector3(0, 0.102, 0), "fabric", 0.004), Vector3(0, PI / 4.0, 0)),
		Meshes.ball(0.012, GOLD, Vector3(0, 0.112, 0)),
		bar(Vector3(0, 0.112, 0), Vector3(0.15, 0.108, -0.05), 0.004, GOLD),
		bar(Vector3(0.15, 0.108, -0.05), Vector3(0.155, 0.02, -0.052), 0.004, GOLD, "plain", 0.013)])


static func sombrero() -> Node3D:
	var hat := group([
		Meshes.cylinder(0.2, 0.05, STRAW, Vector3(0, 0.005, 0), 0.3, "fabric"),
		Meshes.cylinder(HEAD * 1.03, 0.2, STRAW, Vector3(0, 0.1, 0), 0.045, "fabric"),
		dome(0.046, 0.04, STRAW, Vector3(0, 0.2, 0), "fabric"),
		Meshes.cylinder(HEAD * 1.05, 0.03, RED, Vector3(0, 0.035, 0), 0.1, "fabric")])
	for i in 18:
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 18.0) * 0.298
		hat.add_child(Meshes.ball(0.016, [RED, Color("3b8f5a"), GOLD][i % 3], way + Vector3(0, 0.025, 0), "fabric"))
	return hat


static func bonnet() -> Node3D:
	var lace := Color("f3c8d6")
	var hat := group([
		dome(HEAD * 1.06, 0.13, lace, Vector3(0, -0.01, 0.015), "fabric"),
		bar(Vector3(-0.1, -0.02, -0.03), Vector3(-0.045, -0.165, -0.03), 0.006, WHITE, "fabric"),
		bar(Vector3(0.1, -0.02, -0.03), Vector3(0.045, -0.165, -0.03), 0.006, WHITE, "fabric")])
	for i in 13:
		var turn := lerpf(-1.75, 1.75, i / 12.0)
		var at := Vector3(sin(turn) * 0.118, cos(turn) * 0.13 - 0.005, -0.045)
		hat.add_child(blob(Vector3(0.045, 0.045, 0.06), WHITE, at, "fabric"))
	return hat


static func fishing_hat() -> Node3D:
	var green := Color("7c8a58")
	return group([
		Meshes.cylinder(0.165, 0.05, green, Vector3(0, -0.005, 0), HEAD, "fabric"),
		Meshes.cylinder(HEAD, 0.09, green, Vector3(0, 0.06, 0), 0.085, "fabric"),
		Meshes.cylinder(HEAD * 1.02, 0.018, green.darkened(0.4), Vector3(0, 0.03, 0), -1.0, "fabric"),
		blob(Vector3(0.05, 0.022, 0.014), Color("e2562f"), Vector3(0.05, 0.05, -0.1)),
		blob(Vector3(0.022, 0.05, 0.014), GOLD, Vector3(-0.05, 0.055, -0.098), "metal"),
		blob(Vector3(0.014, 0.03, 0.05), Color("4aa3d8"), Vector3(0.11, 0.05, -0.01))])
