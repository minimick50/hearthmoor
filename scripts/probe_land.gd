extends "res://tests/run_tests.gd"
## AT= MODE=list|shots PART PARTS OUT HOUR=0.45 ONLY=3,7 : pictures of every named part of the open air.
func run() -> void:
	w = main.world; p = w.player
	var out := OS.get_environment("OUT"); var part := int(OS.get_environment("PART")); var parts := maxi(1, int(OS.get_environment("PARTS"))); var only := OS.get_environment("ONLY")
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false
	Weather.held = "fair"; Hours.held = float(OS.get_environment("HOUR")); Game.hud.root.visible = false
	var l: Array = w.map.areas.filter(func(a: Dictionary) -> bool: return a.name != "" and a.rect.position.y < MapData.SURFACE_H and a.rect.get_area() < 9000)
	if OS.get_environment("MODE") == "list":
		for i in l.size(): print("LAND %d %s %s" % [i, l[i].name, l[i].rect])
		get_tree().quit(); return
	DirAccess.make_dir_recursive_absolute(out)
	# AT="124,206;300,60" : these tiles instead of the named parts.
	if OS.get_environment("AT") != "":
		l = []
		for a: String in OS.get_environment("AT").split(";"): var q := a.split(","); l.append({"name": a, "rect": Rect2i(int(q[0]), int(q[1]), 1, 1)})
	for q: String in DB.SKILLS: Game.xp[q] = float(DB.xp_for(DB.TOP))
	for i in l.size():
		if only != "" and not str(i) in only.split(","): continue
		if only == "" and i % parts != part: continue
		var mid: Vector2i = l[i].rect.get_center(); var c := mid; var ok := not w.is_blocked(mid)
		for r in range(1, 20): for y in range(-r, r + 1): for x in range(-r, r + 1): if not ok and maxi(absi(x), absi(y)) == r and not w.is_blocked(mid + Vector2i(x, y)): c = mid + Vector2i(x, y); ok = true
		for n in w.npcs: n.target = null
		p.stop(); p.dying = false; p.stunned = 0; p.busy = 0; Game.hp = 9999; p.teleport(c); main.yaw = float(OS.get_environment("YAW")) if OS.get_environment("YAW") != "" else 30.0; main.pitch = float(OS.get_environment("PITCH")) if OS.get_environment("PITCH") != "" else 30.0; main.zoom = float(OS.get_environment("ZOOM")) if OS.get_environment("ZOOM") != "" else 23.0
		await get_tree().process_frame
		w.finish_drawing()
		for k in 6: await get_tree().process_frame; w.finish_drawing(); Game.hp = 9999
		await get_tree().create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/land_%03d.jpg" % [out, i], 0.9)
	get_tree().quit()
