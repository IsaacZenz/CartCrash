class_name Cart
extends RigidBody3D
## A whole cart is one physics body plus a list of what is attached to what.
## Parts only become their own bodies when their join snaps.

signal crashed(at: Vector3, strength: float)
signal part_broke(at: Vector3, color: Color)
signal rider_lost(cart: Cart, is_little_guy: bool, ragdoll: Ragdoll)
signal arm_lost(at: Vector3)

## A hit smaller than this speed change (m/s) can't break anything.
const MIN_HIT := 0.9
## However weak the parts in front are, at least this share of a hit slows the cart.
const MIN_SHARE := 0.3
## How fast parts wear when pushed past what they can hold. Higher breaks more per crash.
const WEAR := 1.4
## One hit can't take more than this off a part, so no part shatters on first contact.
const MOST_WEAR := 0.8
## Force on a seated driver that pulls an arm off.
const ARM_FORCE := 125.0
## Joins this close in strength both wear when they meet.
const EVEN_MATCH := 1.25
const MAX_STEER := 0.42
const SPRING_TRAVEL := 0.28
const GRIP := 1.5
## The back slides out more easily than the front, which keeps the steering loose.
const REAR_GRIP := 0.62
## How far the cart wanders by itself at speed, as a share of full steering.
const WANDER := 0.3

class Part:
	var def: Dictionary
	var kind: String
	var type: String
	var parent: int
	var at: Vector3
	var color: Color
	var strength: float
	var hold := 1.0
	## 1 is new, 0 falls off.
	var health := 1.0
	var visual_tilt := Vector3.ZERO
	var shape: CollisionShape3D
	var visual: Node3D
	var attached := true
	var spin := 0.0

var parts: Array[Part] = []
var steer := 0.0
var braking := false
var has_little_guy := true
var has_driver := true
var arms_off: Array[String] = []
## Speed change from the hardest single hit, for tuning.
var hardest_hit := 0.0

var _wheel_angle := 0.0
var _last_velocity := Vector3.ZERO
var _last_spin := Vector3.ZERO
var _flipped_for := 0.0
var _wander_clock := randf() * 100.0


func _init(build: Array[Dictionary], shirt: Color, trim: Color) -> void:
	collision_layer = 2
	collision_mask = 1 | 2 | 4 | 8
	contact_monitor = true
	max_contacts_reported = 24
	# Continuous collision is off on purpose: it reports only one contact per step,
	# which gives one cart the better end of a hit.
	can_sleep = false
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.35
	physics_material_override.bounce = 0.1
	for row in build:
		_add_part(row, shirt, trim)
	_update_mass()


func launch(speed: float) -> void:
	linear_velocity = -global_basis.z * speed
	_last_velocity = linear_velocity


func attached_count() -> int:
	return parts.reduce(func(n: int, p: Part) -> int: return n + int(p.attached), 0)


## How much of the cart is still on it and in good shape, from 0 to 1.
func condition() -> float:
	var left := 0.0
	for p in parts:
		left += p.health if p.attached else 0.0
	return left / parts.size()


func _add_part(row: Dictionary, shirt: Color, trim: Color) -> void:
	var p := Part.new()
	p.type = row.type
	p.def = PartCatalog.PARTS[p.type]
	p.kind = p.def.get("kind", "")
	p.at = row.at
	p.parent = row.parent
	p.health = row.health
	p.visual_tilt = row.tilt
	p.color = p.def.color
	p.hold = row.get("hold", 1.0)
	p.strength = p.def.strength * p.hold
	if p.type == "deck":
		p.color = trim
	elif p.kind == "rider":
		p.color = shirt
	var box := BoxShape3D.new()
	# A wheel's solid shape is smaller than it looks, because its spring does the rolling.
	box.size = p.def.size * (0.6 if p.kind == "wheel" else 1.0)
	p.shape = CollisionShape3D.new()
	p.shape.shape = box
	p.shape.position = p.at
	p.shape.rotation = p.visual_tilt
	add_child(p.shape)
	if p.kind == "rider":
		p.visual = Looks.person(p.def, p.color, p.type == "little_guy")
	else:
		p.visual = Looks.part(p.def, p.color)
	p.visual.position = p.at
	p.visual.rotation = p.visual_tilt
	add_child(p.visual)
	_show_wear(p)
	parts.append(p)


func _update_mass() -> void:
	var total := 0.0
	var center := Vector3.ZERO
	for p in parts:
		if p.attached:
			total += p.def.mass
			center += p.at * p.def.mass
	center /= total
	var turn := Vector3.ZERO
	for p in parts:
		if p.attached:
			var r := p.at - center
			var s: Vector3 = p.def.size
			turn += p.def.mass * Vector3(
				r.y * r.y + r.z * r.z + (s.y * s.y + s.z * s.z) / 12.0,
				r.x * r.x + r.z * r.z + (s.x * s.x + s.z * s.z) / 12.0,
				r.x * r.x + r.y * r.y + (s.x * s.x + s.y * s.y) / 12.0)
	mass = total
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = center
	inertia = turn


#region Rolling

func _physics_process(delta: float) -> void:
	# The steering is slow to answer and never quite straight, more so at speed.
	_wander_clock += delta
	var wander := sin(_wander_clock * 1.7) * 0.6 + sin(_wander_clock * 3.9 + 1.0) * 0.4
	var wanted := (steer if has_driver else 0.0) + wander * WANDER * clampf(linear_velocity.length() / 18.0, 0.0, 1.0)
	_wheel_angle = lerpf(_wheel_angle, wanted, 1.0 - exp(-delta * 3.2))
	for p in parts:
		if p.attached and p.kind == "wheel":
			_roll_wheel(p, delta)
	_check_flipped(delta)


func _roll_wheel(p: Part, delta: float) -> void:
	var radius: float = p.def.size.y / 2.0
	var up := global_basis.y
	var hub := to_global(p.at)
	var top := hub + up * 0.3
	var query := PhysicsRayQueryParameters3D.create(top, hub - up * (radius + SPRING_TRAVEL * 0.5), 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var speed := linear_velocity.length()
	var is_front := p.at.z < 0.0
	# Steer less at speed, so a twitch at full pace doesn't spin the cart.
	var angle := _wheel_angle * MAX_STEER / (1.0 + speed * 0.07) if is_front else 0.0
	var forward := (-global_basis.z).rotated(up, -angle)
	if hit.is_empty():
		p.visual.position = p.at - Vector3(0, SPRING_TRAVEL * 0.5, 0)
	else:
		var reach: float = top.distance_to(hit.position) - 0.3 - radius
		p.visual.position = p.at - Vector3(0, reach, 0)
		var squash := SPRING_TRAVEL * 0.5 - reach
		var offset: Vector3 = hit.position - global_position
		var velocity := linear_velocity + angular_velocity.cross(hit.position - to_global(center_of_mass))
		var share := mass / 4.0
		var press := share * (squash * 90.0 - velocity.dot(up) * 9.0)
		press = clampf(press, 0.0, share * 60.0)
		apply_force(up * press, offset)
		var ground: Vector3 = hit.normal
		forward = forward.slide(ground).normalized()
		var side := forward.cross(ground).normalized()
		var push := -side * velocity.dot(side) * share / delta * 0.25
		var roll := velocity.dot(forward)
		var drag := -roll * share * 0.012
		if braking and has_driver:
			drag -= signf(roll) * minf(absf(roll) * share / delta * 0.2, press * 0.7)
		push = (push + forward * drag).limit_length(press * GRIP * p.def.get("grip", 1.0) * (1.0 if is_front else REAR_GRIP))
		# Applied near the balance point height, which keeps turns from tipping the cart.
		apply_force(push, offset + up * 0.4)
		p.spin -= roll / radius * delta
	p.visual.basis = Basis(Vector3.UP, -angle) * Basis(Vector3.RIGHT, p.spin) * Basis(Vector3.UP, p.def.get("wobble", 0.0))


func _check_flipped(delta: float) -> void:
	_flipped_for = _flipped_for + delta if global_basis.y.y < 0.1 else 0.0
	if _flipped_for > 0.35:
		for i in parts.size():
			if parts[i].attached and parts[i].kind == "rider":
				_break_off(i, linear_velocity, 0.0)

#endregion

#region Breaking

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var change := state.linear_velocity - _last_velocity
	var count := state.get_contact_count()
	if count > 0 and change.length() > MIN_HIT:
		_take_hit(state, change, count)
	_last_velocity = state.linear_velocity
	_last_spin = state.angular_velocity


## Works out how hard each join is being pulled by this hit, and snaps the ones that can't take it.
func _take_hit(state: PhysicsDirectBodyState3D, change: Vector3, count: int) -> void:
	var hits: Array[Dictionary] = []
	var total := 0.0
	var strongest := 0.0
	var where := global_position
	var hit_cart := false
	for i in count:
		var push := state.get_contact_impulse(i).length()
		var index := _part_of_shape(state.get_contact_local_shape(i))
		if push <= 0.0 or index < 0:
			continue
		var other := state.get_contact_collider_object(i) as Cart
		var other_index := -1
		if other:
			hit_cart = true
			other_index = other._part_of_shape(state.get_contact_collider_shape(i))
		hits.append({index = index, push = push, other = other, other_index = other_index})
		total += push
		if push > strongest:
			strongest = push
			where = state.get_contact_collider_position(i)
	if total <= 0.0:
		return

	# First, the parts that were hit directly. They wear down, and only fall off once
	# worn out, so most of a cart survives a crash. Two carts always feel the same
	# force, and neither can push harder than the weaker of the two parts can hold.
	# So the stronger part wins, and weak parts work as a crumple zone.
	var momentum := mass * change.length()
	var passed := 0.0
	var snapped := {}
	var by_part := {}
	for hit in hits:
		var load: float = momentum * hit.push / total
		by_part[hit.index] = true
		var limit := load
		if hit.other and hit.other_index >= 0:
			limit = minf(load, hit.other._holding_strength(hit.other_index) * EVEN_MATCH)
		passed += minf(limit, _holding_strength(hit.index))
		var struck := parts[hit.index]
		if struck.type == "driver" and struck.attached and limit > ARM_FORCE and arms_off.is_empty():
			_lose_arm.call_deferred(_last_velocity)
		var at: int = hit.index
		while parts[at].attached and parts[at].parent >= 0:
			var p := parts[at]
			if _wear(p, limit):
				snapped[at] = true
			limit = minf(limit, p.strength)
			at = p.parent
	var share := clampf(passed / momentum, MIN_SHARE, 1.0)
	var felt := change * share

	# Second, everything else: a sudden stop tugs on parts and riders.
	for index in parts.size():
		var p := parts[index]
		if p.attached and p.parent >= 0 and not by_part.has(index):
			if _wear(p, _weight_beyond(index) * felt.length()):
				snapped[index] = true

	hardest_hit = maxf(hardest_hit, felt.length())
	var before := _last_velocity
	state.linear_velocity = before + felt
	state.angular_velocity = _last_spin + (state.angular_velocity - _last_spin) * share
	if hit_cart:
		crashed.emit(where, change.length())
	for index: int in snapped:
		# Changing shapes has to wait until the physics step is over.
		_break_off.call_deferred(index, before, change.length())


## The most force this part can pass into the cart before some join on the way snaps.
func _holding_strength(index: int) -> float:
	if not parts[index].attached:
		return 0.0
	var least := INF
	while parts[index].parent >= 0:
		least = minf(least, parts[index].strength)
		index = parts[index].parent
	return least


func _part_of_shape(shape_index: int) -> int:
	var node := shape_owner_get_owner(shape_find_owner(shape_index))
	for i in parts.size():
		if parts[i].shape == node:
			return i
	return -1


## Wears a part down by how far the push goes past what it can hold. True once it gives out.
func _wear(p: Part, load: float) -> bool:
	var over := load / p.strength - 0.6
	if over <= 0.0:
		return false
	# People have nothing to crumple, so a big enough jolt throws them straight off.
	p.health -= over * WEAR if p.kind == "rider" else minf(over * WEAR, MOST_WEAR)
	if p.kind == "" and p.type != "deck" and p.type != "scrap_deck":
		var knock := minf(over, 1.0) * 0.16
		p.visual_tilt += Vector3(randf_range(-knock, knock), randf_range(-knock, knock), randf_range(-knock, knock))
		p.visual.rotation = p.visual_tilt
	_show_wear(p)
	return p.health <= 0.0


## Battered parts get darker and dirtier.
func _show_wear(p: Part) -> void:
	if p.kind == "rider" or p.health > 0.98:
		return
	for mesh: MeshInstance3D in p.visual.find_children("*", "MeshInstance3D", true, false):
		var paint: StandardMaterial3D = mesh.mesh.material
		if not paint.has_meta("clean"):
			paint.set_meta("clean", paint.albedo_color)
		paint.albedo_color = paint.get_meta("clean").lerp(Color("4a3c30"), (1.0 - maxf(p.health, 0.0)) * 0.6)


func _lose_arm(velocity: Vector3) -> void:
	if not has_driver or not arms_off.is_empty():
		return
	var side: String = ["l", "r"].pick_random()
	arms_off.append(side)
	for p in parts:
		if p.type == "driver":
			var arm := p.visual.get_node("arm_" + side) as Node3D
			var shoulder := arm.position + Vector3(0, 0.12, 0)
			arm.visible = false
			(p.visual.get_node("hand_" + side) as Node3D).visible = false
			var bone := Looks.bone(0.09)
			bone.position = shoulder
			bone.rotation.z = PI / 2.0 if side == "l" else -PI / 2.0
			p.visual.add_child(bone)
			var up := Vector3(randf_range(-2, 2), randf_range(5, 8), randf_range(-2, 2))
			get_parent().add_child(Ragdoll.loose_arm(p.def, p.color, side, global_transform.translated_local(p.at), velocity * 0.4 + up))
			arm_lost.emit(to_global(p.at))


func _weight_beyond(index: int) -> float:
	var weight: float = parts[index].def.mass
	for i in parts.size():
		if parts[i].attached and parts[i].parent == index:
			weight += _weight_beyond(i)
	return weight


func _collect(index: int, into: Array[int]) -> void:
	into.append(index)
	for i in parts.size():
		if parts[i].attached and parts[i].parent == index:
			_collect(i, into)


func _break_off(index: int, before: Vector3, violence: float) -> void:
	if not parts[index].attached:
		return
	var lost: Array[int] = []
	_collect(index, lost)
	var chunk := Debris.new()
	# Riders are thrown at the speed they already had. Loose parts are knocked back.
	var pop := Vector3(randf_range(-1, 1), randf_range(0.6, 1.6), randf_range(-1, 1)) * minf(violence, 14.0) * 0.42
	for i in lost:
		var p := parts[i]
		p.attached = false
		p.shape.disabled = true
		p.visual.visible = false
		if p.kind == "rider":
			_throw_rider(p, before, violence)
		else:
			chunk.add_part(p, global_transform)
			part_broke.emit(to_global(p.at), p.color)
	if chunk.is_empty():
		chunk.free()
	else:
		get_parent().add_child(chunk)
		chunk.release(before.lerp(linear_velocity, 0.6) + pop, minf(violence, 14.0) * 0.5)
	_update_mass()


func _throw_rider(p: Part, before: Vector3, violence: float) -> void:
	var is_little := p.type == "little_guy"
	if is_little:
		has_little_guy = false
	else:
		has_driver = false
	var ragdoll := Ragdoll.new(p.def, p.color, is_little, [] as Array[String] if is_little else arms_off)
	get_parent().add_child(ragdoll)
	ragdoll.arm_popped.connect(func(at: Vector3) -> void: arm_lost.emit(at))
	var lift := Vector3.UP * minf(violence, 14.0) * 0.5
	ragdoll.throw(global_transform.translated_local(p.at), before * 0.85 + lift)
	rider_lost.emit(self, is_little, ragdoll)

#endregion
