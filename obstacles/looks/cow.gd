extends FourLegs
## A cow with black patches. It has seen worse. tools/make_art/make_cow.py shapes it.

const MODEL := preload("res://obstacles/models/cow.glb")
const HIDE := preload("res://obstacles/looks/cow_hide.gdshader")
const HIP := 0.82
## From the middle to a hip: to the side, then to the front and the back.
const FRONT := Vector2(0.15, -0.5)
const BACK := Vector2(0.17, 0.64)

var _coat := ShaderMaterial.new()


func _init() -> void:
	_coat.shader = HIDE
	_coat.set_shader_parameter("shift", Vector3(randf(), randf(), randf()) * 90.0)
	var model := MODEL.instantiate()
	_add(self, model, "body")
	for hip: Vector3 in [Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(-1, 0, 1), Vector3(1, 0, 1)]:
		var at := FRONT if hip.z < 0.0 else BACK
		var leg := Node3D.new()
		leg.position = Vector3(hip.x * at.x, HIP, at.y)
		_add(leg, model, "front_leg" if hip.z < 0.0 else "back_leg")
		add_child(leg)
		_legs.append(leg)
	model.free()


func _add(to: Node3D, model: Node, part: String) -> void:
	var piece := MeshInstance3D.new()
	piece.mesh = (model.find_child(part, true, false) as MeshInstance3D).mesh
	piece.material_override = _coat
	to.add_child(piece)
