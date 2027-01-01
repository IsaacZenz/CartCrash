class_name FortuneBooth
extends Node3D
## A carnival booth with Professor Probably inside. Put in a token, get bad advice and a prize.
## This is what it looks like and how it moves. What you win is decided in Prize.

## The rabbit is out of the hat, and the prize comes out.
signal revealed

const PAINT := Color("6a2350")
const TRIM := Color("dba728")
const WOOD := Color("4a2a3c")
const WIDE := 1.3
const DEEP := 1.0
const SILL := 0.95
const ROOF := 2.25
## How close you have to be, in metres.
const REACH := 2.6
const VISION_TIME := 2.6
const BULBS := 11
const PUPPET_SIZE := 1.2
const BULB_ON := Color("fff0b0")

var _puppet := PuppetTeller.new()
var _bulbs: Array[MeshInstance3D] = []
var _vision := -1.0
var _clock := 0.0
var _show := PrizeShow.new()


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_add_cabinet()
	_add_front()
	_add_signs()
	_add_bulbs()
	_puppet.position = Vector3(0, SILL, 0.17)
	_puppet.scale = Vector3.ONE * PUPPET_SIZE
	add_child(_puppet)
	_add_lamp()
	_show.position = Vector3(0, 1.3, -DEEP / 2.0 - 0.42)
	add_child(_show)


func is_close(to: Vector3) -> bool:
	return global_position.distance_to(to) < REACH


func is_busy() -> bool:
	return _vision >= 0.0


## The professor starts thinking. `revealed` comes when he is done.
func tell_fortune() -> void:
	_vision = 0.0
	_puppet.mumble()
	_show.clear()


func show_prize(prize: Prize) -> void:
	_show.present(prize)


## He keeps an eye on you.
func watch(spot: Vector3) -> void:
	_puppet.look_at_spot(_puppet.to_local(spot))


func _process(delta: float) -> void:
	_clock += delta * (6.0 if is_busy() else 1.0)
	for i in _bulbs.size():
		var is_on := (int(_clock * 2.0) + i) % 3 != 0
		_bulbs[i].material_override.emission_energy_multiplier = 1.6 if is_on else 0.15
	_puppet.effort = move_toward(_puppet.effort, float(is_busy()), delta * 2.0)
	if not is_busy():
		return
	_vision += delta
	if _vision > VISION_TIME:
		_vision = -1.0
		_puppet.present()
		revealed.emit()


func _add_cabinet() -> void:
	add_child(Meshes.box(Vector3(WIDE, SILL, DEEP), PAINT, Vector3(0, SILL / 2.0, 0), "paint", 0.02))
	add_child(Meshes.box(Vector3(WIDE + 0.1, 0.07, DEEP + 0.1), TRIM, Vector3(0, SILL, 0), "gold", 0.02))
	add_child(Meshes.box(Vector3(WIDE + 0.1, 0.12, DEEP + 0.1), PAINT, Vector3(0, 0.06, 0), "paint", 0.03))
	add_child(Meshes.box(Vector3(WIDE, ROOF - SILL, 0.06), WOOD, Vector3(0, (ROOF + SILL) / 2.0, DEEP / 2.0 - 0.03),
		"fabric"))
	add_child(Meshes.box(Vector3(WIDE + 0.16, 0.12, DEEP + 0.16), PAINT, Vector3(0, ROOF, 0), "paint", 0.03))
	for x: float in [-0.5, 0.5]:
		for z: float in [-0.5, 0.5]:
			var at := Vector3(x * (WIDE - 0.09), (ROOF + SILL) / 2.0, z * (DEEP - 0.09))
			add_child(Meshes.cylinder(0.04, ROOF - SILL, TRIM, at, -1.0, "gold"))
	var glass := VanityLook.see_through(Meshes.box(Vector3(WIDE - 0.14, ROOF - SILL, 0.01), Color("cfe9f5"),
		Vector3(0, (ROOF + SILL) / 2.0, -DEEP / 2.0 + 0.05), "ceramic", 0.002), 0.1)
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glass)
	# Curtains, pulled aside.
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var fold := Meshes.cylinder(0.05, ROOF - SILL, Color("a3243a"), Vector3(side * (WIDE / 2.0 - 0.12 - i * 0.055),
				(ROOF + SILL) / 2.0, -DEEP / 2.0 + 0.14 + 0.02 * (i % 2)), 0.05 + i * 0.012, "fabric")
			add_child(fold)
	var solid := StaticBody3D.new()
	solid.collision_layer = Layers.WALKERS
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(WIDE, ROOF, DEEP)
	shape.position.y = ROOF / 2.0
	solid.add_child(shape)
	add_child(solid)


## The slot for tokens, the hatch the prizes come from, and some stars.
func _add_front() -> void:
	var front := -DEEP / 2.0
	add_child(Meshes.box(Vector3(0.44, 0.3, 0.03), Color("1d1420"), Vector3(-0.2, 0.42, front - 0.005), "plain", 0.01))
	for y: float in [0.26, 0.58]:
		add_child(Meshes.box(Vector3(0.5, 0.035, 0.05), TRIM, Vector3(-0.2, y, front - 0.01), "gold"))
	add_child(Meshes.box(Vector3(0.18, 0.24, 0.03), TRIM, Vector3(0.36, 0.62, front - 0.01), "gold"))
	add_child(Meshes.box(Vector3(0.02, 0.1, 0.02), Color("1d1420"), Vector3(0.36, 0.65, front - 0.025), "plain", 0.004))
	for spot: Vector3 in [Vector3(0.36, 0.3, 0.07), Vector3(-0.52, 0.78, 0.05), Vector3(0.12, 0.76, 0.035),
		Vector3(-0.54, 0.2, 0.04)]:
		add_child(VanityLook.plate(VanityLook.star(5, spot.z, spot.z * 0.45), 0.012, TRIM, Vector3(spot.x, spot.y,
			front - 0.006), "gold"))


func _add_signs() -> void:
	add_child(Meshes.box(Vector3(WIDE + 0.3, 0.4, 0.07), PAINT.darkened(0.3), Vector3(0, ROOF + 0.28, -DEEP / 2.0),
		"paint", 0.03))
	_write("PROFESSOR PROBABLY", 60, Vector3(0, ROOF + 0.33, -DEEP / 2.0 - 0.045), Color("ffe08a"))
	_write("Knows all. Probably.", 34, Vector3(0, ROOF + 0.19, -DEEP / 2.0 - 0.045), Color("f1ece0"))
	_write("1 TOKEN", 26, Vector3(0.36, 0.79, -DEEP / 2.0 - 0.008), Color("ffe08a"))


func _write(words: String, size: int, at: Vector3, color: Color) -> void:
	var label := Label3D.new()
	label.text = words
	label.font_size = size * 2
	label.pixel_size = 0.0012
	label.outline_size = 12
	label.modulate = color
	label.position = at
	label.rotation.y = PI
	add_child(label)


## Hidden behind the top of the window, or his face would be in the shade of the roof.
func _add_lamp() -> void:
	var lamp := OmniLight3D.new()
	lamp.light_color = Color("ffe2b0")
	lamp.light_energy = 1.1
	lamp.omni_range = 1.7
	lamp.position = Vector3(0, ROOF - 0.2, -DEEP / 2.0 + 0.12)
	add_child(lamp)


func _add_bulbs() -> void:
	for i in BULBS:
		var x := lerpf(-0.5, 0.5, i / (BULBS - 1.0)) * (WIDE + 0.2)
		for y: float in [ROOF + 0.1, ROOF + 0.46]:
			var bulb := VanityLook.glowing(Meshes.ball(0.024, BULB_ON, Vector3(x, y, -DEEP / 2.0 - 0.05)))
			_bulbs.append(bulb)
			add_child(bulb)
