extends PartLook
## Seven rockets taped together, with their noses to the front.

const PAPERS: Array[Color] = [Color("c8322b"), Color("2f6fb5"), Color("e0a92e")]
const TAPE := Color("a9abad")
const STICK := Color("c9a26b")


static func build(size: Vector3, _color: Color, finish: String) -> Node3D:
	var bundle := Node3D.new()
	var thick := size.x / 6.0
	var long := size.z * 0.6
	for i in 7:
		var at := Vector3.ZERO if i == 6 else Vector3(thick * 2.0, 0, 0).rotated(Vector3.UP, TAU * i / 6.0)
		var paper := PAPERS[i % PAPERS.size()]
		at.y = -size.z * 0.05
		bundle.add_child(Meshes.cylinder(thick * 0.95, long, paper, at, -1.0, finish))
		var nose := Meshes.cylinder(thick * 1.1, size.z * 0.15, paper.darkened(0.3), at, 0.0, finish)
		nose.position.y -= long / 2.0 + size.z * 0.075
		nose.rotation.x = PI
		bundle.add_child(nose)
		var stick := Vector3(at.x, size.z * 0.35, at.z)
		bundle.add_child(Meshes.cylinder(0.006, size.z * 0.3, STICK, stick, -1.0, "wood"))
	for y in [-0.2, 0.12]:
		bundle.add_child(Meshes.cylinder(size.x / 2.0, 0.04, TAPE, Vector3(0, y * size.z, 0), -1.0, "plain"))
	var holder := Node3D.new()
	holder.add_child(lay_down(bundle))
	return holder
