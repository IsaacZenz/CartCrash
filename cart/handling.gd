class_name Handling
## How a cart answers its driver, worked out from its steering wheel and the wheels in front.
## The workshop shows it, and CartSteering uses it on the road.

## The steering wheel decides this share of the steadiness, and the road wheels the rest.
const FROM_STEERING := 0.6

## How much say the driver has. 1 is a lot.
var control := 0.0
## 0 is loose, late and pulling to the side. 1 goes where you point it.
var steadiness := 0.0


## `steering` is null when there is no steering wheel. `wheels` has [PartDef, share of the
## steering] for each wheel on the road. See CartWheels.share_of_steering().
static func of(steering: PartDef, wheels: Array) -> Handling:
	var handling := Handling.new()
	var total := 0.0
	var turning := 0.0
	var steady := 0.0
	for wheel: Array in wheels:
		total += wheel[1]
		turning += wheel[0].turning * wheel[1]
		steady += wheel[0].steadiness * wheel[1]
	if total > 0.0:
		handling.steadiness = (1.0 - FROM_STEERING) * steady / total
		if steering:
			handling.control = steering.steering * turning / total
	if steering:
		handling.steadiness += FROM_STEERING * steering.steadiness
	return handling
