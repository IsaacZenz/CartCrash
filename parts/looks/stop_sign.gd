extends PartLook
## A stop sign, borrowed from a corner somewhere.

const CREAM := Color("ddd8cc")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(_plate(size.x * 0.54, 0.02, CREAM, finish))
	root.add_child(_plate(size.x * 0.5, 0.026, color, finish))
	for side in [-1.0, 1.0]:
		var word := Label3D.new()
		word.text = "STOP"
		word.font_size = 160
		word.pixel_size = 0.0017
		word.modulate = CREAM
		word.shaded = true
		word.position.z = side * 0.016
		word.rotation.y = 0.0 if side > 0.0 else PI
		root.add_child(word)
	return root


static func _plate(radius: float, thick: float, color: Color, finish: String) -> Node3D:
	var plate := Meshes.cylinder(radius, thick, color, Vector3.ZERO, -1.0, finish)
	plate.mesh.radial_segments = 8
	# Flat edges go at the top and bottom, not the corners.
	plate.basis = Basis(Vector3.BACK, PI / 8.0) * Basis(Vector3.RIGHT, PI / 2.0)
	return plate
