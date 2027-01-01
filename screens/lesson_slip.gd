class_name LessonSlip
extends CanvasLayer
## The one thing a new player should do now, on a slip of paper, and the arrow that shows where.

## Room for the arrow under the slip.
const ARROW := 76.0

var _paper := KeyHints.new()
var _arrow := PointerArrow.new()
var _words := ""
var _noise := AudioStreamPlayer.new()


func _ready() -> void:
	var root := Words.layer()
	add_child(root)
	root.add_child(_arrow)
	_paper.firm()
	Spots.put(root, _paper, Control.PRESET_CENTER_TOP)
	_noise.stream = load("res://sounds/pop.wav")
	add_child(_noise)
	clear()


## `spot` is a place in the world, or Vector3.INF. `down` is how far below the top edge the slip hangs.
func teach(words: String, spot: Vector3, down: float) -> void:
	_paper.paint(SignLook.PAPER)
	_paper.say(words)
	if words != _words and words:
		Pop.jump(_paper)
	_words = words
	# News goes first, and the arrow can wait for nobody.
	_paper.visible = words != "" and not PopUps.is_open()
	_paper.position.y = Spots.MARGIN + down
	_arrow.highest = _paper.position.y + _paper.size.y + ARROW
	_arrow.point_at(spot)


## They did it.
func cheer() -> void:
	_arrow.point_at(Vector3.INF)
	_paper.paint(SignLook.GOOD)
	_noise.play()


func clear() -> void:
	_words = ""
	_paper.say("")
	_arrow.point_at(Vector3.INF)
