extends "res://tests/run_tests.gd"
## Several hours of play in a few minutes, going from place to place. Whatever only ever grows is a leak.
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.playing = false; main.title_spin = false; fresh(70)
	Crowd.start()
	var rng := RandomNumberGenerator.new(); rng.seed = 7 + int(OS.get_environment("PART"))
	var spots: Array = []
	for n in w.npcs: if n.attackable() and n.tile.y < MapData.SURFACE_H and int(n.def.get("level", 99)) < 60 and not n is Adventurer: spots.append(n.tile)
	var began := Time.get_ticks_msec(); var t := 0
	while Time.get_ticks_msec() - began < 200000:
		var at: Vector2i = spots[rng.randi_range(0, spots.size() - 1)]
		if w.is_blocked(at): continue
		p.teleport(at)
		for i in 250:
			t += 1
			Game.hp = Game.max_hp(); w.tick()
			if i % 25 == 0:
				var o := w.near_objects(); var l := w.about()
				if rng.randf() < 0.5 and not l.is_empty(): var n: Npc = l[rng.randi_range(0, l.size() - 1)]; if n.attackable(): p.interact(n, "Attack")
				elif not o.is_empty(): var q: WorldObject = o[rng.randi_range(0, o.size() - 1)]; var op := q.options(); if not op.is_empty(): p.interact(q, op[0])
				Game.hud.close_windows()
			if i % 50 == 0: await get_tree().process_frame
		if Game.free_slots() < 4: for i in range(8, Game.inv.size()): Game.inv[i] = null
		if t % 5000 == 0:
			print("SOAK tick %d objects %d nodes %d orphans %d res %d mem %.0f MB | npcs %d things %d on the ground %d timers %d flags %d record %d save %d" % [t, Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), OS.get_static_memory_usage() / 1048576.0, w.npcs.size(), w.objects.size(), w.ground_items.size(), w.timers.size(), Game.flags.size(), Game.record.size(), JSON.stringify(Game.to_dict()).length()])
	print("SOAK done, %d ticks, %.1f hours" % [t, t * DB.TICK / 3600.0])
	get_tree().quit()
