class_name Cart
extends RigidBody3D
## A whole cart is one physics body plus a list of what is attached to what.
## Parts only become their own bodies when their join snaps.

signal crashed(at: Vector3, strength: float)
signal part_broke(at: Vector3, color: Color)
signal rider_lost(cart: Cart, is_little_guy: bool, ragdoll: Ragdoll)

## A hit smaller than this speed change (m/s) can't break anything.
const MIN_HIT := 0.9
## Even when parts shatter, at least this share of the hit slows the cart.
const MIN_SHARE := 0.12
## Joins this close in strength both snap when they meet.
const EVEN_MATCH := 1.25
const MAX_STEER := 0.42
const SPRING_TRAVEL := 0.28
const GRIP := 1.5

class Part:
	var def: Dictionary
	var kind: String
	var type: String
	var parent: int
	var at: Vector3
	var color: Color
	var strength: float
	var shape: CollisionShape3D
	var visual: Node3D
	var attached := true
	var spin := 0.0

var parts: Array[Part] = []
var steer := 0.0
var braking := false
var has_little_guy := true
var has_driver := true
## Speed change from the hardest single hit, for tuning.
var hardest_hit := 0.0

var _wheel_angle := 0.0
var _last_velocity := Vector3.ZERO
var _last_spin := Vector3.ZERO
var _flipped_for := 0.0


func _init(rows: Array, shirt: Color, trim: Color) -> void:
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
	for row in rows:
		_add_part(row, shirt, trim)
	_update_mass()


func launch(speed: float) -> void:
	linear_velocity = -global_basis.z * speed
	_last_velocity = linear_velocity


func attached_count() -> int:
	return parts.reduce(func(n: int, p: Part) -> int: return n + int(p.attached), 0)


func _add_part(row: Array, shirt: Color, trim: Color) -> void:
	var p := Part.new()
	p.type = row[0]
	p.def = PartCatalog.PARTS[p.type]
	p.kind = p.def.get("kind", "")
	p.at = row[1]
	p.parent = row[2]
	p.color = p.def.color
	p.strength = p.def.strength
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
	add_child(p.shape)
	if p.kind == "rider":
		p.visual = Looks.person(p.def, p.color, p.type == "little_guy")
	else:
		p.visual = Looks.part(p.def, p.color)
	p.visual.position = p.at
	add_child(p.visual)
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
	_wheel_angle = move_toward(_wheel_angle, steer if has_driver else 0.0, delta * 4.0)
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
		push = (push + forward * drag).limit_length(press * GRIP)
		# Applied near the balance point height, which keeps turns from tipping the cart.
		apply_force(push, offset + up * 0.4)
		p.spin -= roll / radius * delta
	p.visual.basis = Basis(Vector3.UP, -angle) * Basis(Vector3.RIGHT, p.spin)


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

	# First, the parts that were hit directly. Two carts always feel the same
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
		var at: int = hit.index
		while parts[at].attached and parts[at].parent >= 0:
			var p := parts[at]
			if limit > p.strength:
				snapped[at] = true
				limit = p.strength
			elif limit > p.strength * 0.35:
				_loosen(p, limit)
			at = p.parent
	var share := clampf(passed / momentum, MIN_SHARE, 1.0)
	var felt := change * share

	# Second, everything else: a sudden stop throws parts and riders forward.
	for index in parts.size():
		var p := parts[index]
		if p.attached and p.parent >= 0 and not by_part.has(index):
			if _weight_beyond(index) * felt.length() > p.strength:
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


func _loosen(p: Part, load: float) -> void:
	p.strength = maxf(p.strength - load * 0.35, p.def.strength * 0.3)
	if p.kind == "" and p.type != "deck":
		p.visual.rotation += Vector3(randf_range(-0.12, 0.12), randf_range(-0.08, 0.08), randf_range(-0.12, 0.12))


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
	var ragdoll := Ragdoll.new(p.def, p.color, is_little)
	get_parent().add_child(ragdoll)
	var lift := Vector3.UP * minf(violence, 14.0) * 0.5
	ragdoll.throw(global_transform.translated_local(p.at), before * 0.85 + lift)
	rider_lost.emit(self, is_little, ragdoll)

#endregion
