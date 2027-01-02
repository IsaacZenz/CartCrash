class_name VersusWords
## What the screen says in a versus match. Everything comes from the run, so every computer can say it.


## Returns the big line, the small one above the rest, and the details, for just before a ride.
static func before(run: CrashRun) -> Array[String]:
	var news := ""
	if run.setup.versus.draws >= Bout.DRAWS:
		news = "%d draws in a row, so both Little Guys sit looser now." % run.setup.versus.draws
	return [score_line(run.setup.versus.score), "Round %d     First to %d" % [run.setup.versus.round, Bout.WINS], news]


## The same three lines for after it.
static func after(run: CrashRun, crashed: bool) -> Array[String]:
	var score := Bout.score_after(run)
	var earned := "You took home: %s" % Materials.words(run.crowd.earned[Teams.mine])
	if not crashed:
		return ["You missed each other", "", "That one doesn't count."]
	var champion := Bout.champion(score)
	if champion:
		var big := "You win the match!" if champion == Teams.mine else "%s the match" % _win(champion)
		return [big, headline(run), score_line(score)]
	return [headline(run), earned, score_line(score)]


static func headline(run: CrashRun) -> String:
	var are_both_out := not run.blue.has_little_guy() and not run.red.has_little_guy()
	match Standings.winner(run):
		"":
			return "Both Little Guys fell at once" if are_both_out else "Both Little Guys held on"
		Teams.mine:
			return "Yours fell last, so you win the round!" if are_both_out else "You got their Little Guy!"
	return "Theirs fell last, so they win the round" if are_both_out else "They got your Little Guy"


static func score_line(score: Dictionary) -> String:
	var other := Teams.other(Teams.mine)
	return "You %d : %d %s" % [score[Teams.mine], score[other], name_of(other)]


## What you do on the cart, and with which keys.
static func job(run: CrashRun) -> String:
	var keys: Array[String] = ["A and D: steer     S: brake"]
	if run.my_seat != Crew.DRIVER:
		var is_gunner := run.mine().swivel.is_manned_by(run.my_seat)
		keys = ["A and D: swing your platform" if is_gunner else "A and D: lean"]
	return KeyHints.GAP.join(keys)


## Everyone on this team, such as "Hank and June".
static func name_of(team: String) -> String:
	return names(Crew.casts[team])


static func names(cast: Array) -> String:
	var all := cast.filter(func(person: String) -> bool: return person != "").map(func(person: String) -> String:
		return person.capitalize())
	if all.is_empty():
		return "Nobody"
	var last: String = all.pop_back()
	return "%s and %s" % [", ".join(all), last] if all else last


static func _win(team: String) -> String:
	return name_of(team) + (" win" if Crew.seats_of(Crew.casts[team]).size() > 1 else " wins")
