extends Node3D
## Snow that keeps falling around whoever is looking.

const FLAKES := 900
const AROUND := Vector3(22, 9, 22)


func _init(_ground: Ground) -> void:
	var snow := CPUParticles3D.new()
	snow.amount = FLAKES
	snow.lifetime = 6.0
	snow.preprocess = 6.0
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = AROUND
	snow.direction = Vector3(0.4, -1, 0.1)
	snow.spread = 14.0
	snow.gravity = Vector3.ZERO
	snow.initial_velocity_min = 1.4
	snow.initial_velocity_max = 2.6
	var flake := SphereMesh.new()
	flake.radius = 0.025
	flake.height = 0.05
	flake.radial_segments = 5
	flake.rings = 2
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flake.material = paint
	snow.mesh = flake
	snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(snow)


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		global_position = camera.global_position + Vector3.UP * 3.0
