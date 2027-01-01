extends Node3D
## Somebody out for a walk. Works out by itself how fast they go, like WalkerBody.

const STEPS := 2.9

var _pose := WalkPose.new()
var _model := PersonModel.new("shopkeeper", 1.0)
var _plan := BodyPlan.make(1.0)
var _last := Vector3.INF


func _init() -> void:
	add_child(_model)
	_pose.hold = WalkPose.Hold.BOTH_HANDS


func _process(delta: float) -> void:
	var now := global_position
	var moved := 0.0 if _last == Vector3.INF else Vector2(now.x - _last.x, now.z - _last.z).length()
	_last = now
	# Flat on the ground nobody walks.
	var is_up := global_basis.y.y > 0.8
	_pose.step = wrapf(_pose.step + moved * STEPS, 0.0, TAU)
	_pose.effort = lerpf(_pose.effort, clampf(moved / maxf(delta, 0.001) / 3.0, 0.0, 1.0) if is_up else 0.0, 0.2)
	_pose.hold = WalkPose.Hold.BOTH_HANDS if is_up else WalkPose.Hold.OVERHEAD
	_model.pose(_pose.places(_plan))
