class_name TooLate
## Everyone shops at the same time, and the host does what it is asked in order. So now and then somebody
## else got there first, and then this says why nothing happened.

const PAID := "Your team just spent that on something else"
const GONE := "Somebody else was just a little faster"


## What to tell a friend whose edit couldn't be done, or "" when they can see that for themselves.
static func words(shop: Shop, edit: Array) -> String:
	if not EditCheck.makes_sense(edit):
		return ""
	var kind: String = edit[0]
	if kind in ["add", "unlock"] and not PartLibrary.has(edit[1]):
		return ""
	if kind == "unlock":
		# When two people unlock the same thing, both have what they wanted.
		return "" if shop.is_unlocked(edit[1]) else PAID
	if kind == "buy_gear" or kind == "add" and not shop.can_take(edit[1]):
		return PAID
	return GONE if kind in ["add", "move", "remove", "sell"] else ""
