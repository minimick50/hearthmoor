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
		for i: String in ["shears", "knife"]: Game.give(i)
		t.ticks(14)
		t.check(k._on and k._team.size() == k.HELPERS and k._left > 100 and is_instance_valid(k._jack), "Jack sits down")
		var had := float(Game.xp.crafting)
		var began := Game.ticks
		var r := _play(t, k, 1300)
		var took := Game.ticks - began
		print("    level %2d: %d s, %d points, %s Handcraft XP an hour" % [lv, took * 0.6, r, Ui.commas(int((float(Game.xp.crafting) - had) / (took * 0.6) * 3600.0))])
		t.check(k._wait > 0 and took > 200, "he goes in the end, after %d ticks" % took)
		t.check(r >= k.WANT and Game.owns("jk_parcel") and k.flag("jk_wins") == 1, "and there's a parcel, with %d points" % r)
		k.item_act("jk_parcel", t.slot("jk_parcel"), "Open")
		t.check(k.flag("jk_flakes") >= 1, "snowflakes for the shelf")
	Game.flags["jk_flakes"] = 60
	t.check(k.buy(0) and Game.owns("jk_skates") and k.flag("jk_flakes") == 20, "Bridie swaps snowflakes")
	# Everything that can go wrong
	t.ticks(k.REST + 2)
	k._gust = Game.ticks + 9999
	k._frames[0].st = "snapped"; k._paint(0)
	var o: WorldObject = k._objs[0]
	var mends := int(Game.record.get("jackmend", {}).get("", 0))
	t.check(o.options() == ["Carve-a-needle"], "a frame with a snapped needle wants another")
	for q: Dictionary in k._team: q.frozen = true; q.thaw = Game.ticks + 60
	t.near(o)
	k.act(o, "Carve-a-needle")
	t.until(func() -> bool: return k._frames[0].st != "snapped", 20)
	t.check(int(Game.record.get("jackmend", {}).get("", 0)) == mends + 1 , "and gets one")
	for q: Dictionary in k._team: q.frozen = false
	var h: Dictionary = k._team[0]
	h.frozen = true
	h.thaw = Game.ticks + 500
	t.near(h.n)
	k.npc_act(h.n, "Wrap-up")
	t.check(not h.frozen and Game.record.has("thaw"), "somebody frozen can be wrapped up")
	# The others keep it going by themselves, slowly.
	k._gust = 0
	k._left = k.STITCHES
	var before: int = k._left
	for i in 44: Game.hp = Game.max_hp(); t.ticks(5)
	t.check(k._left < before, "the others do their share: %d stitches left, and then %d" % [before, k._left])
	# The wrong colour, stitches that run, and the buttons.
	for q: Dictionary in k._team: q.frozen = true; q.thaw = Game.ticks + 400
	k._gust = Game.ticks + 9999
	for f: Dictionary in k._frames: f.st = "knit"
	k._frames[1].st = "knit"; k._frames[1].want = 2; k._paint(1); Game.inv.fill(null); Game.give("shears"); Game.give("knife"); Game.give("jk_logs", 3)
	t.near(k._objs[1]); var left_: int = k._left; k.act(k._objs[1], "Knit"); t.ticks(6)
	t.check(k._left == left_ and Game.count("jk_logs") == 3 and "moss" in t.log_lines[-1], "a frame only takes the colour it asks for")
	k._frames[1].st = "loose"; k._frames[1].t = 0; k._paint(1); p.stop(); t.ticks(17)
	t.check(k._left == left_ + 2, "dropped stitches run")
	k.act(k._objs[1], "Pick-up-the-stitches"); t.until(func() -> bool: return k._frames[1].st == "knit", 12); t.check(k._frames[1].st == "knit", "until somebody picks them up")
	k._left = 1; Game.give("jk_moss"); k.act(k._objs[1], "Knit"); t.until(func() -> bool: return k.sewing(), 12)
	t.check(k.sewing() and k._found().size() == k.BUTTONS and k._worn == 4, "then Bridie throws the buttons")
	k.act(k._found()[0], "Pick-up"); t.check(k._holding and k._found().size() == k.BUTTONS - 1, "one at a time")
	t.near(k._jack); k.npc_act(k._jack, "Sew-on-a-button"); t.until(func() -> bool: return not k._holding, 12); t.check(k._buttons == k.BUTTONS - 1, "and sews one on")
	k._buttons = 0; t.ticks(2); t.check(k._wait > 0 and not k.running(), "and that's that")
	t.ticks(k.REST + 2); k._gust = Game.ticks + 9999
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
	t.check(not k._on and k._team.is_empty() and Hazard.live.is_empty() and not Game.world.npcs.any(func(n: Npc) -> bool: return n.id in ["jk_helper", "jk_jack"]) and not Game.has("jk_logs") and k._found().is_empty(), "leaving clears it all away")
	await t.talk("jk_nan", {"got the tools": 1})
	p.teleport(Vector2i(63, 65))
	t.ticks(2)

## Somebody who looks at what the frames want before they go for the wool.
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
			var need: Array = range(4).filter(func(f: int) -> bool: return k._frames[f].st != "knit")
			var can: Array = range(4).filter(func(f: int) -> bool: return Game.count(k.WOOL[int(k._frames[f].want)]) > 0)
			if k.sewing():
				if k._holding: p.interact(k._jack, "Sew-on-a-button")
				elif not k._found().is_empty(): p.interact(k._found()[0], "Pick-up")
			elif not frozen.is_empty(): p.interact(frozen[0].n, "Wrap-up")
			elif not need.is_empty(): p.interact(k._objs[need[0]], k._objs[need[0]].options()[0])
			elif not can.is_empty(): p.interact(k._objs[can[0]], "Knit")
			else: p.interact(k._sheep(int(k._frames[0].want)), "Shear")
		elif not p.activity.is_null() and p.face_target is WorldObject and p.face_target.id == "jk_roots" and Game.count(k.WOOL[int(p.face_target.data.k)]) >= 10: p.stop()
		Game.energy = 100.0
		t.ticks(1)
		if k._wait > 0: return maxi(score, k._points)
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
	k._frames[0].st = "loose"; k._paint(0); k._left = 50
	k._gust = 0
	t.go(c.x + 12, c.y + 11, 0, 48, 14)
	await t.snap("j_frame", 6.0)
	k._left = 1; k._stitch(1)
	t.go(c.x + 18, c.y + 20, 0, 40, 13)
	await t.snap("j_buttons", 5.0)
