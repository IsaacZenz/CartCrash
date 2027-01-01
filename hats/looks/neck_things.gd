extends VanityLook
## Things around the neck. The chest slopes away in front, see _front().

const ROUND := 0.078


static func bow_tie() -> Node3D:
	var tie := group([Meshes.ball(0.015, RED.darkened(0.25), Vector3(0, -0.028, -0.09), "fabric"),
		Meshes.ring(0.072, 0.01, BLACK, Vector3(0, -0.012, 0), "fabric")])
	for side: float in [-1.0, 1.0]:
		var wing := PackedVector2Array([Vector2(0, 0.008), Vector2(side * 0.07, 0.036), Vector2(side * 0.07, -0.036),
			Vector2(0, -0.008)])
		tie.add_child(plate(wing, 0.018, RED, Vector3(0, -0.028, -0.09), "fabric"))
		for spot: Vector2 in [Vector2(0.035, 0.005), Vector2(0.056, -0.014), Vector2(0.056, 0.018)]:
			tie.add_child(blob(Vector3(0.01, 0.01, 0.022), WHITE, Vector3(side * spot.x, spot.y - 0.028, -0.09)))
	return tie


static func striped_scarf() -> Node3D:
	var scarf := Node3D.new()
	for i in 14:
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 14.0) * ROUND
		scarf.add_child(blob(Vector3(0.055, 0.062, 0.055), RED if i % 2 else WHITE, way + Vector3(0,
			-0.005 + 0.006 * cos(i), 0), "fabric"))
	for i in 7:
		var tail := Meshes.box(Vector3(0.062, 0.043, 0.022), WHITE if i % 2 else RED,
			_front(-0.05 - i * 0.041) + Vector3(0.045, 0, -0.012),
			"fabric", 0.008)
		scarf.add_child(turned(tail, Vector3(-0.2, 0, 0)))
	return scarf


static func gold_chain() -> Node3D:
	var chain := Node3D.new()
	for i in 22:
		var turn := TAU * i / 22.0
		var drop := pow((1.0 + cos(turn)) / 2.0, 1.5)
		var at := Vector3(sin(turn) * lerpf(0.082, 0.1, drop), -0.02 - drop * 0.13, 0.0)
		at.z = lerpf(0.07, _front(at.y).z - 0.012, (1.0 + cos(turn)) / 2.0)
		chain.add_child(Meshes.ball(0.013, GOLD, at, "gold"))
	var plate_at := _front(-0.2) + Vector3(0, 0, -0.02)
	chain.add_child(lay_down(Meshes.cylinder(0.045, 0.014, GOLD, plate_at, -1.0, "gold")))
	var sign_shape := Label3D.new()
	sign_shape.text = "$"
	sign_shape.font_size = 96
	sign_shape.pixel_size = 0.0008
	sign_shape.modulate = Color("6b4a08")
	sign_shape.outline_size = 0
	sign_shape.position = plate_at + Vector3(0, 0, -0.009)
	sign_shape.rotation.y = PI
	chain.add_child(sign_shape)
	return chain


static func flower_lei() -> Node3D:
	var lei := Node3D.new()
	var colors := [Color("ee5c9a"), Color("f7c531"), WHITE, Color("ef6a24"), Color("9a5bd0")]
	for i in 18:
		var turn := TAU * i / 18.0
		var front := (1.0 + cos(turn)) / 2.0
		var at := Vector3(sin(turn) * 0.105, -0.025 - front * 0.12, 0)
		at.z = lerpf(0.075, _front(at.y).z - 0.012, front)
		for j in 4:
			var petal := Vector3.RIGHT.rotated(Vector3.BACK, TAU * j / 4.0) * 0.015
			lei.add_child(blob(Vector3(0.032, 0.032, 0.026), colors[i % 5], at + petal, "fabric"))
		lei.add_child(Meshes.ball(0.01, GOLD, at + Vector3(0, 0, -0.012)))
	return lei


static func cowbell() -> Node3D:
	var at := _front(-0.13) + Vector3(0, 0, -0.035)
	var bell := Meshes.cylinder(0.048, 0.075, GOLD.darkened(0.15), at, 0.03, "gold")
	bell.mesh.radial_segments = 4
	return group([
		Meshes.ring(0.088, 0.018, Color("6b3a20"), Vector3(0, -0.015, 0), "fabric"),
		bar(Vector3(0, -0.02, -0.08), at + Vector3(0, 0.035, 0), 0.012, Color("6b3a20"), "fabric"),
		turned(bell, Vector3(0, PI / 4.0, 0)),
		Meshes.ball(0.014, BLACK, at + Vector3(0, -0.045, 0), "metal")])


static func medal() -> Node3D:
	var at := _front(-0.24) + Vector3(0, 0, -0.018)
	var things: Array = [
		lay_down(Meshes.cylinder(0.05, 0.012, GOLD, at, -1.0, "gold")),
		plate(star(5, 0.034, 0.015), 0.018, GOLD.darkened(0.25), at, "gold")]
	for side: float in [-1.0, 1.0]:
		things.append(bar(Vector3(side * 0.075, -0.01, 0), Vector3(side * 0.07, -0.05, _front(-0.05).z - 0.006), 0.012, RED,
			"fabric"))
		things.append(bar(Vector3(side * 0.07, -0.05, _front(-0.05).z - 0.006), at + Vector3(side * 0.008, 0.045, 0), 0.012,
			RED, "fabric"))
	things.append(Meshes.ring(0.08, 0.012, RED, Vector3(0, -0.005, 0.005), "fabric"))
	return group(things)


static func ruff_collar() -> Node3D:
	var ruff := group([Meshes.cylinder(0.12, 0.022, WHITE.darkened(0.1), Vector3(0, 0.0, 0), -1.0, "fabric")])
	for i in 26:
		var turn := TAU * i / 26.0
		var way := Vector3.FORWARD.rotated(Vector3.UP, turn) * 0.115
		var fold := blob(Vector3(0.022, 0.06, 0.1), WHITE, way + Vector3(0, 0.006 if i % 2 else -0.006, 0), "fabric")
		ruff.add_child(turned(fold, Vector3(0, turn, 0)))
	return ruff


static func novelty_tie() -> Node3D:
	var blue := Color("2d66b1")
	var tie := group([Meshes.ring(0.074, 0.012, blue, Vector3(0, -0.01, 0), "fabric"),
		Meshes.box(Vector3(0.05, 0.045, 0.03), blue, _front(-0.03) + Vector3(0, 0, -0.012), "fabric", 0.01)])
	var flat := PackedVector2Array([Vector2(-0.03, 0), Vector2(0.03, 0), Vector2(0.085, -0.38), Vector2(0, -0.47),
		Vector2(-0.085, -0.38)])
	var cloth := group([plate(flat, 0.012, blue, Vector3.ZERO, "fabric")])
	for i in 4:
		var y := -0.09 - i * 0.09
		cloth.add_child(blob(Vector3(0.05, 0.028, 0.016), Color("f39a2c"), Vector3(0.004, y, -0.002), "ceramic"))
		cloth.add_child(plate(PackedVector2Array([Vector2(0.024, y), Vector2(0.044, y + 0.014), Vector2(0.044, y - 0.014)]),
			0.014,
			Color("f39a2c"), Vector3(0, 0, -0.001)))
	cloth.position = _front(-0.045) + Vector3(0, 0, -0.022)
	cloth.rotation.x = 0.17
	tie.add_child(cloth)
	return tie


static func toilet_seat() -> Node3D:
	var seat := Meshes.ring(0.155, 0.055, WHITE, Vector3(0, -0.005, -0.02), "ceramic")
	seat.scale = Vector3(1.0, 0.6, 1.2)
	return group([turned(seat, Vector3(-0.2, 0, 0)),
		Meshes.box(Vector3(0.1, 0.02, 0.03), Color("a5abae"), Vector3(0, 0.032, 0.155), "metal")])


## The front of someone's clothes at this height, straight below the chin.
static func _front(y: float) -> Vector3:
	return Vector3(0, y, -0.072 - minf(-y, 0.25) * 0.24)


## The real one, for beating the game: as big as a plate, on a wide ribbon.
static func gold_medal() -> Node3D:
	var at := _front(-0.26) + Vector3(0, 0, -0.022)
	var number := Label3D.new()
	number.text = "1"
	number.font = SignLook.title_font()
	number.font_size = 128
	number.pixel_size = 0.0007
	number.modulate = Color("7a5408")
	number.outline_size = 0
	number.position = at + Vector3(0, 0, -0.013)
	number.rotation.y = PI
	var things: Array = [number,
		lay_down(Meshes.cylinder(0.073, 0.014, GOLD, at, -1.0, "gold")),
		lay_down(Meshes.ring(0.08, 0.014, GOLD.lightened(0.25), at + Vector3(0, 0, -0.005), "gold")),
		Meshes.ring(0.083, 0.014, RED, Vector3(0, -0.005, 0.005), "fabric")]
	for side: float in [-1.0, 1.0]:
		var shoulder := Vector3(side * 0.075, -0.05, _front(-0.05).z - 0.008)
		for stripe in 3:
			var aside := Vector3(side * (stripe - 1) * 0.02, 0, 0)
			var color: Color = [RED, WHITE, Color("2d66b1")][stripe]
			things.append(bar(Vector3(side * 0.07, -0.005, 0) + aside, shoulder + aside, 0.0105, color, "fabric"))
			things.append(bar(shoulder + aside, at + Vector3(side * 0.012, 0.072, 0) + aside * 0.6, 0.0105, color, "fabric"))
	return group(things)
