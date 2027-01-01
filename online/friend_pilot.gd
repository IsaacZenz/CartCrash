class_name FriendPilot
extends Pilot
## Passes on what friends do with A and D: steering, leaning, or swinging their platform.

var _line: GameLine
## {seat: friend's number}
var _seats: Dictionary


func _init(line: GameLine, seats: Dictionary) -> void:
	_line = line
	_seats = seats


func drive(cart: Cart) -> void:
	for seat: String in _seats:
		KeyboardPilot.act(cart, seat, _line.lean_of(_seats[seat]), _line.is_braking(_seats[seat]))
