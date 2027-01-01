class_name CartCard
extends SignBoard
## How your cart is doing while you build it: weight, steering, steadiness, and what is wrong.

var _weight := ShareBar.new("Weight on the base")
var _steering := ShareBar.new("Steering")
var _steadiness := ShareBar.new("Steadiness")
var _whole := SignLook.text(15, SignLook.FAINT)
var _verdict := SignLook.text(16)


func _init() -> void:
	super(false, 12)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 7)
	add_child(rows)
	var top := HBoxContainer.new()
	var title := SignLook.title(24, SignLook.INK, "Your cart")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	top.add_child(_whole)
	_verdict.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for row: Control in [top, _weight, _steering, _steadiness, _verdict]:
		rows.add_child(row)


func describe(check: CartCheck) -> void:
	var on_base := ceili(check.carried - WeightLimit.ROUNDING)
	var share := check.carried / maxf(check.limit, 1.0)
	_weight.show_share(share, SignLook.grade(share), "%d / %d kg" % [on_base, roundi(check.limit)])
	_whole.text = "%d kg in all" % roundi(check.weight)
	_show_skill(_steering, check.handling.control)
	_show_skill(_steadiness, check.handling.steadiness)
	_verdict.text = "\n".join(check.warnings) if check.warnings else "It should ride fine"
	_verdict.add_theme_color_override("font_color", SignLook.BAD if check.warnings else SignLook.GOOD.darkened(0.25))


func _show_skill(bar: ShareBar, skill: float) -> void:
	bar.show_share(skill, SignLook.WOOD.lightened(0.15), "%d%%" % roundi(skill * 100.0))
