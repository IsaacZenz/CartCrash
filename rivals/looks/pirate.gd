extends Object
## A bandana or a big hat, an eye patch, and for some a wooden leg.

const RED := Color("a5231f")
const BLACK := Color("1c1a1c")
const BONE := Color("e6dec8")
const WOOD := Color("8a6440")


static func dress(model: PersonModel, number: int) -> void:
	model.put_on_hat(_big_hat() if number % 2 else _bandana())
	model.add_to_head(Meshes.box(Vector3(0.042, 0.034, 0.012), BLACK, Vector3(0.034, 0.108, -0.132), "fabric", 0.006))
	var strap := Meshes.ring(0.108, 0.006, BLACK, Vector3(0, 0.13, -0.012), "fabric")
	strap.rotation = Vector3(0.1, 0, 0.25)
	model.add_to_head(strap)
	# The same people as the slow ones in rivals/kinds/pirate.tres.
	if number % 4 in [0, 3]:
		model.replace_foot("foot_l", _peg())


static func _bandana() -> Node3D:
	var hat := Node3D.new()
	hat.position = Vector3(0, 0.15, -0.03)
	hat.scale = Vector3.ONE * 1.08
	var cloth := Dome.make(0.118, RED, "fabric")
	cloth.scale = Vector3(0.98, 0.85, 1.08)
	hat.add_child(Meshes.cylinder(0.119, 0.03, RED.darkened(0.15), Vector3(0, 0, 0), 0.116, "fabric"))
	hat.add_child(cloth)
	hat.add_child(Meshes.ball(0.026, RED, Vector3(0, -0.02, 0.125), "fabric"))
	for x: float in [-0.03, 0.03]:
		var tail := Meshes.box(Vector3(0.035, 0.13, 0.01), RED, Vector3(x, -0.09, 0.14), "fabric", 0.004)
		tail.rotation.z = x * 6.0
		hat.add_child(tail)
	return hat


static func _big_hat() -> Node3D:
	var hat := Node3D.new()
	hat.position = Vector3(0, 0.17, -0.03)
	hat.scale = Vector3.ONE * 1.08
	hat.rotation.x = -0.1
	hat.add_child(Meshes.cylinder(0.12, 0.1, BLACK, Vector3(0, 0.04, 0), 0.1, "fabric"))
	hat.add_child(Meshes.cylinder(0.17, 0.014, BLACK, Vector3.ZERO, -1.0, "fabric"))
	# Three turned-up sides.
	for i in 3:
		var side := Node3D.new()
		side.rotation.y = TAU * i / 3.0
		var flap := Meshes.box(Vector3(0.29, 0.1, 0.012), BLACK, Vector3(0, 0.05, -0.135), "fabric", 0.005)
		flap.rotation.x = 0.25
		side.add_child(flap)
		var trim := Meshes.box(Vector3(0.29, 0.012, 0.016), Color("d9a520"), Vector3(0, 0.1, -0.123), "gold", 0.004)
		side.add_child(trim)
		hat.add_child(side)
	hat.add_child(Meshes.ball(0.022, BONE, Vector3(0, 0.06, -0.146)))
	for lean: float in [-0.6, 0.6]:
		var bone := Meshes.box(Vector3(0.09, 0.012, 0.012), BONE, Vector3(0, 0.04, -0.143), "plain", 0.004)
		bone.rotation.z = lean
		hat.add_child(bone)
	return hat


## Points along the thigh, so it stays stiff.
static func _peg() -> Node3D:
	var leg := Node3D.new()
	var cup := Meshes.cylinder(0.05, 0.12, WOOD.darkened(0.3), Vector3(0, 0, -0.02), 0.07, "wood")
	cup.rotation.x = PI / 2.0
	leg.add_child(cup)
	var peg := Meshes.cylinder(0.022, 0.42, WOOD, Vector3(0, 0, -0.27), 0.036, "wood")
	peg.rotation.x = PI / 2.0
	leg.add_child(peg)
	return leg
