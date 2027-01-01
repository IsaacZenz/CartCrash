class_name Dome
## Half a ball, for hats.


static func make(radius: float, color: Color, finish: String) -> MeshInstance3D:
	var dome := Meshes.ball(radius, color, Vector3.ZERO, finish)
	dome.mesh.is_hemisphere = true
	dome.mesh.height = radius
	return dome
