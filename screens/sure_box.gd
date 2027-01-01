class_name SureBox
extends CanvasLayer
## Asks whether you are sure, on top of any menu. Nothing behind it can be clicked meanwhile.

signal agreed

const SHADE := Color(0, 0, 0, 0.55)
const WIDE := 560.0

var _title := Words.title(32)
var _about := Words.on_paper(20)
var _yes := Words.button("", _agree)
var _no := Words.button("", close)


func _init(title: String, yes: String, no: String) -> void:
	_title.text = title
	_yes.text = yes
	_no.text = no


func _ready() -> void:
	# The shops are on 2, and the countdown comes after this on 3.
	layer = 3
	visible = false
	var shade := ColorRect.new()
	shade.color = SHADE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var middle := CenterContainer.new()
	middle.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(middle)
	var box := PanelContainer.new()
	box.theme = ShopLook.theme()
	box.add_theme_stylebox_override("panel", ShopLook.box(ShopLook.PAPER, 12, ShopLook.DARK, 5))
	middle.add_child(box)
	var rows := VBoxContainer.new()
	rows.custom_minimum_size.x = WIDE
	rows.add_theme_constant_override("separation", 14)
	var edge := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		edge.add_theme_constant_override("margin_" + side, 14)
	edge.add_child(rows)
	box.add_child(edge)
	var answers := HBoxContainer.new()
	answers.alignment = BoxContainer.ALIGNMENT_CENTER
	answers.add_theme_constant_override("separation", 20)
	for button: Button in [_no, _yes]:
		answers.add_child(button)
	for row: Control in [_title, _about, answers]:
		rows.add_child(row)


func ask(about: String) -> void:
	_about.text = about
	visible = true
	# So that pressing Enter too soon does no harm.
	_no.grab_focus()


func close() -> void:
	visible = false


func _agree() -> void:
	close()
	agreed.emit()


func _input(event: InputEvent) -> void:
	if not visible or event is not InputEventKey or event.physical_keycode not in [KEY_ESCAPE, KEY_E, KEY_TAB]:
		return
	if event.physical_keycode == KEY_ESCAPE and event.pressed and not event.is_echo():
		close()
	get_viewport().set_input_as_handled()
