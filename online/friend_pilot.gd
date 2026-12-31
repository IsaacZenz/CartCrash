class_name FriendPilot
extends Pilot
## Passes a friend's leaning on to the cart.

var _line: GameLine


func _init(line: GameLine) -> void:
	_line = line


func drive(cart: Cart) -> void:
	cart.lean = _line.friend_lean
