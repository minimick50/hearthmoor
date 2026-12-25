extends "res://tests/run_tests.gd"
## An hour of each kind of animal, done the way it's meant to be: put things out, sit down, see who comes, tidy up. TREATS=1 puts out what they like.
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.playing = false; Crowd.clear(); Hours.held = 0.4; Weather.held = "fair"
	var part := int(OS.get_environment("PART")); var parts := int(OS.get_environment("PARTS")); var j := -1
	var ids: Array = Hunter.PREY.keys().filter(func(q: String) -> bool: return Hunter.PREY[q].trap != "" and w.npcs.any(func(n: Npc) -> bool: return n.id == q)); ids.sort_custom(func(a: String, b: String) -> bool: return int(Hunter.PREY[a].level) < int(Hunter.PREY[b].level))
	for id: String in ids:
		var q: Dictionary = Hunter.PREY[id]
		for up: int in [1, 15]:
			j += 1
			if j % parts != part: continue
			fresh(mini(99, int(q.level) + up)); seed(3)
			for z: String in DB.QUESTS: Game.quests[z] = 100
			var lv := Game.lvl("hunter"); var k: String = q.trap; var beasts: Array = w.npcs.filter(func(n: Npc) -> bool: return n.id == id)
			var best := Vector2i.ZERO; var most := -1
			for n: Npc in beasts: var c := beasts.filter(func(m: Npc) -> bool: return m.dist(n.spawn) < 8).size(); if c > most: most = c; best = n.spawn
			var sites: Array = w.objects.filter(func(o: WorldObject) -> bool: return o.id == "trap_" + k and beasts.any(func(n: Npc) -> bool: return n.dist(o.tile) <= Hunter.RANGE)) if k in ["log", "net"] else []
			if k in ["log", "net"]:
				if sites.is_empty(): print("COAX %s: no %s near them" % [id, k]); continue
				best = sites[0].tile
			for i in 4: Game.give("bird_snare" if k == "snare" else "box_trap")
			Game.give("tinderbox")
			p.teleport(best); if w.is_blocked(p.tile): near(beasts[0])
			var t0 := Game.ticks; var x0 := float(Game.xp.hunter); var got := 0; var treats := 0
			var spots: Array = []
			for r in range(0, 6): for z in range(-r, r + 1): for x in range(-r, r + 1):
				var t := best + Vector2i(x, z)
				if maxi(absi(x), absi(z)) == r and not w.is_blocked(t) and w.object_at(t) == null and w.map.flat[w.map.idx(t.x, t.y)] == 0 and spots.all(func(s: Vector2i) -> bool: return absi(s.x - t.x) + absi(s.y - t.y) >= 2): spots.append(t)
			var go := func(cond: Callable, n: int) -> void:
				for i in n: if not cond.call(): w.tick()
			while Game.ticks - t0 < 1500:
				w.tick(); Game.hp = Game.max_hp(); var full: Array = Hunter.active_traps().filter(func(o: WorldObject) -> bool: return o.trap == "full")
				if not full.is_empty():
					for o: WorldObject in full:
						var had := float(Game.xp.hunter); p.interact(o, o.options()[0]); go.call(func() -> bool: return float(Game.xp.hunter) > had, 40)
						if float(Game.xp.hunter) > had: got += 1
					for i in Game.INV_SIZE: if Game.inv[i] != null and not Game.inv[i].id in ["bird_snare", "box_trap", "tinderbox"]: Game.inv[i] = null
				for o: WorldObject in Hunter.active_traps().filter(func(o: WorldObject) -> bool: return o.trap == "down"):
					if k == "log": Game.give("oak_logs")
					elif k == "net": Game.give("bucket_water")
					p.interact(o, o.options()[0]); go.call(func() -> bool: return not is_instance_valid(o) or o.trap != "down", 25)
				if Hunter.active_traps().size() < Hunter.limit():
					var n0 := Hunter.active_traps().size()
					if k in ["log", "net"]:
						if k == "log": Game.give("oak_logs")
						else: Game.give("bucket_water")
						var free: Array = sites.filter(func(o: WorldObject) -> bool: return o.trap == "")
						if not free.is_empty(): p.interact(free[0], free[0].options()[0]); go.call(func() -> bool: return Hunter.active_traps().size() > n0, 40)
					else:
						if slot("bird_snare" if k == "snare" else "box_trap") < 0: Game.give("bird_snare" if k == "snare" else "box_trap")
						var free2: Array = spots.filter(func(t: Vector2i) -> bool: return w.object_at(t) == null)
						if not free2.is_empty(): p.walk_to(free2[0]); go.call(func() -> bool: return p.tile == free2[0], 30); Hunter.lay(slot("bird_snare" if k == "snare" else "box_trap"), k); go.call(func() -> bool: return Hunter.active_traps().size() > n0, 12); ticks(2)
				if OS.get_environment("TREATS") == "1":
					for o: WorldObject in Hunter.active_traps(): if o.trap == "set" and str(o.data.get("treat", "")) == "": Game.give(Hunter.LIKES.get(id, "bread")); Hunter.treat(o, Hunter.LIKES.get(id, "bread")); treats += 1; ticks(1)
				if Hunter.active_traps().size() >= Hunter.limit() or k in ["log", "net"]: go.call(func() -> bool: return Hunter.active_traps().any(func(o: WorldObject) -> bool: return o.trap != "set"), 40)
				else: ticks(1)
			for o in Hunter.active_traps(): Hunter.clear(o, true)
			var h := (Game.ticks - t0) * DB.TICK / 3600.0
			print("COAX %2d %-18s at %2d: %4.0f an hour, %5.1fk XP an hour, %d animals, %d sites, %d at once" % [q.level, id, lv, got / h, (float(Game.xp.hunter) - x0) / h / 1000.0, most, sites.size(), Hunter.limit()])
	get_tree().quit()
