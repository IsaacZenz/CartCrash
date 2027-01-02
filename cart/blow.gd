class_name Blow
## One blow to one part of a cart. Everything that hurts a cart makes one, and CartDamage.apply() works out
## what it does.

enum Kind {
	## A knock. It travels from the part through every join to the middle of the cart.
	IMPACT,
	## A tug or a shake that only this part feels.
	JOLT,
	## A blade or a rope. It wears the part down however strong that is, and nobody else feels it.
	CUT,
	## Something so heavy and fast that it can take a part right off, and go on with what is left of its power.
	SMASH,
}


## What a blow did.
class Result:
	## How much health all parts lost together. 1 is a whole part.
	var wear := 0.0
	## The parts that gave out. What hangs from them comes off too.
	var lost: Array[int] = []
	## What is left of a smash once the part gave way. 0 when the part held, and for other kinds.
	var power_left := 0.0


var cart: Cart
## Index of the part that is hit.
var part: int
var kind: Kind
## What did it, in one word, such as "saw".
var source: String
## How hard it is, next to the `strength` of parts.
var load: float
## The load times this is what wears the part: how sharp the thing is, or how many seconds it kept cutting. An arm
## only feels the load.
var bite := 1.0
## How fast it came in, in m/s. What breaks off flies harder after a faster blow.
var speed: float
## How fast the cart went just before, which is what broken parts start with.
var velocity: Vector3
## Which way the blow goes, as the speed (m/s) that broken parts get from it on top.
var along := Vector3.ZERO
## It can't take the driver's arm off.
var spares_arms := false
## Parts come off right away. Otherwise that waits until the physics step is over, because shapes can't change
## during one.
var at_once := false


func _init(struck: Cart, index: int, what: Kind, from: String, how_hard: float, how_fast: float) -> void:
	cart = struck
	part = index
	kind = what
	source = from
	load = how_hard
	speed = how_fast
	velocity = struck.linear_velocity
