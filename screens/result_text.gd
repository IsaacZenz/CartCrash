class_name ResultText
## What to say when a run is over.

const AGAIN := "Space: shop and rebuild     R: give up and start over     Esc: pause"
const NEXT := "Space: shop, rebuild and face a new rival     R: start over     Esc: pause"


## Who won, in a few words.
static func headline(run: CrashRun) -> String:
	if run.is_won():
		return "You got their Little Guy! + $%d and a token" % run.setup.prize
	if not run.rival.has_little_guy():
		return "Both Little Guys are out"
	return "Both Little Guys held on" if run.player.has_little_guy() else "They got your Little Guy"


## About a fragile part that came through whole, or "".
static func good_news(run: CrashRun) -> String:
	var survivor := run.survivor()
	if not survivor:
		return ""
	return "Your %s made it! + $%d\n" % [survivor.def.name_shown(), survivor.def.survival_bonus]


## About the cash that fell out when your Little Guy came off, or "".
static func bad_news(run: CrashRun) -> String:
	return "Your Little Guy dropped $%d!\n" % run.purse.lost if run.purse.lost > 0 else ""


## Returns the headline, the line under it, and what to press.
static func describe(run: CrashRun, crashed: bool, run_number: int) -> Array[String]:
	if not crashed:
		return ["You missed each other", "", AGAIN]
	if run.is_won():
		var runs := "run" if run_number == 1 else "runs"
		return [headline(run), "It took %d %s." % [run_number, runs], NEXT]
	if not run.rival.has_little_guy():
		return [headline(run), "Nobody wins that one. Run it again.", AGAIN]
	if run.player.has_little_guy():
		return [headline(run), "What's left of your cart goes again.", AGAIN]
	return [headline(run), "He climbs back on. Try again.", AGAIN]
