class_name OldComputer
extends Node3D
## A beige computer from the nineties on a folding table. This is what it looks like: what is on its
## screen comes from ComputerScreen. It faces +Z.

const BEIGE := Color("d3c8a6")
const SHADE := Color("a89d7e")
const DARK := Color("26241f")
const WOOD := Color("7a5533")
const STEEL := Color("5d6468")
const LAMP := Color("59e04a")
const STICKER := Color("e8c43a")

## How high the table is, and the middle of the screen above it.
const TABLE := 0.74
const SCREEN := Vector3(0, TABLE + 0.45, 0.085)
const GLASS := Vector2(0.44, 0.33)
const KEY_ROWS := 4
const KEYS := 13


func _init(picture: Texture2D) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_add_table()
	_add_case()
	_add_monitor()
	_add_glass(picture)
	_add_keyboard()
	_add_mouse()
	_add_solid()


func _put(size: Vector3, color: Color, at: Vector3, finish := "plain", edge := 0.008) -> MeshInstance3D:
	var thing := Meshes.box(size, color, at, finish, edge)
	add_child(thing)
	return thing


func _add_table() -> void:
	_put(Vector3(1.25, 0.04, 0.72), WOOD, Vector3(0, TABLE - 0.02, 0.1), "wood")
	for x: float in [-0.56, 0.56]:
		for z: float in [-0.2, 0.4]:
			add_child(Meshes.cylinder(0.016, TABLE - 0.04, STEEL, Vector3(x, (TABLE - 0.04) / 2.0, z), -1.0, "metal"))
		_put(Vector3(0.025, 0.025, 0.6), STEEL, Vector3(x, 0.2, 0.1), "metal")


## Lies flat, with the monitor on top of it.
func _add_case() -> void:
	var middle := TABLE + 0.075
	_put(Vector3(0.54, 0.13, 0.44), BEIGE, Vector3(0, middle, -0.06), "plain", 0.012)
	var front := 0.162
	_put(Vector3(0.15, 0.035, 0.008), SHADE, Vector3(0.15, middle + 0.025, front))
	_put(Vector3(0.11, 0.006, 0.01), DARK, Vector3(0.15, middle + 0.025, front + 0.002), "plain", 0.002)
	_put(Vector3(0.17, 0.045, 0.008), SHADE, Vector3(-0.03, middle + 0.02, front))
	_put(Vector3(0.03, 0.03, 0.012), SHADE, Vector3(-0.22, middle + 0.02, front + 0.002))
	for i in 5:
		_put(Vector3(0.2, 0.004, 0.006), DARK, Vector3(0.12, middle - 0.02 - i * 0.008, front), "plain", 0.001)
	add_child(VanityLook.glowing(Meshes.ball(0.006, LAMP, Vector3(-0.175, middle + 0.02, front + 0.003)), 2.0))
	_put(Vector3(0.05, 0.035, 0.004), STICKER, Vector3(-0.21, middle - 0.03, front))


## A deep tube gets narrower towards the back.
func _add_monitor() -> void:
	var at := SCREEN
	add_child(Meshes.cylinder(0.12, 0.035, SHADE, Vector3(0, TABLE + 0.155, -0.06), 0.1))
	_put(Vector3(0.58, 0.47, 0.1), BEIGE, at - Vector3(0, 0.012, 0.055), "plain", 0.02)
	_put(Vector3(0.5, 0.4, 0.2), BEIGE, at - Vector3(0, 0, 0.18), "plain", 0.03)
	_put(Vector3(0.36, 0.28, 0.14), SHADE, at - Vector3(0, 0, 0.32), "plain", 0.03)
	for side: float in [-1.0, 1.0]:
		_put(Vector3(0.03, GLASS.y + 0.06, 0.03), SHADE, at + Vector3(side * (GLASS.x / 2.0 + 0.02), 0, 0))
		_put(Vector3(GLASS.x + 0.07, 0.03, 0.03), SHADE, at + Vector3(0, side * (GLASS.y / 2.0 + 0.018), 0))
	for i in 3:
		_put(Vector3(0.022, 0.012, 0.01), SHADE.darkened(0.2), at + Vector3(0.12 + i * 0.035, -0.222, 0))
	add_child(VanityLook.glowing(Meshes.ball(0.005, LAMP, at + Vector3(0.235, -0.222, 0.0)), 2.0))


func _add_glass(picture: Texture2D) -> void:
	var glass := MeshInstance3D.new()
	glass.mesh = QuadMesh.new()
	glass.mesh.size = GLASS
	glass.position = SCREEN
	var paint := ShaderMaterial.new()
	paint.shader = load("res://computer/tube.gdshader")
	paint.set_shader_parameter("picture", picture)
	glass.material_override = paint
	add_child(glass)


func _add_keyboard() -> void:
	var board := Node3D.new()
	board.position = Vector3(-0.04, TABLE + 0.016, 0.34)
	board.rotation.x = 0.08
	add_child(board)
	board.add_child(Meshes.box(Vector3(0.46, 0.022, 0.16), BEIGE, Vector3.ZERO, "plain", 0.006))
	for row in KEY_ROWS:
		for i in KEYS:
			var is_side := i in [0, KEYS - 1]
			board.add_child(Meshes.box(Vector3(0.026, 0.012, 0.024), SHADE if is_side else Color("ece5cd"),
				Vector3((i - (KEYS - 1) / 2.0) * 0.032, 0.014, -0.055 + row * 0.029), "plain", 0.003))
	board.add_child(Meshes.box(Vector3(0.17, 0.012, 0.022), Color("ece5cd"), Vector3(0, 0.014, 0.062), "plain", 0.003))


func _add_mouse() -> void:
	_put(Vector3(0.2, 0.004, 0.18), Color("3a4f8f"), Vector3(0.4, TABLE + 0.003, 0.33), "fabric", 0.001)
	_put(Vector3(0.055, 0.028, 0.09), BEIGE, Vector3(0.4, TABLE + 0.018, 0.33), "plain", 0.012)
	_put(Vector3(0.002, 0.004, 0.035), DARK, Vector3(0.4, TABLE + 0.031, 0.305), "plain", 0.0005)
	add_child(PartLook.bar(Vector3(0.4, TABLE + 0.01, 0.285), Vector3(0.27, TABLE + 0.01, 0.1), 0.003, SHADE))


func _add_solid() -> void:
	var solid := StaticBody3D.new()
	solid.collision_layer = Layers.WALKERS
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(1.25, 1.4, 0.72)
	shape.position = Vector3(0, 0.7, 0.1)
	solid.add_child(shape)
	add_child(solid)
