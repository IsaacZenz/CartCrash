class_name NewsSlip
extends SignBoard
## Something that just happened, on a slip of paper that goes away by itself.

var _words := SignLook.text(21)
var _left := 0.0


func _init() -> void:
	super(false, 9, -0.008)
	_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_words)
	visible = false


func tell(words: String, seconds := 3.0) -> void:
	_words.text = words
	_left = seconds
	visible = words != ""


func _process(delta: float) -> void:
	_left -= delta
	visible = visible and _left > 0.0
