extends VanityLook
## Glasses, beards and noses. The eyes are at the sides of the middle, EYE apart.

const EYE := 0.032
const EAR := Vector3(0.086, 0.004, 0.085)
const HAIR := Color("4a3020")


static func round_glasses() -> Node3D:
	return _glasses(_hoops(0.027, BLACK), BLACK)


static func star_shades() -> Node3D:
	return _shades(star(5, 0.043, 0.022), Color("e8489a"), Color("7a1a4c"))


static func heart_shades() -> Node3D:
	return _shades(heart(0.034), RED, Color("5c0f16"))


static func deal_with_it() -> Node3D:
	var things: Array = [Meshes.box(Vector3(0.17, 0.012, 0.014), BLACK, Vector3(0, 0.018, -0.018), "ceramic", 0.001)]
	for side: float in [-1.0, 1.0]:
		for row in 3:
			things.append(Meshes.box(Vector3(0.06 - row * 0.014, 0.0125, 0.014), BLACK,
				Vector3(side * 0.036, 0.006 - row * 0.012, -0.018), "ceramic", 0.001))
		things.append(Meshes.box(Vector3(0.012, 0.012, 0.016), WHITE, Vector3(side * 0.036 - 0.012, 0.006, -0.019), "plain",
			0.001))
		things.append(Meshes.box(Vector3(0.012, 0.012, 0.016), WHITE, Vector3(side * 0.036, -0.006, -0.019), "plain", 0.001))
	return _glasses(things, BLACK)


static func movie_glasses() -> Node3D:
	var things: Array = []
	for side: float in [-1.0, 1.0]:
		var color := Color("e23b3b") if side < 0.0 else Color("2f8fe0")
		things.append(Meshes.box(Vector3(0.07, 0.054, 0.006), WHITE, Vector3(side * 0.036, 0, -0.014), "plain", 0.002))
		things.append(Meshes.box(Vector3(0.05, 0.034, 0.008), color, Vector3(side * 0.036, 0, -0.015), "ceramic", 0.002))
	return _glasses(things, WHITE)


static func monocle() -> Node3D:
	var last := Vector3(0.062, -0.012, -0.012)
	var things := [
		lay_down(Meshes.ring(0.03, 0.006, GOLD, Vector3(EYE, 0, -0.014), "gold")),
		see_through(lay_down(Meshes.cylinder(0.026, 0.003, Color("cfe9f5"), Vector3(EYE, 0, -0.012), -1.0, "ceramic")), 0.3)]
	for spot: Vector3 in [Vector3(0.078, -0.06, 0.0), Vector3(0.084, -0.1, 0.03), Vector3(0.09, -0.14, 0.02)]:
		things.append(bar(last, spot, 0.002, GOLD, "gold"))
		last = spot
	return group(things)


static func clown_nose() -> Node3D:
	return group([Meshes.ball(0.027, Color("e3222a"), Vector3(0, -0.038, -0.034), "ceramic")])


static func carrot_nose() -> Node3D:
	var tip := Vector3(0.006, -0.03, -0.17)
	var nose := group([bar(Vector3(0, -0.036, -0.01), tip, 0.021, Color("ec7a22"), "plain", 0.002)])
	for i in 4:
		var at := Vector3(0, -0.036, -0.01).lerp(tip, 0.2 + i * 0.17)
		nose.add_child(lay_down(Meshes.ring(0.0185 - i * 0.0032, 0.004, Color("bf5a12"), at)))
	return nose


static func handlebar_mustache() -> Node3D:
	return _mustache(HAIR)


static func disguise() -> Node3D:
	var things := _hoops(0.029, BLACK)
	things.append(blob(Vector3(0.036, 0.056, 0.05), Color("e0a184"), Vector3(0, -0.026, -0.032)))
	things.append(Meshes.ball(0.021, Color("e0a184"), Vector3(0, -0.042, -0.046)))
	for side: float in [-1.0, 1.0]:
		things.append(turned(blob(Vector3(0.055, 0.016, 0.018), BLACK, Vector3(side * 0.036, 0.042, -0.016), "fabric"),
			Vector3(0, 0, side * -0.25)))
		things.append(turned(blob(Vector3(0.05, 0.026, 0.024), BLACK, Vector3(side * 0.02, -0.064, -0.03), "fabric"),
			Vector3(0, 0, side * 0.25)))
	return _glasses(things, BLACK)


static func long_beard() -> Node3D:
	var gray := Color("d9d5cc")
	var root := _mustache(gray)
	for i in 8:
		var share := i / 7.0
		var wide := lerpf(0.13, 0.03, share * share)
		root.add_child(blob(Vector3(wide, 0.075, 0.062), gray.darkened(0.04 * (i % 2)),
			Vector3(sin(i * 1.3) * 0.006, -0.1 - share * 0.27, -0.008 - share * 0.075), "fabric"))
	for side: float in [-1.0, 1.0]:
		for i in 4:
			var share := i / 3.0
			root.add_child(blob(Vector3(0.024, 0.045, 0.05), gray, Vector3(side * lerpf(0.082, 0.058, share),
				-0.035 - share * 0.055, lerpf(0.075, 0.015, share)), "fabric"))
	return root


static func swim_goggles() -> Node3D:
	var rubber := Color("2fa3a0")
	var mask := group([
		Meshes.box(Vector3(0.155, 0.075, 0.035), rubber, Vector3(0, 0, -0.012), "rubber", 0.018),
		Meshes.box(Vector3(0.13, 0.053, 0.012), Color("9fdcf0"), Vector3(0, 0, -0.028), "ceramic", 0.006),
		bar(Vector3(0.012, -0.075, -0.035), Vector3(0.11, -0.07, 0.0), 0.01, Color("ef6a24"), "rubber"),
		bar(Vector3(0.11, -0.07, 0.0), Vector3(0.125, 0.2, 0.05), 0.011, Color("ef6a24"), "rubber")])
	var strap := Meshes.ring(0.1, 0.012, rubber, Vector3(0, 0.0, 0.07), "rubber")
	strap.scale.z = 1.3
	mask.add_child(strap)
	return mask


static func googly_eyes() -> Node3D:
	var root := Node3D.new()
	for side: float in [-1.0, 1.0]:
		root.add_child(blob(Vector3(0.078, 0.078, 0.03), WHITE, Vector3(side * 0.041, 0.006, -0.018), "ceramic"))
		var pupil := Wobble.new(0.021, 2.4 + side * 0.35)
		pupil.position = Vector3(side * 0.041, 0.006, -0.033)
		pupil.add_child(blob(Vector3(0.038, 0.038, 0.012), BLACK, Vector3.ZERO, "ceramic"))
		root.add_child(pupil)
	return root


## Frames with something in front of the eyes, and legs that go to the ears.
static func _glasses(things: Array, color: Color) -> Node3D:
	things.append(bar(Vector3(-0.012, 0.006, -0.018), Vector3(0.012, 0.006, -0.018), 0.003, color))
	for side: float in [-1.0, 1.0]:
		var corner := Vector3(side * 0.07, 0.008, -0.01)
		things.append(bar(Vector3(side * 0.055, 0.008, -0.016), corner, 0.0035, color))
		things.append(bar(corner, EAR * Vector3(side, 1, 1), 0.0035, color))
	return group(things)


static func _hoops(radius: float, color: Color) -> Array:
	return [-1.0, 1.0].map(func(side: float) -> Node3D:
		return lay_down(Meshes.ring(radius, 0.006, color, Vector3(side * (EYE + 0.003), 0, -0.016), "ceramic")))


static func _shades(flat: PackedVector2Array, frame: Color, lens: Color) -> Node3D:
	var smaller := PackedVector2Array(Array(flat).map(func(spot: Vector2) -> Vector2: return spot * 0.72))
	var things: Array = []
	for side: float in [-1.0, 1.0]:
		things.append(plate(flat, 0.008, frame, Vector3(side * 0.041, 0, -0.018), "ceramic"))
		things.append(plate(smaller, 0.01, lens, Vector3(side * 0.041, 0, -0.019), "ceramic"))
	return _glasses(things, frame)


static func _mustache(color: Color) -> Node3D:
	var root := Node3D.new()
	for side: float in [-1.0, 1.0]:
		var bends: Array[Vector3] = [Vector3(0.004, -0.062, -0.03), Vector3(0.036, -0.07, -0.026), Vector3(0.066, -0.062,
			-0.014),
			Vector3(0.076, -0.044, -0.012)]
		var thick := [0.011, 0.012, 0.007, 0.002]
		for i in 3:
			var from := bends[i] * Vector3(side, 1, 1)
			root.add_child(bar(from, bends[i + 1] * Vector3(side, 1, 1), thick[i], color, "fabric", thick[i + 1]))
			root.add_child(Meshes.ball(thick[i], color, from, "fabric"))
	return root


## Thick white ovals with black glass, for beating the game.
static func clout_goggles() -> Node3D:
	var things: Array = []
	for side: float in [-1.0, 1.0]:
		var frame := lay_down(Meshes.ring(0.04, 0.013, WHITE, Vector3.ZERO, "ceramic"))
		var lens := lay_down(Meshes.cylinder(0.031, 0.01, Color("0b0b10"), Vector3.ZERO, -1.0, "ceramic"))
		var eye := group([frame, lens])
		eye.scale = Vector3(1.12, 0.86, 1.3)
		eye.rotation.z = side * 0.16
		eye.position = Vector3(side * 0.043, 0.002, -0.02)
		things.append(eye)
	var root := _glasses(things, WHITE)
	for side: float in [-1.0, 1.0]:
		root.add_child(bar(Vector3(side * 0.082, 0.008, -0.016), EAR * Vector3(side, 1, 1), 0.0075, WHITE, "ceramic"))
	return root
