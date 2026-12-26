extends RefCounted
## Tests and pictures for the Runaway Kettle. t is the test script.

static func run(t: Node, k: Pack) -> void:
	var R: GDScript = k.R
	# Her roads: nothing solid on them, and never squeezed.
	for i in R.WAYS.size():
		var a: Array[Vector2i] = R.tiles(i)
		t.check(a.all(func(q: Vector2i) -> bool: return not t.w.is_blocked(q)), "the road to %s is clear" % R.WAYS[i].to)
		t.check(range(a.size() - 1).all(func(q: int) -> bool: return t.w.can_step(a[q], a[q + 1] - a[q])), "and it goes round fences, and not through them")
		t.check(a.size() > 35 and a.size() < 90, "the road to %s is a good length (%d)" % [R.WAYS[i].to, a.size()])
	for level: int in [10, 30, 70, 110]:
		await _alone(t, k, level)
	_left(t, k)
	_chests(t, k)
	k._end()

## Somebody by themselves, doing whatever needs doing most.
static func _alone(t: Node, k: Pack, level: int) -> void:
	t.fresh(level)
	Game.give("oak_logs" if level >= 15 else "normal_logs", 14)
	for g: String in ["helm", "platebody", "platelegs", "shield", "sword"]:
		var it: String = ("iron_" if level < 60 else "cobalt_") + g
		Game.add_item(it)
		Actions.item_action(t.slot(it), "Wield" if g in ["shield", "sword"] else "Wear")
	Game.auto_retaliate = true
	var xp: float = Game.xp.firemaking + Game.xp.smithing + Game.xp.mining + Game.xp.woodcutting + Game.xp.construction
	var been: int = int(Game.record.get("dolly", {}).get("0", 0))
	k.go(0, 0, 10)
	var d: Npc = k.dolly()
	t.check(d != null and not d.attackable(), "Dolly is out, and nobody can fight her")
	t.p.teleport(k.R.FROM + Vector2i(2, 1))
	var n := 0; var fought := 0; var cleared := 0
	while k.on() and k.r.over == "" and n < 900:
		n += 1
		if not is_instance_valid(d): break
		var snib: Array = t.w.npcs.filter(func(q: Npc) -> bool: return q.id == "ra_snib" and not q.dead and q.dist(t.p.tile) < 14)
		var blocks: Array = t.w.npcs.filter(func(q: Npc) -> bool: return k.R.BLOCKS.has(q.id) and not q.dead and q.dist(t.p.tile) < 9)
		var idle: bool = t.p.target == null and t.p.path.is_empty() and not t.p.activity.is_valid()
		# Nobody goes on knocking dents out while she runs out of road or steam.
		if t.p.activity.is_valid() and (k.r.steam > 90.0 or n % 24 == 0 or not snib.is_empty()): t.p.stop(); idle = true
		if idle:
			if not snib.is_empty(): t.p.interact(snib[0], "Attack"); fought += 1
			elif k.r.steam < 45.0: t.p.interact(d, "Stoke" if k.r.steam > 0.0 or k._blocked() else "Push")
			elif not blocks.is_empty(): t.p.interact(blocks[0], blocks[0].def.options[0]); cleared += 1
			elif d.hp < 70: t.p.interact(d, "Mend")
			elif d.dist(t.p.tile) > 4: t.p.interact(d, "Stoke")
		if not t.p.dying: Game.hp = maxi(Game.hp, Game.lvl("hitpoints") / 2)
		if n % 150 == 149: print("  AT %d: you %s, step %d, steam %d, shape %d, blocks %s" % [n, t.p.tile, k.r.i, k.r.steam, d.hp, blocks.map(func(q: Npc) -> String: return "%s %s hp %d dist %d way %d" % [q.id, q.tile, q.hp, q.dist(t.p.tile), t.w.path_to_entity(t.p.tile, q).size()])])
		t.w.tick()
	t.check(k.on() and k.r.over == "won", "alone at level %d she gets there (%s after %d ticks, step %d, steam %d, shape %d, %d fights, %d things moved, %d points)" % [level, k.r.get("over", "gone"), n, k.r.get("i", -1), k.r.get("steam", -1), d.hp if is_instance_valid(d) else -1, fought, cleared, k.r.get("points", 0)])
	t.check(Game.count("ra_chest") > 0, "there's a tea chest for it (%d)" % Game.count("ra_chest"))
	var now: float = Game.xp.firemaking + Game.xp.smithing + Game.xp.mining + Game.xp.woodcutting + Game.xp.construction
	print("  DOLLY level %d: %d ticks, %.0f skill xp, %.0f an hour, lowest shape %d" % [level, n, now - xp, (now - xp) / (n * DB.TICK) * 3600.0, k.r.get("lowest", -1)])
	k._end()
	t.check(t.w.npcs.all(func(q: Npc) -> bool: return not q.id in ["ra_dolly", "ra_snib"] and not k.R.BLOCKS.has(q.id)), "and the road is empty again afterwards")

## Nobody looks after her.
static func _left(t: Node, k: Pack) -> void:
	t.fresh(40)
	k.go(1, 0, 3)
	t.p.teleport(k.R.FROM + Vector2i(2, 1))
	var i := 0
	k.r.raids = []
	for b: Dictionary in k.r.blocks: t.w.remove_npc(b.n)
	k.r.blocks = []
	for n in 260:
		if not k.on(): break
		t.p.teleport(k.dolly().center_tile() + Vector2i(3, 0)) if n % 12 == 0 and not t.w.is_blocked(k.dolly().center_tile() + Vector2i(3, 0)) else null
		Game.hp = 40
		t.w.tick()
		i = k.r.get("i", i)
	t.check(k.on() and k.r.steam <= 0.0 and k.r.i < k.r.tiles.size() - 1, "without wood she goes cold and stops (step %d)" % i)
	t.p.teleport(Vector2i(150, 103))
	t.ticks(140)
	t.check(not k.on(), "and goes on alone when there is nobody about")
	t.check(Game.count("ra_chest") == 0, "for which there is nothing")
	# A message about a road that is not there, or from somebody whose game she is not in, changes nothing.
	var f := Friend.new(); f.number = 9; f.called = "Nobody"
	for v: Array in [["go", 99, 5, 0, 0], ["go", -3, 5, 0, 0], ["at", 5, 5, 5, 5], ["over", 1, 1, 0, 0], ["word", 50, 0, 0, 0], ["do", 9, 99999, 0, 0], ["gone", 0, 0, 0, 0]]: k.heard(f, v[0], v.slice(1))
	t.check(not k.on(), "odd messages do nothing")
	k.go(0, 0, 50)
	k.heard(f, "do", [0, 99999, 0, 0]); t.check(k.r.steam <= 100.0, "nobody can make her hotter than hot")
	k.heard(f, "over", [1, 100, 0, 0]); t.check(k.r.over == "", "nobody else can say it's over")
	f.free()
	k._end()

static func _chests(t: Node, k: Pack) -> void:
	t.fresh(60)
	for c: String in k.R.CUPS + k.R.SET + ["pet_dinky", "ra_chest", "ra_cosy"]: t.check(DB.items.has(c), "%s is a thing" % c)
	seed(5)
	var order: Array[String] = []
	var tries := 0
	while tries < 4000 and not (k.R.CUPS + k.R.SET + ["ra_cosy"]).all(func(c: String) -> bool: return Game.owns(c)):
		tries += 1
		k.open_chest()
		for c: String in k.R.CUPS: if Game.owns(c) and not c in order: order.append(c)
		for i in Game.inv.size(): if Game.inv[i] != null and not Game.inv[i].id in k.R.CUPS + k.R.SET + ["pet_dinky", "ra_cosy"]: Game.inv[i] = null
	t.check(order.size() == 8 and order[-1] == "ra_cup_gold", "eight cups, and the good one last (%d chests for everything)" % tries)
	t.check(Game.owns("ra_cosy"), "and a tea cosy to wear when you have the set")
	print("  DOLLY everything out of the chests in %d" % tries)

static func shots(t: Node, k: Pack) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	Game.auto_retaliate = false
	for g: String in ["ra_cap", "ra_apron", "ra_mitts", "ra_clogs", "ra_cosy"]: Game.add_item(g)
	for g: String in ["ra_cap", "ra_apron", "ra_mitts", "ra_clogs", "ra_cosy"]: Game.equip[DB.items[g].equip.slot] = {"id": g, "n": 1}
	Game.inv_changed.emit(); p.refresh_look() if p.has_method("refresh_look") else null
	for j in 4:
		k.go([1, 0, 2, 4][j], 0, 2)
		var far: int = [1, 14, 20, 30][j]
		p.teleport(k.R.FROM + Vector2i(2, 1))
		var d: Npc = k.dolly()
		for i in 600:
			k.r.steam = 80.0; d.hp = 90
			for b: Dictionary in k.r.blocks: if is_instance_valid(b.n) and not b.n.dead and b.i < far: Game.world.remove_npc(b.n)
			if k.r.i >= far: break
			if i % 6 == 0:
				var q: Array = Hazard.around(d.center_tile(), 3).filter(func(u: Vector2i) -> bool: return d.dist(u) == 1)
				if not q.is_empty(): p.teleport(q[-1])
			w.tick()
		t.go(p.tile.x, p.tile.y, [20.0, 200.0, 60.0, 300.0][j], 30, 13)
		p.interact(d, "Stoke")
		await t.snap("dolly%d" % j, 4.0)
		k._end()
