extends PartLook
## A long pole with a metal point.

const STEEL := Color("9aa0a4")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(lay_down(Meshes.cylinder(size.x / 2.0, size.z, color, Vector3.ZERO, -1.0, finish)))
	var tip := Meshes.cylinder(size.x * 0.7, 0.35, STEEL, Vector3(0, 0, -size.z / 2.0), 0.015, "metal")
	tip.rotation.x = -PI / 2.0
	root.add_child(tip)
	var neck := Vector3(0, 0, -size.z / 2.0 + 0.2)
	var collar := Meshes.cylinder(size.x * 0.75, 0.08, STEEL.darkened(0.4), neck, -1.0, "metal")
	root.add_child(lay_down(collar))
	return root
