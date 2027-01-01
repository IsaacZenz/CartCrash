class_name RobotTeller
extends Node3D
## Professor Probably: a fortune teller with a toaster for a head, down to his waist. He faces -Z.

const STEEL := Color("b4babd")
const DARK := Color("3a3f44")
const COAT := Color("5a2f86")
const GOLD := Color("dba728")
const MITT := Color("d8483a")
const TOAST := Color("b9793a")
const HEAD_AT := Vector3(0, 0.62, 0)

## 0 dozes and 1 is in the middle of a vision.
var effort := 0.0

var _head := Node3D.new()
var _eyes: Array[MeshInstance3D] = []
var _mitts: Array[Node3D] = []
var _toast := Node3D.new()
var _ball: MeshInstance3D
var _clock := 0.0
var _pop := 1.0


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(Meshes.cylinder(0.24, 0.42, COAT, Vector3(0, 0.21, 0), 0.17, "fabric"))
	add_child(Meshes.cylinder(0.06, 0.16, STEEL, Vector3(0, 0.46, 0), -1.0, "metal"))
	for i in 3:
		add_child(Meshes.ball(0.018, GOLD, Vector3(0, 0.12 + i * 0.11, -0.225 + i * 0.022), "gold"))
	_ball = VanityLook.glowing(Meshes.ball(0.12, Color("7fd8ff"), Vector3(0, 0.17, -0.38), "ceramic"), 0.6)
	add_child(_ball)
	add_child(Meshes.cylinder(0.1, 0.05, GOLD, Vector3(0, 0.03, -0.38), 0.07, "gold"))
	for side: float in [-1.0, 1.0]:
		add_child(PartLook.bar(Vector3(side * 0.19, 0.38, 0), Vector3(side * 0.31, 0.2, -0.12), 0.05, COAT, "fabric"))
		add_child(PartLook.bar(Vector3(side * 0.31, 0.2, -0.12), Vector3(side * 0.22, 0.24, -0.32), 0.045, COAT, "fabric"))
		var mitt := Node3D.new()
		mitt.position = Vector3(side * 0.2, 0.27, -0.36)
		mitt.add_child(PartLook.blob(Vector3(0.09, 0.07, 0.15), MITT, Vector3.ZERO, "fabric"))
		mitt.add_child(PartLook.blob(Vector3(0.04, 0.05, 0.08), MITT, Vector3(side * -0.05, 0.02, 0), "fabric"))
		add_child(mitt)
		_mitts.append(mitt)
	_make_head()


func _make_head() -> void:
	_head.position = HEAD_AT
	add_child(_head)
	_head.add_child(Meshes.box(Vector3(0.36, 0.25, 0.22), STEEL, Vector3(0, 0.03, 0), "metal", 0.05))
	_head.add_child(Meshes.box(Vector3(0.26, 0.012, 0.05), DARK, Vector3(0, 0.153, 0.03), "metal", 0.004))
	_head.add_child(Meshes.box(Vector3(0.16, 0.022, 0.012), DARK, Vector3(0, -0.055, -0.111), "metal", 0.005))
	for i in 5:
		_head.add_child(Meshes.box(Vector3(0.006, 0.024, 0.014), STEEL, Vector3(-0.06 + i * 0.03, -0.055, -0.112), "metal",
			0.001))
	# The lever on his side, and a bow tie.
	_head.add_child(Meshes.box(Vector3(0.05, 0.022, 0.04), DARK, Vector3(0.2, 0.06, 0), "rubber", 0.008))
	for side: float in [-1.0, 1.0]:
		var wing := PackedVector2Array([Vector2.ZERO, Vector2(side * 0.09, 0.045), Vector2(side * 0.09, -0.045)])
		_head.add_child(VanityLook.plate(wing, 0.02, GOLD, Vector3(0, -0.15, -0.1), "fabric"))
		_head.add_child(PartLook.lay_down(Meshes.cylinder(0.052, 0.02, DARK, Vector3(side * 0.085, 0.05, -0.11), -1.0,
			"metal")))
		var eye := VanityLook.glowing(Meshes.ball(0.036, Color("ffcf5a"), Vector3(side * 0.085, 0.05, -0.115)))
		_eyes.append(eye)
		_head.add_child(eye)
		# A mustache made of two brushes.
		var brush := Meshes.box(Vector3(0.095, 0.034, 0.03), Color("6b4a2a"), Vector3(side * 0.05, -0.015, -0.12), "bark",
			0.01)
		_head.add_child(VanityLook.turned(brush, Vector3(0, 0, side * -0.3)))
	_toast.add_child(Meshes.box(Vector3(0.2, 0.2, 0.026), TOAST, Vector3.ZERO, "plain", 0.012))
	_toast.add_child(Meshes.box(Vector3(0.16, 0.16, 0.03), TOAST.lightened(0.4), Vector3.ZERO, "plain", 0.012))
	_head.add_child(_toast)
	_place_toast()


## The toast shoots up. That means the prize is ready.
func pop_toast() -> void:
	_pop = 0.0


## Turns his head towards someone, seen from here.
func look_at_spot(spot: Vector3) -> void:
	var turn := clampf(atan2(-spot.x, -spot.z), -0.7, 0.7)
	_head.rotation.y = lerp_angle(_head.rotation.y, turn, 0.08)


func _process(delta: float) -> void:
	_clock += delta * lerpf(1.0, 9.0, effort)
	_pop = minf(_pop + delta / 1.1, 1.0)
	_place_toast()
	_head.rotation.z = 0.05 * sin(_clock * 0.9) + effort * 0.12 * sin(_clock * 1.9)
	_head.position.y = HEAD_AT.y + effort * 0.02 * sin(_clock * 3.1)
	for i in 2:
		var turn := _clock * 0.7 + PI * i
		_mitts[i].position = Vector3((i * 2.0 - 1.0) * (0.19 - 0.05 * effort) + 0.02 * sin(turn),
			0.27 + (0.012 + 0.06 * effort) * sin(turn * 1.4), -0.36 + (0.01 + 0.05 * effort) * cos(turn))
		_eyes[i].material_override.emission_energy_multiplier = lerpf(0.8, 2.6 + sin(_clock * 2.3), effort)
	var tint := Color.from_hsv(wrapf(0.54 + _clock * 0.05 * effort, 0.0, 1.0), 0.55, 1.0)
	_ball.material_override.albedo_color = tint
	_ball.material_override.emission = tint
	_ball.material_override.emission_energy_multiplier = lerpf(0.5, 1.6, effort)


## Up and back in, with a wobble at the top.
func _place_toast() -> void:
	var up := sin(PI * _pop) * 0.42
	_toast.position = Vector3(0, 0.09 + up, 0.03)
	_toast.rotation.z = sin(_pop * TAU) * 0.35
