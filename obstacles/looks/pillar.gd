extends Node3D
## A stone pillar with a grumpy face, still standing in the middle of the road.

const STONE := Color("918d76")
const MOSS := Color("5b7a3c")


func _init() -> void:
	for i in 4:
		var wide := 0.72 if i % 2 else 0.8
		var shade := STONE.darkened(0.05 * (i % 3))
		add_child(Meshes.box(Vector3(wide, 0.5, wide), shade, Vector3(0, 0.25 + i * 0.5, 0), "bark", 0.05))
	add_child(Meshes.box(Vector3(0.92, 0.14, 0.92), MOSS, Vector3(0, 2.02, 0), "bark", 0.06))
	for turn: float in [0.0, PI]:
		var face := Node3D.new()
		face.rotation.y = turn
		for x: float in [-0.17, 0.17]:
			face.add_child(Meshes.box(Vector3(0.17, 0.11, 0.05), STONE.darkened(0.65), Vector3(x, 1.45, -0.4)))
			var brow := Meshes.box(Vector3(0.26, 0.07, 0.09), STONE.darkened(0.2), Vector3(x, 1.58, -0.41), "bark")
			brow.rotation.z = signf(x) * 0.3
			face.add_child(brow)
		face.add_child(Meshes.box(Vector3(0.12, 0.25, 0.12), STONE, Vector3(0, 1.3, -0.42), "bark"))
		face.add_child(Meshes.box(Vector3(0.42, 0.09, 0.05), STONE.darkened(0.65), Vector3(0, 1.08, -0.4)))
		add_child(face)
