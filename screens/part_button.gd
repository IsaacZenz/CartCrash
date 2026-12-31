class_name PartButton
extends Button
## One part at the stand: its picture, its name, and what it takes to get it.

signal pointed_at(words: String)

const PICTURE := 92
const LOCKED := Color(1, 1, 1, 0.65)
const FOR_CASH := Color("7ed67e")

var type: String

var _is_locked := false


func _init(part_name: String) -> void:
	type = part_name
	name = type
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2(PICTURE + 62, PICTURE + 54)
	add_theme_font_size_override("font_size", 14)
	icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	expand_icon = true
	mouse_entered.connect(func() -> void: pointed_at.emit(_describe()))


## What it costs in materials.
func show_price(shop: Shop) -> void:
	var title := PartLibrary.find(type).name_shown()
	if shop.spares.get(type, 0) > 1:
		title += " x%d" % shop.spares[type]
	text = "%s\n%s" % [title, Materials.words(shop.price(type), "free")]
	disabled = not shop.can_take(type)


## The same, or what it takes to unlock it when it still is a step ahead.
func show_step(shop: Shop) -> void:
	_is_locked = not shop.is_unlocked(type)
	modulate = Color.WHITE
	remove_theme_color_override("font_color")
	if _is_locked:
		_show_lock(shop)
	else:
		show_price(shop)
	if is_hovered():
		# It may just have been unlocked.
		pointed_at.emit(_describe())


func _show_lock(shop: Shop) -> void:
	var def := PartLibrary.find(type)
	disabled = not shop.can_unlock(type)
	var way := "Unlock" if shop.is_next(type) else "Locked"
	text = "%s\n%s: %s" % [def.name_shown(), way, Materials.words(shop.unlock_price(type))]
	if shop.is_next(type):
		add_theme_color_override("font_color", FOR_CASH)
	else:
		modulate = LOCKED


func _describe() -> String:
	var def := PartLibrary.find(type)
	var words := "%s, %s kg. %s." % [def.name_shown().capitalize(), String.num(def.mass, 1), def.about]
	if def.is_base():
		words = "%s. %s. Holds %d kg." % [def.name_shown().capitalize(), def.about, roundi(def.holds)]
		if def.toughness > 1.0:
			words += " Everything on it lasts %s times as long." % String.num(def.toughness, 1)
	if def.steering_words():
		words += " " + def.steering_words() + "."
	if _is_locked:
		words += " Unlock the %s first." % PartLibrary.find(def.comes_after).name_shown() if modulate == LOCKED else ""
		words += " You get one for free, then each costs %s." % Materials.words(Dictionary(def.cost))
	return words
