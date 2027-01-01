class_name BalanceMarker
extends Node3D
## A ball at the cart's balance point, with a line down to the ground. Seen through the cart.
## Green is balanced and red is not.

const GOOD := Color("4fd46b")
const BAD := Color("ff4a36")
## Mirrors leave this layer out, or the marker would show through whoever looks in them.
const LAYER := 19

var _paint := StandardMaterial3D.new()
var _line := Meshes.cylinder(0.008, 1.0, Color.WHITE)
var _foot := Meshes.cylinder(0.07, 0.01, Color.WHITE)


func _init() -> void:
	_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_paint.no_depth_test = true
	_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_paint.render_priority = 10
	for mesh: MeshInstance3D in [Meshes.ball(0.055, Color.WHITE), _line, _foot]:
		mesh.material_override = _paint
		mesh.layers = 1 << (LAYER - 1)
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mesh)


func show_check(check: CartCheck) -> void:
	position = Vector3(check.balance.x, Workshop.DECK_HEIGHT + check.balance.y, check.balance.z)
	var height := position.y
	_line.scale.y = height
	_line.position.y = -height / 2.0
	_foot.position.y = -height + 0.03
	_paint.albedo_color = BAD if check.is_unbalanced else GOOD
	_paint.albedo_color.a = 0.85
