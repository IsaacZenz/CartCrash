extends Node3D
## Stone plate with holes that spikes shoot out of.

const STONE := Color("6f6b58")
const IRON := Color("8f8a80")
const TALL := 0.75

var _spikes := Node3D.new()


func _init() -> void:
	add_child(Meshes.box(Vector3(Trap.HALF * 2.0, 0.12, 0.95), STONE, Vector3(0, 0.02, 0), "bark"))
	var spikes := Node3D.new()
	for i in 14:
		for z: float in [-0.22, 0.22]:
			var x := (i - 6.5) * Trap.HALF / 7.0 + z * 0.5
			spikes.add_child(Meshes.cylinder(0.07, TALL, IRON, Vector3(x, TALL / 2.0, z), 0.0, "metal"))
	var baked := MeshInstance3D.new()
	baked.mesh = Bake.mesh(spikes)
	_spikes.add_child(baked)
	_spikes.position.y = -TALL
	add_child(_spikes)


func show_danger(is_on: bool, delta: float) -> void:
	_spikes.position.y = move_toward(_spikes.position.y, 0.0 if is_on else -TALL, delta * (9.0 if is_on else 2.5))
