class_name Dust
extends CPUParticles3D
## A soft cloud of dust that spreads, fades and removes itself.


func _init(at: Vector3, color: Color, count: int, speed: float, size: float) -> void:
	var puff := QuadMesh.new()
	puff.size = Vector2.ONE * size
	puff.material = _make_paint()
	mesh = puff
	position = at
	amount = count
	one_shot = true
	explosiveness = 0.95
	lifetime = 1.8
	direction = Vector3.UP
	spread = 90.0
	initial_velocity_min = speed * 0.3
	initial_velocity_max = speed
	damping_min = speed * 0.7
	damping_max = speed
	gravity = Vector3(0, 0.3, 0)
	angle_max = 360.0
	scale_amount_min = 0.6
	scale_amount_curve = Curve.new()
	scale_amount_curve.max_value = 2.5
	scale_amount_curve.add_point(Vector2(0, 0.5))
	scale_amount_curve.add_point(Vector2(1, 2.5))
	color_ramp = Gradient.new()
	color_ramp.set_color(0, Color(color, 0.75))
	color_ramp.set_color(1, Color(color, 0.0))
	finished.connect(queue_free)


func _make_paint() -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = load("res://textures/dust.png")
	paint.vertex_color_use_as_albedo = true
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	paint.roughness = 1.0
	return paint
