extends Node3D
## Lamp posts and parked cars along the street.

const LAMP := Color("2d3338")
const GLASS := Color("f5e9c4")
const PAINTS: Array[Color] = [Color("9a2f2a"), Color("2e4f78"), Color("d4d2cb"), Color("33363a"), Color("c49a2d"),
	Color("4c6b4a")]
const LAMP_GAP := 22.0
const CAR_GAP := 11.0


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	var lamps := []
	var cars: Array[Array] = []
	for paint in PAINTS:
		cars.append([])
	for side: float in [-1.0, 1.0]:
		for i in int(Hill.level.length * 2.0 / LAMP_GAP):
			var z := -Hill.level.length + (i + 0.5) * LAMP_GAP
			lamps.append(Transform3D(Basis(Vector3.UP, PI if side > 0.0 else 0.0), Hill.on_ground(side * 9.4, z)))
		for i in int(Hill.level.length * 2.0 / CAR_GAP):
			var z := -Hill.level.length + (i + 0.5) * CAR_GAP + rng.randf_range(-1.5, 1.5)
			# People run around in the middle.
			if absf(z) > 34.0 and absf(z) < Hill.level.length - 14.0 and rng.randf() < 0.6:
				var lean := Basis(Vector3.RIGHT, Hill.slope(side * 12.2, z)) * Basis(Vector3.UP, rng.randf_range(-0.05, 0.05))
				cars[rng.randi() % PAINTS.size()].append(Transform3D(lean, Hill.on_ground(side * 12.2, z)))
	add_child(Scatter.make(Bake.mesh(_make_lamp()), lamps))
	for i in PAINTS.size():
		add_child(Scatter.make(Bake.mesh(load("res://obstacles/looks/parked_car.gd").new(PAINTS[i])), cars[i]))


func _make_lamp() -> Node3D:
	var lamp := Node3D.new()
	lamp.add_child(Meshes.cylinder(0.14, 0.7, LAMP, Vector3(0, 0.35, 0), 0.09, "metal"))
	lamp.add_child(Meshes.cylinder(0.07, 5.2, LAMP, Vector3(0, 2.8, 0), 0.05, "metal"))
	lamp.add_child(Meshes.box(Vector3(1.3, 0.08, 0.08), LAMP, Vector3(0.6, 5.35, 0), "metal"))
	lamp.add_child(Meshes.ball(0.24, GLASS, Vector3(1.25, 5.2, 0), "ceramic"))
	return lamp
