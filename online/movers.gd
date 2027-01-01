class_name Movers
## Numbers everything that moves in a run. Both computers use the same numbers, so
## "number 12 is here now" means the same thing on each.
##
## The carts and their wheels come first, then what is on the road and the balls of cranes.
## Whatever comes off is added as it happens.

var _things: Array[Node3D] = []


func _init(run: CrashRun) -> void:
	for cart: Cart in [run.player, run.rival]:
		add([cart])
		add(cart.parts.filter(func(p: CartPart) -> bool: return _moves(p)).map(
			func(p: CartPart) -> Node3D: return p.visual))
	add(run.course.things)
	add(run.guns.balls)


## Returns the number of the first thing added.
func add(things: Array) -> int:
	var first := _things.size()
	for thing: Node3D in things:
		_things.append(thing)
	return first


func number_of(thing: Node3D) -> int:
	return _things.find(thing)


func thing_number(number: int) -> Node3D:
	return _things[number]


func count() -> int:
	return _things.size()


## Wheels roll, passengers lean and swivel platforms turn. What is on a platform follows it, see
## CartSwivel. Every other part stays put on its cart.
static func _moves(p: CartPart) -> bool:
	return p.is_wheel() or Crew.is_passenger(p.type) or p.def.is_swivel()


## Wheels and passengers are measured from their cart, everything
## else from the world.
func pose_of(number: int) -> Transform3D:
	var thing := _things[number]
	if not is_instance_valid(thing):
		return Transform3D.IDENTITY
	return thing.get_global_transform_interpolated() if thing is RigidBody3D else thing.transform


## `delta` is the seconds since the last time, to work out how fast it is going.
func place(number: int, at: Vector3, turn: Quaternion, delta: float) -> void:
	if number >= _things.size() or not is_instance_valid(_things[number]):
		return
	var pose := Transform3D(Basis(turn), at)
	if _things[number] is RigidBody3D:
		Motion.note_speed(_things[number], at.distance_to(_things[number].global_position) / delta)
		_things[number].global_transform = pose
	else:
		_things[number].transform = pose
