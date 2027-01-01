class_name GearCard
extends PanelContainer
## One thing in the gear shop: its picture, what it does, and a button to buy it or sell it back.

signal edit_wanted(edit: Array)

const SIZE := Vector2(292, 236)
const PICTURE := 96

var gear: String
var button := Words.button("", _on_pressed, 18)

var _picture := TextureRect.new()
var _is_mine := false
var _person := ""


func _init(name_of_gear: String) -> void:
	gear = name_of_gear
	custom_minimum_size = SIZE
	add_theme_stylebox_override("panel", ShopLook.box(ShopLook.CARD, 10, ShopLook.DARK, 2))
	var rows := VBoxContainer.new()
	add_child(rows)
	_picture.custom_minimum_size.y = PICTURE
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rows.add_child(_picture)
	rows.add_child(Words.make(20, GearLibrary.find(gear).name_shown().capitalize()))
	var about := Words.make(15, GearLibrary.find(gear).about)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	about.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows.add_child(about)
	button.focus_mode = Control.FOCUS_NONE
	rows.add_child(button)


## GearPictures calls this. There is no grey one, because nothing here is locked.
func set_pictures(in_color: Texture2D, _grey: Texture2D) -> void:
	_picture.texture = in_color


func show_offer(shop: Shop, person: String) -> void:
	_person = person
	_is_mine = shop.gear.get(person) == gear
	var price := Materials.words(GearTrade.price(gear))
	var problem := GearTrade.problem(shop, gear, person)
	button.disabled = problem != "" and not _is_mine
	button.text = "%s     %s" % [price, problem] if problem else "Buy for " + price
	if _is_mine:
		button.text = "Yours     Sell for " + Materials.words(GearTrade.worth(gear))
	button.add_theme_color_override("font_color", ShopLook.SALE if _is_mine else ShopLook.FOR_CASH)
	add_theme_stylebox_override("panel", ShopLook.box(
		ShopLook.CARD, 10, ShopLook.SALE if _is_mine else ShopLook.DARK, 4 if _is_mine else 2))


func _on_pressed() -> void:
	edit_wanted.emit(["sell_gear", _person] if _is_mine else ["buy_gear", gear, _person])
