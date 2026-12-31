class_name Ragdoll
extends LimpBody
## A person thrown off a cart. Hard knocks can pop an arm off, and birds circle once they land.

signal arm_popped(at: Vector3, arm: String)

## Speed change (m/s) in one step that pops an arm off.
const ARM_POP := 10.0
const TUMBLE := 12.0
const ARM_SPIN := 14.0
## Each limb gets its own jolt (m/s), so people flail instead of flying off still seated.
const FLAIL := 3.0

var torso: RigidBody3D
var head: RigidBody3D
var arms_lost := 0
var is_little: bool
## The seat on the cart this person came from.
var part: CartPart
var thrown_from: Transform3D
## Off when another computer decides whether arms come off.
var decides := true

## Sides ("l", "r") whose arm already came off on the cart.
var _missing: Array[String]
var _body_model: PersonModel
var _shoulders := {}
var _arm_speed := {}


func _init(def: PartDef, team: String, little: bool, missing: Array[String] = []) -> void:
	super(def, team, little)
	is_little = little
	_missing = missing


func throw(from: Transform3D, velocity: Vector3) -> void:
	thrown_from = from
	for piece: String in _plan:
		if not _is_missing(piece):
			add_piece(piece, from, velocity + random_spin(FLAIL))
	for piece: String in pieces:
		if _plan[piece].has("to"):
			var joint := add_joint(piece, from)
			if piece.begins_with("arm_"):
				_shoulders[piece] = joint
	_body_model = add_model(pieces.keys())
	torso = pieces.chest
	head = pieces.head
	for side in _missing:
		add_shoulder_bone("arm_" + side)
	torso.angular_velocity = Vector3(randf_range(-1, 1), randf_range(-0.4, 0.4), randf_range(-1, 1)) * TUMBLE
	add_child(KnockoutBirds.new(self))


## True once it has stopped flying.
func has_landed() -> bool:
	return _age > 1.0 and Motion.speed(torso) < 2.5


## For looking out of its eyes.
func hide_head(hidden: bool) -> void:
	if hidden:
		_body_model.take_off(["head"])
	else:
		_body_model.put_back("head")


func _is_missing(piece: String) -> bool:
	return _missing.any(func(side: String) -> bool: return piece in ["arm_" + side, "hand_" + side])


func _physics_process(delta: float) -> void:
	super(delta)
	for arm: String in _shoulders.keys():
		var now: Vector3 = pieces[arm].linear_velocity
		var before: Vector3 = _arm_speed.get(arm, now)
		_arm_speed[arm] = now
		if decides and not is_little and _age > 0.1 and now.distance_to(before) > ARM_POP:
			pop_arm(arm)


func pop_arm(arm: String) -> void:
	var shoulder: Joint3D = _shoulders[arm]
	_shoulders.erase(arm)
	shoulder.queue_free()
	arms_lost += 1
	var parts := [arm, arm.replace("arm", "hand")]
	_body_model.take_off(parts)
	add_model(parts)
	add_arm_bone(arm)
	add_shoulder_bone(arm, -PI / 2.0 if arm == "arm_r" else PI / 2.0)
	var body: RigidBody3D = pieces[arm]
	body.linear_velocity = torso.linear_velocity + Vector3(randf_range(-2, 2), randf_range(3, 6), randf_range(-2, 2))
	body.angular_velocity = random_spin(ARM_SPIN)
	arm_popped.emit(body.global_position, arm)
