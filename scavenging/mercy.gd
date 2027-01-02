class_name Mercy
extends MeshInstance3D
## The bubble around someone who just got up in a versus match. Nothing hurts them while it is there, and it
## pops when they swing at someone. It only shows what Scavenger.is_safe() says on the host.

const SIZE := Vector3(1.25, 2.1, 1.25)
## It blinks for this many seconds at the end.
const ENDING := 0.8

static var _look := _make_look()

var _left := Scavenger.MERCY


func _init() -> void:
	name = "Mercy"
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	mesh = ball
	material_override = _look
	scale = SIZE
	position.y = 0.95
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func start(walker: Walker) -> void:
	stop(walker)
	walker.add_child(Mercy.new())


static func stop(walker: Walker) -> void:
	var old := walker.get_node_or_null("Mercy")
	if old:
		walker.remove_child(old)
		old.queue_free()


func _process(delta: float) -> void:
	_left -= delta
	visible = _left > ENDING or fmod(_left, 0.2) > 0.1
	if _left <= 0.0:
		queue_free()


static func _make_look() -> StandardMaterial3D:
	var look := StandardMaterial3D.new()
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.albedo_color = Color(0.75, 0.9, 1.0, 0.32)
	return look
