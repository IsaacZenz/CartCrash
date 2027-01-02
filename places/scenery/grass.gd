class_name Grass
extends Node3D
## Tufts of tall grass, thickest along the edge of the road.

const PATCH := 34.0
const PER_PATCH := 520
const VISIBLE := 75.0

var _ground: Ground
var _tint: Color


func _init(ground: Ground) -> void:
	_ground = ground
	_tint = ground.level.place.scenery_look.get("grass", {}).get("tint", Color(0.8, 0.8, 0.75))
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var tuft := _make_tuft()
	var z := -ground.level.length - 8.0
	while z < ground.level.length + 8.0:
		for side in [-1.0, 1.0]:
			add_child(_make_patch(rng, tuft, side, z))
		z += PATCH


## Grass is drawn a patch at a time, so far-off patches can be skipped.
func _make_patch(rng: RandomNumberGenerator, tuft: Mesh, side: float, z: float) -> Node3D:
	var middle := _beside(side * 12.0, z + PATCH / 2.0)
	var places := []
	for i in PER_PATCH:
		var x := side * (Ground.TRACK - 0.9 + 15.0 * pow(rng.randf(), 2.0))
		var at := _beside(x, z + rng.randf() * PATCH)
		var size := Vector3(1.0, rng.randf_range(0.6, 1.3), 1.0) * rng.randf_range(0.6, 1.3)
		# Standing square to the ground, so it is lit the same as the ground around it.
		var lean := Basis(Quaternion(Vector3.UP, _ground.facing(at.x, at.z)))
		var turn := Basis(Vector3.UP, rng.randf() * TAU).scaled(size)
		places.append(Transform3D(lean * turn, at - middle))
	var patch := Scatter.make(tuft, places)
	patch.position = middle
	patch.visibility_range_end = VISIBLE
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return patch


## `x` counts from the middle of the road.
func _beside(x: float, z: float) -> Vector3:
	return _ground.on_ground(_ground.road_x(z) + x, z)


func _make_tuft() -> Mesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 3:
		var side := Vector3.RIGHT.rotated(Vector3.UP, PI * i / 3.0) * 0.35
		var up := Vector3.UP * 0.5
		Scatter.add_card(tool, [-side, side, side + up, -side + up], Vector3.UP)
	tool.set_material(Scatter.cut_out("grass_blades", _tint))
	return tool.commit()
