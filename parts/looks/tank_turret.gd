extends PartLook
## The top of a tank: sloped armor, an open hatch to sit in, and a long gun in front.

const DARK := Color("2c2d2b")
const WHITE := Color("d9d8cc")
## How far the gun reaches from the middle. Goes with `muzzle` in the part's data.
const GUN := 1.95


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x / 2.0
	var base := -size.y / 2.0
	root.add_child(Meshes.cylinder(radius, 0.08, color.darkened(0.35), Vector3(0, base + 0.04, 0), -1.0, finish))
	root.add_child(Meshes.cylinder(radius * 0.98, size.y - 0.1, color, Vector3(0, 0.02, 0), radius * 0.72, finish))
	var top := size.y / 2.0 - 0.03
	# The hatch is behind the gun, and its lid stands open.
	root.add_child(Meshes.cylinder(0.3, 0.02, DARK, Vector3(0, top + 0.005, 0), -1.0))
	root.add_child(Meshes.ring(0.35, 0.07, color.darkened(0.2), Vector3(0, top + 0.01, 0), finish))
	var lid := Meshes.cylinder(0.3, 0.04, color.darkened(0.1), Vector3(0, top + 0.27, 0.42), -1.0, finish)
	lid.rotation.x = PI / 2.0 + 0.25
	root.add_child(lid)
	var line := 0.02
	var shield := Vector3(0, line, -radius * 0.86)
	root.add_child(Meshes.box(Vector3(0.42, 0.32, 0.3), color.darkened(0.12), shield, finish, 0.05))
	root.add_child(bar(Vector3(0, line, -radius), Vector3(0, line, -GUN), 0.085, color, finish, 0.065))
	root.add_child(bar(Vector3(0, line, -GUN + 0.22), Vector3(0, line, -GUN), 0.1, color.darkened(0.25), finish))
	root.add_child(bar(Vector3(0, line, -GUN + 0.05), Vector3(0, line, -GUN - 0.004), 0.05, Color.BLACK))
	var sleeve := Vector3(0, line, -radius - 0.55)
	root.add_child(bar(sleeve, sleeve + Vector3(0, 0, -0.25), 0.105, color.darkened(0.15), finish))
	for i in 10:
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + 0.5) / 10.0)
		root.add_child(Meshes.ball(0.02, color.darkened(0.35), way * radius * 0.9 + Vector3(0, -0.06, 0), finish))
	for side: float in [-1.0, 1.0]:
		var mark := Meshes.box(Vector3(0.012, 0.16, 0.16), WHITE, Vector3(side * radius * 0.86, 0.02, 0.1), "paint", 0.003)
		mark.rotation = Vector3(PI / 4.0, 0, side * 0.3)
		root.add_child(mark)
	root.add_child(bar(Vector3(0.38, top - 0.05, 0.25), Vector3(0.42, top + 0.75, 0.32), 0.01, DARK, "metal", 0.004))
	return root
