extends RefCounted
## Checks and pictures for the Far Water.

static func aboard(t: Node, hull := 4) -> void:
	Game.boat.hull = hull
	Game.boat.sail = mini(3, hull)
	Game.boat.hook = mini(3, hull)
	Game.boat.port = "saltwhistle"
	Game.world.boat.rebuild()
	Game.world.boat.moor()
	Game.aboard = false
	Sailing.board("saltwhistle")
	Game.world.open_sea()

static func put(at: Vector2i) -> void:
	var b: Boat = Game.world.boat
	b.halt()
	b.at = Vector2(at) + Vector2(0.5, 0.5)
	b.was = b.at
	b.tile = at
	Game.player.tile = at

static func run(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var b: Boat = w.boat
	var R: GDScript = preload("rows.gd")
	# People
	for n: String in k.PEOPLE:
		var who: Npc = t.npc(n)
		t.check(who != null and not w.is_blocked(who.tile), "%s stands on open ground" % n)
		t.near(who)
		t.check(who.dist(t.p.tile) <= 1, "%s can be reached" % n)
	# The quest, from the start
	t.fresh(1)
	await t.talk("marrable", {})
	t.check(not Quest.started("anchors"), "the captain wants a sailor")
	t.fresh(70)
	Game.boat.hull = 3
	await t.talk("marrable", {"took them": 1})
	t.check(Quest.at("anchors", 1), "Something Underneath begins")
	aboard(t)
	for r: Array in R.ROPES:
		var o: WorldObject = w.objects.filter(func(q: WorldObject) -> bool: return q.id == "loose_rope" and q.data.rope == r[0])[0]
		put(o.tile + Vector2i(8, 0) if w.sea_open(o.tile + Vector2i(8, 0)) else Sailing.berth("saltwhistle"))
		t.p.interact(o, "Haul-up")
		t.until(func() -> bool: return r[0] in Game.flags.get("ropes", []), 260)
		t.check(r[0] in Game.flags.get("ropes", []), "haul up %s" % r[0])
	t.check(Quest.at("anchors", 2), "three ropes tell a story")
	Sailing.dock("saltwhistle")
	await t.talk("marrable", {})
	Game.give("steel_bar", 14); Game.give("oak_plank", 2)
	for i: String in ["great_anchor", "deck_gun"]:
		for r in DB.recipes: if r.out == i: Actions.produce(r, 1)
		t.ticks(12)
		if not Game.has(i): Game.give(i)
	k.item_act("deck_gun", 0, "Fit")
	t.check(k.flag("gun") == 1 and not Game.has("deck_gun"), "the gun is fitted")
	await t.talk("marrable", {})
	t.check(Quest.at("anchors", 4), "the captain marks the chart")
	# The fight: a player who steers out of the marks wins. Somebody who sits still gets hurt.
	var pool: WorldObject = t.obj("whirlpool")
	aboard(t)
	put(R.POOL + Vector2i(14, 0))
	t.p.interact(pool, "Lower-anchor")
	t.until(func() -> bool: return k.fighting(), 60)
	t.check(k.fighting() and not Game.has("great_anchor"), "something takes the anchor")
	Game.inv.fill(null)
	Game.hp = 70
	t.ticks(30)
	t.check(Game.hp < 70, "sitting still hurts: %d of 70 left" % Game.hp)
	Game.inv.fill(null)
	Game.give("cannonball", 160)
	Game.give("shark", 12)
	Game.hp = 70
	var began := Game.ticks
	var ate := 0
	var shots := 160
	for i in 1500:
		if not k.fighting() or t.p.dying: break
		steer(k, b)
		if Game.hp < 40 and Game.has("shark") and t.p.eat_cd == 0: Actions.item_action(t.slot("shark"), "Eat"); ate += 1
		t.ticks(1)
	print("    Old Ninefingers: %d ticks, %d cannonballs, %d grinners, %d health left" % [Game.ticks - began, shots - Game.count("cannonball"), ate, Game.hp])
	t.check(Quest.at("anchors", 5) and int(Game.kills.get("ninefingers", 0)) == 1, "Old Ninefingers goes back to her nest")
	Sailing.leave()
	t.p.teleport(Sailing.land("saltwhistle"))
	await t.talk("marrable", {})
	t.check(Quest.done("anchors"), "Something Underneath is finished")
	# A second fight, and leaving it
	aboard(t)
	put(R.POOL + Vector2i(6, 0))
	t.p.interact(pool, "Lower-anchor")
	t.until(func() -> bool: return k.fighting(), 30)
	t.check(k.fighting(), "she fights again when asked")
	put(R.POOL + Vector2i(40, 0))
	t.ticks(2)
	t.check(not k.fighting() and Hazard.live.is_empty() and not w.npcs.any(func(n: Npc) -> bool: return n.id == "nine_arm"), "sailing away ends it")
	# Trawling
	t.fresh(90)
	aboard(t)
	Game.give("trawl_net")
	Game.flags["crew"] = ["posy"]
	for s: String in R.SHOALS:
		put(Vector2i(R.SHOALS[s].home[0], R.SHOALS[s].home[1]))
		t.ticks(2)
		var o: WorldObject = k._shoals.get(s)
		t.check(is_instance_valid(o), "a %s shoal is up" % s)
		var before: int = k._hold_free()
		var from := Game.ticks
		for i in 260:
			o = k._shoals.get(s)
			if is_instance_valid(o) and not t.p.activity.is_valid() and b.way.is_empty(): t.p.interact(o, "Trawl")
			t.ticks(1)
			if k._hold_free() < 8: k._unload()
		t.check(int(Game.record.get("trawl", {}).get(s, 0)) > 12, "trawl %s: %d hauls in %d ticks" % [s, int(Game.record.get("trawl", {}).get(s, 0)), Game.ticks - from])
		t.check(before > 0, "the hold is emptied")
	k._stow("raw_bluefin")
	var held := 0
	for i: Variant in Game.bank: if i != null and i.id == "raw_bluefin": held = int(i.qty)
	Sailing.dock("saltwhistle")
	t.ticks(2)
	var now := 0
	for i: Variant in Game.bank: if i != null and i.id == "raw_bluefin": now = int(i.qty)
	t.check(now > held and not Game.flags.has("hold"), "the catch goes to Left Luggage when the boat ties up")
	# Crew
	t.fresh(80)
	Game.boat.hull = 4
	Game.flags["crew"] = []
	Game.give("coins", 60000)
	for c: String in R.CREW: await t.talk("crew_" + c, {"hired": 1})
	t.check(Game.flags.crew.size() == 3, "three bunks on a brig: %s" % [Game.flags.crew])
	t.check(not t.npc("crew_posy").present() and t.npc("crew_dunmore").present(), "crew who are aboard aren't ashore")
	# Flotsam
	aboard(t)
	k._drift_in = 0
	put(Vector2i(150, 124))
	t.p.walk_to(Vector2i(250, 124))
	t.until(func() -> bool: return is_instance_valid(k._drift), 40)
	t.check(is_instance_valid(k._drift), "something floats by")
	if is_instance_valid(k._drift):
		var f: WorldObject = k._drift
		var x: float = Game.xp.sailing
		t.p.interact(f, "Haul-in")
		t.until(func() -> bool: return Game.xp.sailing > x + 20.0, 40)
		t.check(Game.xp.sailing > x + 20.0 and not is_instance_valid(k._drift), "and comes aboard")
	Sailing.dock("saltwhistle")
	Game.flags.erase("crew")

## What a careful player does: out of the marks, round in a circle, and shoot the nearest arm.
static func steer(k: Pack, b: Boat) -> void:
	var w: World = Game.world
	if not is_instance_valid(k._aim) or k._aim.dead:
		var l: Array = k._foes.filter(func(n: Variant) -> bool: return is_instance_valid(n) and not n.dead)
		if is_instance_valid(k._head) and not k._head.dead: l.append(k._head)
		l.sort_custom(func(m: Npc, n: Npc) -> bool: return m.dist(b.tile) < n.dist(b.tile))
		if not l.is_empty(): Game.player.interact(l[0], "Attack")
	var bad := func(at: Vector2i) -> bool: return Hazard.live.any(func(h: Dictionary) -> bool: return at in h.tiles)
	if bad.call(b.tile):
		var best := b.tile
		var least := INF
		for j in range(-6, 7): for i in range(-6, 7):
			var q := b.tile + Vector2i(i, j)
			if w.sea_open(q) and not bad.call(q) and Vector2(i, j).length() < least and Vector2(q).distance_to(k.pool()) < 20.0: least = Vector2(i, j).length(); best = q
		if b.way.is_empty() or bad.call(Vector2i(b.way[-1].floor())): Game.player.walk_to(best)

static func shots(k: Pack, t: Node) -> void:
	Game.flags["gun"] = 1
	Game.flags["anchors_seen"] = 1
	Game.quests["anchors"] = 100
	Game.xp.sailing = float(DB.xp_for(90)); Game.xp.ranged = float(DB.xp_for(80))
	t.go(70, 113, 0, 45, 11)
	await t.snap("captain", 2.0)
	aboard(t)
	Game.give("cannonball", 99)
	put(preload("rows.gd").POOL + Vector2i(9, 3))
	await t.snap("pool", 2.5)
	k._lower()
	await t.snap("arms", 3.5)
	k._left = 0
	for f: Npc in k._foes: f.die()
	await t.snap("head", 5.0)
	k._aim = k._head
	await t.snap("ink", 5.0)
	k._end("")
	put(Vector2i(282, 116))
	Game.give("trawl_net")
	k.tick()
	for s: String in k._shoals: put(k._shoals[s].tile + Vector2i(4, -1))
	await t.snap("shoal", 3.0)
	Game.hud.windows.open_map("sea")
	Game.hud.windows.win.get_child(0)
	await t.snap("chart", 0.4)
	Game.hud.close_windows()
	Sailing.leave()
