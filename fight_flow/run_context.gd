class_name RunContext
extends RefCounted
## What belongs to one run and to no other. CrashRun makes it from the RunSetup and hands it to
## everything that needs it, so two runs can exist at once without changing each other.

var patches: Patches


func _init(setup: RunSetup) -> void:
	patches = Patches.new(Level.new(setup.beaten), not setup.versus.is_empty())
