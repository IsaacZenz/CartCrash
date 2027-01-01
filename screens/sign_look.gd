class_name SignLook
## The one look of everything on the screen: painted wooden signs with chunky letters, and slips
## of cream paper for what someone tells you.

const WOOD := Color("6a4529")
const DARK := Color("3a2415")
const PAPER := Color("f6edd3")
const INK := Color("3b2a1d")
const FAINT := Color("8a7359")
const GOOD := Color("5d9c3f")
const MIDDLING := Color("e0a52c")
const BAD := Color("c8402f")

static var _title_font: Font = load("res://fonts/lilita_one.ttf")
static var _text_font: Font = _make_text_font()


## Big chunky letters, for names and numbers.
static func title(size: int, color := PAPER, text := "") -> Label:
	return _label(_title_font, size, color, text)


## Plain readable letters, for everything else.
static func text(size: int, color := INK, words := "") -> Label:
	return _label(_text_font, size, color, words)


## From good to bad, for a share from 0 to 1.
static func grade(bad: float) -> Color:
	return GOOD.lerp(MIDDLING, clampf(bad * 2.0 - 0.6, 0, 1)).lerp(BAD, clampf(bad * 4.0 - 3.0, 0, 1))


static func _label(font: Font, size: int, color: Color, text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


static func title_font() -> Font:
	return _title_font


static func text_font() -> Font:
	return _text_font


static func _make_text_font() -> Font:
	var bold := FontVariation.new()
	bold.base_font = load("res://fonts/nunito.ttf")
	bold.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 800}
	return bold
