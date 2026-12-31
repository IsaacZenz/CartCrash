extends PartLook
## A huge tractor tire with chunky tread and a small rim.

const RIM := Color("b5862c")
const KNOBS := 14


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.y / 2.0
	var body := radius * 0.93
	var tire := Meshes.ring(body, body * 0.5, color, Vector3.ZERO, finish)
	tire.scale.y = size.x / (body * 0.5)
	root.add_child(tire)
	root.add_child(Meshes.cylinder(radius * 0.55, size.x * 0.6, RIM, Vector3.ZERO, -1.0, "paint"))
	root.add_child(Meshes.cylinder(radius * 0.16, size.x * 0.8, RIM.darkened(0.4), Vector3.ZERO, -1.0, "metal"))
	for i in KNOBS:
		for side in [-1.0, 1.0]:
			var turn: float = TAU * (i + 0.25 * side) / KNOBS
			var knob := Vector3(radius * 0.16, size.x * 0.46, radius * 0.17)
			var at := Vector3(radius * 0.92, side * size.x * 0.23, 0).rotated(Vector3.UP, turn)
			var block := Meshes.box(knob, color.lightened(0.04), at, finish)
			block.rotation = Vector3(side * 0.35, turn, 0)
			root.add_child(block)
	root.rotation.z = PI / 2.0
	var holder := Node3D.new()
	holder.add_child(root)
	return holder
