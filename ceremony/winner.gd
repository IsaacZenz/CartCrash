class_name Winner
extends RefCounted
## Someone on the podium, and where they stand. Everyone is a winner, the Little Guy in the middle.

const WIDE := 1.35
const DEEP := 1.5
## Height of the blocks in the middle, and how much lower each next one is.
const TALL := 1.05
const STEP := 0.22

## A seat from Crew.SEATS, or "little_guy".
var seat: String
## The middle of the top of their block, seen from the stage.
var spot: Vector3


static func of(cast: Array[String]) -> Array[Winner]:
	var seats := Crew.seats_of(cast)
	seats.insert(seats.size() / 2, "little_guy")
	var winners: Array[Winner] = []
	for i in seats.size():
		var aside := i - (seats.size() - 1) / 2.0
		var winner := Winner.new()
		winner.seat = seats[i]
		winner.spot = Vector3(aside * WIDE, TALL - STEP * floorf(absf(aside)), 0)
		winners.append(winner)
	return winners
