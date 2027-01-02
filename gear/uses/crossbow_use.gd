extends GearUse
## Crossbow: one bolt that knocks out whoever it hits, also on your own team. You have to fetch it, and
## then winding up takes a while, so you get about two shots in a run.

const WIND_UP := 25.0
## More than anyone can take, whatever they wear on their head.
const POWER := 5.0
const PUSH := 6.0
const FETCH := 1.3
## It helps you aim at a rival this far off your mark, in radians, and this far away, in metres.
const HELP := 0.14
const RANGE := 32.0

var _left := 0.0
var _bolt: Bolt


func _init(me: Scavenger, scavenge: Scavenge, def: GearDef) -> void:
	super(me, scavenge, def)
	_bolt = scavenge.crowd.bolts[me.number]


func update(delta: float) -> void:
	var is_pressed := _is_pressed()
	if _bolt.state == Bolt.State.LOADED:
		var was := _left
		_left -= delta
		if was > 0.0 and _left <= 0.0:
			_scavenge.crowd.use_gear(_me.number, "wound")
		elif is_pressed and _left <= 0.0 and Limbs.arms(_me.walker.missing) > 0:
			_shoot()
	elif _bolt.state == Bolt.State.LYING and _bolt.global_position.distance_to(_me.walker.global_position) < FETCH:
		_bolt.state = Bolt.State.LOADED
		_left = WIND_UP
		_scavenge.crowd.use_gear(_me.number, "fetch")
	fly(delta)


## Also goes on while the one who shot is knocked out.
func fly(delta: float) -> void:
	var hit := _bolt.fly(delta, _scavenge.people, _me)
	if hit:
		var way := hit.walker.global_position - _me.walker.global_position
		hit.brawler.take_hit(POWER, Vector3(way.x, 0, way.z).normalized() * PUSH, _me)


func lie_still() -> void:
	super()
	fly(_me.walker.get_physics_process_delta_time())


func words() -> String:
	if _bolt.state != Bolt.State.LOADED:
		return "Fetch your bolt to shoot again"
	if Limbs.arms(_me.walker.missing) == 0:
		return "The crossbow takes a hand"
	return "Winding up the crossbow: %d" % ceili(_left) if _left > 0.0 else "F: shoot the crossbow"


func _shoot() -> void:
	var from := _me.walker.global_position + Vector3.UP * 1.3 + _me.walker.facing() * 0.6
	_bolt.shoot(from, (_target_spot(from) - from).normalized())
	_scavenge.crowd.use_gear(_me.number, "shoot")


## Where a rival near your mark will be when the bolt gets there, or else straight ahead.
func _target_spot(from: Vector3) -> Vector3:
	var ahead := _me.walker.global_position + _me.walker.facing() * 15.0
	var best := _scavenge.crowd.context.ground.on_ground(ahead.x, ahead.z) + Vector3.UP * 1.0
	var least := HELP
	for person in _scavenge.people:
		var way := person.walker.middle() - from
		if person.walker.team == _me.walker.team or person.walker.is_down or way.length() > RANGE:
			continue
		var off := Vector2(way.x, way.z).angle_to(Vector2(_me.walker.facing().x, _me.walker.facing().z))
		if absf(off) < least:
			least = absf(off)
			var time := way.length() / Bolt.SPEED
			var drop := Vector3.UP * Bolt.GRAVITY * time * time / 2.0
			best = person.walker.middle() + person.walker.velocity * Vector3(time, 0, time) + drop
	return best
