class_name GunAim
## Which way a shot goes. Whoever sits on the platform turns it left and right. Up and down goes by
## itself, because there are no keys for that and the two hills would make it a matter of luck.

## The most it lifts or lowers a shot, in radians.
const MOST := 0.4
## A shot that goes wider than this, in metres, isn't helped.
const WIDE := 7.0
## It aims this far above the floor of the other cart, in metres.
const ABOVE := 0.6
## Nor is one that takes longer than this, in seconds.
const LONG := 2.5
const GRAVITY := 9.8


static func way(cart: Cart, part: CartPart, target: Cart, speed: float) -> Vector3:
	var gun := PartHits.place(cart, part)
	var ahead := -gun.basis.z.normalized()
	var flat := Vector3(ahead.x, 0, ahead.z)
	# A cart on its side shoots wherever it happens to point.
	if flat.length() < 0.6 or gun.basis.y.y < 0.5:
		return ahead
	flat = flat.normalized()
	var gap := target.global_position + Vector3.UP * ABOVE - gun * part.def.muzzle
	var closing := cart.linear_velocity - target.linear_velocity
	var along := gap.dot(flat)
	var time := along / maxf(speed + closing.dot(flat), 1.0)
	var wide := Vector2(gap.x - flat.x * along, gap.z - flat.z * along).length()
	if along <= 0.0 or time > LONG or wide > WIDE:
		return ahead
	var rise := (gap.y / time + GRAVITY * time / 2.0 - closing.y) / speed
	var level := asin(clampf(ahead.y, -1.0, 1.0))
	var angle := clampf(asin(clampf(rise, -1.0, 1.0)), level - MOST, level + MOST)
	return flat * cos(angle) + Vector3.UP * sin(angle)
