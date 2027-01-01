extends Node3D
## A car parked beside the street. Its front is at -Z. Once it is smashed, that end is.

const GLASS := Color("1b2530")
const CHROME := Color("c3c7ca")
const RUBBER := Color("1d1d1f")
const INSIDE := Color("17130f")


func _init(paint := Color("9a2f2a"), is_smashed := false) -> void:
	if is_smashed:
		_add_wreck(paint)
	else:
		_add_body(paint)
	_add_end(2.1, Color("8f1f1a"))
	_add_wheel(Vector3(-0.82, 0.33, 1.3))
	_add_wheel(Vector3(0.82, 0.33, 1.3))


func _add_body(paint: Color) -> void:
	add_child(Meshes.box(Vector3(1.75, 0.55, 4.2), paint, Vector3(0, 0.62, 0), "paint", 0.16))
	add_child(Meshes.box(Vector3(1.5, 0.55, 2.1), GLASS, Vector3(0, 1.1, 0.2), "ceramic", 0.2))
	add_child(Meshes.box(Vector3(1.42, 0.08, 1.6), paint, Vector3(0, 1.39, 0.2), "paint", 0.04))
	_add_end(-2.1, Color("f3ead0"))
	_add_wheel(Vector3(-0.82, 0.33, -1.3))
	_add_wheel(Vector3(0.82, 0.33, -1.3))


## The front is folded up, the windows are out and a wheel lies flat.
func _add_wreck(paint: Color) -> void:
	add_child(Meshes.box(Vector3(1.75, 0.55, 2.9), paint, Vector3(0, 0.62, 0.65), "paint", 0.16))
	add_child(Meshes.box(Vector3(1.5, 0.3, 0.7), INSIDE, Vector3(0, 0.6, -1.0), "metal", 0.1))
	_add_tilted(Vector3(1.6, 0.06, 0.75), paint, Vector3(0.05, 1.12, -0.95), Vector3(0.95, 0.1, 0.12))
	_add_tilted(Vector3(1.6, 0.06, 0.6), paint, Vector3(-0.05, 1.05, -1.4), Vector3(-0.8, -0.15, 0.1))
	_add_tilted(Vector3(0.1, 0.5, 0.95), paint, Vector3(0.84, 0.6, -1.15), Vector3(0, 0.35, 0.15))
	_add_tilted(Vector3(0.1, 0.5, 0.85), paint, Vector3(-0.8, 0.6, -1.1), Vector3(0, -0.5, -0.1))
	add_child(Meshes.box(Vector3(1.4, 0.45, 1.9), INSIDE, Vector3(0, 1.0, 0.25), "plain", 0.1))
	for x: float in [-0.7, 0.7]:
		for z: float in [-0.65, 1.15]:
			add_child(Meshes.box(Vector3(0.08, 0.5, 0.08), paint, Vector3(x, 1.1, z), "paint"))
	_add_tilted(Vector3(1.48, 0.08, 1.75), paint, Vector3(0, 1.33, 0.25), Vector3(0.07, 0, -0.08))
	_add_tilted(Vector3(1.6, 0.16, 0.14), CHROME, Vector3(0.1, 0.2, -1.75), Vector3(0, 0.3, 0.22))
	_add_wheel(Vector3(-0.95, 0.33, -1.0), 0.5)
	_add_wheel(Vector3(0.95, 0.14, -1.25), 1.5)


func _add_tilted(size: Vector3, color: Color, at: Vector3, turn: Vector3) -> void:
	var sheet := Meshes.box(size, color, at, "metal" if color == CHROME else "paint", 0.03)
	sheet.rotation = turn
	add_child(sheet)


## Bumper and lights.
func _add_end(z: float, light: Color) -> void:
	add_child(Meshes.box(Vector3(1.7, 0.16, 0.14), CHROME, Vector3(0, 0.45, z), "metal", 0.05))
	for x: float in [-0.62, 0.62]:
		add_child(Meshes.box(Vector3(0.32, 0.15, 0.06), light, Vector3(x, 0.72, z), "ceramic", 0.04))


## `fallen` is how far it has tipped over, in radians.
func _add_wheel(at: Vector3, fallen := 0.0) -> void:
	for piece: Array in [[0.33, 0.2, RUBBER, "rubber"], [0.17, 0.22, CHROME, "metal"]]:
		var wheel := Meshes.cylinder(piece[0], piece[1], piece[2], at, -1.0, piece[3])
		wheel.rotation.z = PI / 2.0 - fallen
		add_child(wheel)
