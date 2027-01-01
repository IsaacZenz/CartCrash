class_name LookingGlass
extends Node3D
## A real mirror: a second camera looks at the world from behind the glass. It faces +Z here.
##
## It draws everything once more, so it only does that while someone stands close and in front.

const WIDE := 0.96
const TALL := 1.9
const MIDDLE := 1.12
const PICTURE := Vector2i(512, 1013)
## How far away it still works, in metres.
const REACH := 4.5
const FAR := 160.0
## What only shows in mirrors, such as yourself. See MirrorBody.
const LAYER := 20
const FRAME := Color("8a5a2c")

var _view := SubViewport.new()
var _camera := Camera3D.new()


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_view.size = PICTURE
	_view.msaa_3d = Viewport.MSAA_2X
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_camera.set_cull_mask_value(BalanceMarker.LAYER, false)
	_view.add_child(_camera)
	add_child(_view)
	_add_glass()
	_add_frame()


## Call this every frame with the eyes that look into it.
func reflect(eyes: Vector3) -> void:
	var from := to_local(eyes)
	if from.z < 0.1 or from.length() > REACH:
		_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	# As far behind the glass as the eyes are in front of it. The glass is where the picture begins,
	# so whatever is behind the mirror stays out.
	var behind := Transform3D(Basis(Vector3.UP, PI), Vector3(from.x, from.y, -from.z))
	_camera.global_transform = global_transform.orthonormalized() * behind
	_camera.set_frustum(TALL, Vector2(from.x, MIDDLE - from.y), from.z, FAR)


func _add_glass() -> void:
	var glass := MeshInstance3D.new()
	glass.mesh = QuadMesh.new()
	glass.mesh.size = Vector2(WIDE, TALL)
	glass.position.y = MIDDLE
	var paint := ShaderMaterial.new()
	paint.shader = load("res://hats/mirror.gdshader")
	paint.set_shader_parameter("picture", _view.get_texture())
	glass.material_override = paint
	add_child(glass)


func _add_frame() -> void:
	var thick := 0.09
	for side: float in [-1.0, 1.0]:
		add_child(Meshes.box(Vector3(thick, TALL + thick * 2.0, 0.07), FRAME, Vector3(side * (WIDE + thick) / 2.0, MIDDLE,
			0), "wood", 0.02))
		add_child(Meshes.box(Vector3(WIDE + thick * 2.0, thick, 0.075), FRAME, Vector3(0,
			MIDDLE + side * (TALL + thick) / 2.0, 0), "wood", 0.02))
		add_child(Meshes.box(Vector3(0.08, 0.07, 0.6), FRAME.darkened(0.2), Vector3(side * 0.42, 0.035, 0), "wood", 0.02))
		add_child(Meshes.ball(0.055, Color("dba728"), Vector3(side * (WIDE + thick) / 2.0, MIDDLE + TALL / 2.0 + 0.11, 0),
			"gold"))
	add_child(Meshes.box(Vector3(WIDE + thick, TALL + thick, 0.03), FRAME.darkened(0.4), Vector3(0, MIDDLE, -0.03),
		"wood"))
