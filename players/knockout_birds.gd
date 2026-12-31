class_name KnockoutBirds
extends Node3D
## Three little birds that circle someone's head once they stop moving.

const COUNT := 3
const DELAY := 0.8
const STILL := 3.0

var _owner_body: Ragdoll
var _age := 0.0


func _init(ragdoll: Ragdoll) -> void:
	_owner_body = ragdoll
	visible = false
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for i in COUNT:
		var turn := TAU * i / COUNT
		var bird := _make_bird()
		bird.position = Vector3(0.45, 0, 0).rotated(Vector3.UP, turn)
		bird.rotation.y = turn
		add_child(bird)


func _process(delta: float) -> void:
	_age += delta
	if not visible:
		visible = _age > DELAY and _owner_body.torso.linear_velocity.length() < STILL
	global_position = _owner_body.head.get_global_transform_interpolated().origin + Vector3.UP * 0.45
	rotation.y += delta * 5.0
	for bird in get_children():
		bird.position.y = 0.06 * sin(_age * 14.0 + bird.rotation.y * 2.0)


func _make_bird() -> Node3D:
	var bird := Node3D.new()
	bird.add_child(Meshes.ball(0.09, Color("ffe14d")))
	var beak := Meshes.cylinder(0.035, 0.1, Color("f08a24"), Vector3(0, 0, -0.11), 0.0)
	beak.rotation.x = -PI / 2.0
	bird.add_child(beak)
	for side in [-1, 1]:
		bird.add_child(Meshes.box(Vector3(0.13, 0.02, 0.09), Color("fff2a8"), Vector3(0.1 * side, 0.03, 0)))
	return bird
