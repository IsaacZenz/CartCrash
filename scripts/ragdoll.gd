class_name Ragdoll
extends Node3D
## A thrown rider with a spine, elbows and knees that bend the right way.
## Hard knocks can pop an arm off. Birds circle once they land.

signal arm_popped(at: Vector3)

## Speed change (m/s) in one step that pops an arm off.
const ARM_POP := 10.0
const MAX_SPIN := 25.0

## The chest. The camera follows this.
var torso: RigidBody3D
var head: RigidBody3D
var arms_lost := 0

var _def: Dictionary
var _shirt: Color
var is_little: bool
var _missing: Array[String]
var _bodies: Array[RigidBody3D] = []
var _made := {}
var _shoulders := {}
var _arm_speed := {}
var _birds := Node3D.new()
var _age := 0.0


## `missing` lists sides ("l", "r") whose arm already came off on the cart.
func _init(def: Dictionary, shirt: Color, little: bool, missing: Array[String] = []) -> void:
	_def = def
	_shirt = shirt
	is_little = little
	_missing = missing


func throw(from: Transform3D, velocity: Vector3, spin := 9.0) -> void:
	var plan := Looks.body_plan(_def.scale)
	for piece: String in plan:
		if not _is_missing(piece):
			_add_piece(piece, plan[piece], from, velocity)
	for piece: String in plan:
		if plan[piece].has("to") and _made.has(piece):
			_add_joint(piece, plan[piece], from)
	torso = _made.chest
	head = _made.head
	for side in _missing:
		_add_bone("chest", plan["arm_" + side].pin - plan.chest.at, 0.0)
	torso.angular_velocity = Vector3(randf_range(-1, 1), randf_range(-0.4, 0.4), randf_range(-1, 1)) * spin
	_add_birds()


## Makes just an arm, for one that came off while its owner stayed on the cart.
static func loose_arm(def: Dictionary, shirt: Color, side: String, from: Transform3D, velocity: Vector3) -> Ragdoll:
	var arm := Ragdoll.new(def, shirt, false)
	var plan := Looks.body_plan(def.scale)
	arm.ready.connect(func() -> void:
		for piece: String in ["arm_" + side, "hand_" + side]:
			arm._add_piece(piece, plan[piece], from, velocity)
		arm._add_joint("hand_" + side, plan["hand_" + side], from)
		arm._add_bone("arm_" + side, Vector3(0, plan["arm_" + side].size.y / 2.0, 0), 0.0)
		arm._made["arm_" + side].angular_velocity = Vector3(randf_range(-14, 14), randf_range(-14, 14), randf_range(-14, 14)))
	return arm


func _is_missing(piece: String) -> bool:
	return _missing.any(func(side: String) -> bool: return piece in ["arm_" + side, "hand_" + side])


func _add_piece(piece: String, info: Dictionary, from: Transform3D, velocity: Vector3) -> void:
	var body := RigidBody3D.new()
	body.mass = _def.mass * info.mass
	body.collision_layer = 0
	body.collision_mask = 1
	body.angular_damp = 2.0
	body.physics_material_override = PhysicsMaterial.new()
	body.physics_material_override.friction = 0.6
	body.physics_material_override.bounce = 0.3
	var shape := CollisionShape3D.new()
	if piece == "head":
		shape.shape = SphereShape3D.new()
		shape.shape.radius = info.size.x / 2.0
	else:
		shape.shape = BoxShape3D.new()
		shape.shape.size = info.size
	body.add_child(shape)
	body.add_child(Looks.body_piece(piece, info.size, _shirt, is_little))
	add_child(body)
	body.global_transform = from.translated_local(info.at)
	body.linear_velocity = velocity
	body.reset_physics_interpolation()
	_made[piece] = body
	_bodies.append(body)


func _add_joint(piece: String, info: Dictionary, from: Transform3D) -> void:
	var joint: Joint3D
	var facing: Basis
	if info.bend is Array:
		# A hinge turns around its own Z, which has to point sideways across the body.
		joint = HingeJoint3D.new()
		facing = Basis(Vector3.UP, PI / 2.0)
		joint.set_flag(HingeJoint3D.FLAG_USE_LIMIT, true)
		joint.set_param(HingeJoint3D.PARAM_LIMIT_LOWER, deg_to_rad(info.bend[0]))
		joint.set_param(HingeJoint3D.PARAM_LIMIT_UPPER, deg_to_rad(info.bend[1]))
	else:
		# A cone twists around its own X, which has to point along the limb.
		joint = ConeTwistJoint3D.new()
		facing = Basis(Quaternion(Vector3.RIGHT, info.along))
		joint.set_param(ConeTwistJoint3D.PARAM_SWING_SPAN, deg_to_rad(info.bend))
		joint.set_param(ConeTwistJoint3D.PARAM_TWIST_SPAN, deg_to_rad(30.0))
	add_child(joint)
	joint.global_transform = Transform3D(from.basis * facing, from * info.pin)
	joint.node_a = joint.get_path_to(_made[info.to])
	joint.node_b = joint.get_path_to(_made[piece])
	if piece.begins_with("arm_"):
		_shoulders[piece] = joint


func _add_bone(piece: String, at: Vector3, sideways: float) -> void:
	var bone := Looks.bone(0.09 * _def.scale)
	bone.position = at
	bone.rotation.z = sideways
	_made[piece].add_child(bone)


func pop_arm(piece: String) -> void:
	var shoulder: Joint3D = _shoulders[piece]
	_shoulders.erase(piece)
	shoulder.queue_free()
	arms_lost += 1
	var arm: RigidBody3D = _made[piece]
	var plan := Looks.body_plan(_def.scale)
	_add_bone(piece, Vector3(0, plan[piece].size.y / 2.0, 0), 0.0)
	var outward := 1.0 if piece == "arm_r" else -1.0
	_add_bone("chest", plan[piece].pin - plan.chest.at, -PI / 2.0 * outward)
	arm.linear_velocity = torso.linear_velocity + Vector3(randf_range(-2, 2), randf_range(3, 6), randf_range(-2, 2))
	arm.angular_velocity = Vector3(randf_range(-14, 14), randf_range(-14, 14), randf_range(-14, 14))
	arm_popped.emit(arm.global_position)


func _physics_process(delta: float) -> void:
	var was := _age
	_age += delta
	for body in _bodies:
		body.angular_velocity = body.angular_velocity.limit_length(MAX_SPIN)
	if was <= 0.3 and _age > 0.3:
		for body in _bodies:
			body.collision_layer = 8
			body.collision_mask = 1 | 4
	for piece: String in _shoulders.keys():
		var now: Vector3 = _made[piece].linear_velocity
		var before: Vector3 = _arm_speed.get(piece, now)
		_arm_speed[piece] = now
		if not is_little and _age > 0.1 and now.distance_to(before) > ARM_POP:
			pop_arm(piece)


func _process(delta: float) -> void:
	if not head:
		return
	if not _birds.visible:
		_birds.visible = _age > 0.8 and torso.linear_velocity.length() < 3.0
	_birds.global_position = head.get_global_transform_interpolated().origin + Vector3.UP * 0.45
	_birds.rotation.y += delta * 5.0
	for bird in _birds.get_children():
		bird.position.y = 0.06 * sin(_age * 14.0 + bird.rotation.y * 2.0)


func _add_birds() -> void:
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
