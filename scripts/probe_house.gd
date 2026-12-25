extends "res://tests/run_tests.gd"
## Pictures of named places. WHERE = "name|dx|dz|zoom|pitch;..." from the middle of the zone.
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	main.begin(); main.title_spin = false; fresh(60); Hours.held = 0.32; Weather.held = "fair"; Game.hud.show_game_ui(false)
	for q: String in DB.QUESTS: Game.quests[q] = 100
	if OS.get_environment("TIER") != "":
		Game.house = House.fresh(); Game.house.rooms = House.ROOMS.keys()
		for pid: String in House.SPOTS: var rows: Array = House.BUILDS[House.SPOTS[pid][0]]; Game.house.built[pid] = mini(int(OS.get_environment("TIER")), rows.size())
		House.refresh()
	w.refresh_conditions(); var n := 0; var out := OS.get_environment("OUT")
	for s: String in OS.get_environment("WHERE").split(";"):
		var a := s.split("|"); var at := Vector2i(int(a[1]), int(a[2]))
		if a[0] != "": for z: Dictionary in w.map.zones: if z.name == a[0]: at += z.rect.get_center(); break
		p.teleport(at); main.zoom = float(a[3]); main.pitch = float(a[4]); main.yaw = float(a[5]) if a.size() > 5 else 15.0
		await get_tree().process_frame; w.finish_drawing(); await get_tree().create_timer(2.5 if n else 3.5).timeout; w.finish_drawing(); await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/r_%02d.png" % [out, n]); n += 1
	get_tree().quit()
