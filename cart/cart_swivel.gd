class_name CartSwivel
## All swivel platforms on a cart that have a friend on them. CartPlatform does the work for each. A
## platform without a friend stays as it was built.

var _platforms: Array[CartPlatform] = []


func _init(cart: Cart) -> void:
	for part in cart.parts:
		var up := part if Crew.is_passenger(part.type) else null
		while up and not up.def.is_swivel():
			up = cart.parts[up.parent] if up.parent >= 0 else null
		if up:
			_platforms.append(CartPlatform.new(cart, up, part))


## Whether whoever has this seat can turn a platform. See Crew.SEATS.
func is_manned_by(seat: String) -> bool:
	return _platforms.any(func(platform: CartPlatform) -> bool: return platform.is_manned_by(seat))


## The seat of whoever turns the platform that this part is on, or "" when nobody does.
func gunner_of(part: CartPart) -> String:
	for platform in _platforms:
		if platform.has(part) and platform.is_manned():
			return platform.seat()
	return ""


func turn(delta: float) -> void:
	for platform in _platforms:
		platform.turn(delta)


## On a friend's computer: only the platforms are told where to be, and the rest goes along.
func follow() -> void:
	for platform in _platforms:
		platform.follow()


## How fast this part moves at a spot because of the turning, in the world.
func speed_at(part: CartPart, spot: Vector3) -> Vector3:
	for platform in _platforms:
		if platform.has(part):
			return platform.speed_at(part, spot)
	return Vector3.ZERO


## Something on the platform with this part chopped through what it hit.
func go_through(part: CartPart) -> void:
	for platform in _platforms:
		if platform.has(part):
			platform.go_through()


## The platform with this part hit something and swings back.
func bounce(part: CartPart) -> void:
	for platform in _platforms:
		if platform.has(part):
			platform.bounce()
