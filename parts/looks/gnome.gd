extends PartLook
## A garden gnome: red hat, white beard, blue coat, and proud of it.

const COAT := Color("2f62a8")
const SKIN := Color("e8b48f")
const BEARD := Color("f4f1e8")
const BOOT := Color("33241a")
const BUCKLE := Color("d8b04a")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var high := size.y
	var bottom := -high / 2.0
	for side: float in [-1.0, 1.0]:
		root.add_child(blob(Vector3(0.1, 0.07, 0.15), BOOT, Vector3(side * 0.055, bottom + 0.035, -0.02), finish))
		root.add_child(bar(Vector3(side * 0.09, high * -0.08, 0), Vector3(side * 0.12, bottom + high * 0.24,
			-0.06), 0.03, COAT, finish))
		root.add_child(Meshes.ball(0.03, SKIN, Vector3(side * 0.115, bottom + high * 0.23, -0.07), finish))
	root.add_child(Meshes.cylinder(0.12, high * 0.36, COAT, Vector3(0, bottom + 0.05 + high * 0.18, 0), 0.075, finish))
	root.add_child(Meshes.cylinder(0.117, 0.035, BOOT, Vector3(0, bottom + high * 0.24, 0), 0.112, finish))
	root.add_child(Meshes.box(Vector3(0.045, 0.04, 0.02), BUCKLE, Vector3(0, bottom + high * 0.24, -0.115), "gold"))
	var face := Vector3(0, high * 0.09, 0)
	root.add_child(Meshes.ball(0.085, SKIN, face, finish))
	root.add_child(blob(Vector3(0.16, 0.2, 0.1), BEARD, face + Vector3(0, -0.08, -0.05), finish))
	root.add_child(Meshes.ball(0.024, SKIN.darkened(0.12), face + Vector3(0, 0.0, -0.095), finish))
	for x: float in [-0.032, 0.032]:
		root.add_child(Meshes.ball(0.011, Color.BLACK, face + Vector3(x, 0.03, -0.077), finish))
	root.add_child(Meshes.cylinder(0.1, high * 0.36, color, Vector3(0, high / 2.0 - high * 0.18, 0.01), 0.006, finish))
	return root
