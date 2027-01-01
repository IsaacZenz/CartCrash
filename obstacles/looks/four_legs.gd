class_name FourLegs
extends Node3D
## An animal's body on four legs that walk by themselves as it moves. Faces -Z, stands at 0.

const STRIDE := 0.6

var _legs: Array[Node3D] = []
var _last := Vector3.INF
var _step := 0.0


## A stretched ball.
func add_blob(size: Vector3, at: Vector3, color: Color, finish := "fabric") -> MeshInstance3D:
	var ball := Meshes.ball(0.5, color, at, finish)
	ball.scale = size
	add_child(ball)
	return ball


## `at` is the hip.
func add_leg(at: Vector3, thick: float, color: Color, foot: Color) -> void:
	var leg := Node3D.new()
	leg.position = at
	leg.add_child(Meshes.cylinder(thick * 0.75, at.y, color, Vector3(0, -at.y / 2.0, 0), thick, "fabric"))
	leg.add_child(Meshes.cylinder(thick * 0.95, 0.12, foot, Vector3(0, 0.06 - at.y, 0), thick * 0.8, "plain"))
	add_child(leg)
	_legs.append(leg)


func add_legs(wide: float, long: float, hip: float, thick: float, color: Color, foot: Color) -> void:
	for z: float in [-long, long]:
		for x: float in [-wide, wide]:
			add_leg(Vector3(x, hip, z), thick, color, foot)


func _process(_delta: float) -> void:
	var now := global_position
	if _last != Vector3.INF:
		_step += Vector2(now.x - _last.x, now.z - _last.z).length() * 3.0 / _legs[0].position.y
	_last = now
	for i in _legs.size():
		_legs[i].rotation.x = STRIDE * sin(_step + (0.0 if i in [0, 3] else PI))
