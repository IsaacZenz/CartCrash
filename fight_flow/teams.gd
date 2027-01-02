class_name Teams
## The two sides of a run. Blue starts at the near end of the valley, and the host is always on it.
## Against the computer red is the rival. In a versus duel red is a friend, and both sides are equal.
##
## Nothing that decides what happens may ask whose side is "mine", because that differs from one
## computer to the next. It is only for what someone sees and hears.

const BLUE := "blue"
const RED := "red"
const BOTH: Array[String] = [BLUE, RED]

## The color of whatever holds a cart together.
const BLUE_TRIM := Color("a8713f")
const RED_TRIM := Color("7d6f78")

## The side that this computer plays. Casting keeps it right.
static var mine := BLUE


static func other(team: String) -> String:
	return RED if team == BLUE else BLUE
