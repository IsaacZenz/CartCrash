class_name Trap
extends Node3D
## Blocks one half of the road, on and off: spikes or a laser. It follows the clock of the run,
## so every computer sees the same without being told. Only the host decides what it hurts.

## Half as wide as the part of the road it covers, in metres.
const HALF := 3.4
const DEEP := 0.45
## Seconds before the same cart is hurt again.
const REST := 0.3

var def: ObstacleDef
## Never goes off.
var is_off := false

var _phase: float
var _look: Node3D
var _hurt_at := {}


func _init(kind: ObstacleDef, ground: Ground, z: float, side: float, phase: float) -> void:
	def = kind
	_phase = phase
	var x := ground.road_x(z) + side * (HALF + 0.3)
	position = ground.on_ground(x, z)
	rotation.x = ground.slope(x, z)
	_look = load("res://obstacles/looks/%s.gd" % def.look).new()
	add_child(_look)


func is_on(clock: float) -> bool:
	return not is_off and fposmod(clock + _phase, def.period) < def.period * def.share


## `share` of the way out, from 0 to 1, for a look that moves.
func show_at(clock: float, delta: float) -> void:
	_look.show_danger(is_on(clock), delta)


func hurt(cart: Cart, clock: float) -> void:
	if not is_on(clock) or clock - _hurt_at.get(cart, -INF) < REST:
		return
	for index in cart.parts.size():
		var part := cart.parts[index]
		if part.attached and part.parent >= 0 and _reaches(cart.to_global(part.at), part.def.size):
			_hurt_at[cart] = clock
			CartDamage.apply(Blow.new(cart, index, Blow.Kind.IMPACT, "trap", def.bite, 3.0))
			cart.sawed.emit(cart.to_global(part.at))


func _reaches(at: Vector3, size: Vector3) -> bool:
	var gap := to_local(at)
	if absf(gap.x) > HALF or absf(gap.z) > DEEP + size.z / 2.0:
		return false
	return gap.y + size.y / 2.0 > def.lowest and gap.y - size.y / 2.0 < def.highest
