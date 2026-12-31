class_name WorkshopHud
extends CanvasLayer
## Words on screen while building: what you hold, what the cart weighs, and what is wrong.

const WARNING := Color("ff9a7a")
const FINE := Color("9fe8a8")
const EMPTY_KEYS := "Right click: pick up     X: throw away     Z: undo     E: shop, at the stand     %s"
const FULL_KEYS := (
	"Left click: stick it on     Scroll: turn     Shift or Ctrl + scroll: tip     T: straighten\n"
	+ "Q: snapping (%s)     Right click: %s     %s")

var _pile := PileRow.new()
var _news := Words.make(24)
var _weight := Words.make(22)
var _warnings := Words.make(20)
var _held := Words.make(26)
var _problem := Words.make(20)
var _keys := Words.make(18)
var _walk := Words.make(16, "WASD: walk     Shift: faster     Space: jump     C: crouch     Esc: free the mouse")
var _dot := Words.make(26, "+")
var _done := ""


func _ready() -> void:
	var root := Words.layer()
	add_child(root)
	Words.put(root, _weight, 0.0, 50, 78)
	Words.put(root, _warnings, 0.0, 82, 172)
	Words.put(root, _dot, 0.5, -20, 20)
	Words.put(root, _held, 1.0, -164, -130)
	Words.put(root, _problem, 1.0, -130, -104)
	Words.put(root, _keys, 1.0, -100, -46)
	Words.put(root, _walk, 1.0, -40, -16)
	_pile.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE, Control.PRESET_MODE_MINSIZE, 14)
	root.add_child(_pile)
	Words.put(root, _news, 0.5, 40, 74)
	_problem.modulate = WARNING


func start(is_host: bool) -> void:
	_done = "Enter: done building" if is_host else "The host says when it's done"


## Shows a line for a moment.
func tell(words: String) -> void:
	_news.text = words
	get_tree().create_timer(3.0).timeout.connect(func() -> void:
		if _news.text == words:
			_news.text = "")


func describe(check: CartCheck, hands: Hands, shop: Shop) -> void:
	_pile.show_pile(shop.pile)
	_weight.text = "On the base: %d of %d kg     Whole cart: %d kg     Steering: %d%%     Steadiness: %d%%" % [
		ceili(check.carried - WeightLimit.ROUNDING), roundi(check.limit), roundi(check.weight),
		roundi(check.handling.control * 100.0), roundi(check.handling.steadiness * 100.0)]
	_warnings.text = "\n".join(check.warnings) if check.warnings else "It should ride fine"
	_warnings.modulate = WARNING if check.warnings else FINE
	if hands.held.is_empty():
		_describe_pointed(hands.pointed_part())
		_problem.text = ""
		_keys.text = EMPTY_KEYS % _done
	else:
		_held.text = _describe_part(hands.held.def())
		if hands.held.is_new():
			_held.text += ", " + Materials.words(shop.price(hands.held.parts[0].type), "free")
		_problem.text = hands.problem
		var is_new := hands.held.is_new()
		_keys.text = FULL_KEYS % ["on" if hands.snapping else "off", "empty your hands" if is_new else "put it back",
			"X: throw away" if is_new else "X: throw away     To sell it, take it to the shop"]


func show_control(has_control: bool) -> void:
	_dot.visible = has_control
	if not has_control:
		_problem.text = "Click to go on building"


func _describe_pointed(part: PlannedPart) -> void:
	if not part:
		_held.text = ""
	elif part.def().role == PartDef.Role.RIDER:
		_held.text = "Little Guy" if part.type == "little_guy" else "Your seat" if part.type == "driver" else "Friend"
	else:
		_held.text = "%s, %d%% left" % [_describe_part(part.def()), roundi(part.health * 100.0)]


func _describe_part(def: PartDef) -> String:
	var mass := def.mass * (Blueprint.DECK_PIECES if def.is_base() else 1)
	return "%s, %s kg" % [def.name_shown().capitalize(), String.num(mass, 1).trim_suffix(".0")]
