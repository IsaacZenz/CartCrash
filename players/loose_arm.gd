class_name LooseArm
extends LimpBody
## Just an arm, for one that came off while its owner stayed on the cart.

const SPIN := 14.0

var _side: String


func _init(def: PartDef, team: String, side: String) -> void:
	super(def, team, false)
	_side = side


func throw(from: Transform3D, velocity: Vector3) -> void:
	var arm := "arm_" + _side
	var hand := "hand_" + _side
	add_piece(arm, from, velocity)
	add_piece(hand, from, velocity)
	add_joint(hand, from)
	add_model([arm, hand])
	add_arm_bone(arm)
	pieces[arm].angular_velocity = random_spin(SPIN)
