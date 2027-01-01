class_name Level
extends RefCounted
## Which hill you are on. It follows from how many rivals you beat, so every computer agrees.

const ORDER: Array[String] = ["valley", "farmland", "city", "desert", "winter", "jungle", "spaceship"]
## The last rival of each place is its boss.
const RIVALS_EACH := 5
## Hills in one place differ this much in length. A boss gets the longest.
const SHORTEST := 0.94
const LONGEST := 1.08
const BOSS_LENGTH := 1.15

var number: int
var place: Place
## Which rival of this place it is, from 0.
var step: int
var is_boss: bool
## How often you have been through every place before.
var lap: int
## From the middle of the valley to the top of the slope, in metres.
var length: float


func _init(beaten: int) -> void:
	number = beaten
	step = beaten % RIVALS_EACH
	is_boss = step == RIVALS_EACH - 1
	var stop := beaten / RIVALS_EACH
	lap = stop / ORDER.size()
	place = load("res://places/data/%s.tres" % ORDER[stop % ORDER.size()])
	length = place.length * _stretch()


## The boss of the last place. Beat this one and you beat the game, whichever time around it is.
func is_final() -> bool:
	return is_boss and is_last_place()


func is_last_place() -> bool:
	return number / RIVALS_EACH % ORDER.size() == ORDER.size() - 1


## The first rival of this place.
func first_here() -> int:
	return number - step


## Everyone you may meet here, whoever is new last.
func kinds() -> Array[String]:
	var met: Array[String] = []
	if is_boss:
		met.append(place.new_kinds[-1])
		return met
	var last := ORDER.size() if lap else number / RIVALS_EACH + 1
	for name in ORDER.slice(0, last):
		var there: Place = load("res://places/data/%s.tres" % name)
		met.append_array(there.new_kinds)
	for kind in place.new_kinds:
		met.erase(kind)
	# The second newcomer waits until you have met the first.
	met.append_array(place.new_kinds.slice(0, step + 1))
	return met


## Such as "Farmland", or "Farmland 2" the second time around.
func title() -> String:
	return place.title if lap == 0 else "%s %d" % [place.title, lap + 1]


## Such as "Round 2 of 5".
func round_words() -> String:
	return "Boss round" if is_boss else "Round %d of %d" % [step + 1, RIVALS_EACH]


## The very first place keeps one length, because everything is tuned on it.
func _stretch() -> float:
	if is_boss and number >= RIVALS_EACH:
		return BOSS_LENGTH
	if number < RIVALS_EACH:
		return 1.0
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("hill %d" % number)
	return rng.randf_range(SHORTEST, LONGEST)
