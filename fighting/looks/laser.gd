extends Object
## A fat, slow, glowing bolt.

const GLOW := Color("ff4fd8")


static func build() -> Node3D:
	var root := Node3D.new()
	var bolt := Meshes.cylinder(0.045, 0.55, GLOW)
	bolt.rotation.x = PI / 2.0
	var paint: StandardMaterial3D = bolt.material_override
	paint.emission_enabled = true
	paint.emission = GLOW
	paint.emission_energy_multiplier = 1.0
	root.add_child(bolt)
	return root
