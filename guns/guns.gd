class_name Guns
extends Node3D
## The big weapons of both carts in a run: sends off what they fire, and has the balls of the cranes. The
## host decides what gets hit, and a friend's computer only shows it.

## Something was fired and is on its way.
signal launched(shell: Shell)
## A shot or a wrecking ball hit something here. `size` is from 0 to 1.
signal struck(at: Vector3, size: float)

## Off when another computer decides.
var decides := true
var carts: Array[Cart] = []
## The wrecking balls of all cranes.
var balls: Array[CraneBall] = []


func _init(both: Array[Cart]) -> void:
	carts = both
	for cart in carts:
		cart.fired.connect(_on_fired.bind(cart))
		for part in cart.parts:
			if part.def.ball_rope > 0.0:
				balls.append(CraneBall.new(self, cart, part))
				add_child(balls[-1])


## The cart on the other side.
func other(cart: Cart) -> Cart:
	return carts[1] if cart == carts[0] else carts[0]


func _on_fired(_number: int, part: CartPart, cart: Cart) -> void:
	if not part.def.shot:
		return
	# What a harpoon gun has in it isn't there any more.
	if part.visual.has_node("Loaded"):
		part.visual.get_node("Loaded").visible = false
	var shell := Shell.new(self, cart, part)
	add_child(shell)
	if shell.kind.has_rope:
		add_child(RopeLook.new(part, shell, cart.context.ground))
	if decides:
		shell.fly()
	else:
		shell.set_physics_process(false)
		Puppet.make(shell)
	launched.emit(shell)
