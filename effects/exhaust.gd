class_name Exhaust
extends CPUParticles3D
## What shoots out of the back of a booster while it burns. Removes itself afterwards.

const LIFE := 0.55

var _left: float


func _init(def: PartDef) -> void:
	_left = def.burn
	var puff := QuadMesh.new()
	puff.size = Vector2.ONE * def.size.x * 1.1
	puff.material = _make_paint()
	mesh = puff
	position.z = def.size.z / 2.0
	amount = 70
	lifetime = LIFE
	direction = Vector3.BACK
	spread = 7.0
	gravity = Vector3.UP
	initial_velocity_min = 5.0
	initial_velocity_max = 9.0
	angle_max = 360.0
	scale_amount_curve = Curve.new()
	scale_amount_curve.max_value = 2.0
	scale_amount_curve.add_point(Vector2(0, 0.5))
	scale_amount_curve.add_point(Vector2(1, 2.0))
	color_ramp = Gradient.new()
	color_ramp.set_color(0, def.exhaust.lightened(0.5))
	color_ramp.set_color(1, Color(def.exhaust.darkened(0.6), 0.0))
	color_ramp.add_point(0.3, Color(def.exhaust, 0.8))


func _process(delta: float) -> void:
	_left -= delta
	emitting = _left > 0.0
	if _left < -LIFE:
		queue_free()


func _make_paint() -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = load("res://textures/dust.png")
	paint.vertex_color_use_as_albedo = true
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	return paint
