extends RefCounted
## Checks for the Unders. A simulated player of the right level works out every puzzle and fights every boss.
const R := preload("res://scripts/content/delves/rows.gd")
const Tricks := preload("res://scripts/content/delves/tricks.gd")
const Bosses := preload("res://scripts/content/delves/bosses.gd")

static func run(t: Node, pack: Pack) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.check(R.ALL.size() == 18 and R.ALL[0].lv == 15 and R.ALL[-1].lv == 100, "eighteen dungeons from 15 to 100")
	for i in R.ALL.size(): t.check(int(R.ALL[i].lv) == 15 + i * 5, "one every five levels: %d" % R.ALL[i].lv)
	var only := OS.get_environment("DELVE")
	for d in R.ALL:
		var lv: int = d.lv
		if only != "" and not str(lv) in only.split(","): continue
		ready(t, lv)
		if lv == 100: for e in R.ALL: if e.lv < 80: Game.flags["dl_%d" % e.lv] = 1
		var way: WorldObject = t.obj("dl_in_%d" % lv)
		t.near(way)
		t.check(way.dist(p.tile) <= 1, "%s: the way in can be reached" % d.name)
		pack.enter(lv)
		t.check(R.which(p.tile) == lv and not w.is_blocked(p.tile), "%s: you can go in" % d.name)
		t.check(reaches(p.tile, R.at(lv, 1, 5)), "%s: there is a way to the puzzle" % d.name)
		if lv != 100: t.check(w.is_blocked(R.gate(lv)) and not reaches(p.tile, R.middle(lv) + Vector2i(0, 3)), "%s: the door is shut" % d.name)
		var most := 0
		solve(t, lv)
		t.check(Tricks.done() and not w.is_blocked(R.gate(lv)), "%s: the puzzle opens the door" % d.name)
		t.check(reaches(R.at(lv, 10, 5), R.middle(lv) + Vector2i(0, 3)), "%s: there is a way to the boss" % d.name)
		# Several fights, to see that it can be done at this level, and that it is not a stroll.
		var won := 0
		var food := 0
		var time := 0
		var tries := 5
		for i in tries:
			var r := fight(t, pack, lv)
			if r[0]: won += 1; food += r[1]; time += r[2]
			most = maxi(most, r[3])
		print("    %3d %-26s hp %3d  won %d of %d  food %.1f  %d s  worst hit %d of %d" % [lv, d.name, DB.NPCS["dl_b%d" % lv].hp, won, tries, food / maxf(1, won), time * 0.6 / maxf(1, won), most, Game.max_hp()])
		t.check(won >= 3, "%s: somebody of level %d can win, %d of %d" % [d.name, lv, won, tries])
		t.check(most < Game.max_hp(), "%s: nothing kills from full health in one tick" % d.name)
		t.check(pack.flag("dl_owed_%d" % lv) == won, "%s: every win opens the chest" % d.name)
		if won > 0:
			pack._open(null)
			t.check(Game.owns(d.item) and pack.cleared(lv) >= 1 and pack.flag("dl_marks") >= lv / 5, "%s: the chest pays" % d.name)
		pack.leave()
		t.check(R.which(p.tile) == 0 and Tricks.lv == 0 and not Bosses.going() and Hazard.live.is_empty(), "%s: leaving puts everything away" % d.name)
		var lit: Node = t.obj("dl_in_100").get_node_or_null("lit")
		t.check(lit != null and lit.get_child_count() == R.ALL.filter(func(q: Dictionary) -> bool: return int(Game.flags.get("dl_%d" % q.lv, 0)) > 0).size(), "%s: a lamp for every one that has been beaten" % d.name)
		pack.enter(lv)
		t.check(not w.is_blocked(R.gate(lv)) or won == 0, "%s: the door knows you the next time" % d.name)
		pack.leave()
	# Orla
	ready(t, 20)
	await t.talk("dl_orla", {"advice": 1})
	pack.window()
	Game.flags["dl_marks"] = 200
	t.check(pack.buy(2) and Game.has("dl_lamp") and pack.flag("dl_marks") == 140, "Orla swaps marks for a lamp")
	Game.flags["dl_marks"] = 0
	t.check(not pack.buy(2), "nothing for nothing")
	# The puzzles, many times over: every one of them can be solved.
	for i in 40:
		Tricks.lv = 95; Tricks.s = {}
		Tricks._case()
		t.check(Tricks.verdicts() == [Tricks.s.guilty], "one witness did it")
	Tricks.close()
	var q := Tricks.rocks(RandomNumberGenerator.new())
	t.check(Tricks.slides(q) >= 4 and Tricks.slides(q) < 99, "the ice takes some thought: %d slides" % Tricks.slides(q))

static func reaches(a: Vector2i, b: Vector2i) -> bool:
	if a == b: return true
	var l := Game.world.find_path(a, b)
	return not l.is_empty() and l[-1] == b

## Somebody of this combat level, in what they would be wearing.
static func ready(t: Node, lv: int) -> void:
	var n := 1
	while true:
		t.fresh(n)
		Game.xp["hitpoints"] = maxf(Game.xp["hitpoints"], float(DB.xp_for(10)))
		if Game.combat_level() >= lv or n >= 99: break
		n += 1
	Game.running = true
	Game.energy = 100.0
	Game.hp = Game.max_hp()
	var tier := "steel" if n < 20 else ("cobalt" if n < 30 else ("verdite" if n < 40 else "sunsteel"))
	for sl: Array in [["weapon", "sword"], ["body", "platebody"], ["legs", "platelegs"], ["head", "helm"], ["shield", "shield"], ["feet", "boots"]]: if DB.items.has("%s_%s" % [tier, sl[1]]): Game.equip[sl[0]] = {"id": "%s_%s" % [tier, sl[1]], "qty": 1}
	Game.combat_style = 3

static func step(t: Node, to: Vector2i, most := 60) -> void:
	Game.player.walk_to(to)
	for i in most:
		if Game.player.tile == to: return
		t.ticks(1)

static func use(_t: Node, id: String, opt: String, k := -1) -> void:
	for o in Game.world.objects: if o.id == id and R.which(o.tile) == Tricks.lv and (k < 0 or int(o.data.get("k", 0)) == k): Tricks.act(o, opt); return

static func solve(t: Node, lv: int) -> void:
	var p: Player = Game.player
	var s: Dictionary = Tricks.s
	var full := func() -> void: Game.hp = Game.max_hp()
	p.place(R.at(lv, 1, 5))
	t.ticks(1)
	match R.spec(lv).trick:
		"candles":
			for m in 32:
				var l: Array = s.lit.duplicate()
				for k in 5: if m & (1 << k): for i in range(maxi(0, k - 1), mini(5, k + 2)): l[i] = not l[i]
				if l == [true, true, true, true, true]:
					for k in 5: if m & (1 << k): use(t, "dl_candle", "Touch", k)
					return
		"barrels":
			# The first goes along and up, the second along and down.
			for mv: Array in [[Vector2i(4, 3), Vector2i(0, -1), 1], [Vector2i(4, 2), Vector2i(1, 0), 5], [Vector2i(8, 6), Vector2i(-1, 0), 2], [Vector2i(6, 6), Vector2i(0, 1), 2]]:
				var b: Vector2i = mv[0]
				for i in int(mv[2]):
					p.place(R.at(lv, b.x - mv[1].x, b.y - mv[1].y))
					for o: WorldObject in Tricks.s.barrels.duplicate(): if o.tile == R.at(lv, b.x, b.y): Tricks.act(o, "Push")
					p.stop()
					b += mv[1]
		"dance":
			step(t, R.at(lv, 4, 9))
			t.check(not Tricks.done(), "guessing does not get you across")
			full.call()
			var way: Array = s.way
			step(t, R.at(lv, 2, way[0].y))
			for q: Vector2i in way: step(t, R.at(lv, q.x, q.y), 6)
			step(t, R.at(lv, 9, way[-1].y), 6)
		"graves":
			Tricks.bury(0, 1); Tricks.bury(1, 0); Tricks.bury(2, 2)
			t.check(not Tricks.done(), "the wrong things make a row")
			for k in 3: Tricks.bury(k, k)
		"coins":
			var a := Tricks.weigh(0)
			if a == 0: Tricks.pay(7 if Tricks.weigh(5) == -1 else 8)
			else:
				var b := Tricks.weigh(3 if a == -1 else 4)
				var from := 1 if a == -1 else 4
				Tricks.pay(from if b == -1 else (from + 1 if b == 1 else from + 2))
		"bells":
			use(t, "dl_hymn", "Listen")
			for n: int in s.tune.duplicate(): use(t, "dl_bell", "Ring", n)
		"points":
			t.ticks(3)
			for i in 90:
				if posmod(Tricks.corner() - int(s.i), 26) == 2: use(t, "dl_points", "Throw")
				t.ticks(1)
				if Tricks.done(): break
		"jugs":
			for m: Array in [["dl_jug5", "Fill"], ["dl_jug5", "Pour-into-three"], ["dl_jug3", "Empty"], ["dl_jug5", "Pour-into-three"], ["dl_jug5", "Fill"], ["dl_jug5", "Pour-into-three"], ["dl_boiler", "Pour-in-the-five"]]: use(t, m[0], m[1])
		"mirrors": for k in 5: if s.face[k] != Tricks.FACES[k]: use(t, "dl_mirror", "Turn", k)
		"weights":
			for m in 81:
				var n: int = s.heart
				var l: Array = []
				for k in 4: var v: int = [0, 1, -1][m / [1, 3, 9, 27][k] % 3]; l.append(v); n -= [1, 3, 9, 27][k] * v
				if n != 0: continue
				for k in 4: for i in {0: 0, 1: 1, -1: 2}[l[k]]: if not Tricks.done(): use(t, "dl_stone", "Move", k)
				return
		"sleepers":
			for i in 90:
				var beat: int = int(s.t) % 13
				if beat == 0 and p.path.is_empty(): p.walk_to(R.at(lv, clampi(Tricks.cell(p.tile).x + 8, 3, 10), 5))
				if beat >= 8: p.stop()
				t.ticks(1)
				if Tricks.done(): break
		"ice": _glacier(t, lv)
		"gauntlet": step(t, R.at(lv, 10, 5), 40)
		"clock":
			var sum: int = s.want[0] + s.want[1]
			var gap := absi(s.want[0] - s.want[1])
			var big := (sum + gap) / 2
			s.set = [big, sum - big] if s.want[0] > s.want[1] else [sum - big, big]
			use(t, "dl_clock", "Start")
		"breath":
			for q: Array in [[3, 9], [5, 9], [5, 7], [5, 0], [7, 0], [7, 2], [7, 9], [10, 9]]: step(t, R.at(lv, q[0], q[1]), 30)
		"stars":
			var l: Array = s.stars
			p.place(R.at(lv, 1, 5)); t.ticks(1)
			p.place(R.at(lv, l[0].x, l[0].y)); t.ticks(1)
			for i in range(1, l.size()): step(t, R.at(lv, l[i].x, l[i].y), 4)
		"witness": use(t, "dl_dock", "Accuse", s.guilty)
	full.call()

static func _glacier(t: Node, lv: int) -> void:
	var p: Player = Game.player
	var shut := func(c: Vector2i) -> bool: return c.x > 11 or Game.world.is_blocked(R.at(lv, c.x, c.y))
	var from := {}
	var edge: Array = []
	for r in 10: if not shut.call(Vector2i(2, r)): edge.append(Vector2i(2, r)); from[Vector2i(2, r)] = null
	var end: Variant = null
	while not edge.is_empty() and end == null:
		var q: Vector2i = edge.pop_front()
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if q.x < 3 and d.x != 1: continue
			var n := Tricks.slid(q, d, shut)
			if not from.has(n): from[n] = [q, d]; edge.append(n)
			if n.x > 8 and end == null: end = n
	t.check(end != null, "there is a way over the ice")
	if end == null: return
	var moves: Array = []
	while from[end] != null: moves.push_front(from[end]); end = from[end][0]
	t.check(moves.size() >= 4, "the ice takes %d slides" % moves.size())
	step(t, R.at(lv, moves[0][0].x, moves[0][0].y))
	for m: Array in moves:
		var to: Vector2i = m[0] + m[1]
		p.walk_to(R.at(lv, to.x, to.y))
		t.ticks(6)

## One fight. Returns [won, meals eaten, ticks, worst tick].
static func fight(t: Node, pack: Pack, lv: int) -> Array:
	var w: World = Game.world
	var p: Player = Game.player
	Bosses.stop()
	p.stop(); p.dying = false; p.busy = 0
	Game.hp = Game.max_hp()
	Game.special_energy = 100.0
	p.place(R.middle(lv) + Vector2i(0, 4))
	for n in w.npcs: if n.id.begins_with("dl_b%d" % lv):
		if n.dead: n._respawn()
		n.def = DB.NPCS[n.id]; n.hp = n.max_hp; n.place(n.spawn); n.target = null; n.stun = 0
	w._wake()
	var foe: Npc = null
	for n in w.npcs: if n.id == "dl_b%d" % lv: foe = n
	for n in w.npcs: if n.id.begins_with("dl_b%d" % lv): n.target = p
	var owed: int = pack.flag("dl_owed_%d" % lv)
	var began := Game.ticks
	var meals := 0
	var worst := 0
	var bite: int = DB.items[R.food(lv)].heal
	for i in 900:
		if pack.flag("dl_owed_%d" % lv) > owed: return [true, meals, Game.ticks - began, worst]
		if p.dying or Game.hp <= 0: break
		if meals >= 24: break
		if Game.hp <= Game.max_hp() * 0.55 and p.eat_cd == 0: Game.hp = mini(Game.max_hp(), Game.hp + bite); p.eat_cd = 3; p.attack_cd += 3; meals += 1
		_think(lv, foe)
		var had := Game.hp
		t.ticks(1)
		worst = maxi(worst, had - Game.hp)
	p.dying = false
	w.timers.clear()
	Game.hp = Game.max_hp()
	p.stop()
	return [false, meals, Game.ticks - began, worst]

## What a player who is paying attention does.
static func _think(lv: int, foe: Npc) -> void:
	var p: Player = Game.player
	var w: World = Game.world
	var st := Bosses.st
	if st.is_empty() and foe.dead == false and lv != 30: p.interact(foe, "Attack"); return
	var bad := {}
	for h: Dictionary in Hazard.live: if int(h.at) - Game.ticks <= 3: for q: Vector2i in h.tiles: bad[q] = mini(bad.get(q, 99), int(h.at) - Game.ticks)
	if st.get("orders", "") == "SIT!" and Game.ticks >= int(st.orders_from): p.stop(); return
	if st.get("orders", "") == "SILENCE!": p.stop(); return
	if st.get("orders", "") == "ALL RISE!" and p.path.is_empty(): p.walk_to(p.tile + (Vector2i(0, 2) if Game.ticks % 4 < 2 else Vector2i(0, -2))); return
	if st.get("go") != null:
		if p.tile != st.go: p.walk_to(st.go)
		return
	if bad.has(p.tile):
		var best: Variant = null
		for r in range(1, 6):
			for q in Hazard.around(p.tile, r, true): if not bad.has(q) and R.arena(lv).has_point(q) and (best == null or (q as Vector2i).distance_squared_to(foe.tile) < (best as Vector2i).distance_squared_to(foe.tile)): best = q
			if best != null: break
		if best != null: p.walk_to(best); return
	for o in Bosses._burning(): p.place(p.tile); Bosses.snuff(o); return
	var l := w.npcs.filter(func(n: Npc) -> bool: return not n.dead and R.which(n.tile) == lv and (n.id.begins_with("dl_b%d" % lv) or n.id == "dl_sprout") and n.awake)
	if l.is_empty(): return
	l.sort_custom(func(a: Npc, b: Npc) -> bool: return (a.id == "dl_sprout") if (a.id == "dl_sprout") != (b.id == "dl_sprout") else a.dist(p.tile) < b.dist(p.tile))
	if p.target == null or (p.target as Npc).dead: p.interact(l[0], "Attack")
