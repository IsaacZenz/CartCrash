class_name PersonStage
extends SubViewportContainer
## A little stage where someone turns around, so you can see who you pick.

const TURN_SPEED := 0.5
## Starts out looking a little to the side of the camera.
const START_TURN := PI - 0.6
const BODY_SCALE := 0.95
const FLOOR := Color("59636e")
const WALL := Color("2b3440")

var _view := SubViewport.new()
var _model: PersonModel
var _pose := WalkPose.new()
var _plan := BodyPlan.make(BODY_SCALE)


func _init() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.own_world_3d = true
	_view.msaa_3d = Viewport.MSAA_4X
	# People are moved every frame here, not every physics step.
	_view.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_view)
	_add_light()
	_view.add_child(Meshes.cylinder(0.62, 0.12, FLOOR, Vector3(0, -0.06, 0)))
	var camera := Camera3D.new()
	camera.fov = 32.0
	_view.add_child(camera)
	camera.look_at_from_position(Vector3(0, 1.25, 4.3), Vector3(0, 0.82, 0))


## They come up swinging.
func show_person(person: String) -> void:
	if _model:
		_model.queue_free()
	_model = PersonModel.new(person, BODY_SCALE)
	_model.rotation.y = START_TURN
	_view.add_child(_model)
	# Shows them in your clothes.
	var clothes := Clothes.new(_model, person)
	clothes.remove_from_group(Clothes.group_of(person))
	clothes.wear(Wardrobe.mine.wearing)
	_model.add_child(clothes)
	_pose.swing = 0.0
	_model.pose(_pose.places(_plan))


func _process(delta: float) -> void:
	if not _model or not is_visible_in_tree():
		return
	_model.rotation.y += delta * TURN_SPEED
	if _pose.swing >= 0.0:
		_pose.swing += delta / WalkerBody.SWING_TIME
		if _pose.swing >= 1.0:
			_pose.swing = -1.0
		_model.pose(_pose.places(_plan))


func _add_light() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.7, 0.6, 0)
	sun.light_energy = 1.2
	_view.add_child(sun)
	var around := WorldEnvironment.new()
	around.environment = Environment.new()
	around.environment.background_mode = Environment.BG_COLOR
	around.environment.background_color = WALL
	around.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	around.environment.ambient_light_color = Color.WHITE
	around.environment.ambient_light_energy = 0.6
	_view.add_child(around)
