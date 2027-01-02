class_name ResultText
## What to say when a run is over.

const AGAIN := "Space: shop and rebuild     R: give up and start over     Esc: pause"
const BOSS := "Space: shop, rebuild and move on to %s     R: start over     Esc: pause"
const PARTY := "Space: go to the award ceremony!     Esc: pause"
const NEXT := "Space: shop, rebuild and face a new rival     R: start over     Esc: pause"


## Who won, in a few words.
static func headline(run: CrashRun) -> String:
	if run.is_won():
		var what := "You beat the boss!" if Level.new(run.setup.beaten).is_boss else "You got their Little Guy!"
		return "%s + $%d and a token" % [what, run.setup.prize]
	if not run.theirs().has_little_guy():
		return "Both Little Guys are out"
	return "Both Little Guys held on" if run.mine().has_little_guy() else "They got your Little Guy"


## About a fragile part that came through whole, or "".
static func good_news(run: CrashRun) -> String:
	var survivor := Standings.survivor(run.mine())
	if not survivor:
		return ""
	return "Your %s made it! + $%d\n" % [survivor.def.name_shown(), survivor.def.survival_bonus]


## About the cash that fell out when your Little Guy came off, or "".
static func bad_news(run: CrashRun) -> String:
	var news := "Your Little Guy dropped $%d!\n" % run.purse.lost if run.purse.lost > 0 else ""
	return news + ("You owe the farmer $%d.\n" % run.course.paid if run.course.paid else "")


## Returns the headline, the line under it, and what to press.
static func describe(run: CrashRun, crashed: bool, run_number: int) -> Array[String]:
	if not crashed:
		return ["You missed each other", "", AGAIN]
	if run.is_won():
		var level := Level.new(run.setup.beaten)
		var runs := "run" if run_number == 1 else "runs"
		var after := NEXT if not level.is_boss else BOSS % Level.new(level.number + 1).place.title
		if level.is_final():
			after = PARTY
		return [headline(run), _praise(level) + "It took %d %s." % [run_number, runs], after]
	if not run.theirs().has_little_guy():
		return [headline(run), "Nobody wins that one. Run it again.", AGAIN]
	if run.mine().has_little_guy():
		return [headline(run), "What's left of your cart goes again.", AGAIN]
	return [headline(run), "He climbs back on. Try again.", AGAIN]


static func _praise(level: Level) -> String:
	if level.is_final():
		return "That was the last boss. You beat the game! "
	return "%s is yours! " % level.place.title if level.is_boss else ""
