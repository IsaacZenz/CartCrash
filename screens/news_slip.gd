class_name NewsSlip
extends SignBoard
## Something that just happened, on a slip of paper that fades away by itself. See PopUps.

const FADE := 0.4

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
	modulate.a = 1.0
	if words:
		PopUps.open(self)
	else:
		visible = false


func _process(delta: float) -> void:
	_left -= delta
	modulate.a = clampf(_left / FADE, 0.0, 1.0)
	visible = visible and _left > 0.0
