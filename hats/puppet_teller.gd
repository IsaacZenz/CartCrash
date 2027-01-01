class_name PuppetTeller
extends Node3D
## Professor Probably: a ventriloquist's puppet dressed as a stage magician, down to his waist. He faces
## -Z, with a wand in one hand, cards in the other, and a hat with a rabbit on the counter.

const COAT := Color("232027")
const LINING := Color("a51f2d")
const SHIRT := Color("f4f1ea")
const GOLD := Color("dba728")
const HEAD_AT := Vector3(0, 0.63, 0)
const SHOULDER := Vector3(0.175, 0.37, 0)
const RABBIT_HAT := Vector3(-0.02, 0.0, -0.27)
## How long the rabbit stays up, in seconds.
const POP_TIME := 2.2
const TALK_TIME := 3.2

## 0 dozes and 1 is in the middle of a vision.
var effort := 0.0

var _head := PuppetHead.new()
var _neck := Node3D.new()
var _arms: Array[PuppetArm] = []
var _rabbit := Node3D.new()
var _spark: MeshInstance3D
var _clock := 0.0
var _pop := 1.0
var _looks_at := Vector3(0, 0.6, -2)


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_add_body()
	_neck.position = HEAD_AT
	_neck.add_child(_head)
	_neck.add_child(MagicThings.top_hat(Vector3(0, 0.1, 0.008)))
	add_child(_neck)
	for side: float in [-1.0, 1.0]:
		var arm := PuppetArm.new(side, COAT)
		arm.position = SHOULDER * Vector3(side, 1, 1)
		_arms.append(arm)
		add_child(arm)
	var wand := MagicThings.wand()
	_spark = wand.get_node("Tip")
	_arms[1].hand.add_child(wand)
	_arms[0].hand.add_child(MagicThings.cards())
	add_child(MagicThings.open_hat(RABBIT_HAT + Vector3(0, 0.19, 0)))
	_rabbit.add_child(MagicThings.rabbit())
	add_child(_rabbit)
	_move_rabbit()


## The rabbit jumps up. That means the prize is ready.
func present() -> void:
	_pop = 0.0
	_head.talk(TALK_TIME)


func mumble() -> void:
	_head.talk(TALK_TIME)


## Turns his head towards someone, seen from here.
func look_at_spot(spot: Vector3) -> void:
	_looks_at = spot


func _process(delta: float) -> void:
	_clock += delta
	_pop = minf(_pop + delta / POP_TIME, 1.0)
	_move_rabbit()
	var turn := clampf(atan2(-_looks_at.x, -_looks_at.z), -0.7, 0.7)
	_neck.rotation.y = lerp_angle(_neck.rotation.y, turn, 1.0 - exp(-delta * 5.0))
	_neck.rotation.z = 0.04 * sin(_clock * 0.9) + effort * 0.09 * sin(_clock * 6.0)
	_neck.rotation.x = effort * 0.1 * sin(_clock * 4.3)
	_head.live(delta, _neck.transform.affine_inverse() * _looks_at, effort)
	_move_hands()
	_spark.material_override.emission_energy_multiplier = lerpf(0.5, 3.0 + sin(_clock * 21.0), effort)


## He waves the wand in circles over the hat, and the other hand goes along.
func _move_hands() -> void:
	var slow := _clock * 1.1
	var fast := _clock * 5.5
	var wand := Vector3(0.04 + 0.012 * sin(slow), -0.14 + 0.01 * sin(slow * 1.7), -0.3)
	var circle := Vector3(-0.05 + 0.09 * cos(fast), 0.0 + 0.05 * sin(fast * 0.5), -0.3 + 0.06 * sin(fast))
	_arms[1].reach(wand.lerp(circle, effort))
	_arms[1].hand.rotation = Vector3(0.25 + 0.25 * effort * sin(fast), 0.35 + 0.3 * effort, 0.5)
	var cards := Vector3(-0.02, -0.08 + 0.012 * sin(slow + 1.0), -0.29)
	_arms[0].reach(cards + effort * Vector3(0.02 * sin(fast), 0.05 + 0.03 * cos(fast), 0))
	_arms[0].hand.rotation = Vector3(0.95, -0.25, 0.0)


func _move_rabbit() -> void:
	var up := smoothstep(0.0, 0.1, _pop) - smoothstep(0.85, 1.0, _pop)
	_rabbit.position = RABBIT_HAT + Vector3(0, lerpf(-0.1, 0.18, up), 0)
	_rabbit.rotation.z = 0.12 * sin(_pop * 40.0) * up
	_rabbit.visible = up > 0.0


## The coat, the shirt and a red waistcoat. The last two are balls that only come out at the front.
func _add_body() -> void:
	for piece: Array in [[Vector3(0.4, 0.68, 0.27), COAT, Vector3(0, 0.14, 0)], [Vector3(0.43, 0.17, 0.2), COAT,
		Vector3(0, 0.37, 0)], [Vector3(0.2, 0.5, 0.25), SHIRT, Vector3(0, 0.22, -0.026)],
		[Vector3(0.235, 0.4, 0.26), LINING, Vector3(0, 0.05, -0.03)]]:
		var round_piece := PartLook.blob(piece[0], piece[1], piece[2])
		round_piece.mesh.radial_segments = 40
		round_piece.mesh.rings = 20
		add_child(round_piece)
	add_child(Meshes.cylinder(0.052, 0.14, PuppetHead.SKIN, Vector3(0, 0.47, 0.005), -1.0, "ceramic"))
	add_child(Meshes.cylinder(0.068, 0.045, SHIRT, Vector3(0, 0.465, 0.002), 0.062, "plain"))
	for i in 3:
		add_child(Meshes.ball(0.011, GOLD, Vector3(0, 0.05 + i * 0.055, -0.161 + i * 0.006), "gold"))
	for side: float in [-1.0, 1.0]:
		var lapel := PackedVector2Array([Vector2(side * 0.045, 0.2), Vector2(side * 0.115, 0.13), Vector2(side * 0.1, 0.07),
			Vector2(side * 0.118, 0.06), Vector2(side * 0.06, -0.14), Vector2(side * 0.035, -0.05)])
		var cloth := VanityLook.plate(lapel, 0.012, Color("3a3640"), Vector3(0, 0.24, -0.135), "ceramic")
		add_child(VanityLook.turned(cloth, Vector3(-0.12, side * -0.2, 0)))
		var wing := PackedVector2Array([Vector2.ZERO, Vector2(side * 0.068, 0.034), Vector2(side * 0.068, -0.034)])
		add_child(VanityLook.plate(wing, 0.022, LINING, Vector3(0, 0.445, -0.085), "ceramic"))
	add_child(PartLook.blob(Vector3(0.026, 0.032, 0.03), LINING.darkened(0.2), Vector3(0, 0.445, -0.09), "ceramic"))
	MagicThings.add_cape(self, COAT, LINING)
