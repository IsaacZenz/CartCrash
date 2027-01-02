class_name GhostPart
extends Node3D
## Shows the part in your hands, tinted by whether it can go where you point.

enum Tint { NONE, GOOD, BAD }

const COLORS := {
	Tint.NONE: Color.TRANSPARENT, Tint.GOOD: Color(0.35, 0.85, 1.0, 0.3), Tint.BAD: Color(1.0, 0.15, 0.1, 0.5),
}
const ARROW := Color("ffcf3a")

var shown_tint := Tint.NONE


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func clear() -> void:
	for child in get_children():
		child.free()


func show_parts(parts: Array[PlannedPart], crew: Crew) -> void:
	clear()
	shown_tint = Tint.NONE
	for part in parts:
		var model := CartPart.new(part, Teams.mine, Teams.BLUE_TRIM, crew)
		model.shape.free()
		add_child(model.visual)
	if parts[0].def().role == PartDef.Role.WHEEL or parts[0].def().push > 0.0:
		add_child(_make_arrow(parts[0].def().size.y / 2.0))


func tint(kind: Tint) -> void:
	if kind != shown_tint:
		shown_tint = kind
		for child: Node3D in get_children():
			if child is not Arrow:
				PartPaint.cover(child, COLORS[kind])


func _make_arrow(radius: float) -> Arrow:
	var arrow := Arrow.new()
	arrow.add_child(PartLook.lay_down(Meshes.cylinder(0.025, 0.5, ARROW)))
	var tip := Meshes.cylinder(0.08, 0.2, ARROW, Vector3(0, 0, -0.33), 0.0)
	tip.rotation.x = -PI / 2.0
	arrow.add_child(tip)
	arrow.position = Vector3(0, radius + 0.15, 0)
	return arrow


## Points the way a held wheel will roll or a held booster will push.
class Arrow extends Node3D:
	func _init() -> void:
		name = "Arrow"
