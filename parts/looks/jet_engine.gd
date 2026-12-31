extends PartLook
## A small jet engine: a fat ring with a fan in front, and a narrow pipe at the back.

const DARK := Color("33363a")
const BLADES := 12


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var engine := Node3D.new()
	var radius := size.x / 2.0
	var front := -size.z / 2.0
	var cowl_at := Vector3(0, front + size.z * 0.3, 0)
	engine.add_child(Meshes.cylinder(radius, size.z * 0.55, color, cowl_at, radius * 0.88, finish))
	engine.add_child(Meshes.ring(radius, 0.07, color.lightened(0.2), Vector3(0, front + 0.035, 0), finish))
	engine.add_child(Meshes.cylinder(radius * 0.87, 0.02, DARK, Vector3(0, front + 0.02, 0), -1.0, "plain"))
	for i in BLADES:
		var blade := Meshes.box(Vector3(radius * 0.8, 0.012, 0.05), color, Vector3.ZERO, finish, 0.002)
		blade.position = Vector3(radius * 0.45, front + 0.005, 0).rotated(Vector3.UP, TAU * i / BLADES)
		blade.rotation = Vector3(0.0, TAU * i / BLADES, 0.0)
		engine.add_child(blade)
	engine.add_child(Meshes.ball(radius * 0.22, DARK, Vector3(0, front + 0.02, 0), "metal"))
	var pipe := size.z * 0.43
	var at := Vector3(0, size.z / 2.0 - pipe / 2.0, 0)
	engine.add_child(Meshes.cylinder(radius * 0.8, pipe, color.darkened(0.45), at, radius * 0.5, "metal"))
	engine.add_child(Meshes.cylinder(radius * 0.42, 0.01, Color.BLACK, Vector3(0, size.z / 2.0, 0), -1.0, "plain"))
	var holder := Node3D.new()
	holder.add_child(lay_down(engine))
	return holder
