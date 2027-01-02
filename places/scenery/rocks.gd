class_name Rocks
extends Node3D
## Half-buried rocks on the banks. Only scenery.

const COUNT := 170
const KINDS := 3

var _look: Dictionary


func _init(ground: Ground) -> void:
	_look = ground.level.place.scenery_look.get("rocks", {})
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for kind in KINDS:
		var places := []
		for i in COUNT / KINDS:
			var x := (Ground.TRACK + 1.0 + 26.0 * rng.randf()) * (1.0 if i % 2 else -1.0)
			var z := rng.randf_range(-ground.level.length, ground.level.length)
			var at := ground.on_ground(ground.road_x(z) + x, z)
			var size := lerpf(0.15, _look.get("most", 0.9), pow(rng.randf(), 3.0))
			var turn := Basis.from_euler(Vector3(rng.randf(), rng.randf() * TAU, rng.randf()))
			places.append(Transform3D(turn.scaled(Vector3(1.2, 0.8, 1.0) * size), at))
		add_child(Scatter.make(_make_rock(kind), places))


## A ball pushed in and out by noise.
func _make_rock(kind: int) -> ArrayMesh:
	var noise := FastNoiseLite.new()
	noise.seed = kind
	noise.frequency = 0.9
	var ball := SphereMesh.new()
	ball.radial_segments = 20
	ball.rings = 10
	ball.radius = 1.0
	ball.height = 2.0
	var shape := ball.get_mesh_arrays()
	var points: PackedVector3Array = shape[Mesh.ARRAY_VERTEX]
	for i in points.size():
		points[i] *= 1.0 + 0.55 * noise.get_noise_3dv(points[i])
	shape[Mesh.ARRAY_VERTEX] = points
	var rough := ArrayMesh.new()
	rough.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, shape)
	var tool := SurfaceTool.new()
	tool.create_from(rough, 0)
	tool.generate_normals()
	tool.set_material(_make_paint())
	return tool.commit()


func _make_paint() -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = load("res://textures/rock.jpg")
	paint.albedo_color = _look.get("tint", Color.WHITE)
	paint.uv1_triplanar = true
	paint.uv1_scale = Vector3.ONE * 0.6
	paint.roughness = 0.95
	return paint
