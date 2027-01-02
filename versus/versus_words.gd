class_name VersusWords
## What the screen says in a versus match. Everything comes from the run, so every computer can say it.


## Returns the big line, the small one above the rest, and the details, for just before a ride.
static func before(run: CrashRun) -> Array[String]:
	var versus := run.setup.versus
	var news := ""
	if versus.draws >= Bout.DRAWS:
		news = "Nobody fell for %d rounds, so both Little Guys sit looser now." % versus.draws
	return [_score_line(run, versus.score), "Round %d     First to %d" % [versus.round, Bout.WINS], news]


## The same three lines for after it.
static func after(run: CrashRun, crashed: bool) -> Array[String]:
	var score := Bout.score_after(run)
	var earned := "You took home: %s" % Materials.words(run.crowd.earned[Teams.mine])
	if not crashed:
		return ["You missed each other", "", "That one doesn't count."]
	var champion := Bout.champion(score)
	if champion:
		var big := "You win the match!" if champion == Teams.mine else "%s the match" % _win(run, champion)
		return [big, headline(run), _score_line(run, score)]
	return [headline(run), earned, _score_line(run, score)]


static func headline(run: CrashRun) -> String:
	match Standings.winner(run):
		"":
			return "Both Little Guys held on" if run.blue.has_little_guy() else "Both Little Guys fell, so nobody wins"
		Teams.mine:
			return "You got their Little Guy!"
	return "They got your Little Guy"


static func _score_line(run: CrashRun, score: Dictionary) -> String:
	var other := Teams.other(Teams.mine)
	return "You %d : %d %s" % [score[Teams.mine], score[other], name_of(run, other)]


## What you do on the cart, and with which keys.
static func job(run: CrashRun) -> String:
	var keys: Array[String] = ["A and D: steer     S: brake"]
	if run.my_seat != Crew.DRIVER:
		var is_gunner := run.mine().swivel.is_manned_by(run.my_seat)
		keys = ["A and D: swing your platform" if is_gunner else "A and D: lean"]
	return KeyHints.GAP.join(keys)


## Everyone on this team, such as "Hank and June".
static func name_of(run: CrashRun, team: String) -> String:
	return names(run.context.crew.casts[team])


static func names(cast: Array) -> String:
	var all := cast.filter(func(person: String) -> bool: return person != "").map(func(person: String) -> String:
		return person.capitalize())
	if all.is_empty():
		return "Nobody"
	var last: String = all.pop_back()
	return "%s and %s" % [", ".join(all), last] if all else last


static func _win(run: CrashRun, team: String) -> String:
	return name_of(run, team) + (" win" if Crew.seats_of(run.context.crew.casts[team]).size() > 1 else " wins")
