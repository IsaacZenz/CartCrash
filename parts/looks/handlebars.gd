extends PartLook
## Bicycle handlebars on a post, with rubber grips.

const GRIP := Color("262422")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(0.025, size.y, color, Vector3.ZERO, -1.0, finish))
	root.add_child(Meshes.cylinder(0.06, 0.03, color.darkened(0.3), Vector3(0, -size.y / 2.0 + 0.015, 0), -1.0, finish))
	var top := size.y / 2.0 - 0.02
	var bar := Meshes.cylinder(0.018, size.x * 0.9, color, Vector3(0, top, 0), -1.0, finish)
	bar.rotation.z = PI / 2.0
	root.add_child(bar)
	for side in [-1.0, 1.0]:
		var grip := Meshes.cylinder(0.026, 0.16, GRIP, Vector3(side * size.x * 0.42, top, 0.05), -1.0, "rubber")
		grip.rotation = Vector3(0, side * 0.45, PI / 2.0)
		root.add_child(grip)
	return root
