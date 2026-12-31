class_name HillTrees
extends Node3D
## Trees along both banks of the hill. They are only scenery.

const COUNT := 80


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in COUNT:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(14.0, 20.0)
		var z := rng.randf_range(-Hill.END + 3.0, Hill.END - 3.0)
		var tree := _make_tree(rng)
		tree.position = Vector3(x, Hill.height(x, z), z)
		add_child(tree)


func _make_tree(rng: RandomNumberGenerator) -> Node3D:
	var tree := Node3D.new()
	tree.scale = Vector3.ONE * rng.randf_range(0.8, 1.6)
	var green := Color("3f8a4f").lightened(rng.randf() * 0.2)
	tree.add_child(Meshes.cylinder(0.2, 1.2, Color("7d5230"), Vector3(0, 0.5, 0)))
	tree.add_child(Meshes.cylinder(1.2, 1.8, green, Vector3(0, 1.8, 0), 0.4))
	tree.add_child(Meshes.cylinder(0.9, 1.6, green.lightened(0.08), Vector3(0, 3.0, 0), 0.0))
	return tree
