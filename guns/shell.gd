class_name Shell
extends RigidBody3D
## Something that a big weapon fired. Physics lets it fall and roll over the ground. Whether it hits a
## cart is worked out here, because it is too fast for physics to notice. It hits whatever is in its
## way, and that can be your own cart.

## With less power than this left, it stops breaking things.
const SPENT := 60.0
## How fast it bounces back off something it couldn't get through, in m/s.
const BACK := 3.0
## What people who lie in the way get of its speed.
const PEOPLE_TOO := 0.3

var kind: ShellKind
var _guns: Guns
var _cart: Cart
var _gun: CartPart
var _power := 0.0
## Where it was one step ago.
var _last := Vector3.ZERO
## What it already went through, and the weapon it came out of.
var _passed: Array[CartPart] = []
## Only a harpoon has one.
var _rope: RopePull


func _init(guns: Guns, cart: Cart, gun: CartPart) -> void:
	_guns = guns
	_cart = cart
	_gun = gun
	kind = ShellKind.find(gun.def.shot)
	mass = kind.heft
	collision_layer = 0
	collision_mask = Layers.GROUND
	continuous_cd = true
	angular_damp = 1.0
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.bounce = 0.3
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = kind.radius
	add_child(shape)
	add_child(ShellLook.build(kind))
	transform = PartHits.place(cart, gun).translated_local(gun.def.muzzle).orthonormalized()


## Off it goes, and the weapon kicks back.
func fly() -> void:
	var way := GunAim.way(_cart, _gun, _guns.other(_cart), kind.speed)
	look_at(global_position + way, Vector3.RIGHT if absf(way.y) > 0.9 else Vector3.UP)
	reset_physics_interpolation()
	linear_velocity = _cart.linear_velocity + way * kind.speed
	_last = global_position
	_power = kind.power
	_passed = [_gun]
	if kind.has_rope:
		_rope = RopePull.new(_cart, _gun, self)
	Smash.shove(_cart, -way * kind.recoil, global_position)


func _physics_process(delta: float) -> void:
	if _power > 0.0:
		_go_on()
	if _rope:
		_rope.pull(delta)


func _go_on() -> void:
	var from := _last
	_last = global_position
	_hit_people(from)
	while _power > 0.0:
		var nearest := []
		for cart in _guns.carts:
			var hit := PartHits.first(cart, from, _last, kind.radius, _passed)
			if hit and (not nearest or from.distance_to(hit[1]) < from.distance_to(nearest[2])):
				nearest = [cart, hit[0], hit[1]]
		if not nearest:
			break
		_hit.callv(nearest)
	if _power > 0.0 and _last.y < _cart.context.ground.height(_last.x, _last.z) + kind.radius * 2.0:
		_power = 0.0
		_guns.struck.emit(_last, 1.0 if kind.blast else 0.3)
		_blow_up(_last)


func _hit(cart: Cart, index: int, at: Vector3) -> void:
	var speed := linear_velocity - cart.linear_velocity
	var way := speed.normalized()
	_passed.append(cart.parts[index])
	if _rope:
		# First, so that it goes along when the part comes right off.
		_rope.stick(cart, cart.parts[index], Transform3D(global_basis, at))
	var left := Smash.part(cart, index, _power, way, speed.length(), "shell")
	var used := 1.0 - left / _power
	Smash.shove(cart, speed * kind.heft * used, at)
	_guns.struck.emit(at, clampf(_power / 2000.0, 0.2, 1.0))
	_power = left if left > SPENT and not _rope and not kind.blast else 0.0
	if _power > 0.0:
		linear_velocity = cart.linear_velocity + speed * (1.0 - used * 0.5)
	elif not _rope:
		global_position = at - way * kind.radius
		linear_velocity = cart.linear_velocity - way * BACK + Vector3.UP * BACK
		_blow_up(at)


func _blow_up(at: Vector3) -> void:
	if kind.blast:
		Smash.around(_guns.carts, at, kind.blast, kind.power)
		visible = false


## Anyone who was thrown off and is in the way, no matter whose side they are on.
func _hit_people(from: Vector3) -> void:
	var query := PhysicsRayQueryParameters3D.create(from, _last, Layers.PEOPLE)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider.get_parent() is Ragdoll:
		hit.collider.linear_velocity += linear_velocity * PEOPLE_TOO
		hit.collider.get_parent().lose_limb_at(hit.collider)
