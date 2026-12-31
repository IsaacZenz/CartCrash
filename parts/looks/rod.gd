extends PartLook
## A long pole with a red tip.


static func build(size: Vector3, color: Color) -> Node3D:
	var root := Node3D.new()
	var rod := Meshes.cylinder(size.x / 2.0, size.z, color)
	rod.rotation.x = PI / 2.0
	root.add_child(rod)
	var tip := Meshes.cylinder(size.x * 0.8, 0.3, Color("d5483e"), Vector3(0, 0, -size.z / 2.0), 0.03)
	tip.rotation.x = -PI / 2.0
	root.add_child(tip)
	return root
