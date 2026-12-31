class_name PartButton
extends Button
## One part at the stand: its picture, its name, and what it takes to get it. Until you unlock
## it, it is only a grey picture. The next step of a branch also shows its price.

signal pointed_at(words: String)

const SIZE := Vector2(136, 112)
const WIDE := Vector2(290, 84)
const SMALL_PRINT := 13
const PRICE_TAG := 20

var type: String

var _picture: Texture2D
var _grey_picture: Texture2D
var _is_locked := false
var _is_next := false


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
	_is_next = shop.is_next(type)
	icon = _grey_picture if _is_locked else _picture
	add_theme_font_size_override("font_size", PRICE_TAG if _is_locked else SMALL_PRINT)
	remove_theme_color_override("font_color")
	if _is_locked:
		disabled = not shop.can_unlock(type)
		text = Materials.words(shop.unlock_price(type)) if _is_next else " "
		add_theme_color_override("font_color", ShopLook.FOR_CASH)
	else:
		disabled = not shop.can_take(type)
		text = "%s\n%s" % [_title(shop), Materials.words(shop.price(type), "free")]
	if is_hovered():
		# It may just have been unlocked.
		pointed_at.emit(_describe())


## The same for a special buy, with what it cost before.
func show_sale(shop: Shop) -> void:
	show_step(shop)
	var def := PartLibrary.find(type)
	var before := {"cash": def.unlock_price} if _is_locked else Dictionary(def.cost)
	text += (" (was %s)" if _is_locked else "\n(was %s)") % Materials.words(before)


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
	if def.steering_words():
		words += " " + def.steering_words() + "."
	if def.seat_words():
		words += " " + def.seat_words() + "."
	if _is_next:
		words += " Unlock it and you get one for free."
	elif _is_locked:
		words += " Unlock the %s first." % PartLibrary.find(def.comes_after).name_shown()
	return words
