class_name PersonLook
## A whole person sitting on a cart, before they get thrown off it.


static func seated(body_scale: float, shirt: Color, is_little: bool) -> Node3D:
	var root := Node3D.new()
	var plan := BodyPlan.make(body_scale)
	for piece: String in plan:
		var node := BodyLook.piece(piece, plan[piece].size, shirt, is_little)
		node.name = piece
		node.position = plan[piece].at
		root.add_child(node)
	return root


## Hides an arm and leaves a clean bone end in its place.
static func remove_arm(person: Node3D, side: String) -> void:
	var arm: Node3D = person.get_node("arm_" + side)
	var hand: Node3D = person.get_node("hand_" + side)
	arm.visible = false
	hand.visible = false
	var bone := BodyLook.bone(0.09)
	bone.position = arm.position + Vector3(0, 0.12, 0)
	bone.rotation.z = PI / 2.0 if side == "l" else -PI / 2.0
	person.add_child(bone)
