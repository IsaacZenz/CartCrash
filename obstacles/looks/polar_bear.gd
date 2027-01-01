extends FourLegs
## A polar bear who was here first.

const COLORS := {
	main_color = Vector3(0.80, 0.76, 0.66), patch_color = Vector3(0.70, 0.60, 0.42),
	patches_from = 0.62, blur = 0.3, dirty_below = 0.5,
}


func _init() -> void:
	build("polar_bear", 0.70, Vector2(0.24, -0.44), Vector2(0.25, 0.60), COLORS)
