class_name CeremonyHud
extends CanvasLayer
## The words at the award ceremony: that you won, who did it, and what you get for it.

## Seconds before the slip with your trophies shows, after you had a look at yourself.
const SLIP_FROM := 6.0

var _sign := SignBoard.new(true, 14)
var _slip := SignBoard.new(false, 10).firm()
var _hints := KeyHints.new()
## What to press when it can end.
var _way_out := ""
## A friend who came in during the party has won nothing yet.
var _has_won := false


func _init(setup: RunSetup, team: String, is_guest: bool) -> void:
	var cast: Array[String] = setup.casts[team]
	var title := "You beat the game!"
	if setup.versus:
		title = "You win the match!" if team == Teams.mine else "The other team wins!"
	var root := Words.layer()
	add_child(root)
	var rows := VBoxContainer.new()
	rows.add_child(Words.title(46, title, SignLook.PAPER))
	rows.add_child(Words.make(20, _names(cast)))
	_sign.add_child(rows)
	Spots.put(root, _sign, Control.PRESET_CENTER_TOP)
	var bottom := VBoxContainer.new()
	bottom.add_theme_constant_override("separation", 10)
	var mine := Vanity.trophies().filter(func(item: String) -> bool: return Wardrobe.mine.owned.has(item))
	var about := VBoxContainer.new()
	about.add_child(Words.title(24, "Yours forever"))
	about.add_child(SignLook.text(19, SignLook.INK, "     ".join(mine.map(Vanity.title))))
	_slip.add_child(about)
	_slip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_hints.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_has_won = not mine.is_empty() and not setup.versus
	_slip.visible = false
	for box: Control in [_slip, _hints]:
		bottom.add_child(box)
	Spots.put(root, bottom, Control.PRESET_CENTER_BOTTOM)
	var next := "play again" if setup.versus else "keep playing with this cart"
	_way_out = "The host picks what's next" if is_guest else "Space: %s     Esc: pause" % next


func show_at(clock: float, can_end: bool) -> void:
	_slip.visible = clock > SLIP_FROM and _has_won
	_hints.say(_way_out if can_end else "")


## Such as "Hank, June and the Little Guy are the champions".
static func _names(cast: Array[String]) -> String:
	var names := cast.filter(func(person: String) -> bool: return person != "").map(func(person: String) -> String:
		return person.capitalize())
	return "%s and the Little Guy are the champions" % ", ".join(names)
