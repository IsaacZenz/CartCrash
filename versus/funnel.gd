class_name Funnel
## Where the rails stand that bring two carts together in the valley. They narrow towards the middle,
## until two carts between them can't pass without touching. Plain sums, for Rails and Marshal.

## How far from the middle of the valley the rails begin and end, in metres.
const FROM := 50.0
const TO := 6.0
## How far beside the middle of the road a cart's own middle may be there, in metres. Carts are about
## 2 metres wide.
const WIDE := 6.5
const NARROW := 0.7


## How far to the side the middle of a cart may be here. Past the end of the rails it stays narrow,
## because one of the carts may get there first.
static func room(z: float) -> float:
	return lerpf(NARROW, WIDE, clampf((absf(z) - TO) / (FROM - TO), 0.0, 1.0))
