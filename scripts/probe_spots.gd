extends "res://tests/run_tests.gd"
## SPOTS="name:x,z,yaw,hour[,pitch,zoom,flags];..." FLAGS: ui shows the interface
func run() -> void:
	w = main.world
	p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true)
	main.begin()
	main.title_spin = false
	var out := OS.get_environment("OUT")
	DirAccess.make_dir_recursive_absolute(out)
	fresh(60)
	for i: Array in [["head", "steel_helm"], ["body", "steel_platebody"], ["legs", "steel_platelegs"], ["weapon", "steel_sword"], ["shield", "steel_shield"]]: Game.equip[i[0]] = {"id": i[1], "qty": 1}
	Game.equip_changed.emit(); Game.inv_changed.emit()
	if OS.get_environment("SETUP") != "":
		for pk in Packs.all: if pk.id == "hearth": pk.call("show_all", int(OS.get_environment("SETUP")))
	if OS.get_environment("EMBERS") != "": Packs.named("embers").call("show_all", float(OS.get_environment("EMBERS")))
	if OS.get_environment("MOTHS") != "": Game.quests["moths"] = 100; Game.equip["shield"] = {"id": "hand_lantern", "qty": 1}; for i: String in ["moon_hood", "moon_shirt", "moon_skirt", "moon_slippers", "moth_cloak"]: Game.equip[DB.items[i].equip.slot] = {"id": i, "qty": 1}
	if OS.get_environment("MOTHS") != "": Game.equip.erase("weapon"); Game.equip_changed.emit(); p.refresh_gear()
	for s: String in OS.get_environment("SPOTS").split(";", false):
		var nm := s.get_slice(":", 0)
		var a := s.get_slice(":", 1).split(",")
		p.teleport(Vector2i(int(a[0]), int(a[1])))
		p.visible = a.size() < 7 or a[6] != "x"
		main.yaw = float(a[2])
		Hours.held = float(a[3])
		Weather.held = a[7] if a.size() > 7 else "fair"
		if a.size() > 4: main.pitch = float(a[4]); main.zoom = float(a[5])
		for k in 3: w.tick()
		await get_tree().create_timer(1.3).timeout
		if a.size() < 7 or a[6] != "ui": Game.hud.root.visible = false
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, nm])
		Game.hud.root.visible = true
	get_tree().quit()
