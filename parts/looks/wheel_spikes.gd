extends PartLook
## A hub cap with a long spike in the middle and a ring of short ones around it. Points along -Z.

const AROUND := 6


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x / 2.0
	var back := size.z / 2.0
	root.add_child(lay_down(Meshes.cylinder(radius, 0.04, color.darkened(0.45), Vector3(0, 0, back - 0.02), -1.0, finish)))
	_add_spike(root, Vector3(0, 0, back - 0.03), size.z - 0.03, radius * 0.26, Vector3.FORWARD, color, finish)
	for i in AROUND:
		var out := Vector3.RIGHT.rotated(Vector3.BACK, TAU * i / AROUND)
		var way := (Vector3.FORWARD + out * 0.45).normalized()
		_add_spike(root, out * radius * 0.68 + Vector3(0, 0, back - 0.03), size.z * 0.55, radius * 0.16, way, color, finish)
	return root


static func _add_spike(
	root: Node3D, from: Vector3, length: float, thick: float, way: Vector3, color: Color, finish: String
) -> void:
	var spike := Meshes.cylinder(thick, length, color, from + way * length / 2.0, 0.004, finish)
	spike.basis = Basis(Quaternion(Vector3.UP, way))
	root.add_child(spike)
