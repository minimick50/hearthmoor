extends "res://tests/run_tests.gd"
func run() -> void:
	w = main.world
	p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true)
	main.begin(); main.title_spin = false
	var out := OS.get_environment("OUT"); DirAccess.make_dir_recursive_absolute(out)
	fresh(60); Hours.held = 0.35; Weather.held = "fair"
	Game.flags["handy"] = {"carver": 1200, "breadknife": 6500}
	p.teleport(Vector2i(63, 64)); main.pitch = 22.0; main.zoom = 4.2
	var k := 0
	for q: Array in [["steel_sword", "steel_shield", "steel"], ["verdite_battleaxe", "", "verdite"], ["sunsteel_greatsword", "", "sunsteel"], ["bronze_dagger", "bronze_shield", "bronze"], ["cobalt_sword", "cobalt_shield", "cobalt"], ["tr_steel_dart", "steel_shield", "steel"]]:
		Game.equip = {"weapon": {"id": q[0], "qty": 40}, "head": {"id": q[2] + "_helm", "qty": 1}, "body": {"id": q[2] + "_platebody", "qty": 1}, "legs": {"id": q[2] + "_platelegs", "qty": 1}}
		if q[1] != "": Game.equip["shield"] = {"id": q[1], "qty": 1}
		Hours.held = 0.6 if q[2] == "cobalt" else (0.8 if q[2] == "verdite" else 0.35)
		Game.combat_style = k % 4
		Game.equip_changed.emit(); Game.stats_changed.emit(); p.refresh_gear(); main.yaw = 20.0; p.model.rotation.y = 0.0
		Game.hud.show_tab("combat" if k % 2 == 0 else "worn")
		for i in 3: w.tick()
		await get_tree().create_timer(0.9).timeout; await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/g%d.png" % [out, k])
		k += 1
	get_tree().quit()
