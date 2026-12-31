extends PartLook
## A round saw blade that keeps spinning, between two arms with a motor behind it. Points along -Z.

const TURNS := 3.5
const TEETH := 20
const FRAME := Color("8c3b22")
const MOTOR := Color("3a3d40")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.y / 2.0
	var hub := Vector3(0, 0, radius - size.z / 2.0)
	var blade := Spinner.new(TURNS)
	blade.position = hub
	blade.add_child(_make_blade(radius, size.x * 0.2, color, finish))
	root.add_child(blade)
	var back := size.z / 2.0
	var arm := Vector3(size.x * 0.16, size.y * 0.12, back - hub.z + radius * 0.12)
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * size.x * 0.4, 0, back - arm.z / 2.0)
		root.add_child(Meshes.box(arm, FRAME, at, "paint", 0.006))
	var axle := Meshes.cylinder(radius * 0.09, size.x, MOTOR, hub, -1.0, "metal")
	axle.rotation.z = PI / 2.0
	root.add_child(axle)
	root.add_child(Meshes.box(Vector3(size.x, size.y * 0.42, 0.05), FRAME, Vector3(0, 0, back - 0.025), "paint"))
	var room := size.z - radius * 2.0
	root.add_child(Meshes.box(Vector3(size.x * 0.66, size.y * 0.3, room * 0.8), MOTOR,
		Vector3(0, 0, back - room * 0.4), "metal"))
	return root


static func _make_blade(radius: float, thick: float, color: Color, finish: String) -> Node3D:
	var blade := Node3D.new()
	blade.add_child(Meshes.cylinder(radius * 0.88, thick, color, Vector3.ZERO, -1.0, finish))
	blade.add_child(Meshes.cylinder(radius * 0.25, thick * 1.8, color.darkened(0.5), Vector3.ZERO, -1.0, finish))
	for i in TEETH:
		var turn := TAU * i / TEETH
		var tooth := Meshes.box(Vector3(radius * 0.2, thick, radius * 0.14), color.lightened(0.15),
			Vector3(radius * 0.86, 0, 0).rotated(Vector3.UP, turn), finish, 0.002)
		tooth.rotation.y = turn + 0.6
		blade.add_child(tooth)
	# Holes, so you can see it spin.
	for i in 5:
		var hole := Vector3(radius * 0.58, 0, 0).rotated(Vector3.UP, TAU * i / 5.0)
		blade.add_child(Meshes.cylinder(radius * 0.1, thick * 1.1, Color("1c1b1a"), hole))
	blade.rotation.z = PI / 2.0
	return blade
