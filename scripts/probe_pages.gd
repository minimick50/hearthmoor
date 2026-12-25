extends "res://tests/run_tests.gd"
func run() -> void:
	w = main.world
	p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true)
	main.begin(); main.title_spin = false
	var out := OS.get_environment("OUT"); DirAccess.make_dir_recursive_absolute(out)
	fresh(60)
	for i: Array in [["head", "steel_helm"], ["body", "steel_platebody"], ["legs", "steel_platelegs"], ["weapon", "steel_sword"], ["shield", "steel_shield"]]: Game.equip[i[0]] = {"id": i[1], "qty": 1}
	Game.equip_changed.emit(); Game.inv_changed.emit()
	p.teleport(Vector2i(66, 82)); main.yaw = 0.0; Hours.held = 0.3; Weather.held = "fair"
	Game.prayer_points = 60.0; Game.active_prayers["ward_melee"] = true; Game.active_prayers["titan_might"] = true; Game.active_prayers["mystic_lore"] = true; Game.prayers_changed.emit()
	for k in 3: w.tick()
	await get_tree().create_timer(1.3).timeout
	for t: String in ["prayer", "inv", "combat", "stats", "quests", "worn", "magic", "settings"]:
		Game.hud.show_tab(t); await get_tree().create_timer(0.35).timeout; await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().get_region(Rect2i(960, 0, 320, 460)).save_png("%s/%s.png" % [out, t])
	Game.active_prayers.erase("mystic_lore")
	var win := Game.hud.windows
	var shots := {"bank": func() -> void: Game.hud.open_bank(), "shop": func() -> void: Game.hud.open_shop(DB.SHOPS.keys()[0]), "peg": func() -> void: Game.hud.open_exchange(), "beasts": func() -> void: win.open_beasts(), "knacks": func() -> void: win.open_knacks(), "rank": func() -> void: win.open_rankings(""), "quest": func() -> void: win.open_quest("king"), "tasks": func() -> void: win.open_tasks("vale"), "music": func() -> void: win.open_music(), "ship": func() -> void: Game.hud.open_shipyard(), "port": func() -> void: Game.hud.open_port("saltwhistle"), "map": func() -> void: win.open_map("land"), "next": func() -> void: win.open_next(), "day": func() -> void: win.open_day(), "settings": func() -> void: win.open_settings()}
	for k: String in shots:
		if OS.get_environment("ONLY") == "pages": break
		Game.hud.close_windows(); shots[k].call(); await get_tree().create_timer(0.5).timeout; await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/w_%s.png" % [out, k])
	get_tree().quit()
