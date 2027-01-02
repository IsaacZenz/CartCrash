class_name RunContext
extends RefCounted
## What belongs to one run and to no other. CrashRun makes it from the RunSetup and hands it to
## everything that needs it, so two runs can exist at once without changing each other.

var ground: Ground
var patches: Patches
var crew: Crew


func _init(setup: RunSetup) -> void:
	ground = Ground.new(Level.new(setup.beaten), not setup.versus.is_empty())
	patches = Patches.new(ground)
	crew = Crew.new(setup)
