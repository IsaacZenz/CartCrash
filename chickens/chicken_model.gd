class_name ChickenModel
extends Node3D
## What a chicken looks like. It stands on its own origin and faces -Z.

const WHITE := Color("f2ece0")
const RED := Color("cf2f27")
const YELLOW := Color("eba62f")
## How fast the wings and legs go at a full run, in radians a second.
const FLUTTER := 34.0

## 0 stands still and 1 runs for its life.
var effort := 0.0

var _legs: Array[Node3D] = []
var _wings: Array[Node3D] = []
var _head := Node3D.new()
var _clock := 0.0


func _init() -> void:
	add_child(PartLook.blob(Vector3(0.21, 0.21, 0.29), WHITE, Vector3(0, 0.2, 0)))
	add_child(PartLook.bar(Vector3(0, 0.24, 0.08), Vector3(0, 0.36, 0.2), 0.07, WHITE.darkened(0.08), "plain", 0.02))
	for side: float in [-1.0, 1.0]:
		_legs.append(_joint(Vector3(side * 0.05, 0.12, 0.0)))
		_legs[-1].add_child(PartLook.bar(Vector3.ZERO, Vector3(0, -0.11, 0.001), 0.01, YELLOW))
		_legs[-1].add_child(Meshes.box(Vector3(0.05, 0.012, 0.08), YELLOW, Vector3(0, -0.114, -0.02), "plain", 0.004))
		_wings.append(_joint(Vector3(side * 0.095, 0.25, 0.0)))
		_wings[-1].add_child(PartLook.blob(Vector3(0.04, 0.14, 0.21), WHITE.darkened(0.06),
			Vector3(side * 0.01, -0.05, 0.02)))
	_make_head()


func _joint(at: Vector3) -> Node3D:
	var joint := Node3D.new()
	joint.position = at
	add_child(joint)
	return joint


func _make_head() -> void:
	_head.position = Vector3(0, 0.25, -0.1)
	add_child(_head)
	var top := Vector3(0, 0.13, -0.05)
	_head.add_child(PartLook.bar(Vector3.ZERO, top, 0.06, WHITE, "plain", 0.045))
	_head.add_child(Meshes.ball(0.055, WHITE, top))
	_head.add_child(PartLook.bar(top + Vector3(0, 0, -0.04), top + Vector3(0, -0.01, -0.1), 0.02, YELLOW, "plain", 0.003))
	_head.add_child(PartLook.blob(Vector3(0.02, 0.06, 0.03), RED, top + Vector3(0, -0.05, -0.05)))
	for i in 3:
		_head.add_child(Meshes.ball(0.02, RED, top + Vector3(0, 0.055 - 0.006 * absf(i - 1), 0.028 * (i - 1))))
	for x: float in [-0.043, 0.043]:
		_head.add_child(Meshes.ball(0.01, Color.BLACK, top + Vector3(x, 0.012, -0.03)))


func _process(delta: float) -> void:
	_clock += delta * lerpf(2.0, FLUTTER, effort)
	for i in 2:
		var side := i * 2.0 - 1.0
		_legs[i].rotation.x = sin(_clock * 0.7 + i * PI) * 0.9 * effort
		_wings[i].rotation.z = side * (0.1 + effort * (0.8 + 0.7 * sin(_clock)))
	_head.position.z = -0.1 + 0.03 * sin(_clock * 0.7)
