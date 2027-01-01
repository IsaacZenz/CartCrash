class_name ShellKind
extends Resource
## One kind of thing that a big weapon fires. Each file in guns/data is one of these. A part names the
## one it fires in `shot`.

## What it looks like: a name from ShellLook.
@export var look := "ball"
## How fast it leaves the weapon, in m/s.
@export var speed := 50.0
## Half as thick as it is, in metres. Anything this close to its path is hit.
@export var radius := 0.1
## How much it can break before it stops: it goes through parts as long as some of this is left. A plank
## wall takes 420 and a metal one 950, times how long the cart's base makes them last.
@export var power := 1000.0
## Kilograms behind it. That shoves the cart it hits.
@export var heft := 10.0
## How hard it kicks the cart it is fired from, in kg*m/s.
@export var recoil := 500.0
## How far around it everything gets hurt when it lands, in metres. 0 for what doesn't blow up.
@export var blast := 0.0
## Stays stuck in whatever it hits, and a rope pulls the two together.
@export var has_rope := false
## A name from effects/sounds.gd.
@export var sound := "cannon"


static func find(kind: String) -> ShellKind:
	return load("res://guns/data/%s.tres" % kind)
