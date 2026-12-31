class_name Puppet
## Takes a physics object out of physics, so it only goes where the host says.


static func make(body: RigidBody3D) -> void:
	# Unlike a static object, a kinematic one may be moved at any time.
	body.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	body.freeze = true
	body.contact_monitor = false
	body.collision_mask = 0
