class_name Cart
extends RigidBody3D
## A whole cart is one physics body plus a list of what is attached to what.
## Parts only become their own bodies when their join snaps.
##
## This file holds the cart together. The work is done by CartWheels (rolling),
## CartDamage (what a hit does), CartBreakage (parts coming off), CartRiders
## (people coming off), CartLean (the passenger's weight), CartDig (scraping the
## ground) and CartBalance (weight).

signal crashed(at: Vector3, strength: float)
signal part_broke(at: Vector3, color: Color)
signal rider_lost(cart: Cart, is_little_guy: bool, ragdoll: Ragdoll)
signal arm_lost(at: Vector3)
## An arm came off someone still seated.
signal arm_torn(arm: LooseArm)
signal chunk_lost(chunk: Debris)

var parts: Array[CartPart] = []
## -1 is full left, 1 is full right.
var steer := 0.0
var braking := false
## Which way the passenger leans. -1 is left, 1 is right.
var lean := 0.0
## Sides ("l", "r") the driver has lost while still seated.
var arms_off: Array[String] = []
## Speed change from the hardest single hit, for tuning.
var hardest_hit := 0.0

var joins := CartJoins.new(self)
var riders := CartRiders.new(self)
var breakage := CartBreakage.new(self)
var _wheels := CartWheels.new(self)
var _lean := CartLean.new(self)
var _damage := CartDamage.new(self)


func _init(plan: Array[PlannedPart], team: String, trim: Color) -> void:
	collision_layer = Layers.CARTS
	collision_mask = Layers.GROUND | Layers.CARTS | Layers.DEBRIS | Layers.PEOPLE
	contact_monitor = true
	max_contacts_reported = 24
	# Continuous collision is off on purpose: it reports only one contact per step,
	# which gives one cart the better end of a hit.
	can_sleep = false
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.35
	physics_material_override.bounce = 0.1
	for planned in plan:
		var part := CartPart.new(planned, team, trim)
		add_child(part.shape)
		add_child(part.visual)
		parts.append(part)
	CartBalance.update(self)


func launch(speed: float) -> void:
	linear_velocity = -global_basis.z * speed
	_damage.expect(linear_velocity)


func has_little_guy() -> bool:
	return parts.any(func(p: CartPart) -> bool: return p.attached and p.is_little_guy())


func has_driver() -> bool:
	return parts.any(func(p: CartPart) -> bool: return p.attached and p.type == "driver")


func attached_count() -> int:
	return parts.reduce(func(n: int, p: CartPart) -> int: return n + int(p.attached), 0)


## How much of the cart is still on it and in good shape, from 0 to 1.
func condition() -> float:
	var left := 0.0
	for p in parts:
		left += p.health if p.attached else 0.0
	return left / parts.size()


func _physics_process(delta: float) -> void:
	_wheels.roll(delta)
	_lean.shift(delta)
	riders.spill_if_flipped(delta)


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	_damage.check(state)
	CartDig.scrape(self, state)
