extends Node3D
## A street light. Its arm points to +X.

const IRON := Color("2d3338")
const GLASS := Color("f5e9c4")


func _init(_paint := IRON, is_smashed := false) -> void:
	add_child(Meshes.cylinder(0.14, 0.7, IRON, Vector3(0, 0.35, 0), 0.09, "metal"))
	add_child(Meshes.cylinder(0.07, 5.2, IRON, Vector3(0, 2.8, 0), 0.05, "metal"))
	add_child(Meshes.box(Vector3(1.3, 0.08, 0.08), IRON, Vector3(0.6, 5.35, 0), "metal"))
	if not is_smashed:
		add_child(Meshes.ball(0.24, GLASS, Vector3(1.25, 5.2, 0), "ceramic"))
