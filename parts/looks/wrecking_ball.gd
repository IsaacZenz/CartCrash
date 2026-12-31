extends PartLook
## An iron ball on a short beam, with a bit of chain.

const STEEL := Color("6d7276")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x / 2.0
	var middle := Vector3(0, 0, -size.z / 2.0 + radius)
	root.add_child(Meshes.ball(radius, color, middle, finish))
	var band := lay_down(Meshes.ring(radius * 1.02, 0.05, color.lightened(0.12), middle, finish))
	band.rotation = Vector3(0, 0, 0.3)
	root.add_child(band)
	root.add_child(bar(middle + Vector3(0, 0, radius * 0.9), Vector3(0, 0, size.z / 2.0), 0.09, STEEL, finish))
	root.add_child(Meshes.box(Vector3(0.45, 0.45, 0.06), STEEL, Vector3(0, 0, size.z / 2.0 - 0.03), finish))
	for i in 3:
		var link := Meshes.ring(0.06, 0.022, STEEL.lightened(0.2), middle + Vector3(0, radius + 0.03 + 0.07 * i, 0), finish)
		link.rotation = Vector3(PI / 2.0, i * PI / 2.0, 0)
		root.add_child(link)
	return root
