extends PartLook
## A big fan in a cage, blowing to the back. The part named Fan turns while it runs.

const CAGE := Color("70767b")
const BLADES := 4
const BARS := 10


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x / 2.0
	for z: float in [-0.35, 0.35]:
		root.add_child(lay_down(Meshes.ring(radius, 0.035, CAGE, Vector3(0, 0, z * size.z), "metal")))
	for i in BARS:
		var way := Vector3.RIGHT.rotated(Vector3.BACK, TAU * i / BARS)
		var edge := way * (radius - 0.02)
		root.add_child(bar(edge + Vector3(0, 0, -0.35 * size.z), edge + Vector3(0, 0, 0.35 * size.z), 0.012, CAGE, "metal"))
		root.add_child(bar(Vector3(0, 0, 0.42 * size.z), edge + Vector3(0, 0, 0.35 * size.z), 0.007, CAGE, "metal"))
	root.add_child(Meshes.box(Vector3(0.2, 0.2, size.z * 0.45), CAGE.darkened(0.3),
		Vector3(0, 0, -size.z * 0.27), "metal", 0.04))
	var fan := Node3D.new()
	fan.name = "Fan"
	fan.position.z = size.z * 0.08
	fan.add_child(lay_down(Meshes.cylinder(0.08, 0.14, color.darkened(0.3), Vector3.ZERO, 0.05, finish)))
	for i in BLADES:
		var arm := Node3D.new()
		arm.rotation.z = TAU * i / BLADES
		var blade := Meshes.box(Vector3(0.15, radius * 0.86, 0.02), color, Vector3(0, radius * 0.46, 0), finish, 0.008)
		blade.rotation.y = 0.5
		arm.add_child(blade)
		fan.add_child(arm)
	root.add_child(fan)
	return root
