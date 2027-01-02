class_name RopeLook
extends Node3D
## Draws a rope or a chain from a weapon to what hangs from it. Works the same on a friend's computer,
## because it only looks at where both ends are.

const PIECES := 10
const ROPE := Color("c9b285")
const CHAIN := Color("55595d")
const THICK := 0.022
## How deep it hangs in the middle, as a share of its length.
const SAG := 0.04

var _part: CartPart
var _end: Node3D
var _ground: Ground
var _sag: float
var _pieces: Array[Node3D] = []


func _init(part: CartPart, end: Node3D, ground: Ground, is_chain := false) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_part = part
	_end = end
	_ground = ground
	_sag = 0.0 if is_chain else SAG
	for i in PIECES:
		var piece := Meshes.cylinder(THICK * (1.1 if is_chain else 1.0), 1.0, CHAIN if is_chain else ROPE,
			Vector3.ZERO, -1.0, "metal" if is_chain else "fabric")
		_pieces.append(piece)
		add_child(piece)


func _process(_delta: float) -> void:
	visible = _part.attached and is_instance_valid(_end) and _end.is_inside_tree() and _part.visual.is_inside_tree()
	if not visible:
		return
	var from := _part.visual.get_global_transform_interpolated() * _part.def.muzzle
	var to := _end.get_global_transform_interpolated().origin
	var last := from
	for i in PIECES:
		var share := (i + 1.0) / PIECES
		var next := from.lerp(to, share)
		next.y -= from.distance_to(to) * _sag * 4.0 * share * (1.0 - share)
		if _sag:
			next.y = maxf(next.y, minf(_ground.height(next.x, next.z) + THICK, maxf(from.y, to.y)))
		_stretch(_pieces[i], last, next)
		last = next


func _stretch(piece: Node3D, from: Vector3, to: Vector3) -> void:
	var way := to - from
	if way.length() < 0.001:
		piece.visible = false
		return
	piece.visible = true
	piece.global_position = (from + to) / 2.0
	# Turning it exactly upside down has no one right way, and a cylinder looks the same either way up.
	var turn := Basis(Quaternion(Vector3.UP, way.normalized() if way.y >= 0.0 else -way.normalized()))
	piece.global_basis = turn * Basis.from_scale(Vector3(1, way.length(), 1))
