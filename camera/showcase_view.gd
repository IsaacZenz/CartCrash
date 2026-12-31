class_name ShowcaseView
extends CameraView
## Before a run, circles your cart, then the rival's, so you can see what you're up against.

signal showing(cart: Cart, is_mine: bool)

## Seconds spent on each cart.
const LOOK_TIME := 3.5
const BACK := 5.4
## A cart that reaches further than this (metres) is looked at from further away.
const USUAL_REACH := 2.4

var _swing := 0.0


func move(camera: Camera3D, run: CrashRun, delta: float, _snap: bool) -> void:
	_swing += delta * 0.5
	var is_mine := fmod(run.clock, LOOK_TIME * 2.0) < LOOK_TIME
	var cart := run.player if is_mine else run.rival
	var center := cart.global_position + Vector3.UP * 0.6
	# Swings around the front corner, where the damage and the weapons are.
	var angle := cart.global_rotation.y + PI + 0.7 * sin(_swing) + 0.35
	var reach: float = cart.parts.map(func(p: CartPart) -> float: return p.at.length()).max()
	var back := BACK + maxf(reach - USUAL_REACH, 0.0)
	camera.position = center + Vector3(sin(angle) * back, back * 0.35, cos(angle) * back)
	keep_above_ground(camera, 0.8)
	camera.look_at(center)
	showing.emit(cart, is_mine)
