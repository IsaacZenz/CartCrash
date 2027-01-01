class_name Seller
extends Node
## Selling: you bring a part of the cart to the shopkeeper, he makes an offer, and you say yes
## or walk off.

signal sale_wanted(id: int)

var _workshop: Workshop
var _hands: Hands
var _stand: ShopStand
var _builder: Builder
var _prompt := SalePrompt.new()


func _init(workshop: Workshop, hands: Hands, stand: ShopStand, builder: Builder) -> void:
	_workshop = workshop
	_hands = hands
	_stand = stand
	_builder = builder
	add_child(_prompt)


## You hold part of the cart up to him.
func is_asking() -> bool:
	return _builder.has_control and _hands.is_carrying_off() and _stand.is_looked_at(_builder.camera)


## A right click on the stand means the shopkeeper, unless you point at the cart.
func is_called_by(event: InputEvent) -> bool:
	if event is not InputEventMouseButton or event.button_index != MOUSE_BUTTON_RIGHT or not event.pressed:
		return false
	return not _hands.pointed_part() and _hands.held.is_empty() and _stand.is_looked_at(_builder.camera)


## Returns what to tell the player.
func accept() -> String:
	var index := _index()
	var problem := Sale.problem(_workshop.plan, index)
	if problem:
		return problem
	var worth := Sale.worth(_workshop.shop, Sale.types(_workshop.plan, index))
	var id := _hands.held.id
	_hands.put_back()
	sale_wanted.emit(id)
	return "Sold for " + Materials.words(worth)


func _process(_delta: float) -> void:
	if not is_asking() or _index() < 0:
		_prompt.visible = false
		return
	_prompt.visible = true
	var problem := Sale.problem(_workshop.plan, _index())
	if problem:
		_prompt.refuse(problem)
	else:
		var types := Sale.types(_workshop.plan, _index())
		_prompt.offer(types, Sale.worth(_workshop.shop, types))


func _index() -> int:
	return PlanTree.find_id(_workshop.plan, _hands.held.id)
