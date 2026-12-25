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
	await until_t(14.0); see("SAME " + same())
	see("clock %d hour %.3f" % [int(Game.clock + Company.clock_off), Hours.real()])
	# the same cow
	var cow := pick_one("cow"); Game.combat_style = 1
	p.interact(cow, "Attack")
	for k in 12:
		await until_t(15.0 + k * 1.5); see(one(cow) + (" | friend hp %d/%d" % [f().hp, f().max_hp] if f() else "") + " my hp %d" % Game.hp)
		if cow.dead and k > 2: break
	await until_t(34.0); see("cow kills %d, on the ground %s" % [int(Game.kills.get("cow", 0)), w.ground_items.map(func(g: GroundItem) -> String: return g.id)])
	# food and money
	p.stop(); p.teleport(Vector2i(48, 97) if who == "a" else Vector2i(49, 97))
	if who == "b": Game.hp = 5; Game.stats_changed.emit()
	if who == "a": Game.give("coins", 500); Game.give("bread", 3)
	await until_t(36.5); see("friend hp %d, coins %d bread %d" % [f().hp, Game.count("coins"), Game.count("bread")])
	if who == "a": Company.feed(f(), Company.food()); Company.give(f(), slot_of("coins"), 120)
	await until_t(39.0); see("after: my hp %d, friend hp %d, coins %d bread %d" % [Game.hp, f().hp, Game.count("coins"), Game.count("bread")])
	# a tree and a fire
	var tree: WorldObject = w.marked.filter(func(o: WorldObject) -> bool: return o.id == "tree" and o.dist(Vector2i(48, 97)) < 30)[0]
	if who == "b": tree.deplete(30); w.spawn_fire(p.tile + Vector2i(0, 1), 60)
	await until_t(41.0); see("tree %d empty %s, fires %d" % [tree.mark, tree.depleted, w.objects.filter(func(o: WorldObject) -> bool: return o.id == "fire" and o.dist(p.tile) < 6).size()])
	# somebody who attacks by himself
	fresh(20); Game.hp = Game.max_hp()
	var wolf := pick_one(OS.get_environment("BEAST") if OS.get_environment("BEAST") != "" else "wolf")
	p.teleport(wolf.tile + (Vector2i(8, 0) if who == "a" else Vector2i(2, 0)))
	Game.auto_retaliate = false
	for k in 6: await until_t(43.0 + k * 1.5); see(one(wolf) + " my hp %d friend hp %d" % [Game.hp, f().hp if f() else -1])
	Game.auto_retaliate = true
	if who == "a": p.interact(wolf, "Attack")
	for k in 8:
		await until_t(53.0 + k * 1.5); see(one(wolf) + " my hp %d friend hp %d" % [Game.hp, f().hp if f() else -1])
		if wolf.dead: break
	await until_t(66.0); see("kills %s" % [Game.kills])
	if who == "b": t.leave()
	await until_t(69.0); see("end: %s friends %d on %s crowd %d, borrowed %d" % [t.state, t.friends.size(), Company.on, Crowd.out.size(), w.npcs.filter(func(n: Npc) -> bool: return n.borrowed).size()])
	get_tree().quit()
