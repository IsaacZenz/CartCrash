extends Node3D
## Fields of ripe wheat along both sides of the road.

const PATCH := 24.0
const PER_PATCH := 950
const VISIBLE := 110.0
const NEAREST := 2.4
const DEEP := 26.0

var _ground: Ground


func _init(ground: Ground) -> void:
	_ground = ground
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var stalks := _make_stalks()
	var z := -ground.level.length
	while z < ground.level.length:
		for side: float in [-1.0, 1.0]:
			# The scrap bins and the way up to them stay clear.
			if absf(z + PATCH / 2.0) > 26.0:
				add_child(_make_field(rng, stalks, side, z))
		z += PATCH


func _make_field(rng: RandomNumberGenerator, stalks: Mesh, side: float, z: float) -> Node3D:
	var middle := _ground.on_ground(side * 16.0, z + PATCH / 2.0)
	var places := []
	for i in PER_PATCH:
		var deep := z + rng.randf() * (PATCH - 1.5)
		var x := _ground.road_x(deep) + side * (Ground.TRACK + NEAREST + DEEP * rng.randf())
		var size := Vector3(1.9, rng.randf_range(1.5, 2.1), 1.9)
		var turn := Basis(Vector3.UP, rng.randf() * TAU).scaled(size)
		places.append(Transform3D(turn, _ground.on_ground(x, deep) - middle))
	var field := Scatter.make(stalks, places)
	field.position = middle
	field.visibility_range_end = VISIBLE
	field.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return field


func _make_stalks() -> Mesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 2:
		var side := Vector3.RIGHT.rotated(Vector3.UP, PI * i / 2.0) * 0.4
		var up := Vector3.UP * 0.6
		Scatter.add_card(tool, [-side, side, side + up, -side + up], Vector3.UP)
	tool.set_material(Scatter.cut_out("grass_blades", Color(1.45, 0.82, 0.6)))
	return tool.commit()
