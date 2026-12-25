extends "res://tests/run_tests.gd"
var who := ""
func secs(s: float) -> void: await get_tree().create_timer(s).timeout
func now_t() -> float: return Time.get_unix_time_from_system() - float(OS.get_environment("T0"))
func until_t(t: float) -> void: await secs(maxf(0.05, t - now_t()))
func see(what: String) -> void: print("SEE %05.1f %s %s" % [now_t(), who, what])
func f() -> Friend: return Together.one.friends.values()[0] if not Together.one.friends.is_empty() else null
func one(n: Npc) -> String: return "%s#%d at %s hp %d/%d %s aims at %s kept by %d mine %d" % [n.id, n.mark, n.tile, n.hp, n.max_hp, "DEAD" if n.dead else "up", "me" if n.target == p else (str(n.target.def.name) if n.target != null else "-"), Company.keeper(n), n.mine]
func same() -> String:
	var l: Array = w.npcs.filter(func(n: Npc) -> bool: return n.mark >= 0 and not n is Adventurer and n.awake and Company._there(n, 1) and Company._there(n, 2)); l.sort_custom(func(a: Npc, b: Npc) -> bool: return a.mark < b.mark)
	return "%d creatures " % l.size() + JSON.stringify(l.map(func(n: Npc) -> Array: return [n.mark, n.tile.x, n.tile.y, n.hp]))
func slot_of(id: String) -> int:
	for i in Game.INV_SIZE: if Game.inv[i] != null and Game.inv[i].id == id: return i
	return -1
func pick_one(id: String) -> Npc:
	var l: Array = w.npcs.filter(func(n: Npc) -> bool: return n.id == id and not n.dead and n.mark >= 0); l.sort_custom(func(a: Npc, b: Npc) -> bool: return a.mark < b.mark); return l[0]
func run() -> void:
	who = OS.get_environment("WHO"); w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	fresh(int(OS.get_environment("LEVEL")) if OS.get_environment("LEVEL") != "" else 20); Game.player_name = {"a": "Marigold", "b": "Tamsin"}[who]
	Game.crowd_size = "Normal"; Game.hud.show_game_ui(true); main.begin(); main.title_spin = false
	var t := Together.one; Weather.held = ""
	Game.message.connect(func(m: String, _c: Color) -> void: if "give" in m or "kill" in m.to_lower() or "friend" in m or "rare" in m or "room" in m: see("SAID " + m))
	p.teleport(Vector2i(48, 97) if who == "a" else Vector2i(50, 96)); Game.auto_retaliate = true
	if who == "a": t.code = "K7WQ9P"; t._begin("new")
	await until_t(7.0)
	see("crowd before %d" % Crowd.out.size())
	if who == "b": t.join("k7wq9p")
	await until_t(9.0); see("in %s co %s number %d friends %d crowd %d" % [t.state, Company.on, Company.me, t.friends.size(), Crowd.out.size()])
	# Round the world together for five minutes: fighting, dropping, talking, being knocked out, and once each leaving and coming back.
	var rng := RandomNumberGenerator.new(); rng.seed = 11
	var spots := [Vector2i(48, 97), Vector2i(20, 22), Vector2i(104, 28), Vector2i(60, 14), Vector2i(74, 36), Vector2i(30, 60), Vector2i(212, 176), Vector2i(66, 286), Vector2i(410, 78), Vector2i(48, 97)]
	var at := 14.0; var round_ := 0
	while at < 300.0:
		var s: Vector2i = spots[round_ % spots.size()]; round_ += 1
		await until_t(at); Game.hp = Game.max_hp(); p.stop(); p.teleport(s + (Vector2i.ZERO if who == "a" else Vector2i(1, 1)))
		for k in 8:
			await until_t(at + 1.5 + k * 1.6)
			var l: Array = w.about().filter(func(n: Npc) -> bool: return n.attackable() and not n.dead and not n is Adventurer and n.dist(p.tile) < 14 and int(n.def.get("level", 99)) < 40)
			Game.hp = Game.max_hp()
			if not l.is_empty() and k < 6: p.interact(l[rng.randi_range(0, l.size() - 1)], "Attack")
			else: p.stop()
		await until_t(at + 16.0); p.stop()
		await until_t(at + 18.0); see("SAME " + same()); see("here %d friends %d crowd %d borrowed %d objects %d hp %d" % [round_, t.friends.size(), Crowd.out.size(), w.npcs.filter(func(n: Npc) -> bool: return n.borrowed).size(), Performance.get_monitor(Performance.OBJECT_COUNT), Game.hp])
		if round_ == 5 and who == "b": t.leave()
		if round_ == 6 and who == "b": t.join("k7wq9p")
		at += 20.0
	see("LONGDONE"); get_tree().quit()
