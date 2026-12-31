class_name RivalCast
## Decides how many people are on a rival's cart, and what kinds.

const MOST := 4
## A crew has at most this many more people than yours.
const MOST_EXTRA := 2
## Rivals beaten before a crew has this many people. The first rival is alone.
const GROWS_AT := {2: 1, 3: 5, 4: 10}
## Rivals beaten before each kind shows up. A Duel can be told other kinds, see Duel.rival_kinds.
const SHOWS_UP_AT := {
	"townsfolk": 0, "granny": 5, "farmer": 7, "businessman": 10, "builder": 12,
	"prisoner": 15, "police": 20, "pirate": 25, "trooper": 30,
}
## People of one kind can differ. A number below this picks how.
const VARIETY := 12


## How many ride along besides the Little Guy.
static func crew_size(beaten: int, players: int) -> int:
	var size := 1
	for people: int in GROWS_AT:
		if beaten >= GROWS_AT[people]:
			size = people
	return mini(mini(size, MOST), players + MOST_EXTRA)


## Every kind you have met by now, the newest one last.
static func kinds_by(beaten: int) -> Array[String]:
	var kinds: Array[String] = []
	kinds.assign(SHOWS_UP_AT.keys().filter(func(kind: String) -> bool: return beaten >= SHOWS_UP_AT[kind]))
	return kinds


## A crew in the order of Crew.SEATS. Someone of the newest kind is always aboard.
static func make(rng: RandomNumberGenerator, size: int, kinds: Array[String]) -> Array[String]:
	var crew: Array[String] = []
	var newest := rng.randi() % size
	var number := rng.randi() % VARIETY
	for seat in size:
		var kind: String = kinds[-1] if seat == newest else kinds[rng.randi() % kinds.size()]
		# Counting on keeps two of a kind from looking the same.
		crew.append("%s/%d" % [kind, (number + seat) % VARIETY])
	return crew


## Such as "a granny and 2 farmers".
static func describe(crew: Array[String]) -> String:
	var counts := {}
	for member in crew:
		var kind := RivalKind.of(member)
		counts[kind] = counts.get(kind, 0) + 1
	var words: Array = counts.keys().map(func(kind: RivalKind) -> String:
		return _a(kind.title) if counts[kind] == 1 else "%d %s" % [counts[kind], kind.plural])
	return words[0] if words.size() == 1 else ", ".join(words.slice(0, -1)) + " and " + words[-1]


## Who is coming, and what to know about the newest kind among them.
static func announce(crew: Array[String]) -> String:
	if crew.is_empty():
		return ""
	var kinds: Array = crew.map(func(member: String) -> String: return member.get_slice("/", 0))
	var newest := ""
	for kind: String in SHOWS_UP_AT:
		newest = kind if kind in kinds else newest
	return "Against %s. %s" % [describe(crew), RivalKind.find(newest).about]


static func _a(title: String) -> String:
	return ("an " if title[0] in "aeiou" else "a ") + title
