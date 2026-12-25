extends "res://tests/run_tests.gd"
## Nothing that the mouse is over may be left out by the quicker way of looking.
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; fresh(60); seed(2); var missed := 0; var hits := 0; var tests := 0; var asked := 0; var all := 0; var took := 0; var mean := 0
	var places: Array = [Vector2i(63, 68), Vector2i(76, 200), Vector2i(400, 215), Vector2i(330, 200), Vector2i(100, 24), Vector2i(20, 550), Vector2i(150, 215)]
	for z: Dictionary in w.map.zones: if z.kind == "up" and places.size() < 24: places.append(z.rect.get_center())
	for at: Vector2i in places:
		var t := at; for r in 9: for q: Vector2i in [Vector2i(r, 0), Vector2i(0, r), Vector2i(-r, 0), Vector2i(0, -r)]: if w.is_blocked(t): t = at + q
		p.teleport(t); main.yaw = randf() * 360.0; main.pitch = randf_range(20.0, 70.0); main.zoom = randf_range(6.0, 22.0); await get_tree().process_frame; w.finish_drawing(); w.tick(); await get_tree().process_frame
		var sz := get_viewport().get_visible_rect().size
		for i in 60:
			var m := Vector2(randf() * sz.x, randf() * sz.y); var from: Vector3 = main.cam.project_ray_origin(m); var dir: Vector3 = main.cam.project_ray_normal(m); var few := w.objects_along(from, dir)
			asked += few.size(); all += w.near_objects().size(); tests += 1
			for o in w.near_objects(): if o.pick_box().intersects_ray(from, dir) != null: hits += 1; if not o in few: missed += 1; print("ALONG missed %s at %s from %s" % [o.id, o.tile, p.tile])
			var a := Time.get_ticks_usec(); main.pick(m); took += Time.get_ticks_usec() - a
	print("ALONG %d places, %d looks, %d things under the mouse, %d missed; asked %d of %d; a pick takes %.0f us" % [places.size(), tests, hits, missed, asked, all, float(took) / tests]); get_tree().quit()
