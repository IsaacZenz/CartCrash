class_name Burst
extends CPUParticles3D
## A puff of little blocks that removes itself when done.


func _init(at: Vector3, color: Color, count: int, speed: float, size: float) -> void:
	var block := BoxMesh.new()
	block.size = Vector3.ONE * size
	block.material = Finishes.make("plain", color)
	mesh = block
	position = at
	amount = count
	one_shot = true
	explosiveness = 1.0
	lifetime = 1.1
	direction = Vector3.UP
	spread = 85.0
	initial_velocity_min = speed * 0.4
	initial_velocity_max = speed
	angular_velocity_max = 400.0
	scale_amount_curve = Curve.new()
	scale_amount_curve.add_point(Vector2(0, 1))
	scale_amount_curve.add_point(Vector2(1, 0))
	finished.connect(queue_free)
