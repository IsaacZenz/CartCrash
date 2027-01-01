class_name KeeperPose
extends WalkPose
## Standing behind a counter, with a little act every now and then. See KeeperActs.

## A new deal only starts the act over when it is at least this far along, or it would look like a hiccup.
const AGAIN_AFTER := 0.5

var _act := ""
## How far through the act, from 0 to 1.
var _through := 1.0


func start(act: String) -> void:
	if not is_busy() or _through > AGAIN_AFTER:
		_act = act
		_through = 0.0


func is_busy() -> bool:
	return _through < 1.0


func go_on(delta: float) -> void:
	_through = minf(_through + delta / KeeperActs.TIME, 1.0)


## How far off the ground they are, in metres. Below 0 they duck behind the counter.
func rise() -> float:
	return KeeperActs.at(_act, _through).get("rise", 0.0) * _share() if is_busy() else 0.0


## Which way they face, in radians.
func turn() -> float:
	return KeeperActs.at(_act, _through).get("turn", 0.0) if is_busy() else 0.0


func _walk(legs: int) -> void:
	super(legs)
	if not is_busy():
		return
	var wanted := KeeperActs.at(_act, _through)
	for piece: String in wanted:
		if _turns.has(piece):
			_turns[piece] = lerpf(_turns[piece], wanted[piece], _share())


## Goes smoothly into the act and out of it.
func _share() -> float:
	return smoothstep(0.0, 0.14, _through) * (1.0 - smoothstep(0.82, 1.0, _through))
