class_name ShopTabs
extends HFlowContainer
## The row of names at the top of the shop. Each opens one page. A green name means there is
## something on that page you can unlock right now.

const FOR_CASH := PartButton.FOR_CASH

var _group := ButtonGroup.new()
var _pages: Array[Control] = []


func _init() -> void:
	alignment = FlowContainer.ALIGNMENT_CENTER


func add(title: String, page: Control) -> void:
	var tab := Button.new()
	tab.text = title
	tab.toggle_mode = true
	tab.button_group = _group
	tab.focus_mode = Control.FOCUS_NONE
	tab.add_theme_font_size_override("font_size", 17)
	add_child(tab)
	_pages.append(page)
	page.visible = false
	tab.toggled.connect(func(is_on: bool) -> void: page.visible = is_on)
	if _pages.size() == 1:
		tab.button_pressed = true


func open(page: Control) -> void:
	(get_child(_pages.find(page)) as Button).button_pressed = true


func mark(page: Control, has_news: bool) -> void:
	var tab := get_child(_pages.find(page)) as Button
	for state in ["font_color", "font_pressed_color", "font_hover_color", "font_hover_pressed_color"]:
		if has_news:
			tab.add_theme_color_override(state, FOR_CASH)
		else:
			tab.remove_theme_color_override(state)
