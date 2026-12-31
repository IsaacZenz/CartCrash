class_name PartPaint
## Colors parts of the cart while building: the one you point at, and overloaded ones.

const POINTED := Color(1.0, 0.85, 0.35, 0.28)
const OVERLOADED := Color(1.0, 0.1, 0.05, 0.45)

var _pointed: Array[int] = []
var _overloaded: Array[int] = []


## The cart was rebuilt, so nothing is colored any more.
func forget() -> void:
	_pointed = []
	_overloaded = []


func highlight(cart: Cart, indexes: Array[int]) -> void:
	if indexes != _pointed:
		var before := _pointed
		_pointed = indexes
		_repaint(cart, before + indexes)


func mark_overloaded(cart: Cart, indexes: Array[int]) -> void:
	# The held part is judged too, but it isn't on this cart yet.
	var on_cart := indexes.filter(func(i: int) -> bool: return i < cart.parts.size())
	if on_cart != _overloaded:
		var before := _overloaded
		_overloaded = on_cart
		_repaint(cart, before + on_cart)


func hide(cart: Cart, indexes: Array[int]) -> void:
	for i in indexes:
		cart.parts[i].detach()


func show_all(cart: Cart) -> void:
	if not cart:
		return
	for part in cart.parts:
		part.attached = true
		part.shape.disabled = false
		part.visual.visible = true


func _repaint(cart: Cart, indexes: Array[int]) -> void:
	for i in indexes:
		if i in _pointed:
			cover(cart.parts[i].visual, POINTED)
		elif i in _overloaded:
			cover(cart.parts[i].visual, OVERLOADED)
		else:
			cover(cart.parts[i].visual, Color.TRANSPARENT)


## Lays a see-through color over a model.
static func cover(model: Node3D, color: Color) -> void:
	var paint: StandardMaterial3D = null
	if color.a > 0.0:
		paint = StandardMaterial3D.new()
		paint.albedo_color = color
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	if model is MeshInstance3D:
		meshes.append(model)
	for mesh: MeshInstance3D in meshes:
		mesh.material_overlay = paint
