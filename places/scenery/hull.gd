extends Node3D
## The inside of a spaceship: ribs, pipes and big windows full of stars.

const STEEL := Color("7c8797")
const DARK := Color("3a414d")
const PIPE := Color("a56a3a")
const LIGHT := Color("7fdcff")
const GAP := 9.0
const WALL := 15.4
const TALL := 11.0


func _init(ground: Ground) -> void:
	var ribs := []
	var panels := []
	var z := -ground.end() + GAP
	while z < ground.end() - GAP:
		for side: float in [-1.0, 1.0]:
			var turn := Basis(Vector3.UP, 0.0 if side < 0.0 else PI)
			ribs.append(Transform3D(turn, Vector3(side * WALL, ground.height(side * 14.0, z) - 1.0, z)))
			var low := ground.on_ground(side * 14.0, z + GAP / 2.0) - Vector3.UP
			# Panels lean with the floor, so they meet the ribs.
			var lean := Basis(Vector3.RIGHT, ground.slope(side * 14.0, low.z)) * turn
			panels.append(Transform3D(lean, Vector3(side * WALL, low.y, low.z)))
		z += GAP
	add_child(Scatter.make(Bake.mesh(_make_rib()), ribs))
	add_child(Scatter.make(Bake.mesh(_make_panel()), panels))


## Half an arch that reaches over the road.
func _make_rib() -> Node3D:
	var rib := Node3D.new()
	rib.add_child(Meshes.box(Vector3(1.0, TALL, 0.9), STEEL, Vector3(0, TALL / 2.0, 0), "plain", 0.1))
	var from := Vector3(0, TALL - 0.3, 0)
	for to: Vector3 in [Vector3(3.4, TALL + 3.4, 0), Vector3(9.0, TALL + 5.4, 0), Vector3(WALL + 0.2, TALL + 5.9, 0)]:
		var beam := Meshes.box(Vector3(from.distance_to(to) + 0.5, 0.9, 0.9), STEEL, (from + to) / 2.0, "plain", 0.1)
		beam.rotation.z = (to - from).angle_to(Vector3.RIGHT)
		rib.add_child(beam)
		from = to
	rib.add_child(_glowing(Vector3(0.12, TALL * 0.6, 0.2), Vector3(0.52, TALL * 0.5, 0)))
	return rib


func _make_panel() -> Node3D:
	var panel := Node3D.new()
	var long := GAP * 1.12
	panel.add_child(Meshes.box(Vector3(0.4, 3.8, long), DARK, Vector3(0, 1.9, 0), "plain", 0.04))
	panel.add_child(Meshes.box(Vector3(0.6, 0.4, long), STEEL, Vector3(0, 3.8, 0), "plain", 0.04))
	panel.add_child(Meshes.box(Vector3(0.5, 1.6, long), DARK, Vector3(0, TALL - 0.6, 0), "plain", 0.04))
	for i in 3:
		var pipe := Meshes.cylinder(0.13, long, PIPE if i == 1 else STEEL, Vector3(0.4, 1.5 + i * 0.42, 0), -1.0, "plain")
		pipe.rotation.x = PI / 2.0
		panel.add_child(pipe)
	panel.add_child(Meshes.box(Vector3(0.3, 0.9, 1.5), STEEL, Vector3(0.3, 3.0, 2.2), "plain", 0.05))
	panel.add_child(_glowing(Vector3(0.1, 0.3, 0.9), Vector3(0.46, 3.05, 2.2)))
	return panel


func _glowing(size: Vector3, at: Vector3) -> MeshInstance3D:
	var strip := Meshes.box(size, LIGHT, at)
	strip.material_override.emission_enabled = true
	strip.material_override.emission = LIGHT
	strip.material_override.emission_energy_multiplier = 1.8
	return strip
