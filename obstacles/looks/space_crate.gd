extends Node3D
## A cargo crate that somebody forgot to strap down.

const SHELL := Color("8a929d")
const DARK := Color("2f3640")
const GLOW := Color("ffb02e")


func _init() -> void:
	add_child(Meshes.box(Vector3(1.0, 0.85, 1.0), SHELL, Vector3(0, 0.45, 0), "metal", 0.09))
	for x: float in [-0.46, 0.46]:
		for z: float in [-0.46, 0.46]:
			add_child(Meshes.box(Vector3(0.16, 0.92, 0.16), DARK, Vector3(x, 0.46, z), "metal", 0.03))
	for turn in 4:
		var side := Node3D.new()
		side.rotation.y = turn * PI / 2.0
		var strip := Meshes.box(Vector3(0.5, 0.07, 0.03), GLOW, Vector3(0, 0.6, -0.5))
		strip.material_override.emission_enabled = true
		strip.material_override.emission = GLOW
		side.add_child(strip)
		side.add_child(Meshes.box(Vector3(0.55, 0.22, 0.03), DARK, Vector3(0, 0.33, -0.5), "metal"))
		add_child(side)
