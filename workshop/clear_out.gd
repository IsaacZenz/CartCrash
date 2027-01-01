class_name ClearOut
extends Node
## Selling the whole cart at once, to build from scratch. The button is in the scrap shop. Everyone
## who is building hears who did it.

const ABOUT := "You get %s.\nYou keep your base, and everyone gets a free pail to sit on."
const UNDO := "Changed your mind? Z brings it all back."

var box := SureBox.new("Sell your whole cart?", "Sell everything", "Keep my cart")

var _workshop: Workshop
var _panel: ShopPanel
var _tell: Callable
## How often it had happened when last looked at.
var _seen := 0


## `my_person` returns the name of who you play, and `tell` shows a line for a moment.
func _init(workshop: Workshop, panel: ShopPanel, my_person: Callable, tell: Callable) -> void:
	_workshop = workshop
	_panel = panel
	_tell = tell
	_seen = Deals.count(workshop.shop, Deals.CLEARED)
	add_child(box)
	panel.clear_wanted.connect(_on_clear_wanted)
	box.agreed.connect(func() -> void:
		panel.close()
		workshop.edit_wanted.emit(["sell_all", my_person.call()]))


func _on_clear_wanted() -> void:
	if BlankCart.can_clear(_workshop.plan):
		box.ask(_describe())
	else:
		_panel.say("There is nothing on your cart to sell")


func _describe() -> String:
	var worth := Sale.worth(_workshop.shop, BlankCart.going(_workshop.plan))
	return ABOUT % Materials.words(worth, "nothing, because it was all free or cheap") + "\n\n" + UNDO


## Undo makes the count go down, and then there is nothing to tell.
func _process(_delta: float) -> void:
	var count := Deals.count(_workshop.shop, Deals.CLEARED)
	if count > _seen:
		var who: String = str(_workshop.shop.deals.get(Deals.CLEARED_BY, "Someone")).capitalize()
		_tell.call("%s sold the whole cart. Z brings it back" % who)
	_seen = count
