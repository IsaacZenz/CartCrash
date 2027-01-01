class_name FourLegs
extends Node3D
## An animal whose legs walk by themselves as it moves. Faces -Z, stands at 0.
## tools/make_art/make_animals.py shapes the models.

const COAT := preload("res://obstacles/looks/animal_coat.gdshader")
const STRIDE := 0.6

var _legs: Array[Node3D] = []
var _last := Vector3.INF
var _step := 0.0


## `front` and `back` say where the hips are: to the side, and along the body. `colors` goes to the
## coat's shader.
func build(animal: String, hip: float, front: Vector2, back: Vector2, colors: Dictionary) -> void:
	var model: Node = load("res://obstacles/models/%s.glb" % animal).instantiate()
	var shift := Vector3(randf(), randf(), randf()) * 90.0
	add_child(_piece(model, "body", _paint(colors, shift, 0.0)))
	var on_legs := _paint(colors, shift, hip)
	for at: Vector2 in [front, back]:
		for side: float in [-1.0, 1.0]:
			var leg := _piece(model, "front_leg" if at == front else "back_leg", on_legs)
			leg.position = Vector3(side * at.x, hip, at.y)
			add_child(leg)
			_legs.append(leg)
	model.free()


func _piece(model: Node, part: String, paint: Material) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = (model.find_child(part, true, false) as MeshInstance3D).mesh
	piece.material_override = paint
	return piece


func _paint(colors: Dictionary, shift: Vector3, hip: float) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = COAT
	paint.set_shader_parameter("shift", shift)
	paint.set_shader_parameter("hip", hip)
	for setting: String in colors:
		paint.set_shader_parameter(setting, colors[setting])
	return paint


func _process(_delta: float) -> void:
	var now := global_position
	if _last != Vector3.INF:
		_step += Vector2(now.x - _last.x, now.z - _last.z).length() * 3.0 / _legs[0].position.y
	_last = now
	for i in _legs.size():
		_legs[i].rotation.x = STRIDE * sin(_step + (0.0 if i in [0, 3] else PI))
