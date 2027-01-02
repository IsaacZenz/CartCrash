class_name BareRun
## What a cart needs to roll down the first hill, for tests that start before there is a run.


static func context() -> RunContext:
	var setup := RunSetup.new()
	setup.casts.blue.append(Crew.PLAYABLE.keys()[0])
	return RunContext.new(setup)
