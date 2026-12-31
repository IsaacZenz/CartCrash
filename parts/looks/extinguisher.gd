extends PartLook
## A fire extinguisher lying down, with its nozzle to the back.

const BLACK := Color("222325")
const LABEL := Color("e9e4d4")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var tank := Node3D.new()
	var radius := size.x / 2.0
	var long := size.z * 0.62
	var middle := -size.z / 2.0 + long / 2.0 + 0.02
	tank.add_child(Meshes.cylinder(radius, long, color, Vector3(0, middle, 0), -1.0, finish))
	tank.add_child(Meshes.cylinder(radius * 1.01, long * 0.35, LABEL, Vector3(0, middle, 0), -1.0, finish))
	var top := middle + long / 2.0
	tank.add_child(Meshes.cylinder(radius, 0.07, color, Vector3(0, top + 0.035, 0), radius * 0.4, finish))
	tank.add_child(Meshes.cylinder(0.035, 0.08, BLACK, Vector3(0, top + 0.1, 0), -1.0, "metal"))
	var horn := size.z / 2.0 - top - 0.13
	tank.add_child(Meshes.cylinder(0.03, horn, BLACK, Vector3(0, size.z / 2.0 - horn / 2.0, 0), 0.08, "plain"))
	tank.add_child(Meshes.box(Vector3(0.03, 0.03, 0.16), BLACK, Vector3(0, top + 0.12, -0.08), "metal"))
	var holder := Node3D.new()
	holder.add_child(lay_down(tank))
	return holder
