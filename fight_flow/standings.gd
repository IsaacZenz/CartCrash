class_name Standings
## How a run turned out, worked out from what is left of the two carts.


## The team that knocked out the other Little Guy and kept its own, or "" for nobody. Losing both counts
## for nobody.
static func winner(run: CrashRun) -> String:
	if run.blue.has_little_guy() == run.red.has_little_guy():
		return ""
	return Teams.BLUE if run.blue.has_little_guy() else Teams.RED


## The part that pays for coming through the crash whole, or null. Only the one that pays best counts, or
## a cart full of gnomes would beat winning.
static func survivor(cart: Cart) -> CartPart:
	var best: CartPart = null
	for part in cart.parts:
		if part.attached and part.def.survival_bonus > (best.def.survival_bonus if best else 0):
			best = part
	return best


## Who is still aboard and how many parts are left, in a few words. Every computer should say the same.
static func outcome(run: CrashRun) -> String:
	return "blue: %s %d parts, red: %s %d parts, got %s" % [
		"in" if run.blue.has_little_guy() else "out", run.blue.attached_count(),
		"in" if run.red.has_little_guy() else "out", run.red.attached_count(),
		Materials.words(run.crowd.earned.blue)]
