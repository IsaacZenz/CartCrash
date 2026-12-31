extends PartLook
## A tire as high as your chest, with deep tread and a chrome rim.

const RIM := Color("b9bec2")
const PAINT := Color("4c9a35")
const KNOBS := 16


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.y / 2.0
	var body := radius * 0.9
	var tire := Meshes.ring(body, body * 0.55, color, Vector3.ZERO, finish)
	tire.scale.y = size.x / (body * 0.55)
	root.add_child(tire)
	root.add_child(Meshes.cylinder(radius * 0.5, size.x * 0.7, RIM, Vector3.ZERO, -1.0, "metal"))
	for side: float in [-1.0, 1.0]:
		var face := Vector3(0, side * size.x * 0.35, 0)
		root.add_child(Meshes.ring(radius * 0.52, 0.05, RIM.lightened(0.3), face, "metal"))
		root.add_child(Meshes.cylinder(radius * 0.17, 0.12, PAINT, face, -1.0, "paint"))
		for i in 6:
			var spoke := Meshes.box(Vector3(radius * 0.42, 0.04, 0.09), PAINT, face, "paint")
			spoke.position += Vector3(radius * 0.28, 0, 0).rotated(Vector3.UP, TAU * i / 6.0)
			spoke.rotation.y = TAU * i / 6.0
			root.add_child(spoke)
	for i in KNOBS:
		for side: float in [-1.0, 1.0]:
			var turn := TAU * (i + 0.25 * side) / KNOBS
			var at := Vector3(radius * 0.92, side * size.x * 0.25, 0).rotated(Vector3.UP, turn)
			var knob := Meshes.box(Vector3(radius * 0.17, size.x * 0.44, radius * 0.18), color.lightened(0.05), at, finish)
			knob.rotation = Vector3(side * 0.5, turn, 0)
			root.add_child(knob)
	return as_wheel(root)
