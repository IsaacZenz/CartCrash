extends VanityLook
## Things on the back. They are kept short, because people also sit with them on.


static func hero_cape() -> Node3D:
	return _cape(RED, Color("e9b93a"))


static func golden_cape() -> Node3D:
	var cape := _cape(GOLD, WHITE, "gold")
	for i in 11:
		var at := Vector3(lerpf(-0.17, 0.17, i / 10.0), 0.15 - 0.012 * cos(lerpf(-1.5, 1.5, i / 10.0)), 0.03)
		cape.add_child(Meshes.ball(0.032, WHITE, at, "fabric"))
		if i % 2:
			cape.add_child(Meshes.ball(0.009, BLACK, at + Vector3(0, 0, 0.027)))
	return cape


static func angel_wings() -> Node3D:
	var root := Node3D.new()
	for side: float in [-1.0, 1.0]:
		var wing := Node3D.new()
		for i in 8:
			var share := i / 7.0
			var feather := blob(Vector3(0.062, lerpf(0.36, 0.17, share), 0.02), WHITE.darkened(0.03 * (i % 2)),
				Vector3(side * (0.06 + share * 0.24), 0.06 - lerpf(0.13, 0.0, share), 0.012 * (i % 2)), "fabric")
			wing.add_child(turned(feather, Vector3(0, 0, side * lerpf(0.05, 0.9, share))))
		wing.add_child(bar(Vector3(side * 0.02, 0.05, 0), Vector3(side * 0.3, 0.13, 0), 0.026, WHITE, "fabric", 0.014))
		wing.position = Vector3(side * 0.02, 0.03, 0.045)
		wing.rotation.y = side * -0.45
		root.add_child(wing)
	return root


static func butterfly_wings() -> Node3D:
	var root := group([bar(Vector3(0, 0.12, 0.03), Vector3(0, -0.12, 0.03), 0.012, BLACK, "plain", 0.006)])
	for side: float in [-1.0, 1.0]:
		var wing := Node3D.new()
		for spot: Array in [[Vector3(0.14, 0.12, 0), Vector3(0.28, 0.2, 0.012), 0.5], [Vector3(0.11, -0.07, 0), Vector3(0.2,
			0.15, 0.012), -0.5]]:
			var at: Vector3 = spot[0] * Vector3(side, 1, 1)
			var turn := Vector3(0, 0, side * spot[2])
			wing.add_child(turned(blob(spot[1], BLACK, at), turn))
			wing.add_child(turned(blob(spot[1] * Vector3(0.84, 0.8, 1.3), Color("ef7d22"), at), turn))
			wing.add_child(blob(Vector3(0.045, 0.045, 0.02), Color("f7d56a"), at + Vector3(side * 0.05, 0.025, 0)))
		wing.position.z = 0.035
		wing.rotation.y = side * -0.4
		root.add_child(wing)
	return root


static func wind_up_key() -> Node3D:
	var steel := Color("b9bec2")
	var key: Array = [Meshes.cylinder(0.014, 0.12, steel, Vector3.ZERO, -1.0, "metal")]
	for side: float in [-1.0, 1.0]:
		key.append(lay_down(Meshes.ring(0.062, 0.02, steel, Vector3(side * 0.056, 0.09, 0), "metal")))
	var turning := spinning(key, 0.35)
	var holder := lay_down(group([turning]))
	holder.position.z = 0.07
	return group([holder, lay_down(Meshes.cylinder(0.035, 0.015, steel.darkened(0.3), Vector3(0, 0, 0.006), -1.0,
		"metal"))])


static func shark_fin() -> Node3D:
	var gray := Color("6f8290")
	var flat := PackedVector2Array([Vector2(0, 0.14), Vector2(0.09, 0.09), Vector2(0.17, -0.01), Vector2(0.2, -0.11),
		Vector2(0.13, -0.08),
		Vector2(0, -0.12)])
	var fin := turned(plate(flat, 0.03, gray, Vector3.ZERO, "rubber"), Vector3(0, -PI / 2.0, 0))
	return group([fin, blob(Vector3(0.09, 0.29, 0.05), gray, Vector3(0, 0.005, 0.005), "rubber")])


static func bottle_rockets() -> Node3D:
	var pack := group([Meshes.box(Vector3(0.12, 0.13, 0.03), Color("5d6468"), Vector3(0, 0.02, 0.015), "metal")])
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * 0.07, 0.0, 0.075)
		pack.add_child(Meshes.cylinder(0.055, 0.2, Color("3a1a10"), at, -1.0, "ceramic"))
		pack.add_child(Meshes.cylinder(0.057, 0.07, RED, at))
		pack.add_child(Meshes.cylinder(0.055, 0.06, Color("3a1a10"), at + Vector3(0, 0.13, 0), 0.018, "ceramic"))
		pack.add_child(Meshes.cylinder(0.02, 0.022, WHITE, at + Vector3(0, 0.168, 0)))
		pack.add_child(Meshes.cylinder(0.045, 0.05, Color("8d9296"), at + Vector3(0, -0.12, 0), 0.025, "metal"))
		pack.add_child(glowing(Meshes.cylinder(0.002, 0.09, Color("ff9a2e"), at + Vector3(0, -0.18, 0), 0.028), 1.6))
	return pack


static func red_balloon() -> Node3D:
	var top := Vector3(0.05, 0.92, 0.12)
	var balloon := group([
		bar(Vector3(0, 0.05, 0.02), Vector3(-0.02, 0.4, 0.12), 0.002, WHITE),
		bar(Vector3(-0.02, 0.4, 0.12), top - Vector3(0, 0.17, 0), 0.002, WHITE),
		blob(Vector3(0.27, 0.32, 0.27), Color("e3323a"), top, "ceramic"),
		Meshes.cylinder(0.018, 0.022, Color("b92229"), top - Vector3(0, 0.165, 0), 0.004)])
	return balloon


static func teddy_backpack() -> Node3D:
	var fur := Color("9a6a3c")
	var bear := group([
		blob(Vector3(0.18, 0.21, 0.12), fur, Vector3(0, -0.03, 0.06), "fabric"),
		blob(Vector3(0.1, 0.12, 0.05), fur.lightened(0.35), Vector3(0, -0.04, 0.108), "fabric"),
		Meshes.ball(0.075, fur, Vector3(0, 0.12, 0.075), "fabric"),
		blob(Vector3(0.055, 0.045, 0.045), fur.lightened(0.35), Vector3(0, 0.105, 0.14), "fabric"),
		Meshes.ball(0.011, BLACK, Vector3(0, 0.115, 0.163), "ceramic")])
	for side: float in [-1.0, 1.0]:
		bear.add_child(Meshes.ball(0.028, fur, Vector3(side * 0.055, 0.18, 0.07), "fabric"))
		bear.add_child(Meshes.ball(0.009, BLACK, Vector3(side * 0.027, 0.138, 0.142), "ceramic"))
		bear.add_child(turned(blob(Vector3(0.055, 0.13, 0.06), fur, Vector3(side * 0.1, 0.0, 0.085), "fabric"), Vector3(0,
			0, side * 0.5)))
		bear.add_child(blob(Vector3(0.07, 0.07, 0.11), fur, Vector3(side * 0.055, -0.125, 0.11), "fabric"))
	return bear


## Hangs in folds from the shoulders, and ends above the seat.
static func _cape(color: Color, trim: Color, finish := "fabric") -> Node3D:
	var cape := Node3D.new()
	for i in 9:
		var share := lerpf(-1.0, 1.0, i / 8.0)
		var out := 0.02 + (0.014 if i % 2 else 0.0)
		cape.add_child(bar(Vector3(share * 0.16, 0.15, 0.012), Vector3(share * 0.21, -0.3, 0.05 + out), 0.022,
			color.darkened(0.12 * (i % 2)), finish, 0.034))
	for side: float in [-1.0, 1.0]:
		cape.add_child(Meshes.ball(0.026, trim, Vector3(side * 0.155, 0.155, -0.03), "gold"))
	return cape
