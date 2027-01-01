extends Node3D
## Two posts with a laser between them. A lamp on top shows red while it is on.

const STEEL := Color("5b6573")
const RED := Color("ff2a2a")
const GREEN := Color("2aff7a")
const TALL := 1.5
const BEAMS := [0.95, 1.2]

var _beams := Node3D.new()
var _lamps: Array[MeshInstance3D] = []


func _init() -> void:
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * Trap.HALF, 0, 0)
		add_child(Meshes.box(Vector3(0.34, TALL, 0.4), STEEL, at + Vector3.UP * TALL / 2.0, "metal", 0.06))
		var lamp := Meshes.ball(0.12, GREEN, at + Vector3.UP * (TALL + 0.06))
		lamp.material_override.emission_enabled = true
		add_child(lamp)
		_lamps.append(lamp)
	for y: float in BEAMS:
		var beam := Meshes.cylinder(0.035, Trap.HALF * 2.0, RED, Vector3(0, y, 0))
		beam.rotation.z = PI / 2.0
		beam.material_override.emission_enabled = true
		beam.material_override.emission = RED
		beam.material_override.emission_energy_multiplier = 3.0
		_beams.add_child(beam)
	add_child(_beams)


func show_danger(is_on: bool, _delta: float) -> void:
	_beams.visible = is_on
	for lamp in _lamps:
		lamp.material_override.emission = RED if is_on else GREEN
