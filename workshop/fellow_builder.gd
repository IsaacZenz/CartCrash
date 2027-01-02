class_name FellowBuilder
extends Node3D
## A friend in the workshop: their person walking around with their name above them, and the part in
## their hands. It only goes where their own computer says.

## How quickly they catch up with the last news.
const GLIDE := 14.0
## Further than this, in metres, they are simply there.
const FAR := 3.0
const NAME_HEIGHT := 2.05
const NAME_HEIGHT_LOW := 1.45

## Their person, seat and gear when this was made. When that changes, they are made anew.
var looks: Array
## What they hold. The ids are those of parts that are still on the cart, or 0 for new ones.
var held: Array[PlannedPart] = []

var _crew: Crew
var _body: WalkerBody
var _name := name_label()
var _ghost := GhostPart.new()
var _wanted := BuilderPose.new()
var _ghost_now := Transform3D.IDENTITY
var _is_new := true


func _init(of: Array, crew: Crew) -> void:
	_crew = crew
	looks = of
	# It moves with every picture, and not with physics.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_body = WalkerBody.new(PartLibrary.find(of[1]), Teams.mine, [] as Array[String], crew)
	_name.text = of[0].capitalize()
	for node: Node in [_body, _name, _ghost]:
		add_child(node)


## Also for the names over the seats.
static func name_label() -> Label3D:
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.004
	label.font = SignLook.title_font()
	label.font_size = 48
	label.outline_size = 14
	return label


func go(to: BuilderPose) -> void:
	_wanted = to
	_body.pose.hold = WalkPose.Hold.BOTH_HANDS if held or to.is_rolling else WalkPose.Hold.NOTHING
	_ghost.tint(to.tint)
	if _is_new or _body.position.distance_to(to.at) > FAR:
		_is_new = false
		_move(1.0)


func carry(parts: Array[PlannedPart]) -> void:
	held = parts
	if held.is_empty():
		_ghost.clear()
		return
	_ghost.show_parts(held, _crew)
	_ghost_now = _wanted.part


func _process(delta: float) -> void:
	_move(1.0 - exp(-delta * GLIDE))


func _move(share: float) -> void:
	_body.position = _body.position.lerp(_wanted.at, share)
	_body.rotation.y = lerp_angle(_body.rotation.y, _wanted.yaw, share)
	_body.pose.look = lerpf(_body.pose.look, _wanted.pitch, share)
	_body.pose.crouch = lerpf(_body.pose.crouch, float(_wanted.is_low), share)
	_ghost_now = _ghost_now.interpolate_with(_wanted.part, share)
	_ghost.transform = _ghost_now
	_name.position = _body.position + Vector3.UP * lerpf(NAME_HEIGHT, NAME_HEIGHT_LOW, _body.pose.crouch)
