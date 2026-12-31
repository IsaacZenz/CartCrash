class_name Limbs
## What someone can still do with the arms and legs they have left. A limb is named after its
## upper piece in BodyPlan, such as "arm_l" or "leg_r".

const ALL: Array[String] = ["arm_l", "arm_r", "leg_l", "leg_r"]
## The lower piece that goes along with each limb.
const ENDS := {"arm_l": "hand_l", "arm_r": "hand_r", "leg_l": "foot_l", "leg_r": "foot_r"}
## Metres per second with one leg, which is hopping, and with two.
const HOP := 3.2
const RUN := 4.8
## Without legs, by how many arms are left: rolling, dragging along on one arm, crawling.
const CRAWL := [0.8, 1.1, 1.5]


static func arms(missing: Array[String]) -> int:
	return 2 - int("arm_l" in missing) - int("arm_r" in missing)


static func legs(missing: Array[String]) -> int:
	return 2 - int("leg_l" in missing) - int("leg_r" in missing)


static func speed(missing: Array[String]) -> float:
	return [CRAWL[arms(missing)], HOP, RUN][legs(missing)]


## What someone can hold things with, best one first. Each holds one thing. The names are
## pieces of BodyPlan, and "head" means the teeth.
static func grips(missing: Array[String]) -> Array[String]:
	var hands: Array[String] = []
	for side in ["r", "l"]:
		if "arm_" + side not in missing:
			hands.append("hand_" + side)
	if hands.is_empty():
		hands.append("head")
	return hands


## With nothing left, all you can do is roll over and over on your side.
static func has_none(missing: Array[String]) -> bool:
	return arms(missing) + legs(missing) == 0


## Every piece that is gone, upper and lower.
static func pieces(missing: Array[String]) -> Array:
	return missing + missing.map(func(limb: String) -> String: return ENDS[limb])
