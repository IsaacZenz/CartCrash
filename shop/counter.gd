class_name Counter
extends RefCounted
## The shopkeeper serves one person at a time. The host keeps track of whose turn it is.

const NOBODY := 0
const HOST := 1

## A computer's number, the way Godot counts them. The host is 1.
var customer := NOBODY


## `friends` are the computers still in the game. Whoever left no longer holds up the others.
func keep_only(friends: Array[int]) -> void:
	if customer != HOST and customer not in friends:
		customer = NOBODY


## Returns true when that changes who is being served.
func ask(who: int, wants_in: bool) -> bool:
	if wants_in and customer == NOBODY:
		customer = who
		return true
	if not wants_in and customer == who:
		customer = NOBODY
		return true
	return false
