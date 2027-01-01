class_name PuppetHead
extends Node3D
## The head of a ventriloquist's puppet: painted wood, glass eyes that follow you, eyelids, and a jaw
## on a hinge. It faces -Z. The middle of the head is at zero.

const SKIN := Color("e6ab84")
const ROUGE := Color("d8665a")
const LIPS := Color("a83a38")
const HAIR := Color("1d1614")
const MOUTH := Color("2a0d0c")
## The jaw: how far to each side, and where the mouth is.
const JAW := 21.0
const LIP := -29.0
## How far the jaw drops, in metres.
const DROP := 0.015
## How far an eyelid is turned up.
const LID_SHUT := 0.6
const LID_OPEN := 2.0
const EYE := Vector3(0.039, 0.028, -0.094)
const EYE_SIZE := 0.0245

var _jaw := Node3D.new()
var _eyes: Array[Node3D] = []
var _lids: Array[Node3D] = []
var _brows: Array[Node3D] = []
var _clock := 0.0
var _talking := 0.0


func _init() -> void:
	var skin := func(aside: float, up: float) -> Color: return _skin_at(aside, up)
	add_child(PuppetShape.piece(Vector2(-180, 180), _always(-89), _always(89), skin, 0.0, Vector2i(96, 44)))
	_add_hair()
	_add_eyes()
	_add_jaw(skin)
	for side: float in [-1.0, 1.0]:
		add_child(PartLook.blob(Vector3(0.022, 0.062, 0.04), SKIN, Vector3(side * 0.112, 0.008, 0.012), "ceramic"))
		_add_mustache(side)


## Moves his mouth for a while.
func talk(seconds: float) -> void:
	_talking = seconds


## `spot` is seen from here. `effort` is how hard he is thinking: his eyes roll and his eyebrows go up.
func live(delta: float, spot: Vector3, effort: float) -> void:
	_clock += delta
	_talking = maxf(_talking - delta, 0.0)
	# Strings and levers move in jerks, so a mouth is open or shut and hardly ever in between.
	var is_open := _talking > 0.0 and sin(_clock * 23.0) + 0.6 * sin(_clock * 9.1) > 0.0
	_jaw.position.y = move_toward(_jaw.position.y, -DROP if is_open else 0.0, delta * 0.3)
	var is_shut := fmod(_clock, 3.7) < 0.14
	for i in 2:
		var to := spot - _eyes[i].position
		var roll := effort * _clock * 7.0
		var turn := Vector3(clampf(atan2(to.y, Vector2(to.x, to.z).length()), -0.3, 0.3), clampf(atan2(-to.x, -to.z), -0.5,
			0.5), 0)
		_eyes[i].rotation = turn.lerp(Vector3(sin(roll), cos(roll), 0) * 0.45, effort)
		var lid := LID_SHUT if is_shut else LID_OPEN + 0.25 * effort
		_lids[i].rotation.x = move_toward(_lids[i].rotation.x, lid, delta * 16.0)
		_brows[i].position.y = 0.011 * effort * (0.6 + 0.4 * sin(_clock * 5.0 + i * 2.0))


func _always(up: float) -> Callable:
	return func(_aside: float) -> float: return up


func _skin_at(aside: float, up: float) -> Color:
	var off := Vector2((absf(aside) - 36.0) / 12.0, (up + 13.0) / 9.0)
	var nose := Vector2(aside / 8.0, (up + 9.0) / 6.0)
	return SKIN.lerp(ROUGE, 0.62 * exp(-off.length_squared()) + 0.25 * exp(-nose.length_squared()))


## Painted, with a parting on one side. Lower at the back, with sideburns.
func _add_hair() -> void:
	var black := func(aside: float, _up: float) -> Color: return HAIR.lightened(0.05 * absf(sin(aside * 0.45)))
	var line := func(aside: float) -> float:
		var far := absf(aside)
		if far < 58.0:
			return 43.0 - 7.0 * cos((aside - 24.0) * 0.11)
		return lerpf(38.0, -14.0, smoothstep(58.0, 74.0, far)) - 22.0 * smoothstep(95.0, 130.0, far)
	add_child(PuppetShape.piece(Vector2(-180, 180), line, _always(89), black, 0.007, Vector2i(96, 14)))
	for side: float in [-1.0, 1.0]:
		var low := func(aside: float) -> float: return 25.0 + 6.0 * sin((absf(aside) - 6.0) / 34.0 * PI * 0.8)
		var high := func(aside: float) -> float:
			return low.call(aside) + 5.5 * (1.0 - smoothstep(12.0, 40.0, absf(aside))) + 0.6
		var sides := Vector2(7, 38) if side > 0.0 else Vector2(-38, -7)
		var brow := PuppetShape.piece(sides, low, high, black, 0.005, Vector2i(14, 3))
		_brows.append(brow)
		add_child(brow)


func _add_eyes() -> void:
	for side: float in [-1.0, 1.0]:
		var at := EYE * Vector3(side, 1, 1)
		var eye := Node3D.new()
		eye.position = at
		var white := Meshes.ball(EYE_SIZE, Color("f7f3ea"), Vector3.ZERO, "ceramic")
		white.mesh.radial_segments = 32
		white.mesh.rings = 24
		eye.add_child(PartLook.lay_down(white))
		# Smaller balls that stick out a little, for the iris and the pupil.
		for ring: Array in [[0.0165, Color("2f6f9a"), -0.0095], [0.0105, Color("0b0b0d"), -0.016]]:
			var ball := Meshes.ball(ring[0], ring[1], Vector3(0, 0, ring[2]), "ceramic")
			ball.mesh.radial_segments = 32
			ball.mesh.rings = 24
			eye.add_child(PartLook.lay_down(ball))
		_eyes.append(eye)
		add_child(eye)
		var lid := Node3D.new()
		lid.position = at
		var shell := VanityLook.dome(EYE_SIZE + 0.0022, EYE_SIZE + 0.0022, SKIN.darkened(0.16), Vector3.ZERO, "ceramic")
		shell.rotation.x = -PI / 2.0
		lid.add_child(shell)
		_lids.append(lid)
		add_child(lid)


## The face goes on behind the jaw, painted dark. So there is a slit on both sides, and a mouth when
## the jaw drops.
func _add_jaw(skin: Callable) -> void:
	var dark := func(_aside: float, _up: float) -> Color: return MOUTH
	add_child(PuppetShape.piece(Vector2(-JAW - 1.6, JAW + 1.6), _always(-80), _always(LIP + 2.0), dark, 0.0012))
	var painted := func(aside: float, up: float) -> Color:
		return LIPS if up > LIP - 6.5 and absf(aside) < JAW - 3.0 else skin.call(aside, up)
	_jaw.add_child(PuppetShape.piece(Vector2(-JAW, JAW), _always(-82), _always(LIP), painted, 0.0045, Vector2i(20, 24)))
	var upper := func(aside: float) -> float: return LIP + 3.2 + 1.6 * cos(aside * 0.14) * cos(aside * 0.06)
	var red := func(_aside: float, _up: float) -> Color: return LIPS
	add_child(PuppetShape.piece(Vector2(-JAW + 3.0, JAW - 3.0), _always(LIP + 0.8), upper, red, 0.0045, Vector2i(16, 3)))
	# Teeth, and a pointed little beard that goes along with the chin.
	var white := func(_aside: float, _up: float) -> Color: return Color("f4efe2")
	add_child(PuppetShape.piece(Vector2(-13, 13), _always(LIP - 2.5), _always(LIP + 1.0), white, 0.0025, Vector2i(10, 2)))
	var black := func(_aside: float, _up: float) -> Color: return HAIR
	var beard_low := func(aside: float) -> float: return -66.0 + absf(aside) * 1.2
	_jaw.add_child(PuppetShape.piece(Vector2(-10, 10), beard_low, _always(-44), black, 0.01, Vector2i(12, 8)))
	add_child(_jaw)


## Thin, waxed and curled up at the end.
func _add_mustache(side: float) -> void:
	var last := PuppetShape.spot(side * 2.0, -19.0, 0.004)
	for step: Array in [[10.0, -20.5, 0.006, 0.0062], [20.0, -22.0, 0.008, 0.0054], [30.0, -20.0, 0.013, 0.0042],
		[35.0, -14.0, 0.02, 0.003], [32.0, -9.0, 0.024, 0.002]]:
		var next := PuppetShape.spot(side * step[0], step[1], step[2])
		add_child(PartLook.bar(last, next, step[3] + 0.001, HAIR, "ceramic", step[3]))
		add_child(Meshes.ball(step[3], HAIR, next, "ceramic"))
		last = next
