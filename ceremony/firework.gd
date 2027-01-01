class_name Firework
extends CPUParticles3D
## A rocket that just burst in the sky: a ball of sparks that sinks and goes out.


func _init(at: Vector3, color: Color) -> void:
	var spark := SphereMesh.new()
	spark.radius = 0.09
	spark.height = 0.18
	spark.radial_segments = 6
	spark.rings = 3
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = color.lightened(0.15)
	spark.material = glow
	mesh = spark
	position = at
	amount = 90
	one_shot = true
	explosiveness = 1.0
	lifetime = 1.9
	direction = Vector3.UP
	spread = 180.0
	initial_velocity_min = 5.0
	initial_velocity_max = 6.5
	damping_min = 2.5
	damping_max = 3.0
	gravity = Vector3(0, -1.8, 0)
	scale_amount_curve = Curve.new()
	scale_amount_curve.add_point(Vector2(0, 1))
	scale_amount_curve.add_point(Vector2(0.6, 0.8))
	scale_amount_curve.add_point(Vector2(1, 0))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	finished.connect(queue_free)
