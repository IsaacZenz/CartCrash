class_name Ragdoll
extends Node3D
## A thrown rider: six loose pieces pinned together, with birds once they land.

var torso: RigidBody3D
var head: RigidBody3D

var _def: Dictionary
var _bodies: Array[RigidBody3D] = []
var _birds := Node3D.new()
var _age := 0.0
var _shirt: Color
var _is_little: bool


func _init(def: Dictionary, shirt: Color, is_little: bool) -> void:
	_def = def
	_shirt = shirt
	_is_little = is_little


func throw(from: Transform3D, velocity: Vector3) -> void:
	var plan := Looks.body_plan(_def.scale)
	var made := {}
	for piece: String in plan:
		var info: Dictionary = plan[piece]
		var body := RigidBody3D.new()
		body.mass = _def.mass * info.mass
		body.collision_layer = 0
		body.collision_mask = 1
		body.angular_damp = 1.5
		body.continuous_cd = true
		body.physics_material_override = PhysicsMaterial.new()
		body.physics_material_override.friction = 0.6
		body.physics_material_override.bounce = 0.35
		var shape := CollisionShape3D.new()
		if piece == "head":
			shape.shape = SphereShape3D.new()
			shape.shape.radius = info.size.x / 2.0
		else:
			shape.shape = BoxShape3D.new()
			shape.shape.size = info.size
		body.add_child(shape)
		body.add_child(Looks.body_piece(piece, info.size, _shirt, _is_little))
		add_child(body)
		body.global_transform = from.translated_local(info.at)
		body.linear_velocity = velocity
		body.reset_physics_interpolation()
		made[piece] = body
		_bodies.append(body)
	torso = made.torso
	head = made.head
	for piece: String in plan:
		if piece != "torso":
			var pin := PinJoint3D.new()
			add_child(pin)
			pin.global_position = from * plan[piece].pin
			pin.node_a = pin.get_path_to(torso)
			pin.node_b = pin.get_path_to(made[piece])
	torso.angular_velocity = Vector3(randf_range(-9, 9), randf_range(-4, 4), randf_range(-9, 9))
	for i in 3:
		var bird := Node3D.new()
		bird.add_child(Looks.ball(0.09, Color("ffe14d")))
		bird.add_child(Looks.cylinder(0.035, 0.1, Color("f08a24"), Vector3(0, 0, -0.11), 0.0))
		bird.get_child(1).rotation.x = -PI / 2.0
		for side in [-1, 1]:
			bird.add_child(Looks.box(Vector3(0.13, 0.02, 0.09), Color("fff2a8"), Vector3(0.1 * side, 0.03, 0)))
		bird.position = Vector3(0.45, 0, 0).rotated(Vector3.UP, TAU * i / 3.0)
		bird.rotation.y = TAU * i / 3.0
		_birds.add_child(bird)
	_birds.visible = false
	_birds.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_birds)


func _physics_process(delta: float) -> void:
	var was := _age
	_age += delta
	if was <= 0.3 and _age > 0.3:
		for body in _bodies:
			body.collision_layer = 8
			body.collision_mask = 1 | 4


func _process(delta: float) -> void:
	if not _birds.visible:
		_birds.visible = _age > 0.8 and torso.linear_velocity.length() < 3.0
	_birds.global_position = head.get_global_transform_interpolated().origin + Vector3.UP * 0.45
	_birds.rotation.y += delta * 5.0
	for bird in _birds.get_children():
		bird.position.y = 0.06 * sin(_age * 14.0 + bird.rotation.y * 2.0)
