extends RefCounted
## A whole sitting with Old Jack, at three levels, by somebody who knows what they are doing, and one by somebody who only stands there.

static func run(t: Node, k: Pack) -> void:
	var p: Player = Game.player
	var gate: WorldObject = t.obj("jk_gate")
	for lv: int in [5, 45, 90]:
		k._leave()
		t.fresh(lv)
		if lv == 5: Game.xp["hitpoints"] = float(DB.xp_for(12)); Game.hp = 12
		t.near(gate)
		k.act(gate, "Go-through")
		t.check(k.here(), "through the gate")
		for i: String in ["bronze_axe", "knife", "tinderbox", "hammer"]: Game.give(i)
		t.ticks(14)
		t.check(k._on and k._team.size() == k.HELPERS and k._cold > 900.0, "Jack sits down")
		var had := float(Game.xp.firemaking)
		var began := Game.ticks
		var r := _play(t, k, 1100)
		var took := Game.ticks - began
		print("    level %2d: %d s, %d points, %s Kindling XP an hour" % [lv, took * 0.6, r, Ui.commas(int((float(Game.xp.firemaking) - had) / (took * 0.6) * 3600.0))])
		t.check(k._wait > 0 and took > 200, "he goes in the end, after %d ticks" % took)
		t.check(r >= k.WANT and Game.owns("jk_parcel") and k.flag("jk_wins") == 1, "and there's a parcel, with %d points" % r)
		k.item_act("jk_parcel", t.slot("jk_parcel"), "Open")
		t.check(k.flag("jk_flakes") >= 1, "snowflakes for the shelf")
	Game.flags["jk_flakes"] = 60
	t.check(k.buy(0) and Game.owns("jk_skates") and k.flag("jk_flakes") == 20, "Bridie swaps snowflakes")
	# Everything that can go wrong
	t.ticks(k.REST + 2)
	k._gust = Game.ticks + 9999
	k._fires[0] = {"st": "broken", "fuel": 0}; k._paint(0)
	var o: WorldObject = k._objs[0]
	var mends := int(Game.record.get("jackmend", {}).get("", 0))
	t.check(o.options() == ["Mend"], "a broken brazier wants mending")
	for q: Dictionary in k._team: q.frozen = true; q.thaw = Game.ticks + 60
	t.near(o)
	k.act(o, "Mend")
	t.until(func() -> bool: return k._fires[0].st != "broken", 20)
	t.check(int(Game.record.get("jackmend", {}).get("", 0)) == mends + 1 , "and can be mended")
	for q: Dictionary in k._team: q.frozen = false
	var h: Dictionary = k._team[0]
	h.frozen = true
	h.thaw = Game.ticks + 500
	t.near(h.n)
	k.npc_act(h.n, "Thaw")
	t.check(not h.frozen and Game.record.has("thaw"), "somebody frozen can be thawed")
	# The others keep it going by themselves, slowly.
	k._gust = 0
	var before: float = k._cold
	t.ticks(150)
	t.check(k._cold < before, "the others do their share: %d to %d" % [before, k._cold])
	# Falling over costs nothing.
	var coins := Game.count("coins")
	Game.hp = 1
	p.hurt(9)
	t.ticks(12)
	t.check(not k._on and not k.here() and not p.dying and Game.hp > 1 and Game.count("coins") == coins, "Bridie carries you out, with everything you had")
	k.act(gate, "Go-through")
	t.ticks(16)
	k.act(t.obj("jk_out"), "Climb-out")
	t.ticks(2)
	t.check(not k._on and k._team.is_empty() and Hazard.live.is_empty() and not Game.world.npcs.any(func(n: Npc) -> bool: return n.id in ["jk_helper", "jk_jack"]) and not Game.has("jk_logs"), "leaving clears it all away")
	await t.talk("jk_nan", {"got the tools": 1})
	p.teleport(Vector2i(63, 65))
	t.ticks(2)

static func _play(t: Node, k: Pack, most: int) -> int:
	var p: Player = Game.player
	for i in most:
		if k._wait > 0: break
		var score: int = k._points
		var bad := {}
		for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
		if Game.hp < Game.max_hp() / 2: Game.hp = Game.max_hp()
		if bad.has(p.tile):
			for q in Hazard.around(p.tile, 2, true):
				if not bad.has(q): p.walk_to(q); break
		elif p.activity.is_null() and p.path.is_empty() and p.target == null:
			var frozen: Array = k._team.filter(func(h: Dictionary) -> bool: return h.frozen)
			var need: Array = range(4).filter(func(f: int) -> bool: return k._fires[f].st != "lit")
			if not frozen.is_empty(): p.interact(frozen[0].n, "Thaw")
			elif not need.is_empty(): p.interact(k._objs[need[0]], k._objs[need[0]].options()[0])
			elif Game.count("jk_kindling") >= 1 and Game.count("jk_logs") == 0:
				var l: Array = range(4)
				l.sort_custom(func(a: int, b: int) -> bool: return k._fires[a].fuel < k._fires[b].fuel)
				p.interact(k._objs[l[0]], "Feed")
			elif Game.count("jk_logs") >= 8: k._carve()
			else: p.interact(k._nearest(p.tile), "Chop")
		elif not p.activity.is_null() and Game.count("jk_logs") >= 8 and Game.count("jk_kindling") == 0 and p.model.loop_anim == "chop": p.stop()
		if OS.has_environment("JK") and i % 25 == 0: print(i, " ", p.tile - k.org(), " cold ", int(k._cold), " lit ", k.lit(), " pts ", k._points, " logs ", Game.count("jk_logs"), " kin ", Game.count("jk_kindling"), " tgt ", p.target.id if p.target else "-", " act ", not p.activity.is_null(), " frozen ", k._team.filter(func(h: Dictionary) -> bool: return h.frozen).size())
		Game.energy = 100.0
		t.ticks(1)
		if k._wait > 0: return score
	return k._points

static func shots(t: Node, k: Pack) -> void:
	var gate: WorldObject = null
	for o in Game.world.objects: if o.id == "jk_gate": gate = o
	t.go(gate.tile.x, gate.tile.y + 2, 0, 40, 11)
	await t.snap("j_gate", 1.5)
	k.act(gate, "Go-through")
	await t.snap("j_in", 3.0)
	k._wait = 1
	var c: Vector2i = k.org()
	t.go(c.x + 18, c.y + 21, 0, 50, 19)
	await t.snap("j_sit", 9.0)
	k._fires[0] = {"st": "broken", "fuel": 0}; k._paint(0)
	k._gust = 0
	t.go(c.x + 12, c.y + 11, 0, 48, 14)
	await t.snap("j_fire", 6.0)
