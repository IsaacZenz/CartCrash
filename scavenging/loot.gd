class_name Loot
extends RefCounted
## One thing lying around that can be picked up: small scrap, a limb, a big broken
## piece, or a weapon that a rival lost.

enum Kind { SMALL, LIMB, BIG, WEAPON }

var kind: Kind
## Everything that moves along with it. The first one leads.
var bodies: Array[RigidBody3D]
var worth: Dictionary
## What to call it, such as "a pipe".
var title: String
## The part's name when it came off without a scratch and can be used again. Usually "".
var perfect := ""
## Its name in fighting/weapons, when it is one.
var weapon := ""
var holder: Walker
## In someone's bin.
var is_gone := false

var _offsets: Array[Transform3D] = []


func _init(what: Kind, made_of: Array[RigidBody3D], amount: Dictionary, called: String) -> void:
	kind = what
	bodies = made_of
	worth = amount
	title = called


## What to show about it on the screen: its name, its materials, whether it is big and
## whether it is a weapon.
func label() -> Array:
	return [title, worth.keys(), kind == Kind.BIG, kind == Kind.WEAPON]


func is_free() -> bool:
	return holder == null and not is_gone


func at() -> Vector3:
	return bodies[0].global_position


func take(who: Walker) -> void:
	holder = who
	var lead := bodies[0].global_transform.affine_inverse()
	_offsets.assign(bodies.map(func(body: RigidBody3D) -> Transform3D: return lead * body.global_transform))
	for body in bodies:
		body.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		body.freeze = true
		body.collision_layer = 0


func carry_to(place: Transform3D) -> void:
	for i in bodies.size():
		bodies[i].global_transform = place * _offsets[i]


func let_go(velocity: Vector3, spin: float) -> void:
	holder = null
	for body in bodies:
		body.freeze = false
		body.linear_velocity = velocity
		body.angular_velocity = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * spin


## Half the height it takes up the way it is turned now.
func half_height() -> float:
	var most := 0.1
	for child in bodies[0].get_children():
		if child is CollisionShape3D and child.shape is BoxShape3D:
			var basis: Basis = child.global_basis
			var half: Vector3 = child.shape.size / 2.0
			var reach := absf(basis.x.y) * half.x + absf(basis.y.y) * half.y + absf(basis.z.y) * half.z
			most = maxf(most, absf(child.global_position.y - at().y) + reach)
	return most


func mass() -> float:
	return bodies[0].mass


## Takes a body out of sight and out of the way, on any computer.
static func vanish(body: RigidBody3D) -> void:
	body.collision_layer = 0
	body.freeze = true
	if body.get_parent() is LimpBody:
		body.get_parent().vanish(body)
	else:
		body.visible = false
