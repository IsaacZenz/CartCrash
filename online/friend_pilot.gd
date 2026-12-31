class_name FriendPilot
extends Pilot
## Passes on what a friend does with A and D: leaning, or swinging their platform.

var _line: GameLine


func _init(line: GameLine) -> void:
	_line = line


func drive(cart: Cart) -> void:
	cart.lean = _line.friend_lean
