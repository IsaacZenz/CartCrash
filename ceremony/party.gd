class_name Party
extends Node3D
## Everything that flies around at the ceremony: confetti from above, confetti cannons and fireworks.

## A cannon or a rocket went off.
signal popped

const COLORS: Array[Color] = Banner.COLORS
const CANNONS: Array[Vector3] = [Vector3(-3.3, 0.3, -1.7), Vector3(3.3, 0.3, -1.7)]
## Seconds between cannon shots, and between rockets.
const CANNON_REST := 5.0
const ROCKET_REST := 1.3
const ON_GROUND := 500

var _next_shot := 1.2
var _next_rocket := 2.0


func _init() -> void:
	add_child(Confetti.rain())
	add_child(_fallen())


func _process(delta: float) -> void:
	_next_shot -= delta
	_next_rocket -= delta
	if _next_shot < 0.0:
		_next_shot = CANNON_REST
		for at in CANNONS:
			add_child(Confetti.shot(at, Vector3(-signf(at.x) * 0.25, 1.0, -0.1)))
		popped.emit()
	if _next_rocket < 0.0:
		_next_rocket = ROCKET_REST * randf_range(0.5, 1.5)
		var side := -1.0 if randf() < 0.5 else 1.0
		add_child(Firework.new(Vector3(side * randf_range(5, 16), randf_range(9, 15), randf_range(10, 22)),
			COLORS.pick_random()))
		popped.emit()


## Some of it was there before you came.
func _fallen() -> Node3D:
	var all := Node3D.new()
	var middle := Workshop.place_z()
	for color in COLORS:
		var spots := []
		for i in ON_GROUND / COLORS.size():
			var at := Vector3(randf_range(-7, 7), 0, randf_range(-9, 4))
			at.y = Hill.height(at.x, middle + at.z) - Hill.height(0, middle) + 0.03
			if absf(at.x) < 0.9 and at.z < -1.0:
				at.y = 0.095
			spots.append(Transform3D(Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.RIGHT, randf_range(-0.3, 0.3)), at))
		all.add_child(Scatter.make(Confetti.piece(Vector3(0.05, 0.004, 0.08), color), spots))
	return all
