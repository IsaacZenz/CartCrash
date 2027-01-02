class_name WalkerBody
extends Node3D
## What a walker looks like: their model, moved by WalkPose. It works out by itself how fast
## they go, so it looks the same on a friend's computer.

## Radians of step for each metre walked.
const STEPS := 2.9
const FULL_SPEED := 3.0
const RISE_TIME := 0.7
const SWING_TIME := 0.75

var pose := WalkPose.new()
var model: PersonModel
## They hold a weapon that a rival lost, so their own stays on their back.
var has_taken_weapon := false

var _plan: Dictionary
var _stumps: Array[Node3D] = []
var _last := Vector3.INF
## Where the pieces lay when they started to get up.
var _rise_from := {}
var _rise := 1.0


func _init(def: PartDef, team: String, missing: Array[String], crew: Crew) -> void:
	_plan = BodyPlan.make(def.body_scale)
	model = crew.person(team, def, false)
	add_child(model)
	lose(missing)


## Shows exactly these limbs as gone.
func lose(missing: Array[String]) -> void:
	pose.missing = missing
	for bone in _stumps:
		bone.queue_free()
	_stumps.assign(missing.map(model.add_stump))
	model.put_all_back()
	model.take_off(Limbs.pieces(missing))


func places() -> Dictionary:
	return pose.places(_plan)


## Gets up from lying like this. The places are measured from this node.
func rise_from(lying: Dictionary) -> void:
	_rise_from = lying
	_rise = 0.0
	_last = Vector3.INF


func swing(has_club: bool) -> void:
	pose.has_club = has_club
	pose.swing = 0.0


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var now := get_global_transform_interpolated().origin
	if _last == Vector3.INF:
		_last = now
	var moved := now - _last
	moved.y = 0.0
	_last = now
	var speed := moved.length() / maxf(delta, 0.0001)
	# Walking backwards turns the steps around.
	var way := -1.0 if moved.dot(-global_basis.z) < -0.001 else 1.0
	pose.step = wrapf(pose.step + moved.length() * STEPS * way, 0.0, TAU)
	pose.effort = lerpf(pose.effort, clampf(speed / FULL_SPEED, 0.0, 1.0), 1.0 - exp(-delta * 12.0))
	if pose.swing >= 0.0:
		pose.swing += delta / SWING_TIME
		if pose.swing >= 1.0:
			pose.swing = -1.0
	model.show_weapon(HeldWeapon.place_for(pose.missing, pose.hold, pose.swing >= 0.0 and not has_taken_weapon))
	model.pose(_blended(places(), delta))


func _blended(standing: Dictionary, delta: float) -> Dictionary:
	if _rise >= 1.0:
		return standing
	_rise = minf(_rise + delta / RISE_TIME, 1.0)
	var share := smoothstep(0.0, 1.0, _rise)
	for piece: String in standing:
		if _rise_from.has(piece):
			standing[piece] = _rise_from[piece].interpolate_with(standing[piece], share)
	return standing
