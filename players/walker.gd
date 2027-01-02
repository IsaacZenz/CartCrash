class_name Walker
extends CharacterBody3D
## Someone on their feet after a crash. On the host it walks by itself from its FootInput. On
## a friend's computer it only goes where the host says.

const GRAVITY := 12.0
const JUMP := 4.4
const PUSH := 30.0
const HEIGHT := 1.7
const CRAWL_HEIGHT := 0.6
## Nobody walks further from the road than this, in metres.
const ROOM := Vector2(26, 60)

var team: String
var def: PartDef
## The seat they came from. See Crew.SEATS.
var type: String
var missing: Array[String] = []
## What is in their gear slot, or "".
var gear := ""
var input := FootInput.new()
var body: WalkerBody
## A name from fighting/weapons, or "" for bare hands. Set it with arm().
var weapon := ""
## What kind of rival this is, such as "granny/3". "" for someone that a person plays. See RivalKind.
var member := ""
var has_hat := true
## Knocked out. Their floppy body takes over until they get up.
var is_down := false
## Set by what they carry: 1 is not slowed at all.
var burden := 1.0
## Rivals are slower than you.
var pace := 1.0
## Set by running shoes: more than 1 is faster.
var fleetness := 1.0
## Seconds left of stumbling, when they can hardly steer.
var stumble := 0.0

var _ground: Ground
var _shape := CollisionShape3D.new()
var _jumps_seen := 0


func _init(team_name: String, seat: String, lost: Array[String], context: RunContext) -> void:
	_ground = context.ground
	team = team_name
	type = seat
	def = PartLibrary.find(seat)
	collision_layer = Layers.WALKERS
	collision_mask = Layers.GROUND | Layers.CARTS | Layers.WALKERS
	floor_max_angle = deg_to_rad(65.0)
	floor_snap_length = 0.4
	_shape.shape = CapsuleShape3D.new()
	add_child(_shape)
	body = WalkerBody.new(def, team, lost, context.crew)
	add_child(body)
	lose(lost)
	if context.crew.is_computer(team):
		member = context.crew.rival_in(seat)
		arm(RivalKind.of(member).weapon_of(RivalKind.number_of(member)))


## `from` keeps counting between runs, so old presses are ignored.
func listen_to(from: FootInput) -> void:
	input = from
	_jumps_seen = from.jumps


func arm(with: String) -> void:
	weapon = with
	body.model.hold(with)


## Whether the computer thinks for them.
func is_rival() -> bool:
	return member != ""


## On your side, as this computer sees it.
func is_mine() -> bool:
	return team == Teams.mine


func lose(limbs: Array[String]) -> void:
	missing = limbs.duplicate()
	body.lose(missing)
	var height := CRAWL_HEIGHT if Limbs.legs(missing) == 0 else HEIGHT
	_shape.shape.radius = 0.28
	_shape.shape.height = height
	_shape.position.y = height / 2.0


func go_down() -> void:
	is_down = true
	velocity = Vector3.ZERO
	body.visible = false
	_shape.set_deferred("disabled", true)


## `lying` says where each piece was, measured in the world.
func get_up(at: Vector3, yaw: float, lying: Dictionary) -> void:
	is_down = false
	position = at
	rotation = Vector3(0, yaw, 0)
	reset_physics_interpolation()
	var from := {}
	for piece: String in lying:
		from[piece] = global_transform.affine_inverse() * lying[piece]
	body.rise_from(from)
	body.visible = true
	_shape.set_deferred("disabled", false)


## One step of walking. Only on the host.
func walk(delta: float) -> void:
	if is_down:
		return
	stumble = maxf(stumble - delta, 0.0)
	var speed := Limbs.speed(missing) * burden * pace * fleetness
	var control := 0.15 if stumble > 0.0 else 1.0
	var want := input.move.limit_length(1.0) * speed
	velocity.x = move_toward(velocity.x, want.x, PUSH * control * delta)
	velocity.z = move_toward(velocity.z, want.z, PUSH * control * delta)
	velocity.y -= GRAVITY * delta
	if is_on_floor() and input.jumps != _jumps_seen and Limbs.legs(missing) > 0:
		velocity.y = JUMP
	_jumps_seen = input.jumps
	rotation.y = lerp_angle(rotation.y, input.yaw, 1.0 - exp(-delta * 14.0))
	move_and_slide()
	position.x = clampf(position.x, -ROOM.x, ROOM.x)
	position.z = clampf(position.z, -ROOM.y, ROOM.y)
	# A safety net, in case someone gets squeezed through the ground.
	position.y = maxf(position.y, _ground.height(position.x, position.z) - 0.3)


## Where each piece of their body is in the world.
func standing() -> Dictionary:
	var places := body.places()
	for piece: String in places:
		places[piece] = global_transform * places[piece]
	return places


func facing() -> Vector3:
	return -global_basis.z


## Middle of the body, for judging hits and reach.
func middle() -> Vector3:
	return global_position + Vector3.UP * _shape.position.y
