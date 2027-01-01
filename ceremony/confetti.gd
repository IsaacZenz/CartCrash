class_name Confetti
extends CPUParticles3D
## Slips of colored paper, tumbling down.

const PAPER := Vector3(0.05, 0.08, 0.004)


## It keeps snowing paper over the whole hilltop.
static func rain() -> Confetti:
	var paper := Confetti.new()
	paper.amount = 420
	paper.lifetime = 7.0
	paper.preprocess = 6.0
	paper.position.y = 9.0
	paper.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	paper.emission_box_extents = Vector3(8, 0.5, 7)
	paper.direction = Vector3.DOWN
	paper.initial_velocity_min = 0.9
	paper.initial_velocity_max = 1.5
	paper.gravity = Vector3(0.05, -0.08, 0)
	return paper


## One bang from a cannon. It removes itself.
static func shot(at: Vector3, way: Vector3) -> Confetti:
	var paper := Confetti.new()
	paper.amount = 130
	paper.lifetime = 4.0
	paper.one_shot = true
	paper.explosiveness = 0.97
	paper.position = at
	paper.direction = way
	paper.spread = 14.0
	paper.initial_velocity_min = 6.0
	paper.initial_velocity_max = 13.0
	paper.damping_min = 4.0
	paper.damping_max = 6.0
	paper.gravity = Vector3(0, -2.2, 0)
	paper.finished.connect(paper.queue_free)
	return paper


static func piece(size: Vector3, color: Color) -> BoxMesh:
	var mesh_shape := BoxMesh.new()
	mesh_shape.size = size
	mesh_shape.material = Finishes.make("plain", color)
	return mesh_shape


func _init() -> void:
	mesh = piece(PAPER, Color.WHITE)
	mesh.material.vertex_color_use_as_albedo = true
	color_initial_ramp = Gradient.new()
	color_initial_ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var colors := PackedColorArray(Banner.COLORS)
	color_initial_ramp.offsets = PackedFloat32Array(range(colors.size()).map(func(i: int) -> float:
		return float(i) / colors.size()))
	color_initial_ramp.colors = colors
	set_particle_flag(CPUParticles3D.PARTICLE_FLAG_ROTATE_Y, true)
	angle_max = 360.0
	angular_velocity_min = -500.0
	angular_velocity_max = 500.0
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
