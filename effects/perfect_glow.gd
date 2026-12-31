class_name PerfectGlow
extends Node3D
## A golden light with a beam above it, so a perfect part is easy to spot in the mess.

const GOLD := Color(1.0, 0.82, 0.25, 0.3)
const HEIGHT := 3.0


func _init() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var beam := Meshes.cylinder(0.3, HEIGHT, Color.WHITE, Vector3(0, HEIGHT / 2.0, 0), 0.12)
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	paint.albedo_color = GOLD
	beam.material_override = paint
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(beam)
	var light := OmniLight3D.new()
	light.light_color = Color(GOLD, 1.0)
	light.light_energy = 2.0
	light.omni_range = 3.0
	light.position.y = 0.6
	add_child(light)


## Stays upright however the part lies.
func _process(_delta: float) -> void:
	var part: RigidBody3D = get_parent()
	global_position = part.get_global_transform_interpolated().origin
