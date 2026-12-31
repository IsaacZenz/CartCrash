class_name PartDef
extends Resource
## One kind of part. Each file in parts/data is one of these, and can be edited in Godot.

enum Role { STRUCTURE, WHEEL, RIDER }

@export var role := Role.STRUCTURE
## Metres.
@export var size := Vector3.ONE
## Kilograms.
@export var mass := 10.0
## How hard a push its join holds without wearing, in kg*m/s.
@export var strength := 300.0
@export var color := Color.WHITE
## What it is made of: a name from shared/finishes.gd.
@export var finish := "plain"
## The script in parts/looks that builds the model.
@export var look: Script
## The free part that replaces this one when a cart can't roll without it.
@export var basic_version := ""
## Decks stay straight when hit. Everything else gets knocked crooked.
@export var stays_straight := false
## Painted in the owner's color instead of its own.
@export var uses_trim_color := false

@export_group("Wheels")
@export var grip := 1.0
@export var wobble := 0.0

@export_group("Riders")
@export var body_scale := 1.0
