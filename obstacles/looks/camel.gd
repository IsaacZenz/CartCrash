extends FourLegs
## A camel in no hurry at all.

const COLORS := {
	main_color = Vector3(0.52, 0.37, 0.22), patch_color = Vector3(0.25, 0.155, 0.08),
	skin_color = Vector3(0.24, 0.15, 0.10), patches_from = 0.95, blur = 0.3, dark_above = 1.75,
}


func _init() -> void:
	build("camel", 1.28, Vector2(0.14, -0.46), Vector2(0.16, 0.60), COLORS)
