class_name PuppetArm
extends Node3D
## One arm of a puppet: a sleeve that bends at the elbow, a cuff and a white glove. Say where the hand
## has to be, and the rest follows.

const UPPER := 0.21
const LOWER := 0.2
const THICK := 0.05
const GLOVE := Color("f4f1ea")

## Things in this hand go here. Its -Z is where the fingers point, and +Y is the back of the hand.
var hand := Node3D.new()

var _side: float
var _upper: Node3D
var _lower: Node3D
var _elbow: MeshInstance3D


## `side` is -1 for the arm on the -X side and 1 for the other.
func _init(side: float, cloth: Color) -> void:
	_side = side
	_upper = _sleeve(UPPER, THICK * 1.12, THICK * 0.95, cloth)
	_lower = _sleeve(LOWER, THICK * 0.95, THICK * 0.78, cloth)
	_lower.add_child(Meshes.cylinder(0.041, 0.03, GLOVE, Vector3(0, LOWER / 2.0 + 0.012, 0), -1.0, "plain"))
	_lower.add_child(Meshes.ball(0.009, Color("dba728"), Vector3(0.04, LOWER / 2.0 + 0.012, 0), "gold"))
	_elbow = Meshes.ball(THICK * 0.96, cloth, Vector3.ZERO, "plain")
	for piece: Node3D in [_upper, _lower, _elbow, hand, Meshes.ball(THICK * 1.25, cloth, Vector3.ZERO, "plain")]:
		add_child(piece)
	_add_glove()


## `to` is seen from the shoulder.
func reach(to: Vector3) -> void:
	var far := clampf(to.length(), 0.08, UPPER + LOWER - 0.005)
	var way := to.normalized()
	var along := (UPPER * UPPER - LOWER * LOWER + far * far) / (2.0 * far)
	# Elbows hang down and point a little outwards.
	var out := Vector3(_side * 0.8, -1.0, 0.25)
	out = (out - way * out.dot(way)).normalized()
	var elbow := way * along + out * sqrt(maxf(UPPER * UPPER - along * along, 0.0))
	_elbow.position = elbow
	_lay(_upper, Vector3.ZERO, elbow)
	_lay(_lower, elbow, way * far)
	hand.position = way * far


func _lay(sleeve: Node3D, from: Vector3, to: Vector3) -> void:
	sleeve.position = (from + to) / 2.0
	sleeve.basis = Basis(Quaternion(Vector3.UP, (to - from).normalized()))


func _sleeve(length: float, thick: float, end: float, cloth: Color) -> Node3D:
	var sleeve := Node3D.new()
	sleeve.add_child(Meshes.cylinder(thick, length, cloth, Vector3.ZERO, end, "plain"))
	return sleeve


## Four fingers that curl a bit, and a thumb.
func _add_glove() -> void:
	hand.add_child(PartLook.blob(Vector3(0.078, 0.042, 0.09), GLOVE, Vector3(0, 0, -0.035), "plain"))
	for i in 4:
		var x := (i - 1.5) * 0.019
		var knuckle := Vector3(x, 0.004, -0.07)
		var middle := knuckle + Vector3(x * 0.2, 0.002, -0.034 + 0.003 * absf(i - 1.5))
		var tip := middle + Vector3(0, -0.02, -0.018)
		for bone: Array in [[knuckle, middle], [middle, tip]]:
			hand.add_child(PartLook.bar(bone[0], bone[1], 0.0105, GLOVE, "plain", 0.0095))
			hand.add_child(Meshes.ball(0.01, GLOVE, bone[1], "plain"))
	var thumb := Vector3(-_side * 0.055, -0.006, -0.06)
	hand.add_child(PartLook.bar(Vector3(-_side * 0.028, 0, -0.025), thumb, 0.0125, GLOVE, "plain", 0.0105))
	hand.add_child(Meshes.ball(0.0107, GLOVE, thumb, "plain"))
	# The three stitches on the back of a white glove.
	for i in 3:
		hand.add_child(PartLook.bar(Vector3((i - 1) * 0.017, 0.021, -0.02), Vector3((i - 1) * 0.019, 0.016, -0.055), 0.0022,
			Color("3b3b40")))
