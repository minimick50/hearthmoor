extends "res://tests/run_tests.gd"
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; fresh(40)
	for at: Vector2i in [Vector2i(63, 68), Vector2i(76, 200), Vector2i(40, 45)]:
		p.teleport(at); for i in 90: await get_tree().process_frame
		var sz := get_viewport().get_visible_rect().size; var tot := 0; var worst := 0; var n := 0; var names := {}
		for y in 12: for x in 16:
			var m := Vector2((x + 0.5) / 16.0 * sz.x, (y + 0.5) / 12.0 * sz.y); var a := Time.get_ticks_usec(); var r: Dictionary = main.pick(m); var us := Time.get_ticks_usec() - a; tot += us; worst = maxi(worst, us); n += 1
			names["%d,%d" % [x, y]] = r.ents.map(func(e: Entity) -> String: return "%s@%s" % [e.id, e.tile])
		var a2 := Time.get_ticks_usec(); for i in 50: w.near_objects()
		var no := (Time.get_ticks_usec() - a2) / 50.0; a2 = Time.get_ticks_usec(); for i in 50: main.menu_for(sz / 2.0)
		print("PICK at %s: mean %.0f us, worst %d, near_objects %.0f us for %d, a menu %.0f us, sum %s" % [at, float(tot) / n, worst, no, w.near_objects().size(), (Time.get_ticks_usec() - a2) / 50.0, str(names).md5_text().left(8)])
	get_tree().quit()
