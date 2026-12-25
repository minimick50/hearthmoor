extends "res://tests/run_tests.gd"
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; fresh(99); Hours.held = 0.45; Weather.held = "fair"; Crowd.clear()
	for t: String in Sfx.TRACKS.keys().slice(0, 14): Sfx.unlocked[t] = true
	Game.house = {"rooms": House.ROOMS.keys(), "built": {"clock": 1, "gramophone": 1, "telescope": 1, "globe": 1}, "used": {}, "at": {"clock": [74, 36, 0], "globe": [73, 35, 0], "telescope": [75, 36, 0], "gramophone": [76, 36, 0]}}; House.refresh()
	p.teleport(Vector2i(74, 39)); w.finish_drawing(); Game.hud.windows.open_plans(); await get_tree().create_timer(1.5).timeout; await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("OUT") + "p.png")
	Game.hud.windows.open_records(); await get_tree().create_timer(0.5).timeout; await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("OUT") + "r.png"); Game.hud.close_windows()
	Game.hud.root.visible = false; p.visible = false; main.set_process(false)
	var c := spot("clock").global_position; main.cam.global_position = c + Vector3(0.9, 1.7, 3.0); main.cam.look_at(c + Vector3(0.9, 1.0, 0)); w.update_roofs(main.cam.global_position)
	await get_tree().create_timer(0.6).timeout; await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("OUT") + "c.png"); get_tree().quit()
