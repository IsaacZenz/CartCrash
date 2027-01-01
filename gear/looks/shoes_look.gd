extends GearLook
## Loud running shoes with wings on the heels.

const BODY := Color("ff5a36")
const SOLE := Color("f7f7f2")
const STRIPE := Color("ffe14d")
## Big enough to go over anyone's own shoes.
const OVER := Vector3(1.22, 1.35, 1.12)


static func show() -> Node3D:
	var root := Node3D.new()
	for side: float in [-1.0, 1.0]:
		var shoe := _shoe()
		shoe.position = Vector3(side * 0.08, 0, side * 0.05)
		shoe.rotation.y = side * 0.12
		root.add_child(shoe)
	return root


static func wear(model: PersonModel) -> void:
	for foot: String in ["foot_l", "foot_r"]:
		var shoe := _shoe()
		shoe.position = Vector3(0, _sole(model, foot) - 0.006, 0.015)
		shoe.scale = OVER
		put(model, foot, shoe)


## How far below the knee this person's own soles are. Their legs aren't all the same length.
static func _sole(model: PersonModel, foot: String) -> float:
	var skin: MeshInstance3D = model.find_child("person", true, false)
	for i in skin.skin.get_bind_count():
		if skin.skin.get_bind_name(i) == foot:
			var knee := skin.skin.get_bind_pose(i).affine_inverse().origin
			var ground := Vector3(knee.x, skin.mesh.get_aabb().position.y, knee.z)
			return (skin.skin.get_bind_pose(i) * ground).y
	return 0.0


## The sole is at height 0 and the toes point to -Z.
static func _shoe() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(Vector3(0.108, 0.034, 0.3), SOLE, Vector3(0, 0.017, -0.075), "rubber", 0.015))
	root.add_child(blob(Vector3(0.105, 0.12, 0.2), BODY, Vector3(0, 0.05, -0.13), "fabric"))
	root.add_child(Meshes.box(Vector3(0.1, 0.105, 0.14), BODY, Vector3(0, 0.08, 0.0), "fabric", 0.03))
	for side: float in [-1.0, 1.0]:
		var stripe := Meshes.box(Vector3(0.006, 0.02, 0.1), STRIPE, Vector3(side * 0.051, 0.085, -0.02), "plain", 0.002)
		stripe.rotation.x = 0.5
		root.add_child(stripe)
		for i in 3:
			var from := Vector3(side * 0.05, 0.11 - i * 0.02, 0.05)
			root.add_child(bar(from, from + Vector3(side * 0.02, 0.035 - i * 0.018, 0.055), 0.011, SOLE, "plain", 0.004))
	for z: float in [-0.12, -0.085, -0.05]:
		root.add_child(Meshes.box(Vector3(0.055, 0.01, 0.012), SOLE, Vector3(0, 0.112 + (z + 0.05) * 0.2, z), "plain", 0.004))
	return root
