extends GearLook
## A thick glove with a horseshoe magnet bolted to it.

const RED := Color("c9302c")
const STEEL := Color("c9ced2")
const GLOVE := Color("3a3d42")


static func show() -> Node3D:
	var root := Node3D.new()
	var glove := _glove()
	glove.rotation.x = PI / 2.0
	glove.position.y = 0.0
	root.add_child(glove)
	return root


static func wear(model: PersonModel) -> void:
	var glove := _glove()
	glove.position = Vector3(0, 0, -0.17)
	put(model, "hand_r", glove)


## Starts at the wrist and points to -Z.
static func _glove() -> Node3D:
	var root := Node3D.new()
	root.add_child(lay_down(Meshes.cylinder(0.058, 0.12, GLOVE, Vector3(0, 0, -0.03), 0.066, "rubber")))
	root.add_child(Meshes.box(Vector3(0.11, 0.06, 0.13), GLOVE, Vector3(0, 0, -0.15), "rubber", 0.03))
	root.add_child(Meshes.box(Vector3(0.05, 0.03, 0.08), STEEL, Vector3(0, 0.045, -0.11), "metal", 0.008))
	var before := Vector3.ZERO
	for i in 9:
		var turn := PI * i / 8.0
		var at := Vector3(cos(turn) * 0.09, 0.075, -0.17 + sin(turn) * 0.09)
		if i:
			root.add_child(bar(before, at + (at - before) * 0.15, 0.03, RED, "paint"))
		before = at
	for side: float in [-1.0, 1.0]:
		root.add_child(Meshes.box(Vector3(0.055, 0.055, 0.08), RED, Vector3(side * 0.09, 0.075, -0.21), "paint", 0.01))
		root.add_child(Meshes.box(Vector3(0.057, 0.057, 0.05), STEEL, Vector3(side * 0.09, 0.075, -0.27), "metal", 0.01))
	return root
