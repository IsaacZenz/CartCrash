extends PartLook
## A round platform that turns on a ring of rollers. Wooden ones are made of boards, and metal ones
## have studs, so you can see them turn.

const BOARDS := 5
const STUDS := 12
const IRON := Color("4b4a4c")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x / 2.0
	var top := size.y / 2.0
	root.add_child(Meshes.cylinder(radius * 0.62, size.y * 0.5, IRON, Vector3(0, -size.y * 0.25, 0), -1.0, "metal"))
	root.add_child(Meshes.cylinder(radius, size.y * 0.55, color, Vector3(0, size.y * 0.2, 0), -1.0, finish))
	root.add_child(Meshes.ring(radius * 1.01, 0.035, color.darkened(0.3), Vector3(0, size.y * 0.2, 0), finish))
	if finish == "wood":
		_add_seams(root, radius, top, color.darkened(0.55))
	else:
		_add_studs(root, radius, top, color.lightened(0.2), finish)
	# Shows which way it faced when it was built.
	var mark := Meshes.cylinder(0.05, 0.012, Color("e0a526"), Vector3(0, top, -radius * 0.86), 0.0, "paint")
	root.add_child(mark)
	return root


static func _add_seams(root: Node3D, radius: float, top: float, color: Color) -> void:
	for i in range(1, BOARDS):
		var x := lerpf(-radius, radius, float(i) / BOARDS)
		var long := sqrt(radius * radius - x * x) * 1.94
		root.add_child(Meshes.box(Vector3(0.014, 0.012, long), color, Vector3(x, top - 0.004, 0), "wood", 0.002))


static func _add_studs(root: Node3D, radius: float, top: float, color: Color, finish: String) -> void:
	root.add_child(Meshes.ring(radius * 0.72, 0.03, color, Vector3(0, top - 0.008, 0), finish))
	for i in STUDS:
		var at := Vector3(0, top, radius * 0.86).rotated(Vector3.UP, TAU * (i + 0.5) / STUDS)
		root.add_child(Meshes.ball(0.022, color, at, finish))
