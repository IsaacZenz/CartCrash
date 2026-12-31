class_name ResultText
## What to say when a run is over.

const AGAIN := "Space: patch up and rebuild     R: give up and start over     Esc: quit"
const NEXT := "Space: patch up, rebuild and face a new rival     R: start over     Esc: quit"


## Returns the headline, the line under it, and what to press.
static func describe(run: CrashRun, crashed: bool, run_number: int) -> Array[String]:
	if not crashed:
		return ["You missed each other", "", AGAIN]
	if run.is_won():
		var runs := "run" if run_number == 1 else "runs"
		return ["You got their Little Guy!", "It took %d %s." % [run_number, runs], NEXT]
	if not run.rival.has_little_guy():
		return ["Both Little Guys are out", "Nobody wins that one. Run it again.", AGAIN]
	if run.player.has_little_guy():
		return ["Both Little Guys held on", "What's left of your cart goes again.", AGAIN]
	return ["They got your Little Guy", "He climbs back on. Try again.", AGAIN]
