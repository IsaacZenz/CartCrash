class_name Motion
## How fast something is going, also when it is moved by a friend's computer. Physics
## counts those as standing still, so online/movers.gd writes their speed down.


static func speed(body: RigidBody3D) -> float:
	return body.get_meta("speed", 0.0) if body.freeze else body.linear_velocity.length()


static func note_speed(body: RigidBody3D, speed_now: float) -> void:
	body.set_meta("speed", speed_now)
