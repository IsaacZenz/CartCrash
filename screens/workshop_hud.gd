class_name WorkshopHud
extends CanvasLayer
## What you see while building. Only what matters now: one slip about what you point at or hold,
## and your cart when you open that. Every other key is in the list behind Tab.

const KEYS: Array[String] = [
	"W A S D: walk", "Shift: faster", "Space: jump", "C: crouch", "E: use what you stand at", "Z: undo",
	"F: how your cart is doing", "O: play with friends", "Esc: pause",
	"Right click: pick up, or put back", "Left click: stick it on", "Scroll: turn", "Shift + scroll: tip sideways",
	"Ctrl + scroll: tip forwards", "T: straighten", "Q: snapping on or off", "X: throw away"]
const POINTED := "Right click: pick up     X: throw away"
const HOLDING := "Left click: stick it on     Scroll: turn     Right click: %s"

var _invite: InviteSlip
var _crew: Crew
var _pile := PileRow.new()
var _card := CartCard.new()
var _news := NewsSlip.new()
var _dot := Panel.new()
var _slip := SignBoard.new(false, 7)
var _tag := HBoxContainer.new()
var _name := SignLook.title(22, SignLook.INK)
var _about := SignLook.text(16)
var _problem := SignLook.text(18, SignLook.WARNING)
var _hints := KeyHints.new().bare()
var _place_hint := ""
var _hand_hint := ""
var _is_holding := false
var _is_pointing := false


func _init(invite: InviteSlip, crew: Crew) -> void:
	_invite = invite
	_crew = crew


func _ready() -> void:
	var root := Words.layer()
	add_child(root)
	Spots.put(root, _pile, Control.PRESET_TOP_LEFT)
	Spots.put(root, _card, Control.PRESET_BOTTOM_LEFT)
	Spots.put(root, _invite, Control.PRESET_TOP_RIGHT)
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
	_tag.alignment = BoxContainer.ALIGNMENT_CENTER
	_tag.add_theme_constant_override("separation", 12)
	_tag.add_child(_name)
	_tag.add_child(_about)
	_problem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 2)
	for row: Control in [_tag, _problem, _hints]:
		rows.add_child(row)
	_slip.add_child(rows)
	# It never gets smaller than it is here, so it has to start empty.
	_refresh()
	Spots.put(root, _slip, Control.PRESET_CENTER_BOTTOM)


## Shows a line for a moment.
func tell(words: String) -> void:
	_news.tell(words)


## What you can do where you stand. Empty ones are left out.
func show_place(hints: Array[String]) -> void:
	_place_hint = KeyHints.GAP.join(hints.filter(func(words: String) -> bool: return words != ""))
	_refresh()


## With big letters there isn't always room in the middle beside an open cart sign. Then the slip
## moves over.
func _process(_delta: float) -> void:
	var needed := _card.position.x + _card.size.x + Spots.MARGIN / 2.0
	var left := (_slip.get_parent_control().size.x - _slip.size.x) / 2.0
	var shift := maxf(needed - left, 0.0) if _card.is_open() else 0.0
	_slip.offset_left = shift
	_slip.offset_right = shift


## Opens or closes what you see about your cart.
func toggle_cart() -> void:
	_card.toggle()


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


## What you hold or point at comes first. The place you are at only shows without that.
func _refresh() -> void:
	_tag.visible = _is_holding or _is_pointing
	_problem.visible = _problem.text != ""
	_hints.say(_hand_hint if _tag.visible else _place_hint)
	_slip.visible = (_tag.visible or _problem.visible or _hints.visible) and not PopUps.is_big_open()


func _describe_pointed(part: PlannedPart) -> void:
	_is_pointing = part != null
	_hand_hint = ""
	if not part:
		return
	if part.def().role == PartDef.Role.RIDER:
		_name.text = "Little Guy" if part.type == "little_guy" else _crew.name_in(part.type)
		_about.text = "drives" if part.type == Crew.DRIVER else ""
		return
	_describe_part(part.def(), "%d%% left" % roundi(part.health * 100.0))
	_hand_hint = "" if part.def().is_base() else POINTED


func _describe_part(def: PartDef, more: String) -> void:
	var mass := def.mass * (Blueprint.DECK_PIECES if def.is_base() else 1)
	_name.text = def.name_shown().capitalize()
	_about.text = String.num(mass, 1).trim_suffix(".0") + " kg" + ("     " + more if more else "")
