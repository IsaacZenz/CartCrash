class_name WorkshopHud
extends CanvasLayer
## What you see while building. Only what matters now: what you point at or hold, and your cart
## when you are close to it. Every other key is in the list behind Tab.

const KEYS: Array[String] = [
	"W A S D: walk", "Shift: faster", "Space: jump", "C: crouch", "E: use what you stand at", "Z: undo", "Esc: pause",
	"Right click: pick up, or put back", "Left click: stick it on", "Scroll: turn", "Shift + scroll: tip sideways",
	"Ctrl + scroll: tip forwards", "T: straighten", "Q: snapping on or off", "X: throw away"]
const POINTED := "Right click: pick up     X: throw away"
const HOLDING := "Left click: stick it on     Scroll: turn     Right click: %s"

var _pile := PileRow.new()
var _card := CartCard.new()
var _news := NewsSlip.new()
var _dot := Panel.new()
var _middle := VBoxContainer.new()
var _tag := SignBoard.new(true, 5)
var _name := SignLook.title(22)
var _about := SignLook.text(16)
var _problem := SignLook.text(18, SignLook.BAD)
var _problem_slip := SignBoard.new(false, 6)
var _hints := KeyHints.new()
var _place_hint := ""
var _hand_hint := ""
var _is_close := false
var _is_holding := false


func _ready() -> void:
	var root := Words.layer()
	add_child(root)
	Spots.put(root, _pile, Control.PRESET_TOP_LEFT)
	Spots.put(root, _card, Control.PRESET_BOTTOM_LEFT)
	Spots.put(root, _news, Control.PRESET_CENTER_TOP, Vector2(0, 62))
	_add_dot(root)
	_add_middle(root)
	var keys := KeyList.new()
	keys.fill(KEYS)
	root.add_child(keys)


func _add_dot(root: Control) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = SignLook.PAPER
	style.border_color = SignLook.DARK
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	_dot.add_theme_stylebox_override("panel", style)
	_dot.custom_minimum_size = Vector2(10, 10)
	_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Spots.put(root, _dot, Control.PRESET_CENTER)


func _add_middle(root: Control) -> void:
	var words := HBoxContainer.new()
	words.add_theme_constant_override("separation", 12)
	words.add_child(_name)
	words.add_child(_about)
	_about.add_theme_color_override("font_color", SignLook.PAPER)
	_tag.add_child(words)
	_problem_slip.add_child(_problem)
	_middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_middle.add_theme_constant_override("separation", 8)
	for slip: Control in [_problem_slip, _tag, _hints]:
		slip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_middle.add_child(slip)
	Spots.put(root, _middle, Control.PRESET_CENTER_BOTTOM, Vector2(0, -12))


## Shows a line for a moment.
func tell(words: String) -> void:
	_news.tell(words)


## What you can do where you stand (empty ones are left out), and whether you are close to your cart.
func show_place(hints: Array[String], is_close: bool) -> void:
	_place_hint = KeyHints.GAP.join(hints.filter(func(words: String) -> bool: return words != ""))
	_is_close = is_close
	_refresh()


func describe(check: CartCheck, hands: Hands, shop: Shop) -> void:
	_pile.show_pile(shop.pile)
	_card.describe(check)
	_is_holding = not hands.held.is_empty()
	_say_problem(hands.problem if _is_holding else "")
	if _is_holding:
		var is_new := hands.held.is_new()
		_describe_part(hands.held.def(), Materials.words(shop.price(hands.held.parts[0].type), "free") if is_new else "")
		_hand_hint = HOLDING % ("empty your hands" if is_new else "put it back")
	else:
		_describe_pointed(hands.pointed_part())
	_refresh()


func show_control(has_control: bool) -> void:
	_dot.visible = has_control
	_say_problem("" if has_control else "Click to go on building")


func _say_problem(words: String) -> void:
	_problem.text = words
	_problem_slip.visible = words != ""


func _refresh() -> void:
	_card.visible = _is_close or _is_holding
	# What you hold or point at comes first, and the place you are at goes below it.
	_hints.say(_hand_hint + "\n" + ("" if _is_holding else _place_hint))


func _describe_pointed(part: PlannedPart) -> void:
	_tag.visible = part != null
	_hand_hint = ""
	if not part:
		return
	if part.def().role == PartDef.Role.RIDER:
		_name.text = "Little Guy" if part.type == "little_guy" else "Your seat" if part.type == "driver" else "Friend"
		_about.text = ""
		return
	_describe_part(part.def(), "%d%% left" % roundi(part.health * 100.0))
	_hand_hint = "" if part.def().is_base() else POINTED


func _describe_part(def: PartDef, more: String) -> void:
	_tag.visible = true
	var mass := def.mass * (Blueprint.DECK_PIECES if def.is_base() else 1)
	_name.text = def.name_shown().capitalize()
	_about.text = String.num(mass, 1).trim_suffix(".0") + " kg" + ("     " + more if more else "")
