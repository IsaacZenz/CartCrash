class_name LadderHint
extends CanvasLayer
## What you can do with the rolling ladder, shown while you look at it or hold it.

var _words := Words.make(22)


func _ready() -> void:
	var root := Words.layer()
	add_child(root)
	# One line below the hints of the fortune teller and the mirror.
	Words.put(root, _words, 0.5, 132, 164)


func say(words: String) -> void:
	_words.text = words
