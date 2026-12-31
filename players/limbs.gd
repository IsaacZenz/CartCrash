class_name Limbs
## What someone can still do with the arms and legs they have left. A limb is named after its
## upper piece in BodyPlan, such as "arm_l" or "leg_r".

const ALL: Array[String] = ["arm_l", "arm_r", "leg_l", "leg_r"]
## The lower piece that goes along with each limb.
const ENDS := {"arm_l": "hand_l", "arm_r": "hand_r", "leg_l": "foot_l", "leg_r": "foot_r"}
## Metres per second, by how many legs are left: crawling, hopping, running.
const SPEEDS := [1.5, 3.2, 4.8]
## Small things someone can carry, by how many arms are left. Teeth hold one.
const ROOM := [1, 2, 3]


static func arms(missing: Array[String]) -> int:
	return 2 - int("arm_l" in missing) - int("arm_r" in missing)


static func legs(missing: Array[String]) -> int:
	return 2 - int("leg_l" in missing) - int("leg_r" in missing)


static func speed(missing: Array[String]) -> float:
	return SPEEDS[legs(missing)]


static func room(missing: Array[String]) -> int:
	return ROOM[arms(missing)]


## Without any arms or legs there is nothing left to do but lie there.
static func can_get_up(missing: Array[String]) -> bool:
	return arms(missing) + legs(missing) > 0


## Every piece that is gone, upper and lower.
static func pieces(missing: Array[String]) -> Array:
	return missing + missing.map(func(limb: String) -> String: return ENDS[limb])
