class_name PartButton
extends Button
## One part at the stand: its picture, its name, and what it takes to get it. Until you unlock
## it, it is only a grey picture on dark wood, and then a paper card. The next step of a branch also shows its price.

signal pointed_at(words: String)

const SIZE := Vector2(136, 112)
const WIDE := Vector2(290, 84)
const SMALL_PRINT := 13
const PRICE_TAG := 20

var type: String

var _picture: Texture2D
var _grey_picture: Texture2D
var _is_locked := false
## What to do to get it, for the line at the bottom.
var _advice := ""


## A wide one has its picture on the left instead of on top.
func _init(part_name: String, is_wide := false) -> void:
	type = part_name
	name = type
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = WIDE if is_wide else SIZE
	add_theme_font_size_override("font_size", SMALL_PRINT)
	expand_icon = true
	if not is_wide:
		icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	mouse_entered.connect(func() -> void: pointed_at.emit(_describe()))


func set_pictures(in_color: Texture2D, grey: Texture2D) -> void:
	_picture = in_color
	_grey_picture = grey
	icon = grey if _is_locked else in_color


## What it costs in materials, or in cash when it is the next step.
func show_step(shop: Shop) -> void:
	_is_locked = not shop.is_unlocked(type)
	if not _is_locked:
		show_yours(shop)
		return
	theme_type_variation = ""
	icon = _grey_picture
	add_theme_font_size_override("font_size", PRICE_TAG)
	add_theme_color_override("font_color", ShopLook.FOR_CASH)
	disabled = not shop.can_unlock(type)
	if shop.is_next(type):
		text = Materials.words(shop.unlock_price(type))
		var def := PartLibrary.find(type)
		_say("After unlocking it costs %s." % Materials.words(def.cost) if def.is_one_per_cart()
			else "Unlock it and you get one for free.")
	else:
		text = " "
		_say("Unlock the %s first." % PartLibrary.find(PartLibrary.find(type).comes_after).name_shown())


## One you can have now, even if that kind is still locked.
func show_yours(shop: Shop) -> void:
	_show_in_color("%s\n%s" % [_title(shop), Materials.words(shop.price(type), "free")])
	disabled = not shop.can_take(type)
	_say("")


## A special buy, with what it costs otherwise.
func show_sale(shop: Shop) -> void:
	var def := PartLibrary.find(type)
	if shop.sold.has(type):
		_show_in_color("%s\nSOLD OUT" % def.name_shown())
		disabled = true
		_say("There was only one. New special buys come after every run.")
		return
	var prices := [def.name_shown(), Materials.words(shop.special_price(type)), Materials.words(def.cost)]
	_show_in_color("%s\n%s\n(was %s)" % prices)
	disabled = not shop.can_take(type)
	_say("Only one at this price." + ("" if shop.is_unlocked(type) else " You don't need to unlock it."))


func _show_in_color(words: String) -> void:
	_is_locked = false
	theme_type_variation = "Card"
	icon = _picture
	text = words
	add_theme_font_size_override("font_size", SMALL_PRINT)
	remove_theme_color_override("font_color")


func _say(advice: String) -> void:
	_advice = advice
	if is_hovered():
		# It may just have been unlocked.
		pointed_at.emit(_describe())


func _title(shop: Shop) -> String:
	var count: int = shop.spares.get(type, 0)
	return PartLibrary.find(type).name_shown() + (" x%d" % count if count > 1 else "")


func _describe() -> String:
	var def := PartLibrary.find(type)
	var words := "%s, %s kg. %s." % [def.name_shown().capitalize(), String.num(def.mass, 1), def.about]
	if def.is_base():
		words = "%s. %s. Holds %d kg." % [def.name_shown().capitalize(), def.about, roundi(def.holds)]
		if def.toughness > 1.0:
			words += " Everything on it lasts %s times as long." % String.num(def.toughness, 1)
	if def.is_swivel():
		words += " Holds %d kg, people not counted." % roundi(def.swivel_holds)
	if def.steering_words():
		words += " " + def.steering_words() + "."
	if def.seat_words():
		words += " " + def.seat_words() + "."
	return words + (" " + _advice if _advice else "")
