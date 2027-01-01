class_name MirrorBody
extends Node3D
## You, as mirrors see you. Your own eyes don't, because while building you look out of them.

const BODY_SCALE := 0.95
const FULL_SPEED := 3.2
const STEPS := 2.9

var _person := ""
var _model: PersonModel
var _pose := WalkPose.new()
var _plan := BodyPlan.make(BODY_SCALE)
var _last := Vector3.INF


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Stands here, facing `yaw`.
func stand(at: Vector3, yaw: float, delta: float) -> void:
	if _person != Outfits.me or not _model:
		_become(Outfits.me)
	var moved := Vector2(at.x - _last.x, at.z - _last.z).length() if _last != Vector3.INF else 0.0
	_last = at
	global_position = at
	rotation.y = yaw
	_pose.step = wrapf(_pose.step + moved * STEPS, 0.0, TAU)
	_pose.effort = lerpf(_pose.effort, clampf(moved / maxf(delta, 0.001) / FULL_SPEED, 0.0, 1.0), 1.0 - exp(-delta * 12.0))
	_model.pose(_pose.places(_plan))


func _become(person: String) -> void:
	_person = person
	if _model:
		_model.queue_free()
	_model = PersonModel.new(person if person else Crew.PLAYABLE.keys()[0], BODY_SCALE)
	add_child(_model)
	var clothes := Clothes.new(_model, person)
	_model.add_child(clothes)
	clothes.changed.connect(_hide_from_eyes)
	_hide_from_eyes()


func _hide_from_eyes() -> void:
	for mesh: GeometryInstance3D in _model.find_children("*", "GeometryInstance3D", true, false):
		mesh.layers = 1 << (LookingGlass.LAYER - 1)
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
