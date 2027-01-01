class_name KeeperWindow
extends PanelContainer
## The shopkeeper, live, in a corner of the shop menu. The menu covers the stand, so without this you
## wouldn't see what they think of a deal.

const SIZE := 120
const SPOT := Vector2(14, 6)

var keeper: Keeper


func _init(which: String, shop: Shop, back: Color) -> void:
	position = SPOT
	# What comes below the awning would cover it otherwise.
	z_index = 1
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", ShopLook.box(back, 8, ShopLook.DARK, 4))
	var frame := SubViewportContainer.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	var view := SubViewport.new()
	view.size = Vector2i(SIZE, SIZE)
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	frame.add_child(view)
	keeper = Keeper.new(which, Vector3.ZERO)
	# The one at the stand makes the noise.
	keeper.watch(shop, true)
	view.add_child(keeper)
	_light(view)


func _light(view: SubViewport) -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.6, PI + 0.5, 0)
	view.add_child(sun)
	var air := Environment.new()
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color.WHITE
	air.ambient_light_energy = 0.6
	var camera := Camera3D.new()
	camera.environment = air
	camera.fov = 34.0
	camera.position = Vector3(0, 1.5, -2.2)
	camera.rotation.y = PI
	view.add_child(camera)
