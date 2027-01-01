class_name CartCard
extends SignBoard
## How your cart is doing while you build it: weight, steering, steadiness, and what is wrong.
## Closed, it is only a little cart and the key that opens it, and it is red when something is wrong.

## Stays the way you left it, also in the next round.
static var _is_open := false


var _icon := CartIcon.new()
var _title := SignLook.title(24, SignLook.INK, "Your cart")
var _body := VBoxContainer.new()
var _has_trouble := false
var _weight := ShareBar.new("Weight on the base")
var _steering := ShareBar.new("Steering")
var _steadiness := ShareBar.new("Steadiness")
var _whole := SignLook.text(15, SignLook.FAINT)
var _verdict := SignLook.text(16)


func _init() -> void:
	super(false, 8)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 7)
	add_child(rows)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 7)
	_verdict.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	for thing: Control in [_icon, KeyCap.new("F"), _title, _whole]:
		top.add_child(thing)
	for row: Control in [_weight, _steering, _steadiness, _verdict]:
		_body.add_child(row)
	rows.add_child(top)
	rows.add_child(_body)
	_refresh()


func toggle() -> void:
	_is_open = not _is_open
	_refresh()


func is_open() -> bool:
	return _is_open


func _refresh() -> void:
	for thing: Control in [_title, _whole, _body]:
		thing.visible = _is_open
	# Open, the red words say it, and red behind them would make those hard to read.
	var is_red := _has_trouble and not _is_open
	paint(SignLook.BAD if is_red else SignLook.PAPER)
	_icon.show_color(SignLook.PAPER if is_red else SignLook.INK)


func describe(check: CartCheck) -> void:
	if check.warnings and not _has_trouble:
		Pop.jump(_icon, 1.6)
	_has_trouble = not check.warnings.is_empty()
	_refresh()
	var on_base := ceili(check.carried - WeightLimit.ROUNDING)
	var share := check.carried / maxf(check.limit, 1.0)
	_weight.show_share(share, SignLook.grade(share), "%d / %d kg" % [on_base, roundi(check.limit)])
	_whole.text = "%d kg in all" % roundi(check.weight)
	_show_skill(_steering, check.handling.control)
	_show_skill(_steadiness, check.handling.steadiness)
	_verdict.text = "\n".join(check.warnings) if check.warnings else "It should ride fine"
	_verdict.add_theme_color_override("font_color", SignLook.WARNING if check.warnings else SignLook.GOOD.darkened(0.5))


func _show_skill(bar: ShareBar, skill: float) -> void:
	bar.show_share(skill, SignLook.WOOD.lightened(0.15), "%d%%" % roundi(skill * 100.0))
