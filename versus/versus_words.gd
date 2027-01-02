class_name VersusWords
## What the screen says in a versus duel. Everything comes from the run, so both computers can say it.


## Returns the big line, the small one above the rest, and the details, for before a ride. `ready` has the
## people who pressed Space.
static func before(run: CrashRun, ready: Array[String]) -> Array[String]:
	if not has_friend(run):
		return ["Waiting for your friend", "", "They choose “Join a game” and need your code. Press O to copy it."]
	var news := ""
	var friend := name_of(Teams.other(Teams.mine))
	if friend.to_lower() in ready:
		news = "%s is ready." % friend
	elif ready:
		news = "You are ready. Waiting for %s." % friend
	elif not run.setup.versus.can_choose:
		news = "Same carts again, dents and all, until a Little Guy comes off."
	var carts: Dictionary = run.setup.versus.carts
	var about := "First to %d     Your %s against %s's %s" % [Bout.WINS,
		ReadyCarts.NAMES[carts[Teams.mine]], friend, ReadyCarts.NAMES[carts[Teams.other(Teams.mine)]]]
	return [score_line(run.setup.versus.score), about, news]


static func keys_before(run: CrashRun, ready: Array[String]) -> String:
	var keys: Array[String] = []
	if has_friend(run) and name_of(Teams.mine).to_lower() not in ready:
		keys.append("Space: ready")
	if run.setup.versus.can_choose:
		keys.append("B: another cart")
	keys.append("A and D: steer     S: brake")
	if run.mine().triggers.all():
		keys.append("1: " + run.mine().triggers.all()[0].def.trigger.to_lower())
	return KeyHints.GAP.join(keys)


## The same three lines for after it.
static func after(run: CrashRun, crashed: bool) -> Array[String]:
	var score := Bout.score_after(run)
	var champion := Bout.champion(score)
	if champion:
		var big := "You win the duel!" if champion == Teams.mine else "%s wins the duel" % name_of(champion)
		return [big, headline(run, crashed), score_line(score)]
	return [headline(run, crashed), "", score_line(score)]


static func headline(run: CrashRun, crashed: bool) -> String:
	if not crashed:
		return "You missed each other"
	var friend := name_of(Teams.other(Teams.mine))
	match Standings.winner(run):
		"":
			return "Both Little Guys held on" if run.mine().has_little_guy() else "Both Little Guys are out"
		Teams.mine:
			return "You got %s's Little Guy!" % friend
	return "%s got your Little Guy" % friend


static func score_line(score: Dictionary) -> String:
	var other := Teams.other(Teams.mine)
	return "You %d : %d %s" % [score[Teams.mine], score[other], name_of(other)]


static func has_friend(run: CrashRun) -> bool:
	return not run.setup.casts[Teams.RED].is_empty()


## Whoever drives for this team.
static func name_of(team: String) -> String:
	return Crew.casts[team][0].capitalize() if Crew.casts[team] else "The computer"
