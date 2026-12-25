extends "res://tests/run_tests.gd"
## Every crop in the garden beds, half grown and ready. Pictures in OUT.
func run() -> void:
	var out := OS.get_environment("OUT"); w = main.world; p = w.player; DirAccess.make_dir_recursive_absolute(out)
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(false); main.begin(); main.title_spin = false; Hours.held = 0.32; Weather.held = "fair"
	var beds: Array = w.of("patch"); var ks: Array = DB.CROPS.keys(); print("BEDS ", beds.size())
	var near: Array = beds.duplicate(); var at: Vector2i = beds[0].tile; near.sort_custom(func(a: Entity, b: Entity) -> bool: return a.dist(at) < b.dist(at))
	for shot in 6:
		p.model.visible = false; var b: WorldObject = beds[[0, 1, 3, 0, 1, 3][shot]]; p.teleport(b.tile + Vector2i(0, 2)); main.zoom = 3.4; main.pitch = 42.0; main.yaw = 15.0
		for q: WorldObject in beds:
			var d := Farming.bed(q.data.pid); Game.patches[q.data.pid] = d; d.weeds = 0
			for i in 3: var id: String = ks[(shot * 3 + i) % ks.size()]; d.rows[i] = {"s": id, "at": Game.clock - 100000.0}
			q.refresh_patch()
		await get_tree().process_frame; w.finish_drawing(); for i in 10: await get_tree().process_frame
		main.focus = b.position; await get_tree().create_timer(0.8).timeout; await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%d.png" % [out, shot])
	get_tree().quit()
