class_name PartPictures
extends SubViewport
## Takes a picture of every part for the parts list, one each frame. Pictures are kept, so
## this only happens once.

const SIZE := 160

## Each is the picture and a grey one, by part name.
static var _taken := {}

var _waiting: Array[Array] = []
var _camera := Camera3D.new()
var _model: Node3D


func _init() -> void:
	size = Vector2i(SIZE, SIZE)
	own_world_3d = true
	transparent_bg = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, 0.5, 0)
	sun.light_energy = 1.3
	add_child(sun)
	var surroundings := Environment.new()
	surroundings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	surroundings.ambient_light_color = Color.WHITE
	surroundings.ambient_light_energy = 0.7
	_camera.environment = surroundings
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(_camera)


## Puts the part's picture on the button as soon as there is one.
func want(type: String, button: Control) -> void:
	if _taken.has(type):
		_show_on(button, _taken[type])
	else:
		_waiting.append([type, button])


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		_waiting.clear()
	for order in _waiting:
		_pose(order[0])
		# The first frame after a change may still show the part before it.
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		if not is_inside_tree():
			return
		_taken[order[0]] = _develop(get_texture().get_image())
		if is_instance_valid(order[1]):
			_show_on(order[1], _taken[order[0]])
	render_target_update_mode = SubViewport.UPDATE_DISABLED


func _develop(photo: Image) -> Array[Texture2D]:
	var in_color := ImageTexture.create_from_image(photo)
	photo.adjust_bcs(0.75, 1.0, 0.0)
	return [in_color, ImageTexture.create_from_image(photo)]


func _pose(type: String) -> void:
	if _model:
		_model.free()
	_model = _build(type)
	add_child(_model)
	var around := _bounds(_box_of(type))
	_camera.size = around.size.length() * 0.95
	var from := Vector3(1.0, 0.75, -1.3).normalized() * 5.0
	_camera.look_at_from_position(around.get_center() + from, around.get_center())


func _build(type: String) -> Node3D:
	var def := PartLibrary.find(type)
	return def.look.build(def.size, def.color, def.finish)


func _box_of(type: String) -> AABB:
	var size := PartLibrary.find(type).size
	return AABB(-size / 2.0, size)


func _show_on(button: Control, pictures: Array) -> void:
	button.set_pictures.callv(pictures)


## Models can stick out of the part's box, such as the back of a chair.
func _bounds(around: AABB) -> AABB:
	for mesh: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		var box := mesh.global_transform * mesh.get_aabb()
		around = around.merge(box) if around.size else box
	return around
