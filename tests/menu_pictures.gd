class_name MenuPictures
extends PretendBuilder
## Takes pictures of every menu and pop-up, to look at.
## xvfb-run godot --resolution 1920x1080 --fixed-fps 60 -- --menu-pictures=front --shots=/tmp/pictures
## `front` is what you see before a game, and `shops` is what there is on the hilltop.

var _which: String


static func from_command_line(game: Node) -> MenuPictures:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--menu-pictures="):
			var test := MenuPictures.new(game)
			test._which = arg.get_slice("=", 1)
			return test
	return null


func _ready() -> void:
	seed(6)
	_game.duel.rng.seed = 6
	await _wait(5)
	if _which == "front":
		RenderingServer.render_loop_enabled = false
		await _show_front()
	else:
		await _show_shops()
		await _show_slips()
	get_tree().quit()


func _show_front() -> void:
	var door: FrontDoor = _game.door
	_game.go_home()
	await _wait(20)
	await _shoot("start")
	door.menu._show_address()
	door.menu.say("Nobody answers at that address")
	await _shoot("join")
	door.menu.open()
	door.menu._open_saves(SaveSlot.SOLO)
	await _shoot("saves")
	door.menu.visible = false
	door.picker.open()
	door.picker.invite.offer("code")
	door.picker.say("Waiting for friends. Send them the code.")
	await _wait(20)
	await _shoot("person")
	door.picker.visible = false
	_game.begin_run()
	await _wait(10)
	_game.pause.open()
	await _shoot("pause")
	_game.pause.close()
	door.panel.toggle()
	await _shoot("online")
	door.panel.offer("code")
	door.panel.say("Waiting for friends. Send them the code.")
	await _shoot("online_hosting")
	_game.online.meeting.host_at_home()
	await _shoot("online_home")
	door.panel.close()
	_game.online.host()
	_game.open_build()
	await _wait(10)
	await _shoot("hosting_workshop")


func _show_shops() -> void:
	_game.duel.shop.pile = {"cash": 120, "wood": 23, "metal": 10}
	for item: String in ["top_hat", "viking_helmet", "wizard_hat", "burger", "halo"]:
		Wardrobe.mine.owned[item] = true
	_game.open_build()
	# Only long enough to take the little pictures.
	get_viewport().disable_3d = true
	await _wait(400)
	get_viewport().disable_3d = false
	RenderingServer.render_loop_enabled = false
	_shop()._panel.open()
	await _wait(5)
	await _shoot("scrap_shop")
	_shop()._panel._tabs.open(_shop()._panel._branches[4])
	await _wait(5)
	await _shoot("scrap_shop_building")
	_shop()._panel.close()
	_shop()._gear_corner.panel.open()
	await _wait(5)
	await _shoot("gear_shop")
	_shop()._gear_corner.panel.close()
	_shop()._corner._open_wardrobe()
	await _wait(60)
	await _shoot("wardrobe")
	await _key(KEY_ESCAPE)


func _show_slips() -> void:
	var prompt := _shop()._seller._prompt
	await _look(Vector3(2.7, 0, 2.2), Workshop.STAND + Vector3(0, 0.3, 0))
	_shop()._seller.set_process(false)
	prompt.offer(["fridge"] as Array[String], {"metal": 6, "electrical": 2})
	prompt.visible = true
	await _shoot("sell")
	prompt.visible = false
	await _look(LeverCorner.PLACE + Vector3(0, 0, 1.5), LeverCorner.PLACE + Vector3.UP * 0.5)
	await _shoot("lever")
	await _key(KEY_E)
	await _wait(50)
	await _shoot("countdown")
	await _key(KEY_E)
	await _wait(240)
	var prize := Prize.new()
	prize.item = "wizard_hat"
	_shop()._corner._card.show_fortune("You have the heart of a lion. Please give it back.", prize)
	await _shoot("fortune")
