class_name RivalStage
extends SubViewport
## Where the rival's cart slowly turns around for the computer. Few pixels on purpose.

const PICTURE := Vector2i(200, 168)
const TURN_SPEED := 0.7
const BACK := Color("06122e")
const GRID := Color("1d6f8a")
const GRID_LINES := 9
const ARROW := Color("ffe14a")
## From the middle of the Little Guy to the middle of the arrow.
const ARROW_ABOVE := 0.85

var _table := Node3D.new()
var _camera := Camera3D.new()
## Points at the Little Guy, even through a roof.
var _arrow := Meshes.cylinder(0.2, 0.42, ARROW, Vector3.ZERO, 0.001)
var _arrow_at := 0.0
var _clock := 0.0


func _init() -> void:
	size = PICTURE
	own_world_3d = true
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	# The cart is turned every frame here, not every physics step.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_table)
	_add_grid()
	_add_arrow()
	_add_light()


## `plan` is the cart, with the people on it.
func show_cart(plan: Array[PlannedPart], context: RunContext) -> void:
	for old in _table.get_children():
		if old is Cart:
			old.queue_free()
	var cart := Cart.new(plan, "red", Teams.RED_TRIM, context)
	cart.freeze = true
	cart.contact_monitor = false
	cart.set_physics_process(false)
	var check := CartCheck.of(plan)
	cart.position.y = -check.lowest
	_table.add_child(cart)
	_arrow.position = plan[PlanTree.find_type(plan, "little_guy")].at + Vector3.UP * (ARROW_ABOVE - check.lowest)
	_arrow_at = _arrow.position.y
	_aim(plan, check.lowest)


func run(is_on: bool) -> void:
	render_target_update_mode = SubViewport.UPDATE_ALWAYS if is_on else SubViewport.UPDATE_DISABLED
	set_process(is_on)
	_table.rotation.y = 0.6


func _process(delta: float) -> void:
	_table.rotation.y += delta * TURN_SPEED
	_clock += delta
	_arrow.position.y = _arrow_at + absf(sin(_clock * 4.0)) * 0.18


## Far enough back that the whole cart stays in view all the way around.
func _aim(plan: Array[PlannedPart], lowest: float) -> void:
	var wide := 1.5
	var high := maxf(_arrow_at + 0.6, 1.5)
	for part in plan:
		var half := part.def().size.length() / 2.0
		wide = maxf(wide, Vector2(part.at.x, part.at.z).length() + half * 0.8)
		high = maxf(high, part.at.y - lowest + half * 0.8)
	var middle := Vector3(0, high * 0.45, 0)
	var far := maxf(wide * 2.2, high * 1.9) + 1.2
	_camera.look_at_from_position(middle + Vector3(0, 0.38, 1).normalized() * far, middle)


func _add_grid() -> void:
	var half := GRID_LINES / 2.0
	for i in GRID_LINES:
		var at := i - (GRID_LINES - 1) / 2.0
		for size_and_place: Array in [[Vector3(half * 2.0, 0.01, 0.03), Vector3(0, 0, at)],
				[Vector3(0.03, 0.01, half * 2.0), Vector3(at, 0, 0)]]:
			var line := Meshes.box(size_and_place[0], GRID, size_and_place[1], "plain", 0.001)
			line.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_table.add_child(line)


func _add_arrow() -> void:
	_arrow.rotation.x = PI
	var paint: StandardMaterial3D = _arrow.material_override
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.no_depth_test = true
	paint.render_priority = 1
	_table.add_child(_arrow)


func _add_light() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, 0.5, 0)
	sun.light_energy = 1.4
	add_child(sun)
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = BACK
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color.WHITE
	air.ambient_light_energy = 0.7
	_camera.environment = air
	_camera.fov = 36.0
	add_child(_camera)
