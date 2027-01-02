class_name LooseArm
extends LimpBody
## Just an arm, for one that came off while its owner stayed on the cart.

const SPIN := 14.0

## Which arm: "l" or "r".
var side: String


func _init(def: PartDef, team: String, which: String, crew: Crew) -> void:
	super(def, team, false, crew)
	side = which


func throw(from: Transform3D, velocity: Vector3) -> void:
	var arm := "arm_" + side
	var hand := "hand_" + side
	add_piece(arm, from, velocity)
	add_piece(hand, from, velocity)
	add_joint(hand, from)
	add_model([arm, hand])
	add_limb_bone(arm)
	pieces[arm].angular_velocity = luck.any_way(SPIN)
