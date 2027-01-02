class_name Ragdoll
extends LimpBody
## A person thrown off a cart. Hard knocks can pop a limb off, and birds circle once they land.

signal limb_popped(at: Vector3, limb: String)

## Speed change (m/s) in one step that pops a limb off.
const ARM_POP := 9.5
const LEG_POP := 10.5
const TUMBLE := 12.0
const LIMB_SPIN := 14.0
## Each limb gets its own jolt (m/s), so people flail instead of flying off still seated.
const FLAIL := 3.0

var torso: RigidBody3D
var head: RigidBody3D
var is_little: bool
## The seat on the cart this person came from. Null for someone who was on their feet.
var part: CartPart
var thrown_from: Transform3D
## Off when another computer decides whether limbs come off.
var decides := true
## Limbs that are gone, by name. See Limbs.
var missing: Array[String]
## The ones that came off this body, and not before.
var popped: Array[String] = []

var _body_model: PersonModel
var _birds := KnockoutBirds.new(self)
var _joints := {}
var _limb_speed := {}


func _init(def: PartDef, team: String, little: bool, crew: Crew, lost: Array[String] = []) -> void:
	super(def, team, little, crew)
	is_little = little
	missing = lost.duplicate()


func throw(from: Transform3D, velocity: Vector3) -> void:
	thrown_from = from
	var gone := Limbs.pieces(missing)
	for piece: String in _plan:
		if piece not in gone:
			add_piece(piece, from, velocity + luck.any_way(FLAIL))
	for piece: String in pieces:
		if _plan[piece].has("to"):
			var joint := add_joint(piece, from)
			if piece in Limbs.ALL:
				_joints[piece] = joint
	_body_model = add_model(pieces.keys())
	torso = pieces.chest
	head = pieces.head
	for limb in missing:
		add_stump(limb)
	torso.angular_velocity = Vector3(luck.either(1), luck.either(0.4), luck.either(1)) * TUMBLE
	add_child(_birds)


## Starts out standing instead of sitting. `places` is where each piece is in the world.
## Call it right after throw(), because the joints are made for someone sitting.
func take_pose(places: Dictionary) -> void:
	for piece: String in pieces:
		pieces[piece].global_transform = places[piece]
		pieces[piece].reset_physics_interpolation()


func arm(weapon: String) -> void:
	_body_model.hold(weapon)


func lose_hat() -> void:
	_body_model.lose_hat()


## Where each piece is in the world.
func lying() -> Dictionary:
	var places := {}
	for piece: String in pieces:
		places[piece] = pieces[piece].global_transform
	return places


## They got up, so nothing is left lying here but the limbs they lost.
func stand_up() -> void:
	_birds.queue_free()
	_joints.clear()
	var lost := Limbs.pieces(missing)
	for piece: String in pieces:
		if piece not in lost:
			pieces[piece].collision_layer = 0
			pieces[piece].set_deferred("freeze", true)
			vanish(pieces[piece])


func is_mine() -> bool:
	return _team == Teams.mine


## True once it has stopped flying.
func has_landed() -> bool:
	return _age > 1.0 and Motion.speed(torso) < 2.5


## For looking out of its eyes.
func hide_head(hidden: bool) -> void:
	if hidden:
		_body_model.take_off(["head"])
	else:
		_body_model.put_back("head")


func _physics_process(delta: float) -> void:
	super(delta)
	for limb: String in _joints.keys():
		var now: Vector3 = pieces[limb].linear_velocity
		var before: Vector3 = _limb_speed.get(limb, now)
		_limb_speed[limb] = now
		var most := ARM_POP if limb.begins_with("arm") else LEG_POP
		if decides and not is_little and _age > 0.1 and now.distance_to(before) > most:
			pop_limb(limb)


## Takes off the limb that this piece belongs to, if it still has one and it isn't the Little Guy.
func lose_limb_at(piece: RigidBody3D) -> void:
	for limb: String in _joints.keys():
		if decides and not is_little and piece in [pieces[limb], pieces[Limbs.ENDS[limb]]]:
			pop_limb(limb)


func pop_limb(limb: String) -> void:
	var joint: Joint3D = _joints[limb]
	_joints.erase(limb)
	joint.queue_free()
	popped.append(limb)
	missing.append(limb)
	var parts := [limb, Limbs.ENDS[limb]]
	_body_model.take_off(parts)
	_body_model.show_weapon(HeldWeapon.place_for(missing, WalkPose.Hold.NOTHING, false))
	add_model(parts)
	add_limb_bone(limb)
	add_stump(limb)
	var body: RigidBody3D = pieces[limb]
	body.linear_velocity = torso.linear_velocity + Vector3(luck.either(2), luck.randf_range(3, 6), luck.either(2))
	body.angular_velocity = luck.any_way(LIMB_SPIN)
	limb_popped.emit(body.global_position, limb)
