extends "res://tests/run_tests.gd"
## Every pack's own checks, but with somebody who has exactly what each quest asks for, and nothing else. What they're told they can't do is written down.
var cut := {}
var was := {}
func least(q: String, into: Dictionary) -> void:
	var n: Dictionary = DB.QUESTS[q].get("needs", {})
	for s: String in n.get("skills", {}): into[s] = maxi(int(into.get(s, 1)), int(n.skills[s]))
	into["_c"] = maxi(int(into.get("_c", 3)), int(n.get("combat", 3)))
	for r: String in n.get("quests", []) + n.get("also", []): if DB.QUESTS.has(r): least(r, into)
func poll() -> void:
	for q: String in cut.keys(): if int(Game.quests.get(q, 0)) <= 0 or int(Game.quests.get(q, 0)) >= 100: cut.erase(q)
	if cut.is_empty() and not was.is_empty() and not Game.quests.values().any(func(v: Variant) -> bool: return int(v) in range(1, 100)):
		for s: String in was: Game.xp[s] = maxf(float(Game.xp[s]), was[s])
		was = {}; Game.hp = Game.max_hp()
	for q: String in Game.quests:
		if int(Game.quests[q]) <= 0 or int(Game.quests[q]) >= 100 or cut.has(q): continue
		if was.is_empty(): was = Game.xp.duplicate()
		cut[q] = true; var l := {}; least(q, l)
		for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(int(l.get(s, 1)))) if int(l.get(s, 1)) > 1 else 0.0
		l["_c"] = maxi(l._c, int(OS.get_environment("CB")))
		var c := 1
		while c < 120:
			for s: String in ["attack", "strength", "defence", "hitpoints"]: Game.xp[s] = maxf(Game.xp[s], float(DB.xp_for(maxi(c, 10) if s == "hitpoints" else c)))
			if Game.combat_level() >= l._c: break
			c += 1
		Game.hp = Game.max_hp(); print("Q %s: Renown %d, %s" % [q, Game.combat_level(), l])
func now() -> String:
	var l: Array = []
	for q: String in Game.quests: if int(Game.quests[q]) in range(1, 100): l.append("%s %d" % [q, Game.quests[q]])
	return ",".join(l)
func ticks(n: int) -> void: poll(); super(n)
var told := {}
func near(e: Entity) -> void:
	poll()
	if e != null and now() != "":
		var far := int(e.def.get("far", 1)); var a := w.path_to_entity(p.tile, e, far); var from := "from where they were"
		if a.is_empty() or e.dist(a[-1]) > maxi(1, far): a = w.path_to_entity(start_for(e.tile), e, far); from = "from the nearest way in"
		var bad := {}
		for t: Vector2i in a:
			for n in w.npcs:
				if n is Adventurer or not n.def.has("aggro") or int(n.def.aggro) <= 0 or n.dead or n.max_hp <= 0 or n.def.has("work") or not n.present() or n.temp: continue
				if int(n.def.level) <= Game.combat_level() * 1.5 + 4: continue
				if maxi(absi(n.spawn.x - t.x), absi(n.spawn.y - t.y)) <= int(n.def.aggro): bad["%s %d" % [n.id, n.def.level]] = true
		if not bad.is_empty():
			var k := "%s|%s" % [now().get_slice(" ", 0), bad.keys()]
			if not told.has(k): told[k] = true; print("D [%s] at Renown %d, %d steps %s to %s %s: %s" % [now(), Game.combat_level(), a.size(), from, e.id, e.tile, bad.keys()])
	super(e)
func talk(id: String, picks: Dictionary) -> void: poll(); await super(id, picks); poll()
func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else: failed.append(what); print("F [%s] %s | %s" % [now(), what, log_lines.slice(-2)])
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.new_game(); Game.hud.show_game_ui(true); main.begin(); main.playing = false; Weather.held = "fair"
	Game.message.connect(func(t: String, _c: Color) -> void:
		log_lines.append(t)
		if "You need level" in t or "not ready for" in t or "still need" in t: print("N [%s] %s" % [now(), t]))
	Game.quests_changed.connect(poll)
	for k: String in OS.get_environment("DO").split(","): print("P ", k); await test_packs(k)
	print("END"); get_tree().quit()
