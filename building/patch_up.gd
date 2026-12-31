class_name PatchUp
## Turns what is left of a cart into its next plan. Broken parts stay gone, except that
## anything it needs to roll comes back as a basic part.

## How much wear is repaired on the parts that survived (1 is good as new).
const REPAIR := 0.3
const MOST_CROOKED := 0.06

var plan: Array[PlannedPart] = []
## Names of the parts that were added.
var added: Array[String] = []


static func of(cart: Cart, add_scrap: bool, rng: RandomNumberGenerator) -> PatchUp:
	var patch := PatchUp.new()
	patch._keep_survivors(cart, rng)
	if add_scrap:
		var scrap := ScrapBolter.add_to(patch.plan, rng)
		if scrap:
			patch.added.append(scrap.replace("_", " "))
	return patch


func _keep_survivors(cart: Cart, rng: RandomNumberGenerator) -> void:
	var new_index := {}
	for i in cart.parts.size():
		var old := cart.parts[i]
		var is_base := i < StarterCarts.BASE.size()
		if not old.attached and not is_base:
			continue
		var part := _survivor(old)
		if not is_base:
			part.parent = new_index[old.parent]
		if not old.attached:
			_replace(part, old, rng)
		new_index[i] = plan.size()
		plan.append(part)


func _survivor(old: CartPart) -> PlannedPart:
	var part := PlannedPart.new()
	part.type = old.type
	part.at = old.at
	part.parent = old.parent
	part.hold = old.hold
	if old.is_rider():
		# A loosened rider stays as loose as they were.
		part.health = old.health
	else:
		part.health = minf(old.health + REPAIR, 1.0)
		part.tilt = old.tilt
	return part


func _replace(part: PlannedPart, old: CartPart, rng: RandomNumberGenerator) -> void:
	part.health = 1.0
	# Riders just climb back on.
	if old.is_rider():
		return
	part.type = old.def.basic_version
	part.tilt = ScrapBolter.crooked(rng, MOST_CROOKED)
	added.append(part.type.replace("_", " "))
