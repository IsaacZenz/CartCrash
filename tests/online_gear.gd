class_name OnlineGear
## The part of OnlineTest about gear: both sides buy something, and print what
## happens on foot.

const HOST_BUYS := "vacuum"
const FRIEND_BUYS := "crossbow"
## Random parts often drag so badly that the carts never meet. After this many seconds everyone gets
## off anyway, because what happens on foot has to be compared too.
const PATIENCE := 12.0


## Asks for it until the host agrees. A friend also tries to fill the host's slot, which may not work.
static func shop(game: Node) -> void:
	var me: String = game.online.casting.my_person()
	var slots: Dictionary = game.duel.shop.gear
	if slots.has(me):
		return
	if game.online.is_guest():
		game.build.workshop.edit_wanted.emit(["buy_gear", "bat", game.online.casting.roster.person_of(Roster.HOST)])
	var wanted := FRIEND_BUYS if game.online.is_guest() else HOST_BUYS
	game.build.workshop.edit_wanted.emit(["buy_gear", wanted, me])


static func follow(run: CrashRun) -> void:
	run.started.connect(func() -> void: print("GEAR ", run.setup.gear))
	run.started.connect(func() -> void:
		await run.get_tree().create_timer(PATIENCE).timeout
		if is_instance_valid(run) and run.scavenge and run.phase == CrashRun.Phase.RIDE:
			run.start_scavenge())
	run.crowd.knocked.connect(func(who: int, _ragdoll: Ragdoll) -> void: print("KNOCKED ", who))
	run.crowd.geared.connect(func(who: int, what: String) -> void: print("GEARED %d %s" % [who, what]))
	run.crowd.carried.connect(func(who: int, things: Array) -> void:
		if who == 0 and things.size() > 2:
			print("TANK ", things.size()))
