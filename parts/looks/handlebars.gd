extends PartLook
## Bicycle handlebars, with rubber grips and a bell.

const GRIP := Color("262422")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var bars := Node3D.new()
	var middle := Meshes.cylinder(0.018, size.x * 0.8, color, Vector3.ZERO, -1.0, finish)
	middle.rotation.z = PI / 2.0
	bars.add_child(middle)
	for side in [-1.0, 1.0]:
		var grip := Meshes.cylinder(0.026, 0.17, GRIP, Vector3(side * size.x * 0.52, 0, 0.05), -1.0, "rubber")
		grip.rotation = Vector3(0, -side * 0.6, PI / 2.0)
		bars.add_child(grip)
	bars.add_child(Meshes.ball(0.035, color.lightened(0.3), Vector3(size.x * 0.25, 0.03, 0)))
	return SteeringColumn.make(size, bars)
