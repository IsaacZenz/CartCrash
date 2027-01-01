class_name CeremonyView
extends RefCounted
## Where the camera is: it swings around from the valley to the front of the podium, looks at each
## winner from close by, and then slowly from side to side at everyone. Then it starts again with the winners.

## Seconds for each of those.
const ARRIVE := 6.0
const EACH := 3.6
const ALL := 11.0
const WATCH := Vector3(0, 1.75, 0)
## How far the head is above someone's block, in metres, and how close the camera comes.
const HEAD := 1.5
const LITTLE_HEAD := 1.15
const CLOSE := 1.9

## Where to look at each winner. Yours comes first.
var _faces: Array[Vector3] = []
## Wider for more people.
var _back: float


func _init(winners: Array[Winner], my_seat: String) -> void:
	_back = 7.6 + winners.size() * 0.35
	for winner in winners:
		var face := winner.spot + Vector3.UP * (LITTLE_HEAD if winner.seat == "little_guy" else HEAD)
		if winner.seat == my_seat:
			_faces.push_front(face)
		else:
			_faces.append(face)


func move(camera: Camera3D, clock: float) -> void:
	if clock < ARRIVE:
		_arrive(camera, smoothstep(0.0, 1.0, clock / ARRIVE))
		return
	var turn := fmod(clock - ARRIVE, EACH * _faces.size() + ALL)
	var number := int(turn / EACH)
	if number < _faces.size():
		_look_at_one(camera, _faces[number], fmod(turn, EACH) / EACH, 1.0 if number % 2 else -1.0)
	else:
		_go_around(camera, 0.45 * sin((turn - EACH * _faces.size()) / ALL * TAU), _back, 2.5)


## From behind and above, where you see the valley, to the front.
func _arrive(camera: Camera3D, share: float) -> void:
	_go_around(camera, lerpf(-2.5, 0.0, share), lerpf(15.0, _back, share), lerpf(8.0, 2.5, share))


func _go_around(camera: Camera3D, angle: float, back: float, height: float) -> void:
	camera.position = Vector3(sin(angle) * back, height, -cos(angle) * back)
	_aim(camera, WATCH)


func _look_at_one(camera: Camera3D, face: Vector3, share: float, side: float) -> void:
	camera.position = face + Vector3(side * lerpf(0.8, 0.25, share), 0.1, -CLOSE)
	_aim(camera, face)


func _aim(camera: Camera3D, at: Vector3) -> void:
	camera.basis = Basis.looking_at(at - camera.position)
