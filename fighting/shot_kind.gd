class_name ShotKind
extends Resource
## Something that flies through the air at people. One file per kind in fighting/shots, and the
## file name is its name.

const FOLDER := "res://fighting/shots/%s.tres"

static var _loaded := {}

@export var title := ""
## Metres per second along the ground.
@export var speed := 8.0
## How fast it falls, in m/s per second. 0 flies straight.
@export var gravity := 0.0
## Above 0, it follows the ground at this height in metres instead of falling, so it can be jumped over.
@export var hugs_ground := 0.0
## How close to someone counts as a hit, in metres from their middle line.
@export var girth := 0.35
@export var power := 0.5
@export var push := 3.0
## Seconds until it is gone.
@export var life := 3.0
## Stays lying around after it lands or hits someone.
@export var stays := false
## The sounds of firing it, from Sounds.
@export var sound := "swish"
## Builds the model, pointing towards -Z.
@export var look: Script


static func find(kind: String) -> ShotKind:
	if not _loaded.has(kind):
		_loaded[kind] = load(FOLDER % kind)
	return _loaded[kind]
