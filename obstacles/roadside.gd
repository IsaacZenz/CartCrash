class_name Roadside
## Parks cars and puts up light posts along a street. The same ones every run, on every computer.

const PAINTS: Array[Color] = [Color("9a2f2a"), Color("2e4f78"), Color("d4d2cb"), Color("33363a"), Color("c49a2d"),
	Color("4c6b4a")]
## Metres from the middle of the road, and from one to the next.
const LAMP_ASIDE := 9.4
const LAMP_GAP := 22.0
const CAR_ASIDE := 12.2
const CAR_GAP := 11.0
## The share of parking spots that are taken.
const TAKEN := 0.6
## The middle stays free, because people run around there. So does the top, where carts are built.
const MIDDLE := 34.0
const TOP := 14.0


static func make(ground: Ground) -> Array[Smasher]:
	var level := ground.level
	var made: Array[Smasher] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	for side: float in [-1.0, 1.0]:
		for i in int(level.length * 2.0 / LAMP_GAP):
			var post := Smasher.new(Course.find("lamp_post"), Color.BLACK, ground)
			post.park(side * LAMP_ASIDE, -level.length + (i + 0.5) * LAMP_GAP, PI if side > 0.0 else 0.0, false)
			made.append(post)
		for i in int(level.length * 2.0 / CAR_GAP):
			var z := -level.length + (i + 0.5) * CAR_GAP + rng.randf_range(-1.5, 1.5)
			if absf(z) > MIDDLE and absf(z) < level.length - TOP and rng.randf() < TAKEN:
				var car := Smasher.new(Course.find("parked_car"), PAINTS[rng.randi() % PAINTS.size()], ground)
				car.park(side * CAR_ASIDE, z, rng.randf_range(-0.05, 0.05), true)
				made.append(car)
	return made
