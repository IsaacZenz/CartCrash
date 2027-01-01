extends Lump
## A snowball that got out of hand, with a hat still in it.


func _init() -> void:
	show_lump(0.75, 0.12, 9, Color("f3f7fb"), "plain")
	add_child(Meshes.cylinder(0.17, 0.25, Color("2a2a2e"), Vector3(0.2, 0.78, 0), 0.15, "fabric"))
	add_child(Meshes.box(Vector3(0.08, 0.9, 0.08), Color("6b4a2c"), Vector3(-0.72, 0, 0.1), "bark"))
