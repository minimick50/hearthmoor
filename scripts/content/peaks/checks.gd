extends RefCounted
## Plays the Roof from start to finish, and takes its pictures.
const Map := preload("map.gd")
const Rows := preload("rows.gd")
const Slide := preload("slide.gd")
const Lodger := preload("lodger.gd")

static func shots(k: Pack, t: Node) -> void:
	var only: Variant = null
	if FileAccess.file_exists("user://peaks_shots.txt"): only = FileAccess.get_file_as_string("user://peaks_shots.txt").strip_edges().split(",")
	for s: Array in [["harbour", 36, 121, 10, 38, 22], ["town", 40, 86, 0, 45, 22], ["chimney", 43, 43, 0, 26, 24], ["lift", 55, 99, -30, 28, 22], ["slide", 111, 80, 200, 38, 20], ["lake", 92, 68, 0, 34, 24], ["pass", 100, 24, 200, 42, 22], ["north", 60, 8, 180, 40, 22], ["inn", 22, 87, 0, 55, 13], ["hall", 40, 74, 0, 55, 14], ["fire", 43, 35, 0, 48, 13], ["dormer", 50, 44, 0, 20, 24], ["woods", 78, 106, -20, 38, 18], ["finish", 88, 121, 60, 35, 20], ["steps", 70, 39, -90, 30, 20], ["loft", 56, 32, 0, 50, 13]]:
		if only != null and not s[0] in only: continue
		var q: Vector2i = k.at(s[1], s[2])
		t.go(q.x, q.y, s[3], s[4], s[5])
		await t.snap(s[0], 0.8)

	for s: Array in [["mine", "The Crawlspace", 31, 20, 0, 45, 18], ["office", "The Crawlspace", 31, 6, 0, 50, 12], ["attic", "The Cold Attic", 32, 40, 0, 45, 17], ["floor", "The Cold Attic", 49, 37, 0, 50, 17], ["door", "The Cold Attic", 47, 10, 0, 35, 14], ["drake", "The Cold Attic", 17, 27, 0, 40, 18], ["room", "The Top Room", 13, 17, 0, 45, 19]]:
		if only != null and not s[0] in only: continue
		for z in Game.world.map.zones:
			if z.name != s[1]: continue
			var q: Vector2i = z.rect.position + Vector2i(s[2], s[3])
			t.go(q.x, q.y, s[4], s[5], s[6])
			await t.snap(s[0], 0.8)
	if only == null or "fight" in only:
		for q: String in DB.SKILLS: Game.xp[q] = float(DB.xp_for(80))
		Game.hp = Game.max_hp()
		Game.equip = {"weapon": {"id": "hoarsteel_sword", "qty": 1}, "body": {"id": "hoarsteel_platebody", "qty": 1}, "legs": {"id": "hoarsteel_platelegs", "qty": 1}, "head": {"id": "hoarsteel_helm", "qty": 1}, "shield": {"id": "hoarsteel_shield", "qty": 1}}
		Game.equip_changed.emit()
		Lodger.enter()
		t.go(Lodger.way_in().x, Lodger.way_in().y - 3, 0, 42, 18)
		Lodger.begin()
		Lodger._clock = 22
		await t.snap("fight", 3.0)
		Lodger._clock = 9
		await t.snap("fight2", 1.6)
	if only == null or "run" in only:
		Game.player.teleport(Slide.top())
		var r: Control = Slide.new()
		r.start(func(_a: float, _b: String) -> void: pass, 7)
		await t.snap("run", 1.0)
		await t.snap("run2", 7.0)
		if r.over.is_valid(): r.finish()
	if only == null or "ride" in only:
		k._go(2, 3)
		Game.quests["peaks_smoke"] = 100; Game.quests["peaks_lift"] = 100
		Game.player.busy = 0
		k._go(2, 3)
		await t.snap("ride", 2.5)

static func _obj(id: String, n := -1) -> WorldObject:
	for o: WorldObject in Game.world.of(id): if (n < 0 or int(o.data.get("n", -1)) == n): return o
	return null

static func run(k: Pack, t: Node) -> void:
	_lift(k, t)
	await _going_up(k, t)
	_ways(k, t)
	_gather(k, t)
	_make(k, t)
	await _smoke(k, t)
	_altar(k, t)
	await _attic(k, t)
	await _deposit(k, t)
	_slide(k, t)
	_perks(k, t)
	Game.equip.clear()

static func _done(ids: Array) -> void: for q: String in ids: Game.quests[q] = 100

# ---------------------------------------------------------------- Both Sides the Same
static func _lift(k: Pack, t: Node) -> void:
	t.fresh(75)
	Game.world.refresh_conditions()
	var ways := 0
	for n in 81:
		var w := [n % 3, n / 3 % 3, n / 9 % 3, n / 27]
		if k.balance(w) == 0: ways += 1; t.check(w == [1, 1, 1, 2], "the weights balance as Hilda's lift needs them")
	t.check(ways == 1, "there's exactly one way to balance the lift, found %d" % ways)

static func _going_up(k: Pack, t: Node) -> void:
	await t.talk("roof_nettie", {"help you mend": 1})
	t.check(not Quest.started("peaks_lift"), "the Low Road comes first")
	_done(["low_road"])
	k._lift(_obj("roof_lift"))
	t.check(not Quest.done("peaks_lift"), "the lift doesn't move yet")
	await t.talk("roof_nettie", {"help you mend": 1})
	Game.give("oak_plank", 8); Game.give("rope", 2); Game.give("steel_bar", 4)
	await t.talk("roof_nettie", {"The 1 stone weight: leave": 1, "The 3 stone weight: leave": 1, "The 9 stone weight: on": 1, "The 27 stone weight: leave": 1})
	t.check(Quest.at("peaks_lift", 2) and not Game.has("oak_plank"), "the cage is mended, and too heavy")
	await t.talk("roof_nettie", {"The 1 stone weight: in": 1, "The 3 stone weight: in": 1, "The 9 stone weight: in": 1, "The 27 stone weight: on": 1})
	t.check(Quest.at("peaks_lift", 3), "the lift balances")
	k._lift(_obj("roof_lift"))
	t.check(Game.player.tile.distance_to(k.at(55, 96)) < 4 and not Game.world.is_blocked(Game.player.tile), "the lift goes up to Eaveswick, to %s" % (Game.player.tile - Map.AT))
	Game.player.busy = 0
	await t.talk("ottilie", {})
	t.check(Quest.done("peaks_lift"), "Dame Ottilie has her lift book")

static func _ways(k: Pack, t: Node) -> void:
	var w: World = Game.world
	for i in 3: t.check(k._go((i + 1) % 3, i) and not w.is_blocked(Game.player.tile), "the lift stops at " + Map.LIFTS[i][1]); Game.player.busy = 0
	t.check(not k._go(0, 3), "but not at the Chimney yet")
	Game.give("coins", 1000)
	for s: String in ["saltwhistle", "downpipe"]: t.check(Travel.go("ship", s) and not w.is_blocked(Game.player.tile), "the packet boat goes to " + s)
	var south := w.find_path(Vector2i(430, 293), k.at(39, 87))
	t.check(not south.is_empty() and south.back() == k.at(39, 87), "you can walk from the jungle to Eaveswick")
	for q: Array in [["the town", 39, 87], ["the lake", 92, 72], ["the road north", 58, 1], ["the start of the slide", 108, 77], ["the end of the slide", 85, 121], ["the mine yard", 22, 78], ["the gate", 66, 38]]:
		var path := w.find_path(k.at(34, 126), k.at(q[1], q[2]))
		t.check(not path.is_empty() and path.back() == k.at(q[1], q[2]), "you can walk from the harbour to " + q[0])
	# Nothing on foot is steeper than a person would like.
	var worst := 0.0
	var where := Vector2i.ZERO
	var many := 0
	for z in range(3, Map.H - 3): for x in range(3, Map.W - 3):
		var c: Vector2i = k.at(x, z)
		for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			if not w.can_step(c, d): continue
			var a := w.map.height(c.x + 0.5, c.y + 0.5)
			var b := w.map.height(c.x + d.x + 0.5, c.y + d.y + 0.5)
			if absf(a - b) > 0.6: many += 1
			if absf(a - b) > worst: worst = absf(a - b); where = Vector2i(x, z)
	print("    steepest step on the Roof: %.2f at %s, %d steps over 0.6" % [worst, where, many])
	var road := 0.0
	for r: Array in Map.ROADS: for i in r.size() - 1: for q in 20:
		var a := Vector2(r[i][0], r[i][1]).lerp(Vector2(r[i + 1][0], r[i + 1][1]), q / 20.0) + Vector2(Map.AT)
		var b := a + (Vector2(r[i + 1][0], r[i + 1][1]) - Vector2(r[i][0], r[i][1])).normalized()
		var up := absf(w.map.height(a.x, a.y) - w.map.height(b.x, b.y))
		road = maxf(road, up)
	t.check(road < 0.55, "the roads are gentle: the steepest rises %.2f in a step" % road)

# ---------------------------------------------------------------- gathering and making
static func _gather(k: Pack, t: Node) -> void:
	Game.auto_retaliate = false
	for q: Array in [["larch", "Chop down", "larch_logs"], ["rock_hoarstone", "Mine", "hoarstone"], ["ice_hole", "Dangle-line", "raw_snowfin"]]:
		Game.inv.fill(null)
		for i: String in ["sunsteel_axe", "sunsteel_pickaxe", "fishing_rod"]: Game.give(i)
		Game.give("fishing_bait", 60)
		var o := _obj(q[0])
		t.near(o)
		Game.player.interact(o, q[1])
		t.until(func() -> bool: Game.hp = Game.max_hp(); return Game.has(q[2]), 700)
		t.check(Game.has(q[2]), "%s gives %s" % [q[0], q[2]])
		Game.player.stop()
	var ch := _obj("stall_cheese"); t.near(ch); Game.give("potato", 9)
	t.check(t.until(func() -> bool: ch.data["wary"] = 0; Swap.swap(ch, 0, "potato"); return Game.has("goat_cheese"), 60), "cheese for a potato")
	# Hares and hat boxes
	Game.inv.fill(null)
	Game.give("box_trap", 2)
	var hare: Npc = t.npc("snow_hare")
	Game.player.teleport(hare.spawn)
	Hunter.lay(t.slot("box_trap"), "box")
	t.ticks(4)
	Game.player.teleport(hare.spawn + Vector2i(0, 9))
	var got := func() -> bool:
		for o in Hunter.active_traps():
			if o.trap == "full": Game.player.teleport(o.tile + Vector2i(1, 0)); Game.player.interact(o, "Greet"); return true
			if o.trap == "down": o.trap = "set"
		return false
	t.until(got, 900)
	t.ticks(6)
	t.check(Game.has("raw_hare"), "no hare walks past a hat box")
	for o in Hunter.active_traps(): Game.world.remove_object(o)
	Game.auto_retaliate = true

static func _make(_k: Pack, t: Node) -> void:
	var was: Dictionary = Game.quests.duplicate()
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(99))
	var mine: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/items_peaks.json")).keys()
	Game.inv.fill(null)
	var bar: Dictionary = DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "hoarsteel_bar")[0]
	for i: String in bar["in"]: Game.give(i, bar["in"][i])
	Actions.produce(bar, 1)
	t.ticks(8)
	t.check(not Game.has("hoarsteel_bar"), "nobody can smelt hoarstone before the Lodger explains it")
	_done(["peaks_attic"])
	var n := 0
	for r: Dictionary in DB.recipes:
		if not r.out in mine: continue
		n += 1
		Game.inv.fill(null)
		for i: String in r["in"]: Game.give(i, r["in"][i])
		for i: String in r.tools: Game.give(i)
		Actions.produce(r, 1)
		t.ticks(8)
		t.check(Game.has(r.out), "%s makes %s" % [r.skill, r.out])
	print("    recipes on the Roof: ", n)
	Game.quests = was
	Game.inv.fill(null)
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(75))
	Game.give("hot_cocoa")
	t.check(not load("res://scripts/content/peaks/peaks.gd").warm(), "cold to begin with")
	Actions.item_action(t.slot("hot_cocoa"), "Eat")
	t.check(load("res://scripts/content/peaks/peaks.gd").warm(), "cocoa keeps you warm")
	Game.flags.erase("roof_warm")
	Game.equip = {"head": {"id": "woolly_hat", "qty": 1}, "hands": {"id": "woolly_mitts", "qty": 1}}
	t.check(load("res://scripts/content/peaks/peaks.gd").warm(), "so do two woolly things")
	Game.equip.clear()

# ---------------------------------------------------------------- Send for the Sweeps
static func _smoke(k: Pack, t: Node) -> void:
	var w: World = Game.world
	await t.talk("ottilie", {"get an answer": 1})
	t.check(Quest.at("peaks_smoke", 1), "Dame Ottilie wants an answer")
	t.check(w.is_blocked(k.at(62, 38)), "the Sweeps' gate is shut")
	Game.give("tinderbox"); Game.give("larch_logs", 6)
	k._sent(["black", "white", "yellow"])
	t.check(Quest.at("peaks_smoke", 1) and Game.count("larch_logs") == 3, "top to bottom is the wrong way round, and costs three logs")
	k._sent(["yellow", "white", "black"])
	t.check(Quest.at("peaks_smoke", 2), "from the bottom up it says: not warm, come down")
	await _hear(t, k._book)
	await _hear(t, k._gate)
	t.check(Quest.at("peaks_smoke", 3) and not w.is_blocked(k.at(62, 38)), "Brother Flue opens the gate")
	var up := w.find_path(k.at(66, 38), k.at(44, 43))
	t.check(not up.is_empty() and up.back() == k.at(44, 43), "you can walk up to the Chimney")
	await t.talk("damper", {})
	t.check(Quest.at("peaks_smoke", 4), "the Prior asks for six beacons")
	# One round on foot, starting on the green, as a player would do it.
	Game.inv.fill(null)
	Game.give("tinderbox"); Game.give("larch_logs", 12)
	var p: Player = Game.player
	k._beacon(_obj("roof_beacon", 3))
	t.check(k.lit() == 1, "a beacon burns")
	t.ticks(k.BURNS + 2)
	t.check(k.lit() == 0 and Quest.at("peaks_smoke", 4), "and goes out again")
	p.busy = 0
	p.teleport(k.at(40, 87))
	Game.running = true
	Game.energy = 100.0
	var used := [0]
	for i in Map.BEACONS.size():
		t.until(func() -> bool: used[0] += 1; return p.busy == 0, 10)
		p.interact(_obj("roof_beacon", i), "Light")
		var want := i + 1
		t.until(func() -> bool: used[0] += 1; return k.lit() >= want or Quest.at("peaks_smoke", 5), 200)
	print("    a beacon round takes %d seconds of %d, with %d energy left" % [int(used[0] * 0.6), int(k.BURNS * 0.6), int(Game.energy)])
	t.check(Quest.at("peaks_smoke", 5), "all six beacons in one round")
	t.ticks(4)
	await t.talk("damper", {})
	t.check(Quest.done("peaks_smoke") and k._go(0, 3), "the Prior lets it slip that there's somebody upstairs, and the lift goes to the top")
	p.busy = 0

## Plays a conversation that belongs to an object.
static func _hear(t: Node, f: Callable, picks := {}) -> void:
	Game.hud.auto_talk = func(opts: Array) -> int:
		for i in opts.size(): for q: String in picks: if q in opts[i] and picks[q] > 0: picks[q] -= 1; return i
		return opts.size() - 1
	var c := Talk.new()
	Game.hud.begin_talk(c)
	f.call(c)
	for i in 60: await t.get_tree().process_frame
	Game.hud.auto_talk = Callable()
	Game.hud.end_talk(c)

static func _altar(k: Pack, t: Node) -> void:
	Game.inv.fill(null)
	Game.give("larch_logs", 3); Game.give("big_bones", 3); Game.give("tinderbox")
	var before := [Game.xp.prayer, Game.xp.firemaking]
	t.near(_obj("ash_altar"))
	Game.player.interact(_obj("ash_altar"), "Offer-up")
	t.ticks(24)
	t.check(Game.count("blessed_ash") == 3 and not Game.has("big_bones") and Game.xp.prayer > before[0] and Game.xp.firemaking > before[1], "the ash altar takes a log and a bone, and gives ash and XP for both")
	Game.give("ash_incense")
	Game.prayer_points = 5.0
	k.item_act("ash_incense", 0, "Burn")
	t.ticks(124)
	t.check(Game.prayer_points >= 30.0 and k.flag("roof_incense") == 0, "incense brings prayers back, to %d" % int(Game.prayer_points))

# ---------------------------------------------------------------- Somebody Upstairs
static func _attic(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	await t.talk("damper", {"ask them for you": 1})
	t.check(Quest.at("peaks_attic", 1), "the Prior has a question at last")
	await t.talk("ottilie", {})
	t.check(Quest.at("peaks_attic", 2), "every tenant has an agreement")
	var fall := _obj("rockfall")
	t.near(fall)
	Game.inv.fill(null)
	Game.give("steel_pickaxe")
	p.interact(fall, "Clear")
	t.until(func() -> bool: return Quest.at("peaks_attic", 3), 80)
	t.check(Quest.at("peaks_attic", 3) and not w.is_blocked(fall.tile), "the rockfall is cleared")
	var office := w.find_path(fall.tile + Vector2i(1, 4), _obj("roof_strongbox").tile + Vector2i(0, 1))
	t.check(not office.is_empty() and office.back() == _obj("roof_strongbox").tile + Vector2i(0, 1), "you can walk into the office")
	await _hear(t, k._rents)
	k._turn([4, 3, 3])
	t.check(Quest.at("peaks_attic", 3), "Mrs. Ebb has left, so she doesn't count")
	k._turn(k.DIALS.duplicate())
	t.check(Quest.at("peaks_attic", 4) and Game.has("tenancy_agreement"), "the strongbox opens")
	await _hear(t, k._agreement)
	# The polished floor
	var f: Rect2i = k._polished()
	var start := f.position + Vector2i(5, 10)
	var goal := f.position + Vector2i(7, -1)
	var todo: Array = [[start, 0]]
	var seen := {start: 0}
	var from := {}
	while not todo.is_empty():
		var q: Array = todo.pop_front()
		for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if q[0] == start and d != Vector2i.UP: continue
			var e: Vector2i = k.skid(q[0], d)
			if e == q[0] or seen.has(e): continue
			seen[e] = q[1] + 1
			from[e] = q[0]
			todo.append([e, q[1] + 1])
	t.check(seen.get(goal, 0) >= 6, "the polished floor can be crossed, in %d slides" % seen.get(goal, 0))
	var steps: Array = [goal]
	while from.has(steps[0]): steps.push_front(from[steps[0]])
	p.teleport(start)
	t.ticks(1)
	for i in range(1, steps.size()):
		var d := Vector2i(signi(steps[i].x - steps[i - 1].x), signi(steps[i].y - steps[i - 1].y))
		p.walk_to(steps[i - 1] + d)
		t.ticks(6)
		if p.tile != steps[i]: t.check(false, "slide %d ends at %s and not %s" % [i, p.tile - f.position, steps[i] - f.position]); break
	t.check(p.tile == goal, "and a player who clicks where to go gets across")
	await _hear(t, k._door)
	t.check(Quest.at("peaks_attic", 5), "the Lodger wants his deposit back")
	await t.talk("damper", {})
	t.check(Quest.done("peaks_attic"), "and it's the Long Fire")

# ---------------------------------------------------------------- Fair Wear and Tear
static func _deposit(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	var w: World = Game.world
	_done(["king"])
	await t.talk("damper", {"take it up": 1})
	t.check(Quest.at("peaks_deposit", 1), "somebody has to carry it")
	Game.inv.fill(null)
	Game.give("hoarsteel_bar", 3); Game.give("blessed_ash", 10); Game.give("hammer")
	Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "summer_lantern")[0], 1)
	t.ticks(8)
	t.check(Quest.at("peaks_deposit", 2) and Game.has("summer_lantern"), "a lantern that can't melt")
	k._fire()
	t.check(Quest.at("peaks_deposit", 3) and Game.has("summer_lit") and _obj("long_fire").model_id == "long_embers", "two weeks of summer, and a dark hall")
	Game.remove_item("summer_lit"); k._fire()
	t.check(Game.has("summer_lit"), "it can be caught again")
	var gear := {}
	for s: Array in [["weapon", "hoarsteel_sword"], ["body", "hoarsteel_platebody"], ["legs", "hoarsteel_platelegs"], ["head", "hoarsteel_helm"], ["shield", "hoarsteel_shield"], ["feet", "hoarsteel_boots"]]: gear[s[0]] = {"id": s[1], "qty": 1}
	Game.equip = gear
	await _hear(t, k._door)
	t.check(Lodger.fighting() and Lodger.inside(), "the Lodger lets you in, and then does the sum")
	p.teleport(k.at(44, 43))
	t.ticks(2)
	t.check(not Lodger.fighting(), "leaving ends the fight")
	# The one that steps off the marks is not very clever about it, so it gets three goes.
	var clean := false
	for go in 4:
		var dodge := go < 3
		if dodge and clean: continue
		Game.quests["peaks_deposit"] = 3
		Lodger.enter()
		Lodger.begin()
		var lost := [0]
		var ticks := [0]
		Game.hp = Game.max_hp()
		t.until(func() -> bool:
			ticks[0] += 1
			lost[0] += Game.max_hp() - Game.hp
			Game.hp = Game.max_hp()
			Game.energy = maxf(Game.energy, 30.0)
			if not Lodger.fighting(): return true
			var bad := {}
			for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
			if dodge and bad.has(p.tile):
				if p.target != null or p.path.is_empty() or bad.has(p.path[-1]):
					var best := p.tile
					var far := 999
					for q: Vector2i in Lodger.floor_tiles():
						if bad.has(q) or Vector2(q - p.tile).length() >= far: continue
						var way := w.find_path(p.tile, q)
						if not way.is_empty() and way.back() == q and way.size() < far: far = way.size(); best = q
					if best != p.tile: p.walk_to(best)
			elif p.target == null and p.path.is_empty() and (Hazard.live.is_empty() or Lodger._him.beside(p.tile)) or p.target == null and not dodge: p.interact(Lodger._him, "Attack")
			return false, 2500)
		print("    the Lodger, level 75 in hoarsteel, %s: %d damage in %d seconds, %s" % ["stepping off the marks" if dodge else "standing still", lost[0], int(ticks[0] * 0.6), "caught" if Lodger._touched else "never caught"])
		t.check(Quest.at("peaks_deposit", 4), "the Lodger can be beaten")
		if dodge: clean = not Lodger._touched
		if go == 2 or (dodge and clean): t.check(clean, "somebody who moves in time is never hit by a mark")
		t.ticks(14)
	t.check(t.npc("lodger_calm") != null, "he sits down on his bed")
	await t.talk("lodger_calm", {"You could stay": 1})
	t.check(Quest.at("peaks_deposit", 5) and k.flag("lodger_stays") == 1 and not Game.has("summer_lit"), "he stays, for rent")
	Lodger.sit()
	await t.talk("ottilie", {})
	t.check(Quest.done("peaks_deposit") and _obj("long_fire").model_id == "long_fire", "and Dame Ottilie will knock from now on")
	await _hear(t, k._door, {"A fight": 1})
	t.check(Lodger.fighting(), "he's always glad of a rematch")
	p.teleport(k.at(44, 43))
	t.ticks(2)
	Game.give("law_rune", 2); Game.give("water_rune", 4); Game.give("air_rune", 4)
	Actions.cast_self("eaves_tele")
	t.ticks(6)
	t.check(p.tile == k.at(39, 87), "the teleport goes to the green")
	for who: String in ["roof_nettie", "ottilie", "damper", "roof_marl", "barnaby", "inn_guest", "gwenda", "cheese_seller", "hob", "perrin", "perrin_dad", "woodcutter", "flue", "ashpan", "sweep", "roof_folk"]: await t.talk(who, {})
	for q: String in ["peaks_lift", "peaks_smoke", "peaks_attic", "peaks_deposit"]: t.check(Quest.journal(q).size() == DB.QUESTS[q].stages.size() and Quest.reward_lines(q).size() > 2, "the journal of %s is complete" % q)

# ---------------------------------------------------------------- the Long Slide, and the rest
static func _slide(k: Pack, t: Node) -> void:
	var times := {}
	for how: Array in [["tray", "", true], ["larch", "larch_sledge", true], ["racing", "racing_sledge", true], ["hands off", "", false]]:
		Game.inv.fill(null)
		if how[1] != "": Game.give(how[1])
		var sum := 0.0
		var g := 0
		for round_ in 6:
			var r: Control = Slide.new()
			var out := [0.0, ""]
			r.start(func(a: float, b: String) -> void: out[0] = a; out[1] = b, 40 + round_)
			while r.over.is_valid():
				var aim := 0.0
				for q: Dictionary in r.gates: if float(q.s) > r.s + 0.3: aim = q.u; break
				for q: Dictionary in r.things: if not q.hit and float(q.s) > r.s and float(q.s) - r.s < 3.4 and absf(float(q.u) - r.u) < 0.85: aim = float(q.u) + (1.3 if (r.u > float(q.u)) else -1.3)
				r.steer = clampf((aim - r.u) * 4.0, -1.0, 1.0) if how[2] else 0.0
				r.step(0.05)
			g += r.passed
			sum += out[0]
			t.check(not Scene.playing, "the slide ends")
		times[how[0]] = sum / 6.0
		print("    slide, %s: %.1f seconds on average after gates, %.1f gates, medal %s" % [how[0], sum / 6.0, g / 6.0, Slide.medal(sum / 6.0)])
	t.check(times.racing < times.larch and times.larch < times.tray and times.tray < times["hands off"], "a better sledge is faster, and steering helps")
	t.check(Slide.medal(times["hands off"]) == "", "nobody gets a medal for closing their eyes")
	Game.inv.fill(null)
	Game.give("slide_token", 60)
	t.check(Slide.buy(4) and Game.has("sliders_hat") and not Slide.buy(0), "tokens buy a hat with two bobbles")
	Game.player.busy = 0
	Game.player.teleport(k.at(108, 77))

static func _perks(k: Pack, t: Node) -> void:
	for d: String in ["easy", "medium", "hard"]:
		for task: Array in DB.DIARIES.roof.tiers[d].tasks: Game.goals[task[0]] = -1
		t.check(Goals.claim("roof", d) or Goals.claimed("roof", d), "the %s patches pay" % d)
	Game.inv.fill(null)
	Slide.pay(9.0, "gold")
	t.check(Game.count("slide_token") == 5, "gold is four tokens, and one more for the area tasks")
	Game.inv.fill(null)
	for i in 60: k.noted("mine", "hoarstone", 1); if Game.count("hoarstone") > 0: break
	t.check(Game.has("hoarstone"), "hoarstone sometimes splits in two")
	t.fresh(75)
	_done(["peaks_smoke"])
	Game.goals["claim_roof_hard"] = true
	Game.give("larch_logs", 14); Game.give("big_bones", 14)
	t.near(_obj("ash_altar"))
	Game.player.interact(_obj("ash_altar"), "Offer-up")
	t.ticks(80)
	t.check(Game.has("big_bones") and not Game.has("larch_logs"), "the altar gives some bones back")
