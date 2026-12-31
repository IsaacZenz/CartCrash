class_name LimpBody
extends Node3D
## Loose body pieces pinned together at joints that bend like a person's.
## Ragdoll is a whole person made this way, and LooseArm is just an arm.

const MAX_SPIN := 28.0
## Seconds before pieces can hit carts and scrap, so they clear the crash first.
const GRACE := 0.3

var pieces := {}

var _def: PartDef
var _team: String
var _is_little: bool
var _models: Array[PersonModel] = []
var _plan: Dictionary
var _age := 0.0


func _init(def: PartDef, team: String, is_little: bool) -> void:
	_def = def
	_team = team
	_is_little = is_little
	_plan = BodyPlan.make(def.body_scale)


func add_piece(piece: String, from: Transform3D, velocity: Vector3) -> void:
	var info: Dictionary = _plan[piece]
	var body := RigidBody3D.new()
	body.mass = _def.mass * info.mass
	body.collision_layer = 0
	body.collision_mask = Layers.GROUND
	body.angular_damp = 0.9
	body.physics_material_override = PhysicsMaterial.new()
	body.physics_material_override.friction = 0.6
	body.physics_material_override.bounce = 0.3
	body.add_child(_piece_shape(piece, info.size))
	add_child(body)
	body.global_transform = from.translated_local(info.at)
	body.linear_velocity = velocity
	body.reset_physics_interpolation()
	pieces[piece] = body


## Dresses these pieces. Anything not in the list stays hidden.
func add_model(shown: Array) -> PersonModel:
	var model := Crew.person(_team, _def, _is_little)
	model.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	model.take_off(_plan.keys().filter(func(piece: String) -> bool: return piece not in shown))
	model.set_meta("lead", shown[0])
	add_child(model)
	_models.append(model)
	return model


## Pins a piece to the one it hangs from.
func add_joint(piece: String, from: Transform3D) -> Joint3D:
	var info: Dictionary = _plan[piece]
	var facing: Basis
	var joint: Joint3D
	if info.bend is Array:
		joint = BodyJoints.hinge(info.bend[0], info.bend[1])
		facing = BodyJoints.HINGE_FACING
	else:
		joint = BodyJoints.cone(info.bend)
		facing = Basis(Quaternion(Vector3.RIGHT, info.along))
	add_child(joint)
	joint.global_transform = Transform3D(from.basis * facing, from * info.pin)
	joint.node_a = joint.get_path_to(pieces[info.to])
	joint.node_b = joint.get_path_to(pieces[piece])
	return joint


func add_bone(piece: String, at: Vector3, lean := 0.0) -> void:
	var bone := BoneEnd.make(BoneEnd.SIZE * _def.body_scale)
	bone.position = at
	bone.rotation.z = lean
	pieces[piece].add_child(bone)


## Leaves a clean bone at the top of an arm that came off.
func add_arm_bone(arm: String) -> void:
	add_bone(arm, Vector3(0, _plan[arm].size.y / 2.0, 0))


## Leaves a clean bone on the chest where an arm was.
func add_shoulder_bone(arm: String, lean := 0.0) -> void:
	add_bone("chest", _plan[arm].pin - _plan.chest.at, lean)


func _piece_shape(piece: String, size: Vector3) -> CollisionShape3D:
	var shape := CollisionShape3D.new()
	if piece == "head":
		shape.shape = SphereShape3D.new()
		shape.shape.radius = size.x / 2.0
	else:
		shape.shape = BoxShape3D.new()
		shape.shape.size = size
	return shape


func _process(_delta: float) -> void:
	for model in _models:
		# Move the whole model along too, so it is never culled while in sight.
		var lead: RigidBody3D = pieces[model.get_meta("lead")]
		model.position = lead.get_global_transform_interpolated().origin
		var places := {}
		for piece: String in pieces:
			var place: Transform3D = pieces[piece].get_global_transform_interpolated()
			places[piece] = Transform3D(place.basis, place.origin - model.position)
		model.pose(places)


func _physics_process(delta: float) -> void:
	var was := _age
	_age += delta
	for body: RigidBody3D in pieces.values():
		body.angular_velocity = body.angular_velocity.limit_length(MAX_SPIN)
		if was <= GRACE and _age > GRACE:
			body.collision_layer = Layers.PEOPLE
			body.collision_mask = Layers.GROUND | Layers.DEBRIS


static func random_spin(most: float) -> Vector3:
	return Vector3(randf_range(-most, most), randf_range(-most, most), randf_range(-most, most))
