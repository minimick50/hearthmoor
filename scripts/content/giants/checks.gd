extends RefCounted
## Every Big One is called out, fought and shared out, at the right level and by somebody far too young for it.

static func run(t: Node, k: Pack) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	for id: String in k.BIG:
		var d: Dictionary = DB.NPCS[id]
		var lv := int(k.BIG[id].level)
		t.fresh(mini(99, maxi(10, lv - 8)))
		for v: String in ["The Tor", "The Long Halt", "The Slates"]: Game.note("visit", v)
		var tier: String = "iron" if lv < 40 else ("steel" if lv < 60 else ("cobalt" if lv < 80 else ("verdite" if lv < 95 else "sunsteel")))
		for g: String in ["helm", "platebody", "platelegs", "shield", "sword"]:
			Game.add_item(tier + "_" + g)
			Actions.item_action(t.slot(tier + "_" + g), "Wield" if g in ["shield", "sword"] else "Wear")
		Game.give("coins", 100)
		k.call_out(id)
		t.check(k._now == id and w.map.icons.any(func(i: Array) -> bool: return i[0] == "giant"), "%s is shouted about, and on the map" % d.name)
		k._cart()
		t.check(not w.is_blocked(p.tile) and Game.count("coins") == 0, "a cart goes to %s" % k.BIG[id].place)
		t.ticks(2)
		t.check(is_instance_valid(k._boss) and k._team.size() == k.CROWD, "%s is there, and so are %d others" % [d.name, k._team.size()])
		if not is_instance_valid(k._boss): continue
		var n: Npc = k._boss
		t.check(not w.path_to_entity(p.tile, n).is_empty() or n.dist(p.tile) <= 1, "and it can be reached")
		var began := Game.ticks
		var worst := 0
		var eaten := 0
		for i in 1400:
			if not is_instance_valid(n) or n.dead: break
			if Game.hp < Game.max_hp() * 0.45: Game.hp = Game.max_hp(); eaten += 1
			var bad := {}
			for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
			if bad.has(p.tile):
				for q in Hazard.around(p.tile, 3):
					if not bad.has(q) and n.dist(q) > 0: p.walk_to(q); break
			elif p.target != n and p.path.is_empty(): p.interact(n, "Attack")
			var was := Game.hp
			t.ticks(1)
			worst = maxi(worst, was - Game.hp)
		var s: float = k.share()
		print("    %-20s at combat %d: %d s, %d%% of it, worst hit %d of %d, %d refills" % [d.name, Game.combat_level(), (Game.ticks - began) * 0.6, s * 100.0, worst, Game.max_hp(), eaten])
		t.check(n.dead, "%s goes down in the end" % d.name)
		t.check(s > 0.1 and s < 0.95, "the player did a fair part of it: %d%%" % (s * 100.0))
		t.check(Game.has("gi_sack") and Game.record.has("giant"), "and has a sack to show for it")
		t.ticks(14)
		t.check(k._now == "" and not w.npcs.any(func(q: Npc) -> bool: return k.BIG.has(q.id) or q.id == "gi_helper") and not w.map.icons.any(func(i: Array) -> bool: return i[0] == "giant"), "then everybody goes home")
		var coins := Game.free_slots()
		k.item_act("gi_sack", t.slot("gi_sack"), "Open")
		t.check(Game.free_slots() <= coins + 1, "something was in it")
	# Somebody who is only there for the crabs is left alone.
	t.fresh(15)
	k.call_out("gi_crab")
	p.teleport(k._room(k.at("gi_crab")) + Vector2i(-4, 0))
	t.ticks(60)
	t.check(is_instance_valid(k._boss) and Hazard.live.is_empty() and k._boss.target == null, "it leaves people alone who leave it alone")
	k._end()
	# Somebody new, with sandwiches
	t.fresh(3)
	Game.xp["hitpoints"] = float(DB.xp_for(10)); Game.hp = 10
	Game.give("bread", 20)
	k.call_out("gi_bear")
	p.teleport(k._room(k.at("gi_bear")) + Vector2i(-8, 0))
	t.ticks(3)
	t.check(is_instance_valid(k._boss) and int(k._boss.def.max) <= 4, "it goes easy on beginners")
	var h: Dictionary = k._team[0]
	h.tired = 60
	t.near(h.n)
	k.npc_act(h.n, "Feed")
	t.check(int(h.tired) == 0 and Game.count("bread") == 19 and Game.record.has("feed"), "a sandwich, at the right moment")
	for i in 1500:
		if not is_instance_valid(k._boss) or k._boss.dead: break
		Game.hp = Game.max_hp()
		for q: Dictionary in k._team: if int(q.tired) > 0 and i % 20 == 0: t.near(q.n); k.npc_act(q.n, "Feed")
		if k._boss.dist(p.tile) > 9: t.near(h.n)
		t.ticks(1)
	t.check(Game.has("gi_sack"), "even somebody who never hit it gets a share")
	t.ticks(14)
	# Left alone, it goes away. And one comes by itself in time.
	k.call_out("gi_goose")
	p.teleport(Vector2i(20, 20))
	k._left = 2.0
	t.ticks(6)
	t.check(k._now == "" and k.flag("gi_next") > Game.clock, "nobody came, so it left")
	Game.flags["gi_next"] = Game.clock
	p.teleport(Vector2i(63, 65))
	t.ticks(12)
	t.check(k._now != "" and k.open_to(k._now), "and after a while there is another: %s" % k._now)
	k._end()
	await t.talk("gi_nettie", {"What sort": 1})
	Game.hud.auto_choose = 1
	k.npc_act(t.npc("gi_nettie"), "Big-ones")
	Game.hud.auto_choose = -1
	t.check(k._now != "", "Nettie can wake one up")
	var had: String = k._now
	k._end()
	k.npc_act(t.npc("gi_nettie"), "Big-ones")
	t.check(k._now == "", "but not twice in a row")
	Game.hud.close_windows()
	for i in 200: k.open_sack(k.BIG.keys().pick_random())
	t.check(k.BIG.values().any(func(b: Dictionary) -> bool: return Game.owns(b.keep)), "there are things worth keeping in there")
	k.started()
	t.fresh()

static func shots(t: Node, k: Pack) -> void:
	for i in Game.folk.size(): Game.folk[i].gear = Crowd.outfit(Game.folk[i])
	for id: String in OS.get_environment("PART").split(","):
		k.call_out(id)
		var c: Vector2i = k._room(k.at(id))
		t.go(c.x + 1, c.y + 7, 0, 38, 15)
		await t.snap(id, 9.0)
		k._end()
