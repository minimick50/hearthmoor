extends Node
## Plays the game without a screen and checks that it works.
## Run: godot --headless --path . -- --test [suite,...]   Suites: rules, reach, skills, make, combat, quests, systems, house, hunter, sailing, crabs, fixes, packs (or packs:<id> for one pack)

var main: Node3D
var w: World
var p: Player
var passed := 0
var failed: Array[String] = []
var log_lines: Array[String] = []

func _ready() -> void: run.call_deferred()

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed.append(what)
		print("  FAIL: ", what, "   | last messages: ", log_lines.slice(-3))

func ticks(n: int) -> void: for i in n: w.tick()

func until(cond: Callable, most := 400) -> bool:
	for i in most:
		if cond.call(): return true
		w.tick()
	return cond.call()

func fresh(level := 100) -> void:
	# 99 is what the top level used to be. Checks that ask for it want somebody who can do everything.
	if level == 99: level = DB.TOP
	p.stop()
	p.busy = 0; p.stunned = 0; p.dying = false; p.attack_cd = 0; p.eat_cd = 0; p.under_attack_by = null
	w.timers.clear()
	for n in w.npcs:
		n.target = null
		if n.dead: n._respawn()
	Game.new_game()
	Game.inv.fill(null)
	Game.equip.clear()
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(level)) if level > 1 else 0.0
	Game.hp = Game.max_hp()
	Game.prayer_points = Game.lvl("prayer")
	Game.hud.close_windows()
	for o in Hunter.active_traps(): o.trap = ""; o.set_model(Hunter.TRAPS[Hunter.kind_of(o)].models[2]); if o.id == "trap": w.remove_object(o)
	House.refresh()
	w.boat.rebuild()
	w.boat.moor()
	p.teleport(Vector2i(63, 65))

func obj(id: String) -> WorldObject:
	var best: WorldObject = null
	for o in w.objects: if o.id == id and not o.depleted and (best == null or o.dist(p.tile) < best.dist(p.tile)): best = o
	return best
func npc(id: String) -> Npc:
	for n in w.npcs: if n.id == id and not n.dead: return n
	return null
func slot(id: String) -> int:
	for i in Game.INV_SIZE: if Game.inv[i] != null and Game.inv[i].id == id: return i
	return -1
## A place on foot to start from: town, the dungeon ladder, or the harbour of the right island.
func start_for(t: Vector2i) -> Vector2i:
	if t.y >= MapData.SURFACE_H: return MapData.deep(10, 151)
	if t.x < 128 or w.paths.same_area(Vector2i(63, 65), t): return Vector2i(63, 65)
	for k in Packs.all: for q: Vector2i in k.arrivals(): if w.paths.same_area(q, t): return q
	var best := Vector2i.ZERO
	var near_d := INF
	for q: String in Sea.PORTS:
		var d := Vector2(Sea.PORTS[q].board[0], Sea.PORTS[q].board[1]).distance_to(t)
		if d < near_d: near_d = d; best = Sailing.land(q)
	return best

func near(e: Entity) -> void:
	var path := w.path_to_entity(start_for(e.tile), e, int(e.def.get("far", 1)))
	if e.tile.y >= MapData.SURFACE_H: path = w.path_to_entity(MapData.deep(10, 151), e, int(e.def.get("far", 1)))
	if e.id == "hollow_king" or e.id == "crypt_door": path = w.path_to_entity(MapData.deep(100, 142), e)
	if not path.is_empty() and e.dist(path[-1]) <= maxi(1, int(e.def.get("far", 1))) and (not e.def.get("free", false) or path[-1] == e.tile): p.teleport(path[-1])
	elif e.tile.y >= MapData.SURFACE_H and e.beside(MapData.deep(10, 151)): p.teleport(MapData.deep(10, 151))
	elif e.beside(start_for(e.tile)): p.teleport(start_for(e.tile))
	else:
		# Somewhere the usual starting places do not lead, such as inside a city wall. test_reach checks that people can get there.
		for z in range(e.tile.y - 1, e.tile.y + e.size.y + 1): for x in range(e.tile.x - 1, e.tile.x + e.size.x + 1):
			var t := Vector2i(x, z)
			if not w.is_blocked(t) and e.beside(t) and not w.wall_between(t, e): p.teleport(t); return

func run() -> void:
	w = main.world
	p = w.player
	main.playing = false
	Weather.held = "fair"
	Game.message.connect(func(t: String, _c: Color) -> void: log_lines.append(t))
	var a := OS.get_cmdline_user_args()
	var i := a.find("--test")
	var suites: PackedStringArray = a[i + 1].split(",") if a.size() > i + 1 else PackedStringArray(["rules", "reach", "skills", "make", "combat", "quests", "systems", "house", "hunter", "ui", "text", "styles", "beat", "stroke", "weather", "exchange", "clicks", "crowd", "sound", "sailing", "crabs", "fixes", "bags", "givers", "pad", "packs"])
	for s in suites:
		var before := passed
		var bad := failed.size()
		if s.begins_with("packs"): await test_packs(s.get_slice(":", 1) if ":" in s else "")
		else: await call("test_" + s)
		print("%s: %d passed, %d failed" % [s, passed - before, failed.size() - bad])
	print("TOTAL %d passed, %d failed" % [passed, failed.size()])
	get_tree().quit(1 if failed.size() > 0 else 0)

## Somebody who goes where the journal sends them, and talks to whoever's there, is offered the quest then and there. These begin some other way.
const ELSEWHERE := ["ate", "coals", "embers", "demand", "cupboard", "ogre", "lorn"]
func test_givers() -> void:
	for q: String in DB.QUESTS:
		if not DB.QUESTS[q].has("giver") or q in ELSEWHERE: continue
		var ok := false
		for path: Array in [[0], [1], [2], [0, 0], [3], [1, 0], [2, 0], [0, 1], [1, 1], [0, 0, 0], [0, 1, 0], [4]]:
			if ok: break
			ok = await _first_words(q, path)
		check(ok, "%s offers %s the first time you talk" % [DB.npc_name(DB.QUESTS[q].giver) if DB.has_method("npc_name") else DB.QUESTS[q].giver, q])
	Hours.held = -1.0

## One conversation with somebody new, answering with the choices in path. True if it ended in the quest.
func _first_words(q: String, path: Array) -> bool:
	fresh(100)
	_done_before(q)
	for k in Packs.all: k.started()
	w.refresh_conditions(); w._wake()
	var n := npc(DB.QUESTS[q].giver)
	if n == null: return false
	if not n.present(): Hours.held = 0.8; ticks(1)
	near(n)
	var at := [0]
	Game.hud.auto_talk = func(o: Array) -> int:
		var c: int = 0 if "(Start quest)" in o[0] else (mini(path[at[0]], o.size() - 1) if at[0] < path.size() else o.size() - 1)
		at[0] += 1
		return c
	p.interact(n, "Talk-to"); ticks(3)
	for f in 300:
		await get_tree().process_frame
		if Game.hud.cur_talk == null: break
	Game.hud.auto_talk = Callable(); Hours.held = -1.0
	Game.hud.close_windows()
	return Quest.started(q)

func _done_before(q: String) -> void:
	var n: Dictionary = DB.QUESTS[q].get("needs", {})
	for r: String in n.get("quests", []) + n.get("also", []): if DB.QUESTS.has(r): Game.quests[r] = 100; _done_before(r)
	for r: String in DB.QUESTS: if r != q and Game.quest_points() < int(n.get("points", 0)): Game.quests[r] = 100

func test_rules() -> void:
	# Somebody who played before version 3.1 keeps every level, and as much of the next one.
	var last := -1.0
	for lv in range(1, 120):
		for f: float in [0.0, 0.5, 0.98]:
			var had: float = DB._old_table[lv] + f * (DB._old_table[lv + 1] - DB._old_table[lv])
			var now := DB.carried(had)
			var want := lv if lv < 99 else DB.TOP
			if DB.level_for(now) != want or now <= last: check(false, "level %d and %.2f became %d" % [lv, f, DB.level_for(now)])
			last = now
	check(last > 0.0 and DB.level_for(DB.carried(13034431.0)) == DB.TOP, "old levels are carried over, and the old top one is the new top one")
	for lv in range(1, 121): check(DB.xp_table[lv + 1] > DB.xp_table[lv], "level %d asks for more than %d" % [lv + 1, lv])
	# Every quest can be started by somebody who has finished only quests that could be started before it.
	fresh(99)
	var open_now: Array = DB.QUESTS.keys()
	var turn := 0
	while not open_now.is_empty() and turn < 80:
		turn += 1
		var ready: Array = open_now.filter(func(q: String) -> bool: return Quest.can_start(q))
		if ready.is_empty(): break
		for q: String in ready: Game.quests[q] = 100; open_now.erase(q)
	check(open_now.is_empty(), "every quest can be reached from a new game, in %d rounds. Left over: %s" % [turn, open_now])
	# Somebody can actually be found to start each one with.
	# A few begin by walking into something instead, and say so.
	for q: String in DB.QUESTS: if DB.QUESTS[q].has("giver") or String(DB.QUESTS[q].get("start", "")).length() < 12: check(w.npcs.any(func(n: Npc) -> bool: return n.id == DB.QUESTS[q].get("giver", "")) or w.objects.any(func(o: WorldObject) -> bool: return o.id == DB.QUESTS[q].get("giver", "")), "%s has somebody to give it: %s" % [q, DB.QUESTS[q].get("giver", "nobody")])
	fresh()
	check(DB.xp_for(2) == 85, "level 2 takes 85, not %d" % DB.xp_for(2))
	check(absi(DB.xp_for(50) - 109000) < 20000 and absi(DB.xp_for(100) - 3400000) < 200000, "level 50 takes %d in all, and level 100 %d" % [DB.xp_for(50), DB.xp_for(100)])
	check(DB.level_for(84.9) == 1 and DB.level_for(85) == 2 and DB.level_for(9.0e9) == DB.TOP, "level boundary")
	fresh(1)
	Game.xp["hitpoints"] = float(DB.xp_for(10))
	check(Game.combat_level() == 3, "new character is combat 3, got %d" % Game.combat_level())
	fresh(99)
	check(Game.combat_level() in [118, 119, 120], "the most renown there's is about 120, got %d" % Game.combat_level())
	check(DB.SKILLS.size() == 25, "25 skills")
	check(Combat.max_hit("melee") == int(((99 + Combat.START) * 64 + 320) / 640.0), "max hit formula")
	# Whatever is in your hand, a minute of it is worth about the same, and the slowest things land the heaviest blows.
	for q: Array in [[15, "steel"], [30, "verdite"], [40, "sunsteel"]]:
		fresh(q[0]); var each := {}; var blow := {}
		for k: String in ["dagger", "sword", "battleaxe", "greatsword"]:
			Game.equip = {"weapon": {"id": "%s_%s" % [q[1], k], "qty": 1}}
			var h := Combat.heft("melee"); blow[k] = h
			each[k] = Combat.hit_chance(Combat.attack_roll("melee"), (int(q[0]) + 9) * 64) * (h + 1.0) / 2.0 / int(Game.weapon().speed)
		check(each.values().min() > each.values().max() * 0.72, "at level %d every kind of blade is worth carrying: %s" % [q[0], each])
		check(blow.greatsword > blow.battleaxe and blow.battleaxe > blow.sword and blow.sword > blow.dagger, "and the biggest hits hardest: %s" % blow)
	fresh(90); Game.equip = {"weapon": {"id": "sunsteel_greatsword", "qty": 1}}; check(Combat.swing() == 1.0, "by level 90 it's all the weapon's own doing")
	fresh(99); Game.equip.clear()
	Game.combat_style = Moods.CROSS; check(Combat.max_hit("melee") == int(((99 + Combat.START) * 64 + 320) / 640.0 * 1.1), "somebody cross hits harder"); Game.combat_style = 0
	check(is_equal_approx(Combat.hit_chance(100, 50), 1.0 - 52.0 / 202.0) and is_equal_approx(Combat.hit_chance(50, 100), 50.0 / 202.0), "hit chance formula")
	for r in DB.recipes:
		for id: String in r["in"]: check(DB.items.has(id), "recipe input exists: " + id)
		for t: String in r.tools: check(DB.items.has(t), "recipe tool exists: " + t)
		check(DB.items.has(r.out), "recipe output exists: " + r.out)
	for n: String in DB.NPCS:
		for d: Array in DB.NPCS[n].get("always", []) + DB.NPCS[n].get("drops", []): check(d[0] == "nothing" or DB.items.has(d[0]) or (String(d[0]).begins_with("@") and DB.DROP_TABLES.has(String(d[0]).substr(1))), "%s drop exists: %s" % [n, d[0]])
		for d: Array in DB.NPCS[n].get("rare", []): check(DB.items.has(d[0]) and int(d[1]) > 0, "%s rare drop exists: %s" % [n, d[0]])
		if DB.NPCS[n].has("look"):
			var l: Dictionary = DB.LOOKS[DB.NPCS[n].look]
			for k in ["weapon", "shield"]: check(l.get(k, "") == "" or DB.items.has(l[k]), "%s holds a real item" % n)
	for l: String in DB.DROP_TABLES: for d: Array in DB.DROP_TABLES[l]: check(DB.items.has(d[0]), "shared drop exists: %s" % d[0])
	for s: String in DB.SHOPS: for i: Array in DB.SHOPS[s].stock: check(DB.items.has(i[0]), "shop item exists: " + i[0])
	for s: Dictionary in DB.SPELLS: for r: String in s.runes: check(DB.items.has(r), "mote exists: " + r)
	for s: String in DB.SKILLS: check(not Windows.unlocks(s).is_empty() or s == "hitpoints", "skill guide has entries: " + s)
	for id: String in DB.items:
		# Whatever is worn has to be seen.
		if DB.items[id].get("equip", {}).get("slot", "") == "head":
			People.ready()
			var on: Array = People.dressed({"head": {"id": id, "qty": 1}}, Game.look)[0]
			check(on.any(func(q: String) -> bool: return (q in People.HATS or q in People.COVERS_HAIR or q == "coif") and People.parts.has(q)), "%s shows when it is worn: %s" % [id, on])
		check(ResourceLoader.exists("res://assets/icons/%s.png" % id) and Models.item(id) != null, "item has icon and model: " + id)
	# Every item can be obtained somewhere.
	var src := {"coins": 1, "burnt_food": 1, "weeds": 1, "crypt_key": 1, "hollow_crown": 1, "stolen_ledger": 1, "champion_cape": 1, "wheat": 1, "flax": 1, "wool": 1, "bucket_water": 1, "bucket_milk": 1, "leather": 1, "wolfhide": 1, "drakehide": 1}
	for r in DB.recipes: src[r.out] = 1
	for s: String in DB.SHOPS: for i: Array in DB.SHOPS[s].stock: src[i[0]] = 1
	for n: String in DB.NPCS: for d: Array in DB.NPCS[n].get("always", []) + DB.NPCS[n].get("drops", []): src[d[0]] = 1
	for t: String in DB.TREES: src[DB.TREES[t].log] = 1
	for r: String in DB.ROCKS: src[DB.ROCKS[r].ore] = 1
	for f: String in DB.FISHING: for c: Array in DB.FISHING[f]["catch"]: src[c[0]] = 1
	for n: String in DB.PICKPOCKET: for d: Array in DB.PICKPOCKET[n].loot: src[d[0]] = 1
	for st: String in DB.STALLS: for d: Array in DB.STALLS[st].loot: src[d[0]] = 1
	for c: String in DB.CROPS: src[DB.CROPS[c].gives] = 1; src[DB.CROPS[c].gives.replace("grimy_", "")] = 1
	for a: String in DB.ALTARS: src[a + "_rune"] = 1
	for g in ["sapphire", "emerald", "ruby", "diamond"]: src["uncut_" + g] = 1
	for k in ["attack", "strength", "defence", "energy", "prayer", "ranging", "magic", "hunting", "seafaring"]: for d in 3: src["%s_potion_%d" % [k, d + 1]] = 1
	for n: String in Hunter.PREY: for l: Array in Hunter.PREY[n].loot: src[l[0]] = 1
	for k: String in Sea.SALVAGE:
		src[k + "_salvage"] = 1
		for l: Array in Sea.SALVAGE[k]:
			src[l[0]] = 1
			check(DB.items.has(l[0]), "salvage item exists: " + l[0])
	src["navigator_cape"] = 1
	src["coconut"] = 1
	for k: String in House.BUILDS: for b: Array in House.BUILDS[k]: for i: String in b[2]: check(DB.items.has(i), "%s material exists: %s" % [b[0], i])
	for q: String in Sea.WANTS: for i: Array in Sea.WANTS[q]: check(DB.items.has(i[0]), "wanted item exists: " + i[0])
	for l: Array in [Sea.HULLS, Sea.SAILS, Sea.HOOKS]: for u: Dictionary in l: for i: String in u.get("needs", {}): check(DB.items.has(i), "boat part material exists: " + i)
	for n: String in DB.NPCS: for d: Array in DB.NPCS[n].get("rare", []): src[d[0]] = 1; check(DB.items.has(d[0]), "rare drop exists: " + d[0])
	for pk in Packs.all: for g: String in pk.gifts(): src[g] = 1; check(DB.items.has(g), "gift exists: " + g)
	var orphan: Array = []
	# Half-made draughts are left over from before version 6.3.
	for id: String in DB.items: if not src.has(id) and not id.ends_with("_unf"): orphan.append(id)
	check(orphan.is_empty(), "items with no way to get them (other than the Exchange): %s" % [orphan])

## Every connected piece of land the player can get to, with one tile in each: on foot, by stairs and caves, by boat, and by a pack's own ways.
func lands() -> Dictionary:
	var seen := {}
	var add := func(t: Vector2i) -> bool:
		var a := w.paths.area_at(t)
		if a == 0 or seen.has(a): return false
		seen[a] = t
		return true
	add.call(Vector2i(63, 65))
	add.call(MapData.deep(100, 142))
	for q: String in Sea.PORTS: add.call(Sailing.land(q))
	for pk in Packs.all: for t: Vector2i in pk.arrivals(): add.call(t)
	var more := true
	while more:
		more = false
		for o in w.objects:
			if not o.data.has("to") or not touch(o, seen): continue
			if add.call(Vector2i(o.data.to[0], o.data.to[1])): more = true
	return seen

## A tile from which something can be used, on land the player can get to.
func touch(e: Entity, seen: Dictionary) -> Variant:
	var far: int = maxi(1, e.def.get("far", 1))
	if e is Npc: far = 2
	for z in range(e.tile.y - far, e.tile.y + e.size.y + far): for x in range(e.tile.x - far, e.tile.x + e.size.x + far):
		var t := Vector2i(x, z)
		if w.is_blocked(t) or not seen.has(w.paths.area_at(t)): continue
		if e.def.get("free", false) and e.dist(t) == 0: return t
		if e.dist(t) == 0: continue
		if far == 1 and (not e.beside(t) or w.wall_between(t, e)): continue
		return t
	return null

func test_reach() -> void:
	# Chairs by a table face it.
	var rooms: MapData = main.world.map
	var sat: Array = []
	var laid: Array[Vector2] = []
	for key: int in rooms.chunks: for m: String in rooms.chunks[key]:
		var r: PackedFloat32Array = rooms.chunks[key][m]
		for i in range(0, r.size(), 5):
			if m in ["chair", "fc_chair", "named_chair"]: sat.append([Vector2(r[i], r[i + 2]), r[i + 3]])
			elif m.contains("table"): laid.append(Vector2(r[i], r[i + 2]))
	var wrong := sat.filter(func(c: Array) -> bool:
		var by := laid.filter(func(t: Vector2) -> bool: return t.distance_to(c[0]) < 1.45)
		return not by.is_empty() and not by.any(func(t: Vector2) -> bool: return Vector2(sin(c[1]), cos(c[1])).dot((t - c[0]).normalized()) > -0.5))
	check(sat.size() > 60 and wrong.is_empty(), "nobody sits with their back to the table %s" % [wrong.slice(0, 4)])
	for q: Dictionary in w.map.zones:
		if q.kind != "up": continue
		var c: Vector2i = q.rect.get_center()
		var b: Vector2i = q.base.get_center()
		var up: float = w.map.world_pos(c.x + 0.5, c.y + 0.5).y - w.map.height(b.x + 0.5, b.y + 0.5)
		check(up > 2.0 and up < 14.0, "upstairs at %s is %.1f above the ground floor" % [b, up])
	# Wherever a ship, a spell, a ladder or a door puts somebody down, there is room to stand and to step away.
	var down: Array = []
	for n: String in DB.TRAVEL: for i: String in DB.TRAVEL[n].stops: down.append([n + " " + i, DB.TRAVEL[n].stops[i].at])
	for q: Dictionary in DB.SPELLS: if q.has("to"): down.append([q.id, q.to])
	for o in w.objects: if o.data.has("to"): down.append([o.id, o.data.to])
	for q: String in Sea.PORTS: var l: Vector2i = Sailing.land(q); down.append([q, [l.x, l.y]])
	for r: Array in down:
		var c := Vector2i(int(r[1][0]), int(r[1][1]))
		var free := 0
		for z in range(-1, 2): for x in range(-1, 2): if (x != 0 or z != 0) and not w.is_blocked(c + Vector2i(x, z)): free += 1
		check(not w.is_blocked(c) and free > 0, "%s puts you somewhere you can stand, at %s" % [r[0], c])
	fresh()
	Game.house.rooms = House.ROOMS.keys()
	House.refresh()
	# The Viaduct is built from one end, so it is looked at with one arch to go.
	var bridge: Pack = Packs.all.filter(func(q: Pack) -> bool: return q.id == "viaduct")[0]
	bridge.all().k = bridge.ARCHES - 1
	bridge.started()
	var seen := lands()
	Game.flags.erase("vd")
	for e: Entity in (w.objects as Array) + (w.npcs as Array):
		if e.def.get("sea", false): continue
		if e is Npc: check(not w.is_blocked(e.tile), "%s stands on open ground at %s" % [e.id, e.tile])
		var t: Variant = touch(e, seen)
		check(t != null, "can reach %s at %s" % [e.id, e.tile])
		if t == null: continue
		var from: Vector2i = seen[w.paths.area_at(t)]
		p.place(from)
		p.interact(e, "Attack" if e is Npc and e.attackable() else "x")
		var ok: bool = not p.path.is_empty() or p.in_reach()
		if ok and not p.path.is_empty(): p.tile = p.path[-1]; ok = p.in_reach()
		check(ok, "the way to %s at %s works" % [e.id, e.tile])
		p.stop()
	for o in w.objects:
		if o.data.has("to"): check(not w.is_blocked(Vector2i(o.data.to[0], o.data.to[1])), "%s at %s leads to open ground" % [o.id, o.tile])
	p.place(Vector2i(63, 65))
	var crypt := w.find_path(MapData.deep(10, 151), MapData.deep(107, 141))
	check(crypt.is_empty() or crypt[-1].x < 98, "the crypt is sealed until the door opens")
	for s: Dictionary in DB.SPELLS: if s.type == "teleport": check(not w.is_blocked(Vector2i(s.to[0], s.to[1])), "teleport lands on open ground: " + s.id)
	for l: Array in w.map.labels:
		var spot := false
		for r in 9: for i in range(-r, r + 1): for j in range(-r, r + 1): if not spot and w.map.inside(l[1] + i, l[2] + j) and seen.has(w.paths.area_at(Vector2i(l[1] + i, l[2] + j))): spot = true
		check(spot, "can get close to " + l[0])
	for q: String in Sea.PORTS: check(q == "saltwhistle" or w.find_path(Vector2i(63, 65), Sailing.land(q)).is_empty() or w.find_path(Vector2i(63, 65), Sailing.land(q))[-1] != Sailing.land(q), "%s can only be reached by sea" % q)
	# Real walk: tick the player all the way to the mine.
	p.walk_to(Vector2i(100, 28))
	check(until(func() -> bool: return p.path.is_empty(), 400) and p.tile == Vector2i(100, 28), "walk from town to the mine, ended at %s" % p.tile)

## One fish at a time, and it has to be brought in.
func reel() -> void:
	fresh(1)
	Game.add_item("net")
	var o := obj("fish_net")
	near(o); p.interact(o, "Net"); ticks(8)
	check(p.activity.is_valid() and Reel.on(o) and Reel.line > 0.0 and Reel.line < 1.0 and Game.xp.fishing > 0.0, "something's on the line: %s %.2f" % [Reel.fish, Reel.line])
	p.stop()
	fresh(1); Game.add_item("harpoon"); o = obj("fish_deep"); near(o); p.interact(o, "Harpoon"); ticks(8)
	check(not p.activity.is_valid() and "nearer level %d Angling" % DB.FISHING.Harpoon["catch"][-1][1] in log_lines[-1], "a barrelfish only laughs at a beginner: %s" % log_lines[-1])
	# A stronger fish than you ought to have
	fresh(22); Game.add_item("harpoon"); near(o); p.interact(o, "Harpoon")
	check(until(func() -> bool:
		Game.hp = Game.max_hp()
		if not p.activity.is_valid() and p.target == null: p.interact(o, "Harpoon")
		return Game.has("raw_tuna"), 1500), "ten levels short, and it still comes in sooner or later")
	# Something bigger
	fresh(40); Game.add_item("net"); o = obj("fish_net"); near(o); Actions.fish(o, "Net"); p.activity.call()
	var turned := false
	for i in 400:
		Reel.fish = Reel.row("raw_anchovies"); Reel.line = 0.5
		Reel._taken()
		if Reel.fish[0] == "raw_herring": turned = true; break
	check(turned and Reel.line == 0.0 and "hold of" in log_lines[-1], "something bigger takes the little one")
	Reel._hold = true; p.activity.call()
	check(Game.has("raw_herring") and Reel.fish.is_empty(), "and hanging on brings it straight in")
	for id: String in Reel.BIGGER: check(not Reel.row(id).is_empty() and not Reel.row(Reel.BIGGER[id]).is_empty() and int(Reel.row(Reel.BIGGER[id])[1]) >= int(Reel.row(id)[1]) - 8, "%s is eaten by something" % id)
	# It pays about what it always has, at every level.
	for q: Array in [[1, "Net"], [20, "Lure"], [40, "Lure"], [45, "Harpoon"], [60, "Harpoon"], [85, "Harpoon"], [99, "Cage"]]:
		var lv: int = q[0]
		var l: Array = DB.FISHING[q[1]]["catch"]
		fresh(lv)
		lv = Game.lvl("fishing")
		var was := 0.0
		var left := 1.0
		for c: Array in l:
			if lv < int(c[1]): continue
			var ch := clampf(0.28 + (lv - int(c[1])) * 0.009, 0.0, 0.85)
			was += left * ch * float(c[2]); left *= 1.0 - ch
		var now := 0.0
		var goes := 0.0
		for i in 4000: var c := Reel.bite(l); now += float(c[2]); goes += 1.0 / Reel.pull(int(c[1]), l)
		check(now / goes > was * 0.78 and now / goes < was * 1.25, "%s at level %d teaches %.1f a go, and used to teach %.1f" % [q[1], lv, now / goes, was])
	fresh()

## A grave stays for a while, does better in company, and gives a bit of candle back.
func graves() -> void:
	fresh(40)
	p.teleport(Vector2i(63, 81))
	Game.add_item("bones", 3); Game.add_item("big_bones", 2)
	var x: float = Game.xp.prayer
	Game.prayer_points = 1.0
	Actions.item_action(slot("bones"), "Bury"); ticks(10)
	var g := Graves.near(p.tile)
	check(g != null and int(g.data["in"]) == 3 and Game.count("big_bones") == 2 and not Game.has("bones"), "three bones in one grave, and the big ones still in the satchel")
	check(is_equal_approx(Game.xp.prayer - x, DB.BONES.bones * (1.0 + 1.03 + 1.06)), "they do better in company: %s" % (Game.xp.prayer - x))
	Actions.item_action(slot("big_bones"), "Bury"); ticks(8)
	check(int(g.data["in"]) == 5 and Graves.all.size() == 1, "there's room in it for more")
	ticks(40)
	check(Game.prayer_points >= 1.0 + 3 * Graves.light("bones") + 2 * Graves.light("big_bones") - 0.5 and int(g.data["light"]) == 0, "standing by it gives the candle back, and then it's done: %s" % Game.prayer_points)
	near(g); p.interact(g, "Read-marker"); ticks(3)
	check("5 of them" in log_lines[-1], "it says how many: %s" % log_lines[-1])
	p.stop(); ticks(Graves.STAYS + 5)
	check(Graves.near(p.tile, 50) == null and (not is_instance_valid(g) or g.is_queued_for_deletion()), "and after a while it's grass again")
	fresh()

## Motes that were thrown come back to a staff of their own kind.
func staves() -> void:
	fresh(60)
	Game.equip = {"weapon": {"id": "staff_air", "qty": 1}}
	Game.add_item("air_rune", 30); Game.add_item("mind_rune", 30); Game.add_item("water_rune", 30)
	check(not Charms.pay({"air_rune": 31}, true, true).is_empty() and Charms.pay({"air_rune": 31}, true) == "", "a staff only does without for what isn't thrown")
	var n := npc("goblin"); near(n); n.max_hp = 500; n.hp = 500
	for i in 6: Combat.player_attack(p, n, "air_strike")
	Combat.player_attack(p, n, "water_strike")
	var spent := 30 - Game.count("air_rune")
	check(spent >= 4 and int(n.motes.get("air_rune", 0)) == spent and not n.motes.has("water_rune"), "six puffs take breeze motes: %d" % spent)
	Combat._motes_home(n)
	check(Game.count("air_rune") == 30 and Game.count("water_rune") < 30 and n.motes.is_empty(), "and they come back when it goes down, and the others don't")
	Combat.player_attack(p, n, "air_strike"); Game.equip.erase("weapon"); Combat._motes_home(n)
	check(Game.count("air_rune") < 30, "not without the staff")
	n.max_hp = int(n.def.hp); n.hp = n.max_hp; p.stop()
	fresh()

## A clock, a gramophone and a telescope, for people who have built everything else.
func late_things() -> void:
	fresh(99)
	Game.house = {"rooms": House.ROOMS.keys(), "built": {"clock": 1, "gramophone": 1, "telescope": 1, "globe": 1}, "used": {}, "at": {}}
	House.refresh()
	p.teleport(Vector2i(74, 37))
	Game.hud.auto_choose = 0; Hours.held = -1.0
	House.use(spot("clock"), "Wait")
	for i in 40: await get_tree().process_frame
	check(absf(wrapf(Hours.real() - 0.03, -0.5, 0.5)) < 0.02, "the clock gets it to be first light: %.2f" % Hours.real())
	Game.hud.auto_choose = -1
	check(House.tune() == "", "the gramophone waits to be asked")
	House.play("town")
	check(House.tune() == "town", "and then it plays")
	p.teleport(Vector2i(63, 65)); check(House.tune() == "", "but only at home")
	p.teleport(Vector2i(74, 37)); House.play(""); check(House.tune() == "", "and it can be stopped")
	Game.hud.windows.open_records(); Game.hud.close_windows()
	var x: float = Game.xp.noticing
	House.use(spot("telescope"), "Look-through")
	check(Game.xp.noticing > x and Game.hud.windows.win != null, "there's a lot to see through the telescope")
	x = Game.xp.noticing; House.use(spot("telescope"), "Look-through"); check(Game.xp.noticing == x, "but it only teaches somebody now and then")
	Game.hud.close_windows()
	Game.house.at = {"telescope": [75, 37, 0], "clock": [74, 36, 0], "globe": [76, 36, 0]}; House.refresh()
	check(House.corner("lookout"), "three things to look at make a lookout")
	x = Game.xp.noticing; Game.add_xp("noticing", 100.0); check(Game.xp.noticing - x >= 109.9, "and it helps: %.0f" % (Game.xp.noticing - x))

## Furniture goes where it's put, and what goes together does something.
func arrange() -> void:
	var kept: Dictionary = Game.house.duplicate(true)
	check(House.tiles("altar", 74, 30, 1).size() == 2 and House.tiles("altar", 74, 30, 1)[1] == Vector2i(74, 31), "things can be turned round")
	Game.house.rooms = House.ROOMS.keys(); House.refresh()
	for pid: String in House.SPOTS:
		Game.house.built = {pid: 1}; Game.house.at = {}
		var q: Array = House.SPOTS[pid]
		check(House.fits(pid, q[1], q[2], q[3]) == "", "the %s fits where it usually goes: %s" % [pid, House.fits(pid, q[1], q[2], q[3])])
	Game.house.built = {}; for pid: String in House.SPOTS: Game.house.built[pid] = 1
	Game.house.at = {}
	for pid: String in House.SPOTS: check(House.fits(pid, House.SPOTS[pid][1], House.SPOTS[pid][2], House.SPOTS[pid][3]) == "", "and so it does with everything else there: " + pid)
	House.refresh()
	check(House.fits("chair", 70, 39, 0) != "" and House.fits("chair", 69, 35, 0) != "" and House.fits("chair", 60, 60, 0) != "" and House.fits("chair", 66, 42, 0) != "" and House.fits("garden_1", 70, 37, 0) != "" and House.fits("altar", 72, 38, 0) != "", "not in a doorway, nor on the bookcase, nor in the street, nor in the rain, nor through a wall")
	check(House.put("chair", 71, 36, 2) and w.is_blocked(Vector2i(71, 36)) and not w.is_blocked(Vector2i(72, 39)) and spot("chair").tile == Vector2i(71, 36) and w.object_at(Vector2i(71, 36)) == spot("chair") and w.object_at(Vector2i(72, 39)) == null, "a chair goes where it's put")
	check(House.corner("reading") and Game.flags.corners.has("reading"), "by the fire, next to the books")
	Game.energy = 90.0; Game.xp.hitpoints = float(DB.xp_for(40)); Game.hp = 10; near(spot("chair")); p.interact(spot("chair"), "Sit-in"); ticks(12); check(Game.hp >= 35, "and it does you good: %d" % Game.hp); p.stop()
	check(House.put("chair", 74, 38, 0) and not House.corner("reading"), "not from the next room, though")
	check(House.fits("trophy", 75, 37, 0) != "" and House.fits("trophy", 76, 38, 3) == "" and House.fits("trophy", 76, 38, 1) != "", "a picture wants a wall, and its back to it")
	check(House.put("stove", 66, 38, 3) and spot("stove").tile == Vector2i(66, 38) and House.room_at(Vector2i(66, 38)) == "bedroom", "somebody might want an oven in the bedroom")
	# Walling somebody in
	Game.house.at = {}; Game.house.built = {"wardrobe": 1, "strongbox": 1, "bookcase": 1, "sink": 1}; House.refresh()
	House.put("wardrobe", 74, 32, 0); House.put("strongbox", 74, 33, 0)
	check(House.fits("bookcase", 74, 31, 0) == "", "there's still a way round")
	Game.house.at["bookcase"] = [74, 31, 0]; Game.house.at["sink"] = [74, 34, 0]
	check(House.fits("strongbox", 74, 33, 0) == "", "a wall of cupboards is all right as long as there's a way past")
	Game.house.built["globe"] = 1; Game.house.built["anvil"] = 1; Game.house.at["anvil"] = [76, 31, 0]
	check(House.fits("globe", 74, 30, 0) != "", "and not when there isn't: %s" % House.fits("globe", 74, 30, 0))
	# It is all in the save
	Game.house.at = {}; House.put("sink", 71, 31, 1)
	var d: Dictionary = JSON.parse_string(JSON.stringify(Game.to_dict())); Game.from_dict(d); House.refresh()
	check(House.place_of("sink") == [71, 31, 1] and spot("sink").tile == Vector2i(71, 31), "and it stays there")
	d.house.erase("at"); Game.from_dict(d); House.refresh(); check(spot("sink").tile == Vector2i(70, 30), "an old house is just as it was")
	# Too hard, and much too hard
	fresh(20); Game.house.rooms = ["parlour"]; House.refresh(); p.teleport(Vector2i(70, 37))
	for i: Array in [["hammer", 1], ["saw", 1], ["willow_plank", 4], ["yew_plank", 5]]: Game.add_item(i[0], i[1])
	House.build(spot("bookcase"), 3); ticks(4); check(House.tier("bookcase") == 0, "nobody at level 20 makes a yew bookcase")
	House.build(spot("bookcase"), 2); ticks(4); check(House.tier("bookcase") == 0, "a willow one takes a while"); ticks(8); check(House.tier("bookcase") == 2, "but it gets there")
	Game.house = kept; House.refresh()

## Three to a bed, and who is next to whom.
func beds() -> void:
	for f: Array in Farming.FRIENDS: check(DB.CROPS.has(f[0]) and DB.CROPS.has(f[1]) and DB.CROPS.has(f[2]) and DB.CROPS[f[0]].type == DB.CROPS[f[1]].type and DB.CROPS[f[2]].type == DB.CROPS[f[0]].type, "%s and %s share a kind of bed" % [f[0], f[1]])
	for f: Array in Farming.QUARRELS: check(DB.CROPS.has(f[0]) and DB.CROPS.has(f[1]) and DB.CROPS[f[0]].type == DB.CROPS[f[1]].type and Farming.between(f[0], f[1])[0] == -1, "%s and %s could meet" % [f[0], f[1]])
	# Everything but what the farms sell can be bred from something easier.
	for kind: String in ["allotment", "herb"]:
		var have := {}
		for c: String in DB.CROPS: if DB.CROPS[c].type == kind and int(DB.CROPS[c].level) <= 13: have[c] = true
		for i in 8: for f: Array in Farming.FRIENDS: if have.has(f[0]) and have.has(f[1]): have[f[2]] = true
		for c: String in DB.CROPS: if DB.CROPS[c].type == kind: check(have.has(c), "%s can be had from its neighbours" % c)
	fresh(40)
	for i: Array in [["seed_dibber", 1], ["spade", 1], ["potato_seed", 9], ["cabbage_seed", 9], ["onion_seed", 9], ["melon_seed", 2], ["mossleaf_seed", 2], ["la_onion_seed", 1]]: Game.add_item(i[0], i[1])
	var o: WorldObject = w.objects.filter(func(q: WorldObject) -> bool: return q.id == "patch" and q.data.pid == "tallow_allotment")[0]
	Game.patches["tallow_allotment"] = Farming.fresh(); Game.patches["tallow_allotment"].weeds = 0; near(o)
	check(Farming.notes("potato_seed").begins_with("You don't know"), "nobody knows who gets on with whom to begin with")
	check(Farming.sow(o, 0, "potato_seed") and Farming.sow(o, 1, "cabbage_seed") and "get on" in log_lines[-1] and "cabbage" in Farming.notes("potato_seed"), "until they've seen it: %s" % Farming.notes("potato_seed"))
	check(not Farming.sow(o, 0, "onion_seed") and not Farming.sow(o, 2, "mossleaf_seed") and not Farming.sow(o, 2, "la_onion_seed"), "not two in a row, nor a herb with the vegetables, nor anything far too grand")
	check(Farming.sow(o, 2, "melon_seed") and Farming.takes(Farming.bed("tallow_allotment").rows[2]) > 180.0 * 1.7, "what's a bit too grand takes its time")
	check(Farming.mood("tallow_allotment", 0) == 1 and Farming.mood("tallow_allotment", 1) == 1 and Farming.mood("tallow_allotment", 2) == 0, "and how they all feel about it")
	var sums := {1: 0, 0: 0, -1: 0}
	for m: int in sums:
		Game.patches["tallow_allotment"].rows = [{"s": "potato_seed", "at": 0.0, "by": 1.0}, {1: {"s": "cabbage_seed", "at": 0.0, "by": 1.0}, 0: {}, -1: {"s": "onion_seed", "at": 0.0, "by": 1.0}}[m], {}]
		for i in 300: sums[m] += Farming.crop_of("tallow_allotment", 0)
	check(sums[1] > sums[0] + 250 and sums[0] > sums[-1] + 250, "friends give more, and a quarrel gives less: %s" % sums)
	seed(5); Game.xp.farming = float(DB.xp_for(99)); var found_ := 0
	for i in 120:
		Game.inv.fill(null); Game.add_item("spade"); Game.patches["tallow_allotment"] = {"weeds": 0, "compost": false, "rows": [{"s": "potato_seed", "at": -9999.0, "by": 1.0}, {"s": "cabbage_seed", "at": -9999.0, "by": 1.0}, {}]}
		while Farming.pick(o): pass
		found_ += Game.count("strawberry_seed")
	check(found_ > 8 and found_ < 40, "now and then they leave a strawberry between them: %d of 120" % found_)
	# What was growing before version 6.9
	Game.patches = {"tallow_allotment": {"weeds": 0, "seed": "onion_seed", "at": Game.clock - 20.0, "compost": true, "dies_at": 1}, "herb_1": {"weeds": 2, "seed": ""}}
	check(Farming.state("tallow_allotment") == "growing" and Farming.bed("tallow_allotment").rows.size() == 3 and Farming.bed("tallow_allotment").compost and Farming.state("herb_1") == "weeds" and Farming.state("herb_2") == "weeds", "an old bed is three of a kind, and quite well")
	Game.hud.windows.open_bed(o); check(Game.hud.windows.win_name == "bed", "the bed has a window"); Game.hud.close_windows()
	fresh()

## Nothing to wear or hold is locked, but what is too heavy for somebody never does them more good than the best thing of their own level.
func fitting() -> void:
	var kinds := {"weapon": ["atk_melee", "atk_ranged", "atk_magic"], "body": ["def_melee", "atk_ranged", "atk_magic"], "legs": ["def_melee"], "head": ["def_melee"], "shield": ["def_melee"], "ammo": ["rstr"]}
	for l: int in [1, 5, 10, 20, 30, 40, 50, 60, 70, 80]:
		fresh(l)
		for sl: String in kinds: for stat: String in kinds[sl]:
			var mine := 0.0
			var other := 0.0
			var who := ""
			for id: String in DB.items:
				var it: Dictionary = DB.items[id]
				if not it.has("equip") or it.equip.slot != sl or not Fit.grows(it): continue
				var n := float(it.equip.bonus.get(stat, 0))
				if int(Fit.short(it)[1]) <= 0: mine = maxf(mine, n)
				elif n * Fit.part(id) > other: other = n * Fit.part(id); who = id
			check(other <= mine + 0.5 or (stat != Fit._for(DB.items[who]) and other <= mine * 1.3 + 2.0), "level %d, %s %s: %s is worth %.1f, and the best that fits %.1f" % [l, sl, stat, who, other, mine])
	fresh(1)
	Game.add_item("sunsteel_sword"); Game.equip_slot(slot("sunsteel_sword"))
	check(Game.bonus("atk_melee") <= 5 and "hardly lift" in log_lines[-1], "sunsteel is no use to a beginner: %d" % Game.bonus("atk_melee"))
	for k in 3: Game.equip[Sets.SLOTS[k]] = {"id": Sets.pieces("sunsteel")[k], "qty": 1}
	check(Sets.on() == "", "and nor is a set of it")
	fresh(40); for k in 3: Game.equip[Sets.SLOTS[k]] = {"id": Sets.pieces("sunsteel")[k], "qty": 1}
	check(Sets.on() == "sunsteel" and Game.bonus("def_melee") == 82 + 30 + int(DB.items.sunsteel_platelegs.equip.bonus.def_melee), "until they've grown into it")
	fresh(1); Game.add_item("sunsteel_axe"); check(Game.best_tool("axe", "woodcutting") == 1 and Game.owned_tool("axe") == 5, "a sunsteel axe is an axe, in anybody's hands")
	fresh(1); Game.add_item("fenn_cap"); Game.equip_slot(slot("fenn_cap")); check(not Game.equip.has("head"), "clothes that go with a trade still want the trade")
	# Making things over
	fresh(40)
	var over: Array = DB.recipes.filter(func(r: Dictionary) -> bool: return r.has("over"))
	check(over.size() == 50, "fifty things can be made over: %d" % over.size())
	for r: Dictionary in over: check(DB.items.has(r.out) and r["in"].keys().all(func(i: String) -> bool: return DB.items.has(i)), "%s from %s" % [r.out, r["in"]])
	var anvil := obj("anvil"); near(anvil)
	Game.add_item("hammer"); Game.add_item("iron_platebody"); Game.add_item("steel_bar", 3)
	var body: Dictionary = over.filter(func(r: Dictionary) -> bool: return r.out == "steel_platebody")[0]
	fresh(50); near(anvil); Game.add_item("hammer"); Game.add_item("iron_platebody"); Game.add_item("steel_bar", 3)
	Actions.produce(body, 1, anvil); ticks(8)
	check(Game.has("steel_platebody") and not Game.has("iron_platebody") and not Game.has("steel_bar"), "an iron hearthplate and three bars are a steel one: %s" % log_lines[-1])
	Game.add_item("steel_sword"); Game.add_item("cobalt_bar")
	Actions.produce(over.filter(func(r: Dictionary) -> bool: return r.out == "cobalt_sword")[0], 1, anvil); ticks(8)
	check(Game.has("cobalt_sword") and Game.has("steel_bar") and not Game.has("cobalt_bar"), "a carver gives its old metal back")
	# Hard metal
	fresh(20); near(anvil); Game.add_item("hammer"); Game.add_item("steel_bar")
	var dag: Dictionary = DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "steel_dagger" and not r.has("over"))[0]
	check(Actions.slow(dag) > 1.2 and Actions.slow(dag) < 2.5, "seven levels short is slower: %.2f" % Actions.slow(dag))
	Actions.produce(dag, 1, anvil); ticks(5); check(not Game.has("steel_dagger"), "it takes a while"); ticks(12); check(Game.has("steel_dagger"), "but it can be done")
	fresh(1); check(Actions.slow(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "sunsteel_dagger")[0]) < 0.0 and Actions.slow(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "lobster")[0]) < 0.0, "there are limits, and cooking isn't like that")
	fresh()

## Trees come down whole and rocks fall open, and nothing is locked.
func toil() -> void:
	fresh(1)
	Game.add_item("bronze_axe")
	var o := obj("oak")
	near(o); p.interact(o, "Chop down"); ticks(3)
	check(p.activity.is_valid() and "a lot of tree" in log_lines[-1], "a beginner can have a go at an oak: %s" % log_lines[-1])
	check(until(func() -> bool: Game.hp = Game.max_hp(); return o.work > 0.3, 200) and not Game.has("oak_logs"), "nothing comes until it's down")
	p.stop(); ticks(20)
	var was := o.work
	check(was > 0.3, "the cut is still there")
	near(o); p.interact(o, "Chop down"); ticks(3)
	check("where you left off" in log_lines[-1], "and can be gone on with")
	check(until(func() -> bool: Game.hp = Game.max_hp(); return o.depleted, 1500) and Game.count("oak_logs") >= DB.TREES.oak.logs, "down it comes, all at once: %d logs" % Game.count("oak_logs"))
	check(absf(Game.xp.woodcutting - DB.TREES.oak.xp * DB.TREES.oak.logs) < 1.0, "it teaches as much as its logs are worth: %s" % Game.xp.woodcutting)
	check(until(func() -> bool: return not o.depleted, 100) and o.work == 0.0, "it grows back whole")
	# A clean fall
	fresh(50)
	Game.add_item("steel_axe")
	o = obj("willow"); near(o); Actions.chop(o)
	Toil._hit = true; p.activity.call()
	check(o.depleted and Game.count("willow_logs") >= int(DB.TREES.willow.logs) + 1 and Game.count("willow_logs") <= int(DB.TREES.willow.logs) + 2, "a clean fall is one log more: %d" % Game.count("willow_logs"))
	# A full satchel
	fresh(50)
	Game.add_item("steel_axe"); Game.add_item("oak_plank", Game.free_slots() - 2)
	o = obj("willow"); o.depleted = false; o.work = 0.0; near(o); Actions.chop(o)
	Toil._hit = true; p.activity.call()
	check(Game.count("willow_logs") >= 1 and Game.free_slots() == 0 and w.ground_items.any(func(g: GroundItem) -> bool: return g.id == "willow_logs"), "what won't fit is on the ground: %s" % log_lines[-1])
	for g in w.ground_items.duplicate(): if g.id == "willow_logs": g.life = 1
	# A rock, its crack, and somebody else getting there first
	fresh(60)
	Game.add_item("cobalt_pickaxe")
	o = obj("rock_coal"); near(o); Actions.mine(o)
	Toil._hit = true; p.activity.call()
	check(o.work >= Toil.CRACK and "along the crack" in log_lines[-1], "hitting the crack is worth half a lump")
	o.work = 1.8; o.deplete(20)
	check(not p.activity.call() and Game.count("coal") >= 2, "if somebody else finishes it, you still get your share: %d" % Game.count("coal"))
	# Nobody trains faster on what is too hard for them, and nothing is out of reach for ever.
	for l: int in [1, 10, 20, 30, 40, 50, 60, 70, 80, 90]:
		fresh(l)
		var tool := 0
		for i in DB.TOOLS.size(): if l >= int(DB.items[DB.TOOLS[i] + "_axe"].equip.req.get("woodcutting", 1) if DB.items[DB.TOOLS[i] + "_axe"].has("equip") else 1): tool = i
		var best := ""
		var most := 0.0
		for t: String in DB.TREES:
			var r: Dictionary = DB.TREES[t]
			var x := Toil.power({"act": "chop", "skill": "woodcutting", "level": r.level, "hard": r.hard, "easy": 0}, tool) * float(r.xp)
			if x > most: most = x; best = t
		check(int(DB.TREES[best].level) <= l + 4, "the best tree at level %d isn't one that's far too hard: %s" % [l, best])
	fresh()

func gather(o: WorldObject, opt: String, item: String, skill: String, most := 600) -> void:
	near(o)
	var x: float = Game.xp[skill]
	p.interact(o, opt)
	var idle := [0]
	check(until(func() -> bool:
		Game.hp = maxi(Game.hp, Game.max_hp())
		# Something may have picked a fight in the middle of it. Anybody would go back to what they were doing.
		idle[0] = idle[0] + 1 if p.target == null and not p.activity.is_valid() and not p.dying else 0
		if idle[0] > 6 and not Game.has(item): idle[0] = 0; near(o); p.interact(o, opt)
		return Game.has(item), most), "%s %s gives %s" % [opt, o.id, item])
	check(Game.xp[skill] > x or Game.xp[skill] >= 200000000.0, "%s trains %s" % [opt, skill])

## A better tree teaches more than a lesser one, soon after somebody is good enough for it, and there is always a reason to go to new water.
func worth_going() -> void:
	var best := 0.0
	for id: Array in [["willow", 32], ["maple", 47], ["yew", 62], ["elder", 77], ["kingswood", 87], ["laurel", 97]]:
		fresh(id[1]); Game.add_item(("steel" if id[1] < 40 else ("cobalt" if id[1] < 60 else ("verdite" if id[1] < 80 else "sunsteel"))) + "_axe")
		var rate := func(q: String) -> float:
			var t: Dictionary = DB.TREES[q]
			var s := {"act": "chop", "skill": "woodcutting", "tool": "axe", "level": int(t.level), "hard": float(t.hard), "xp": float(t.xp), "n": int(t.logs), "easy": 0}
			return float(t.xp) * int(t.logs) / (Toil.minutes(s, Game.best_tool("axe", "woodcutting")) + 0.08)
		best = rate.call(id[0])
		for q: String in DB.TREES: if int(DB.TREES[q].level) < int(DB.TREES[id[0]].level) - 12: check(rate.call(q) < best, "level %d: %s teaches more than %s" % [id[1], id[0], q])
	var was := 0.0
	for lv in range(20, 100, 4):
		fresh(lv); var top := 0.0
		for f: String in DB.FISHING:
			var l: Array = DB.FISHING[f]["catch"]
			if int(l[-1][1]) > lv: continue
			var got := 0.0; var pulls := 0.0
			for i in 1200: var c: Array = Reel.bite(l); got += float(c[2]) * Reel.lesson(int(c[1])); pulls += maxf(1.0, 1.0 / maxf(0.001, Reel.pull(int(c[1]), l)))
			top = maxf(top, got / pulls)
		check(top > was * 0.97, "the best fishing at level %d is no worse than four levels ago (%.0f, %.0f)" % [lv, top, was])
		was = top
	fresh(99)
	for f: String in ["Tempt", "Doze", "Present-fly", "Fly-cast", "Gaff"]:
		var c: Array = DB.FISHING[f]["catch"][0]
		check(float(c[2]) * Reel.pull(int(c[1]), [c]) > 114.0 * 0.95, "%s are worth the journey" % Count.plural(Count.thing(c[0])))

func test_skills() -> void:
	worth_going()
	# A brand new character does the basics with starting items only.
	fresh(1)
	Game.new_game()
	gather(obj("tree"), "Chop down", "normal_logs", "woodcutting")
	p.stop()
	p.teleport(Vector2i(63, 80))
	var fires := w.objects.filter(func(o: WorldObject) -> bool: return o.id == "fire").size()
	Actions.item_action(slot("normal_logs"), "Light")
	check(until(func() -> bool: return w.objects.filter(func(o: WorldObject) -> bool: return o.id == "fire").size() > fires, 100), "a new player can light a fire")
	check(Game.xp.firemaking == DB.LOGS.normal_logs[1], "normal logs give what the table says")
	var fire := obj("fire")
	Game.add_item("raw_shrimp", 5)
	p.interact(fire, "Cook")
	check(until(func() -> bool: return Game.hud.windows.win_name == "make", 20), "clicking a fire opens the cooking window")
	Game.hud.close_windows()
	Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "shrimp")[0], 28, fire)
	check(until(func() -> bool: return not Game.has("raw_shrimp"), 60), "mudlings cook on a fire")
	check(Game.has("shrimp") or Game.has("burnt_food"), "cooking gives food or burnt food")
	gather(obj("fish_net"), "Net", "raw_shrimp", "fishing")
	p.stop()
	gather(obj("rock_copper"), "Mine", "copper_ore", "mining")
	check(Game.tasks.has("chop") and Game.tasks.has("light") and Game.tasks.has("fish") and Game.tasks.has("mine"), "starter tasks are ticked off")
	# Every tree, rock and fishing method.
	for t: String in DB.TREES:
		fresh()
		Game.add_item("sunsteel_axe")
		gather(obj(t), "Chop down", DB.TREES[t].log, "woodcutting")
	for r: String in DB.ROCKS:
		fresh()
		Game.add_item("sunsteel_pickaxe")
		var o := obj("rock_" + r)
		near(o)
		p.interact(o, "Mine")
		check(until(func() -> bool: return Game.inv.any(func(i: Variant) -> bool: return i != null and (i.id == DB.ROCKS[r].ore or (DB.ROCKS[r].ore == "" and i.id.begins_with("uncut_")))), 600), "mine " + r)
		if r == "copper": check(o.depleted and until(func() -> bool: return not o.depleted, 30), "rocks run out and come back")
	for f: String in DB.FISHING:
		var d: Dictionary = DB.FISHING[f]
		fresh()
		Game.add_item(d.tool)
		if d.bait != "": Game.add_item(d.bait, 100)
		var ob: WorldObject = null
		for q in w.objects: if f in q.def.options: ob = q; break
		check(ob != null, "there's somewhere to use " + f)
		gather(ob, f, d["catch"][0][0], "fishing")
	# Level and tool checks.
	fresh(1)
	Game.add_item("bronze_axe")
	near(obj("yew")); p.interact(obj("yew"), "Chop down"); ticks(8)
	check(not p.activity.is_valid() and ("nearer level %d Woodcraft" % DB.TREES.yew.level) in log_lines[-1], "a yew doesn't notice a beginner")
	toil()
	reel()
	graves()
	staves()
	fresh()
	near(obj("tree")); p.interact(obj("tree"), "Chop down"); ticks(5)
	check("need an axe" in log_lines[-1], "no axe, no chopping")
	# Runecraft
	for a: String in DB.ALTARS:
		fresh()
		Game.add_item("rune_essence", 20)
		var al: WorldObject = w.objects.filter(func(o: WorldObject) -> bool: return o.id == "rune_altar" and o.data.rune == a)[0]
		near(al); p.interact(al, "Craft-rune"); ticks(3)
		check(Game.count(a + "_rune") >= 20 and not Game.has("rune_essence"), "craft %s motes" % a)
	# Agility
	fresh(1)
	for lap in 2:
		for id in [0, 1, 2, 3, 4, 5]:
			var ob: WorldObject = w.objects.filter(func(o: WorldObject) -> bool: return o.data.has("step") and o.data.step == id)[0]
			p.interact(ob, ob.def.options[0])
			var goal := Vector2i(ob.data.to[0], ob.data.to[1])
			check(until(func() -> bool: return p.tile == goal and p.busy == 0, 80), "agility obstacle %d, at %s" % [id, p.tile])
			ticks(2)
	check(Game.laps == 2 and Game.xp.agility >= 205.0, "two laps counted, xp %s" % Game.xp.agility)
	check(int(Rounds.best("fenn").get("t", 0)) > 20 and (Rounds.best("fenn").way as Array).size() > 40 and not Rounds.running(), "the best one is remembered: %s" % Rounds.best("fenn").get("t"))
	# Backwards, and slower than last time
	var bx: float = Game.xp.agility
	var things: Array = w.objects.filter(func(o: WorldObject) -> bool: return o.id.begins_with("ag_") and o.data.has("step"))
	for id in [5, 5, 3, 4, 0, 2, 1]:
		var ob: WorldObject = things.filter(func(o: WorldObject) -> bool: return o.data.step == id)[0]
		p.interact(ob, ob.def.options[0])
		check(until(func() -> bool: return p.busy > 0, 120) and until(func() -> bool: return p.busy == 0, 30), "over number %d in any order" % id); ticks(2)
	check(Game.laps == 3 and Game.xp.agility - bx >= 60.0 + 45.0 * 0.89 and Game.xp.agility - bx < 60.0 + 45.0 * 1.26, "that's a lap too, and the one that was done twice only counted once: %s" % (Game.xp.agility - bx))
	var again: Dictionary = JSON.parse_string(JSON.stringify(Game.to_dict())); Game.from_dict(again)
	check(int(Rounds.best("fenn").get("t", 0)) > 20, "and it's in the save")
	Rounds.over("fenn", "Fenn's Course", 0, 6, "jump"); check(Rounds.running() and "0 of 6" in Rounds.line() and "best" in Rounds.line(), Rounds.line())
	p.teleport(Vector2i(20, 160)); ticks(2); check(not Rounds.running(), "going somewhere else is giving up")
	fresh()
	p.teleport(Vector2i(83, 78)); p.interact(w.objects.filter(func(o: WorldObject) -> bool: return o.id == "ag_stones")[0], "Cross")
	check(until(func() -> bool: return p.tile.x > 90, 30), "stepping stones shortcut")
	# Thieving
	for n: String in DB.PICKPOCKET:
		fresh()
		var got := false
		for i in 12:
			var t := npc(n)
			near(t); Pockets.reset(); p.interact(t, "Pickpocket"); ticks(5); p.stop(); ticks(1)
			Game.hp = 99
			if Game.free_slots() < Game.INV_SIZE: got = true; break
			p.stunned = 0; p.busy = 0
		check(got, "pickpocket " + n)
	# Deeper is better, and riskier, and if they notice it all goes back.
	fresh(40); var mark_ := npc("villager"); var pd: Dictionary = DB.PICKPOCKET.villager; near(mark_); Pockets.reset()
	check(Pockets.risk(pd, 4) > Pockets.risk(pd, 0) * 3.0 and Pockets.risk(pd, 0) < 0.2, "the first bit's easy: %.2f, and then %.2f" % [Pockets.risk(pd, 0), Pockets.risk(pd, 4)])
	for i in 40:
		near(mark_); Pockets.reset(); Pockets.pick(mark_)
		for k in 20: if Pockets._deep < 3 and Pockets._fn.is_valid(): Pockets._deeper(pd)
		if Pockets._deep == 3: break
	check(Pockets._deep == 3 and Game.count("coins") == 0 and Pockets.busy_with(mark_), "three deep, and nothing's yours yet"); Pockets.pick(mark_); check(Game.count("coins") > 0 and not Pockets.busy_with(mark_), "clicking again takes it out: %s" % log_lines[-1])
	var had_: int = Game.count("coins"); Pockets.pick(mark_); check(not Pockets.busy_with(mark_) and "patting" in log_lines[-1], "they pat their pockets first")
	Pockets.reset(); Pockets.pick(mark_); Pockets._haul = {"coins": 500}; Pockets.finish(false); check(Game.count("coins") == had_ and p.stunned == 0, "noticed, and it all goes back"); Pockets.pick(mark_); check("watching your hands" in log_lines[-1], "and they're wary"); Pockets.reset()
	# Whoever was cross about it has forgotten.
	for n: Npc in w.npcs: n.target = null
	for st: String in DB.STALLS:
		fresh()
		for g in w.npcs: if g.id == "guard": g.place(Vector2i(45, 60))
		var ob := obj(st)
		near(ob); p.interact(ob, "Steal-from"); ticks(2)
		check(Game.hud.windows.win_name == "swap" and Swap.shelf(ob).size() == Swap.SHELF, "there are things on the " + st)
		var want: Dictionary = Swap.shelf(ob)[1]
		Game.add_item("potato", 6); var tx: float = Game.xp.thieving
		check(until(func() -> bool: ob.data["wary"] = 0; return Swap.swap(ob, 1, "potato"), 60), "swap a potato at " + st)
		check(Game.count(want.id) >= int(want.n) and Game.count("potato") <= 5 and Swap.shelf(ob)[1].id == "potato" and Game.xp.thieving > tx, "and it's yours, and the potato's theirs")
		check(not Swap.swap(ob, 1, "potato"), "the potato can't be had back")
		check(until(func() -> bool: return int(Swap.shelf(ob)[1].back) == 0, 400), "somebody buys the potato")
		Game.hud.close_windows()
	fresh(10)
	var sb := obj("stall_bakery"); near(sb); Game.add_item("bread", 3); Game.add_item("bones"); Game.add_item("coins", 50); sb.data["shelf"] = [{"id": "cake", "n": 1, "back": 0}, {"id": "bread", "n": 1, "back": 0}, {"id": "bread", "n": 1, "back": 0}]
	check(Swap.chance(sb, "cake", "bread") > Swap.chance(sb, "cake", "bones") + 0.1, "bread is more like a cake than a bone is")
	check(not Swap.can_leave("coins") and not Swap.swap(sb, 1, "bread") and "same thing" in log_lines[-1], "bread for bread is no good to anybody")
	seed(1); sb.data["wary"] = 0
	check(until(func() -> bool: sb.data["wary"] = 0; Swap.swap(sb, 1, "bones"); return "Oi!" in log_lines[-1] or Game.count("bones") == 0, 40), "sooner or later something happens")
	Game.inv.fill(null); Game.add_item("bones"); sb.data["shelf"][0] = {"id": "cake", "n": 1, "back": 0}; sb.data["wary"] = Game.ticks + 20; p.busy = 0
	check(not Swap.swap(sb, 0, "bones") and Game.has("bones") and "looking at you" in log_lines[-1], "nothing can be done while they're looking")
	Game.hud.windows.open_swap(sb, "bones", 0); check(Game.hud.windows.win_name == "swap", "the window opens"); Game.hud.close_windows()
	for g in w.npcs: if g.id == "guard": g.place(g.spawn)
	fresh()
	var ch := obj("treasure_chest"); near(ch); p.interact(ch, "Pick-lock"); ticks(2)
	check(Game.has("coins"), "old chest opens")
	# Farming: every crop, from weeds to harvest.
	for c: String in DB.CROPS:
		var d: Dictionary = DB.CROPS[c]
		for k in [1, 2]: check(ResourceLoader.exists("res://assets/models/crop_%s_%d.glb" % [WorldObject.plant(c), k]), "%s has a plant of its own, %s" % [c, ["", "half grown", "ready"][k]])
		fresh()
		for i in ["rake", "seed_dibber", "spade", "compost"]: Game.add_item(i)
		Game.add_item(c, 3)
		var pa: WorldObject = w.objects.filter(func(o: WorldObject) -> bool: return o.id == "patch" and o.data.kind == d.type)[0]
		var pid: String = pa.data.pid
		pa.refresh_patch()
		near(pa); p.interact(pa, "Rake")
		check(until(func() -> bool: return Farming.state(pid) == "empty", 30), "rake for " + c)
		while Game.has("weeds"): Game.remove_item("weeds")
		check(Farming.compost(pa) and not Farming.compost(pa), "compost goes in once")
		Actions.plant(pa, c)
		check(Farming.state(pid) == "growing" and not Game.has(c) and Farming.bed(pid).rows.all(func(r: Dictionary) -> bool: return r.s == c), "plant " + c)
		check(until(func() -> bool: Game.hp = 99; return Farming.state(pid) == "ready", 800), "grow " + c)
		near(pa); p.interact(pa, "Harvest")
		check(until(func() -> bool: Game.hp = 99; return Farming.state(pid) == "empty", 60) and Game.count(d.gives) >= 6 and Game.count(d.gives) <= 14, "harvest %s: %d" % [c, Game.count(d.gives)])
	beds()
	# Herblore cleaning and prayer
	for h: Array in [["mossleaf", 1], ["bitterwort", 1], ["silverthyme", 1], ["emberroot", 1], ["dreamcap", 1], ["frostbloom", 1]]:
		fresh(); Game.add_item("grimy_" + h[0]); Actions.item_action(0, "Clean")
		check(Game.has(h[0]), "clean " + h[0])
	for b: String in DB.BONES:
		fresh(); var x: float = Game.xp.prayer; Game.add_item(b); Actions.item_action(0, "Bury"); ticks(4)
		check(is_equal_approx(Game.xp.prayer - x, DB.BONES[b]) and not Game.has(b), "bury " + b)
	for l: String in DB.LOGS:
		fresh(); p.teleport(Vector2i(63, 81)); Game.add_item("tinderbox"); Game.add_item(l); var x: float = Game.xp.firemaking
		Actions.item_action(slot(l), "Light"); ticks(30)
		check(Game.xp.firemaking > x, "burn " + l)
		for o in w.objects.duplicate(): if o.id == "fire": w.remove_object(o)

func _saved_from_burning() -> void:
	# Something that starts to catch can be saved, and so can iron with dirt in it.
	for q: Array in [["raw_shrimp", "shrimp", "burnt_food", "range", "It's catching!", 1], ["iron_ore", "iron_bar", "", "furnace", "Skim it!", 20]]:
		for quick: bool in [true, false]:
			fresh(int(q[5]))
			var by: WorldObject = w.objects.filter(func(o: WorldObject) -> bool: return o.def.station == q[3] and not o.def.has("if"))[0]
			near(by)
			for i in Game.INV_SIZE: Game.inv[i] = null
			Game.add_item(q[0], 26)
			var rec: Dictionary = DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == q[1] and r["in"].has(q[0]))[0]
			Actions.produce(rec, 26, by)
			var asked := 0
			for i in 400:
				if not p.activity.is_valid(): break
				ticks(1)
				if Stroke.left > 0.0 and Stroke.cue() == q[4]:
					asked += 1
					if quick: Stroke.left = 0.2; Stroke.strike()
					else: Stroke.left = 0.0
			var made := Game.count(q[1])
			check(asked >= 3 and (made == 26 if quick else made < 26 and made > 1), "%s: %d made of 26 by somebody who is %s, with %d that went wrong" % [q[1], made, "quick" if quick else "not looking", asked])

func test_make() -> void:
	_saved_from_burning()
	seed(5)
	# Buying materials, making something and selling it pays a wage, not a fortune.
	for r in DB.recipes:
		var cost := 0.0
		for i: String in r["in"]: cost += DB.worth(i) * int(r["in"][i])
		var got := maxf(DB.worth(r.out) * 1.1 * 0.98, DB.worth(r.out) * 0.6) * int(r.qty)
		check(got - cost <= cost * 0.75 + 90.0 + 0.05 * int(r.ticks) * int(r.level) * int(r.level), "%s doesn't pay too well: %d from %d" % [r.out, got, cost])
	for id: String in DB.items: check(DB.worth(id) <= maxi(1, int(DB.items[id].value)) and Exchange.sell_price(id) <= Exchange.guide_price(id), "nobody pays more for %s than it costs to buy" % id)
	for r in DB.recipes:
		fresh()
		if r.has("quest"): Game.quests[r.quest] = 100
		var at: WorldObject = null
		if r.station != "":
			at = obj("range" if r.station == "cook" else r.station)
			if at == null: at = w.objects.filter(func(o: WorldObject) -> bool: return o.def.station == r.station)[0]
			near(at)
		var tries := 6
		for t: String in r.tools: Game.add_item(t)
		while tries > 0 and not Game.has(r.out):
			tries -= 1
			for i: String in r["in"]: Game.add_item(i, int(r["in"][i]) - Game.count(i))
			Actions.produce(r, 1, at)
			ticks(int(r.ticks) + 4)
		check(Game.has(r.out, r.qty), "make %s (%s, level %d)" % [r.out, r.skill, r.level])
		for b: String in r.get("returns", []): check(Game.has(b), "%s gives back %s" % [r.out, b])
		if r.station == "":
			var ids: Array = r["in"].keys() + r.tools
			check(DB.recipes_for_items(ids[0], ids[1]).any(func(q: Dictionary) -> bool: return q.out == r.out), "using %s on %s offers %s" % [ids[0], ids[1], r.out])
		else: check(DB.recipes_for_station("range" if r.station == "cook" else r.station).has(r), "station offers " + r.out)
	fresh(1)
	Game.add_item("iron_bar", 5); Game.add_item("hammer")
	Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "iron_platebody")[0], 1, null); ticks(8)
	check(not Game.has("iron_platebody"), "level requirement stops smithing")
	fresh()
	Game.add_item("cowhide", 3); Game.add_item("wolf_pelt", 1); Game.add_item("drake_hide_raw"); Game.add_item("coins", 500); Actions.tan_hides()
	check(Game.count("leather") == 3 and Game.has("wolfhide") and Game.has("drakehide") and Game.count("coins") == 500 + 100 - 3 - 15 - 60, "tanning")
	fresh()
	Game.add_item("bronze_bar", 28 - 1); Game.add_item("hammer")
	Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "bronze_dagger")[0], 28, null); ticks(200)
	check(Game.count("bronze_dagger") == 27, "make-all keeps going until out of bars, made %d" % Game.count("bronze_dagger"))

func fight(id: String, most := 500) -> bool:
	var n := npc(id)
	near(n)
	p.interact(n, "Attack")
	return until(func() -> bool:
		Game.hp = 99
		if p.target == null and not n.dead: p.interact(n, "Attack")
		return n.dead, most)

func test_combat() -> void:
	fresh(1)
	Game.new_game()
	var ck := npc("chicken")
	near(ck); p.interact(ck, "Attack")
	check(until(func() -> bool:
		if p.target == null and not ck.dead: p.interact(ck, "Attack")
		return ck.dead, 300) and not p.dying, "a new player can kill a chicken")
	check(Game.xp.attack > 0 and Game.xp.hitpoints > DB.xp_for(10), "melee trains Swordplay and Heart")
	check(w.ground_items.any(func(g: GroundItem) -> bool: return g.id == "raw_chicken"), "chicken drops meat")
	var drop: GroundItem = w.ground_items.filter(func(g: GroundItem) -> bool: return g.id == "raw_chicken")[0]
	p.interact(drop, "Take")
	check(until(func() -> bool: return Game.has("raw_chicken"), 20), "pick up a drop")
	for id: String in DB.NPCS:
		# "called" is for those who only appear when somebody asks for them. Their packs check them.
		if not DB.NPCS[id].has("hp") or DB.NPCS[id].get("called", false) or DB.NPCS[id].get("spar", false): continue
		fresh()
		if id == "hollow_king": Game.quests.king = 3
		Game.equip = {"weapon": {"id": "sunsteel_sword", "qty": 1}, "body": {"id": "sunsteel_platebody", "qty": 1}, "legs": {"id": "sunsteel_platelegs", "qty": 1}, "head": {"id": "sunsteel_helm", "qty": 1}, "shield": {"id": "sunsteel_shield", "qty": 1}}
		check(fight(id), "kill " + id)
		# Everything put away in a tick is only let go of between frames.
		await get_tree().process_frame
	# You get better at what you do: light things, heavy things, and a lid.
	for q: Array in [["steel_dagger", "", 1.0, 0.0, 0.0], ["steel_battleaxe", "", 0.2, 0.8, 0.0], ["steel_sword", "", 0.6, 0.4, 0.0], ["steel_sword", "steel_shield", 0.4, 0.4 * 2.0 / 3.0, 1.0 / 3.0]]:
		fresh(60); Game.equip = {"weapon": {"id": q[0], "qty": 1}}
		if q[1] != "": Game.equip["shield"] = {"id": q[1], "qty": 1}
		var had := [Game.xp.attack, Game.xp.strength, Game.xp.defence]
		Moods.teach(30, "melee")
		var got := [Game.xp.attack - had[0], Game.xp.strength - had[1], Game.xp.defence - had[2]]
		check(is_equal_approx(got[0], 120.0 * q[2]) and is_equal_approx(got[1], 120.0 * q[3]) and is_equal_approx(got[2], 120.0 * q[4]), "%s %s teaches %s" % [q[0], q[1], got])
	fresh(60); Game.equip = {"weapon": {"id": "steel_sword", "qty": 1}}
	var guard_: float = Game.xp.defence; var heart_: float = Game.xp.hitpoints
	fight("golem"); check(Game.xp.defence > guard_ and Game.xp.hitpoints > heart_, "what misses you teaches Guard, even without a lid")
	guard_ = Game.xp.defence; p.stop(); Moods.turned(npc("golem")); check(Game.xp.defence == guard_, "and only while you're fighting")
	# A thing fits your hand in the end, whatever it's made of.
	Game.flags.erase("handy"); var plain := Combat.attack_roll("melee"); Game.flags["handy"] = {"carver": 1999}; Moods.used()
	check(Moods.rank() == 3 and Combat.attack_roll("melee") > plain and "stopped thinking" in log_lines[-1], "two thousand blows with a carver")
	Game.equip.weapon.id = "iron_sword"; check(Moods.rank() == 3, "and it's any carver"); Game.equip.weapon.id = "iron_dagger"; check(Moods.rank() == 0, "but not a paring knife")
	# Moods
	Game.equip.weapon.id = "steel_sword"; Game.combat_style = 0; var calm_ := [Combat.heft("melee"), Combat.defence_roll("melee")]
	Game.combat_style = Moods.CROSS; check(Combat.heft("melee") > calm_[0] and Combat.defence_roll("melee") < calm_[1], "cross")
	Game.combat_style = Moods.STUBBORN; check(Combat.heft("melee") < calm_[0] and Combat.defence_roll("melee") > calm_[1], "stubborn")
	Beat.reset(); Beat._go(1); check(Beat.swing == 1, "a good answer is a bead"); Game.combat_style = Moods.SHOWY; Beat._go(1); check(Beat.swing == 3, "two, for somebody who's showing off"); Beat._go(-2); check(Beat.swing == 0, "and one wrong one is all of them"); Game.combat_style = 0
	# Sets: three pieces that match, whatever is in your hands and whatever the time is.
	for m: String in Sets.ALL:
		var kit := {}
		for k in 3: var sl: String = Sets.SLOTS[k]; kit[sl] = {"id": Sets.pieces(m)[k], "qty": 1}; check(DB.items[kit[sl].id].equip.slot == sl, "%s goes on the %s" % [kit[sl].id, sl]); check(DB.items.has(kit[sl].id) and Sets.of(kit[sl].id) == m, "%s is a piece of the %s set" % [kit[sl].id, m])
		Game.equip = kit
		for piece: Dictionary in kit.values(): for sk: String in DB.items[piece.id].equip.req: Game.xp[sk] = maxf(float(Game.xp[sk]), float(DB.xp_for(int(DB.items[piece.id].equip.req[sk]))))
		check(Sets.on() == m and ItemSlot.details(kit.head.id).any(func(l: Array) -> bool: return Sets.ALL[m][0] in l[0]), "the %s set: %s" % [m, Sets.ALL[m][0]])
		Game.hud.panels.refresh_combat()
		for l: Label in Game.hud.panels.tabs["combat"].find_children("*", "Label", true, false): if Sets.ALL[m][0] in l.text and not l.is_queued_for_deletion(): check(Ui.font.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, 214, 15).y <= 2.2 * Ui.font.get_height(15), "%s fits on two lines" % l.text)
		var was_h := Hours.held; var same_ := []
		for h in 10: Hours.held = h / 10.0; same_.append([Combat.heft("melee"), Combat.attack_roll("ranged"), Combat.defence_roll("melee"), Sets.on()])
		Hours.held = was_h; check(same_.all(func(q: Array) -> bool: return q == same_[0]), "and it's the same all day and all night")
		Game.equip.erase("legs"); check(Sets.on() == "" and Sets.count(m) == 2, "two pieces are only two pieces")
	# Whoever wears it here has grown into it.
	var wear := func(m: String) -> void: for k in 3:
		var piece: String = Sets.pieces(m)[k]
		Game.equip[Sets.SLOTS[k]] = {"id": piece, "qty": 1}
		for sk: String in DB.items[piece].equip.req: Game.xp[sk] = maxf(float(Game.xp[sk]), float(DB.xp_for(int(DB.items[piece].equip.req[sk]))))
	wear.call("iron"); var soft := 0; seed(3)
	for i in 4000: soft += Sets.softer(10)
	check(absf(soft / 40000.0 - 0.95) < 0.02, "iron takes a twentieth off: %.3f" % (soft / 40000.0)); wear.call("cobalt"); var none_ := 0
	for i in 4000: if Sets.softer(10) == 0: none_ += 1
	check(absi(none_ - 400) < 90, "1 hit in 10 misses, in dusksteel: %d of 4000" % none_); wear.call("verdite"); var two := 0
	for i in 4000: if Sets.twice(): two += 1
	check(absi(two - 400) < 90, "1 blow in 10 lands twice, in nightsteel: %d of 4000" % two)
	wear.call("steel"); var hard_ := Combat.heft("melee"); Game.equip.erase("legs"); check(hard_ > Combat.heft("melee") * 1.04, "steel hits harder")
	wear.call("sunsteel"); Game.hp = 20; Sets.beaten(); check(Game.hp == 20 + ceili(Game.max_hp() * 0.1), "sunsteel gives some Heart back")
	wear.call("bronze"); Game.hp = 20; p.stop(); ticks(45); check(Game.hp >= 22, "bronze mends")
	wear.call("ibex"); var sure_ := Combat.attack_roll("ranged"); Game.equip.legs.id = "dapplehide_chaps"; check(sure_ > Combat.attack_roll("ranged") * 1.08, "ibex aims better")
	Game.equip.weapon = {"id": "maple_shortbow", "qty": 1}; var paces := p.attack_range(); wear.call("wolfhide"); check(p.attack_range() == paces + 2, "wolfhide shoots further: %d" % p.attack_range())
	wear.call("leather"); Game.equip["ammo"] = {"id": "bronze_arrow", "qty": 1000}; for g: GroundItem in w.ground_items.duplicate(): w.remove_ground(g)
	var mark := npc("golem"); near(mark); for i in 300: mark.dead = false; mark.hp = mark.max_hp; Combat.player_attack(p, mark)
	check(absi(int(Game.equip.ammo.qty) - 760) < 45, "1 shot in 5 uses nothing up, in leather: %d left of 1000" % Game.equip.ammo.qty); ticks(6)
	var lying := 0
	for g: GroundItem in w.ground_items: if g.id == "bronze_arrow": lying += g.qty
	check(lying > 100 and lying + int(Game.equip.ammo.qty) <= 1000, "and nobody ends up with more arrows than they had: %d" % (lying + int(Game.equip.ammo.qty))); for g: GroundItem in w.ground_items.duplicate(): w.remove_ground(g)
	mark.dead = false; mark.hp = mark.max_hp; Game.equip.erase("ammo"); Game.equip.erase("weapon"); wear.call("apprentice"); Game.inv.fill(null); Game.add_item("air_rune", 5000); Game.add_item("mind_rune", 1000)
	for i in 500: Actions.spend_runes("air_strike")
	check(absi(Game.count("mind_rune") - 600) < 45, "1 spell in 5 uses no motes: %d left of 1000" % Game.count("mind_rune")); Game.inv.fill(null)
	Game.equip.erase("legs"); var plain_ := Combat.heft("magic", "fire_blast"); wear.call("stargazer"); check(Combat.heft("magic", "fire_blast") > plain_ * 1.09, "a stargazer's spells are heavier")
	wear.call("clinker"); var g_ := npc("golem"); near(g_); g_.hp = g_.max_hp; Sets.burn(20, g_); check(g_.hp == g_.max_hp - 4, "clinker's hot"); g_.hp = g_.max_hp; p.stop()
	Game.equip = {"weapon": {"id": "steel_greatsword", "qty": 1}}; var cow_ := npc("cow"); near(cow_); cow_.max_hp = 500; cow_.hp = 500; var hits := 0
	for i in 30: cow_.dead = false; Combat.player_attack(p, cow_); ticks(3)
	check(Moods.blows() > 5 and cow_.hp < 500, "a bread knife goes there and back"); cow_.hp = 10; cow_.max_hp = 10
	fresh(60)
	Game.equip = {"weapon": {"id": "maple_shortbow", "qty": 1}, "ammo": {"id": "steel_arrow", "qty": 200}}
	var rx: float = Game.xp.ranged
	check(fight("cow") and Game.xp.ranged > rx and int(Game.equip.ammo.qty) < 200, "bow kills from range and uses arrows")
	check(Game.tasks.has("shoot"), "bow kill ticks the Archery task")
	fresh(60)
	Game.equip = {"weapon": {"id": "staff_air", "qty": 1}}
	Game.autocast = "fire_blast"; Game.add_item("fire_rune", 900); Game.add_item("death_rune", 200)
	var mx: float = Game.xp.magic
	check(fight("cow") and Game.xp.magic > mx and Game.count("death_rune") < 200, "autocast kills and spends motes")
	for s: Dictionary in DB.SPELLS:
		if s.type != "combat": continue
		fresh()
		if s.has("quest"): Game.quests[s.quest] = 100
		for r: String in s.runes: Game.add_item(r, 50)
		var n := npc("golem"); near(n); p.interact(n, "Cast", -1, s.id); ticks(4)
		check(Game.count(s.runes.keys()[0]) < 50, "manual cast " + s.id)
	# Wards and slayer locks
	fresh()
	Game.active_prayers["ward_melee"] = true
	var hurt := false
	for i in 60:
		Game.hp = 99
		Combat.npc_attack(npc("golem"), p, "melee")
		if Game.hp < 99: hurt = true
	check(not hurt, "Ward of Melee blocks melee")
	fresh(1)
	Game.hp = 10
	var cr := npc("crawler"); near(cr); p.interact(cr, "Attack")
	until(func() -> bool: return log_lines.any(func(l: String) -> bool: return "need level 10 Lore" in l), 8)
	check(log_lines.any(func(l: String) -> bool: return "need level 10 Lore" in l), "slayer monsters need the level")
	fresh()
	# A page for Captain Rhea: four things to find out, and any two of them will do.
	Game.slayer = {"npc": "", "left": 0, "points": 0, "streak": 0}; Game.flags.erase("studied"); Game.flags.erase("shrug")
	var three := Field.offer(); check(three.size() == 3 and Field.offer() == three, "she wonders about three of them, and goes on wondering: %s" % [three])
	Field.take("goblin"); check(Field.lines().size() == 4 and Field.answered() == 0 and Field.hand_in() == 0, "a new page is empty")
	Game.slayer.of = 2; Game.slayer.left = 2; var sx: float = Game.xp.slayer
	fight("goblin"); check(Game.xp.slayer > sx and Game.slayer.left == 1 and Field._page().found.size() > 0, "beating one tells you two things")
	fight("goblin"); check(Game.slayer.left == 0 and Field.answered() >= 1, "that's how many there are"); sx = Game.xp.slayer
	fight("goblin"); check(Field.answered() >= 2 or is_equal_approx(Game.xp.slayer, sx), "any more are only for the exercise")
	Packs.looked("npc", "cow"); check(int(Field._page().look) == 0, "a cow's not a snib"); Packs.looked("npc", "goblin"); check(int(Field._page().look) == 1, "looking closely answers one")
	check(Field.fights() == false and Field.lines()[2][3] == Field.MISSES, "a snib hasn't got a heavy blow, so she asks how often it misses")
	for k in Field.MISSES: Field.missed(npc("goblin"))
	for d: String in ["coins", "goblin_tooth", "bones"]: Field.found(npc("goblin"), d)
	check(Field.full() and Field.verdict().size() == 4, "a full page: %s" % [Field.verdict()])
	var pts := Field.hand_in(); check(pts >= 16 and Game.slayer.points == pts and Field.known("goblin") == 4 and not Field.on() and Field.hat("goblin"), "and it goes in the book: %d points" % pts)
	Field.take("goblin_brute"); check(Field.fights() and Field.lines()[2][3] == Field.BLOWS, "a brute has"); Game.flags["shrug"] = true; check(not Field.fights(), "but nobody has to answer them"); Game.flags.erase("shrug")
	for t: Array in DB.SLAYER_TASKS: Field.take(t[0]); check(Field.lines().size() == 4 and Field.where(t[0]) != "", "there's a page for %s" % t[0])
	Game.slayer = {"npc": "cow", "left": 5, "points": 3, "streak": 1}; check(Field.answered() == 0 and int(Game.slayer.of) == 5, "a job from before 6.5 becomes a page"); Field.put_back()
	# Auto retaliate and being chased
	fresh(1)
	Game.new_game()
	p.teleport(Vector2i(24, 25)); ticks(12)
	check(p.under_attack_by != null, "snibs attack low level players")
	# Death
	fresh(50)
	for i in ["sunsteel_sword", "steel_helm", "bread", "bronze_sword", "cobalt_shield"]: Game.add_item(i)
	Game.add_item("champion_cape"); Game.add_item("coins", 1000)
	p.teleport(Vector2i(30, 40)); p.hurt(999); ticks(8)
	check(not p.dying and p.tile == Vector2i(63, 65) and Game.hp == Game.max_hp(), "respawn in town after death")
	check(Game.has("champion_cape") and not Game.has("bread") and not Fallen.row().is_empty(), "the satchel stays where it fell, and what can't be sold comes with you")
	var bag := Fallen.object()
	check(bag != null and bag.tile == Vector2i(30, 40), "it's there in the grass")
	p.teleport(Vector2i(31, 40)); p.interact(bag, "Pick-up"); ticks(4)
	check(Game.count("coins") == 1000 and Game.has("sunsteel_sword") and Fallen.row().is_empty() and Fallen.object() == null, "and it can be picked up again, with everything in it")
	# What you had on stays on.
	Game.equip["weapon"] = {"id": "sunsteel_sword", "qty": 1}
	p.teleport(Vector2i(30, 40)); p.hurt(999); ticks(8)
	check(Game.equip.has("weapon") and not Game.has("bread"), "you wake up in what you had on")
	# Fall over again, and the first one is handed in. So is one that nobody fetches.
	var had := Game.owned("coins")
	Game.add_item("trout", 2); p.teleport(Vector2i(32, 40)); p.hurt(999); ticks(8)
	check(Game.owned("bread") == 1 and Game.owned("coins") < had + 1000 and Game.owned("coins") > 0, "a second fall sends the first satchel to the bank, for the price of some string")
	Game.clock += Fallen.WAIT + 1.0; ticks(11)
	check(Fallen.row().is_empty() and Game.owned("trout") == 2 and Fallen.object() == null, "after a quarter of an hour somebody kind hands it in")

## Everything that holds things says how many, and says so again when it is full.
func test_bags() -> void:
	fresh(60)
	for i in Game.INV_SIZE: Game.inv[i] = {"id": "oak_logs", "qty": 1}
	Game.inv_changed.emit()
	await get_tree().process_frame
	check(Game.hud.side_count.text == "%d/%d" % [Game.INV_SIZE, Game.INV_SIZE], "the satchel says how full it is: %s" % Game.hud.side_count.text)
	Game.no_room(); check(("(%d of %d)" % [Game.INV_SIZE, Game.INV_SIZE]) in log_lines[-1], "so does whoever can't give you something: %s" % log_lines[-1])
	Game.give("trout"); check(Game.owned("trout") == 1 and "went to Left Luggage" in log_lines[-1], "what doesn't fit goes to Left Luggage, and it says so")
	Game.inv.fill(null)
	Game.inv_changed.emit()
	for id: String in Charms.CARRIERS.keys() + ["coal_sack", "water_flask"]:
		if not DB.items.has(id): continue
		Game.give(id)
		var h := Charms.holds(id)
		check(h.size() == 2 and int(h[1]) > 0 and ItemSlot.details(id).any(func(l: Array) -> bool: return ("Holds %d" % h[1]) in l[0]), "%s says what it holds: %s" % [DB.item_name(id), h])

func talk(id: String, picks: Dictionary) -> void:
	var n := npc(id)
	near(n)
	Game.hud.auto_talk = func(opts: Array) -> int:
		for i in opts.size(): for k: String in picks: if k in opts[i] and picks[k] > 0: picks[k] -= 1; return i
		return opts.size() - 1
	p.interact(n, "Talk-to")
	ticks(3)
	for i in 60: await get_tree().process_frame
	Game.hud.auto_talk = Callable()
	check(Game.hud.cur_talk == null, "conversation with %s ends" % id)

## Everybody whose quest is finished can be asked for a favour, once a day, and gives something that really exists.
func favours() -> void:
	fresh(1)
	check(Favours.everybody().is_empty() and not npc("baker").options().has("Ask-a-favour"), "nobody owes a stranger anything")
	for q: String in DB.QUESTS: if DB.QUESTS[q].has("giver"): check(Favours.WHAT.has(Favours.from(q)), "%s has something to give for %s" % [Favours.from(q), q])
	for k: String in Favours.WHAT:
		var r: Array = Favours.WHAT[k]
		check(DB.NPCS.has(k) and DB.QUESTS.keys().any(func(q: String) -> bool: return Favours.from(q) == k), "%s gives a quest" % k)
		for g: Array in r[2]: check(DB.items.has(g[1] if r.size() > 4 else g[0]), "%s gives something real: %s" % [k, g])
		check(r.size() < 5 or r[4] in DB.SKILLS and int(r[2][0][0]) == 1, "%s has something for everybody" % k)
	Game.quests["cake"] = 100
	check(Favours.everybody() == ["baker"] and npc("baker").options().slice(0, 2) == ["Talk-to", "Ask-a-favour"], "Marla owes one: %s" % [npc("baker").options()])
	var ask := func(id: String) -> void:
		var n := npc(id); near(n)
		Game.hud.auto_talk = func(o: Array) -> int: return o.size() - 1
		p.interact(n, "Ask-a-favour"); ticks(3)
		for i in 30: await get_tree().process_frame
		Game.hud.auto_talk = Callable()
	await ask.call("baker")
	check(Game.count("bread") == 4 and Favours.asked("baker") and not npc("baker").options().has("Ask-a-favour"), "four loaves, and that's it for today: %d" % Game.count("bread"))
	Game.clock += Hours.LONG
	check(Favours.ready("baker"), "tomorrow is another day")
	fresh(60); Game.inv.fill(null)
	for q: String in DB.QUESTS: Game.quests[q] = 100
	Game.hp = 3; Game.prayer_points = 0; Game.energy = 5.0
	await ask.call("damper")
	check(Game.hp == Game.max_hp() and Game.prayer_points >= Game.lvl("prayer") and Game.energy > 90.0, "the Prior's chimney does you good all over")
	await ask.call("slayer_master")
	check(int(Game.boosts.attack) == 8, "three favours from Rhea are worth more than one: %d" % int(Game.boosts.attack))
	check(Favours.everybody().size() == Favours.WHAT.size() and Favours.everybody().all(func(k: String) -> bool: return Favours.where(k) != ""), "everybody can be found")
	Game.house.built["bed"] = 1    # Miss Finch only haunts a house with a bed in it.
	for k: String in Favours.WHAT: check(w.npcs.any(func(n: Npc) -> bool: return Favours.key(n.id) == k and n.present()), "%s is still there to be asked when everything is done" % k)
	Game.hud.windows.open_favours(); check(Game.hud.windows.win != null, "and there's a list of them"); Game.hud.close_windows()

func test_quests() -> void:
	await favours()
	fresh(70)
	await talk("priest", {})
	check(Game.quests.king == 0, "final quest is locked at first")
	for i in ["bucket", "pot"]: Game.add_item(i)
	var dc := npc("dairy_cow"); near(dc); p.interact(dc, "Milk"); ticks(4)
	check(Game.has("bucket_milk"), "milk the cow")
	var wh := obj("wheat"); near(wh); p.interact(wh, "Pick"); ticks(8)
	check(Game.has("wheat"), "pick wheat")
	var mill := obj("millstone"); near(mill); Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "flour")[0], 1, mill); ticks(6)
	check(Game.has("flour"), "grind flour")
	Game.quests.cake = 100
	await talk("trader", {"Start quest": 1})
	check(Game.quests.ledger == 1, "ledger quest starts")
	Game.equip = {"weapon": {"id": "steel_sword", "qty": 1}}
	var kills := 0
	while kills < 5 and not w.ground_items.any(func(g: GroundItem) -> bool: return g.id == "stolen_ledger"): fight("goblin"); kills += 1
	var led := w.ground_items.filter(func(g: GroundItem) -> bool: return g.id == "stolen_ledger")
	check(not led.is_empty(), "a snib drops the ledger within 5 kills")
	if not led.is_empty():
		p.interact(led[0], "Take")
		check(until(func() -> bool: Game.hp = 70; return Game.has("stolen_ledger"), 60), "take the ledger")
	await talk("trader", {})
	check(Game.quests.ledger == 100, "ledger quest finishes")
	await talk("priest", {"Start quest": 1})
	check(Game.quests.king == 1, "king quest starts")
	var door := obj("crypt_door")
	p.teleport(MapData.deep(96, 142)); p.interact(door, "Open"); ticks(3)
	check(p.tile.x < 98, "crypt door is locked")
	await talk("wizard", {})
	check(Game.quests.king == 2, "wizard asks for grave dust")
	Game.add_item("grave_dust", 5)
	await talk("wizard", {})
	check(Game.quests.king == 3 and Game.has("crypt_key"), "wizard makes the key")
	p.teleport(Vector2i(62, 11)); p.interact(obj("crypt_stairs"), "Climb-down"); ticks(4)
	check(p.tile.y >= MapData.SURFACE_H, "climb down to the dungeon")
	p.teleport(MapData.deep(96, 142)); p.interact(door, "Open"); ticks(3)
	check(p.tile.x > 98, "crypt door opens with the key")
	Game.equip = {"weapon": {"id": "sunsteel_sword", "qty": 1}}
	Game.hud.close_windows()
	var hk := npc("hollow_king"); p.interact(hk, "Attack")
	check(until(func() -> bool:
		Game.hp = 70
		if p.target == null and not hk.dead: p.interact(hk, "Attack")
		return hk.dead, 900), "defeat the Hollow King")
	check(Game.quests.king == 4 and Game.has("hollow_crown"), "take the crown")
	p.interact(door, "Open"); check(until(func() -> bool: return p.tile.x < 98, 60), "leave the crypt")
	var up: WorldObject = w.objects.filter(func(o: WorldObject) -> bool: return o.id == "ladder_up" and o.tile.distance_to(MapData.deep(10, 151)) < 4.0)[0]; near(up); p.interact(up, "Climb-up"); ticks(3)
	check(p.tile.y < MapData.SURFACE_H, "climb back up")
	await talk("priest", {})
	check(Game.quests.king == 100 and Game.has("champion_cape") and Game.quest_points() == 5, "king quest finishes, %d points" % Game.quest_points())
	await talk("slayer_master", {"What do you want to know": 1, "level": 1})
	check(Field.on(), "Captain Rhea asks about something")
	Field.looked("npc", Field.npc()); Game.slayer.left = 1; Field.beaten(npc(Field.npc())); check(Field.answered() >= 2, "two things are enough")
	await talk("slayer_master", {"Here's your page": 1}); check(not Field.on() and Game.slayer.points > 0, "and she takes the page")
	for id in ["guide", "smith", "gardener", "herbalist", "coach", "villager", "farmer", "tanner", "keeper", "islander", "furrier", "hermit"]: await talk(id, {"What should I do first?": 1, "Where is everything?": 1, "How do I fight?": 1, "Any quests about?": 1})

## Every house can be walked into, and round, and up to everything in it. Furniture stands with its back to the wall, and what floats, floats.
func rooms() -> void:
	var m := w.map; var shut: Array = []; var cut: Array = []; var far: Array = []; var turned: Array = []; var sunk: Array = []
	for r: Dictionary in m.roofs:
		var box := Rect2i(int(r.x), int(r.z), int(r.w), int(r.h))
		if box.position.y >= MapData.SURFACE_H or r.doors.is_empty() or box.intersects(Homes.YOURS): continue
		var from := Vector2i(int(r.doors[0][0]), int(r.doors[0][1]))
		for d: Array in r.doors: if m.blocked[m.idx(int(d[0]), int(d[1]))]: shut.append([box, d])
		var seen := {from: true}; var todo: Array[Vector2i] = [from]
		while not todo.is_empty():
			var t: Vector2i = todo.pop_back()
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if box.has_point(t + d) and not seen.has(t + d) and not m.blocked[m.idx(t.x + d.x, t.y + d.y)]: seen[t + d] = true; todo.append(t + d)
		if box.get_area() <= 80: for z in range(box.position.y, box.end.y): for x in range(box.position.x, box.end.x): if not m.blocked[m.idx(x, z)] and not seen.has(Vector2i(x, z)) and m.area_ids[m.idx(x, z)] != m.area_ids[m.idx(from.x, from.y)]: cut.append(Vector2i(x, z))
	check(shut.is_empty(), "nothing stands in a doorway: %s" % [shut.slice(0, 4)])
	check(cut.is_empty(), "no corner of a small house is cut off: %s" % [cut.slice(0, 6)])
	const SIDE := {Vector2i(0, -1): MapData.N, Vector2i(0, 1): MapData.S, Vector2i(1, 0): MapData.E, Vector2i(-1, 0): MapData.WW}
	for key: int in m.chunks: for model: String in m.chunks[key]:
		var a: PackedFloat32Array = m.chunks[key][model]
		for i in range(0, a.size(), 5):
			var t := Vector2i(floori(a[i]), floori(a[i + 2]))
			if MapData.FLOATS.has(model) and m.g(t.x, t.y) == MapData.T.WATER and a[i + 1] < -0.5: sunk.append([model, t])
			if not model in MapData.BACKS or not m.inside(t.x, t.y): continue
			var f := Vector3(0, 0, 1).rotated(Vector3.UP, a[i + 3]); var d := Vector2i(roundi(f.x), roundi(f.z))
			if SIDE.has(d) and m.walls[m.idx(t.x, t.y)] & int(SIDE[d]) and not m.walls[m.idx(t.x, t.y)] & int(SIDE[-d]): turned.append([model, t])
	check(turned.is_empty(), "no furniture faces the wall: %s" % [turned.slice(0, 5)])
	check(sunk.is_empty(), "no lily or boat is on the bottom: %s" % [sunk.slice(0, 5)])

## The short list of who is about is always the same as looking through everybody, wherever the player has got to and however they got there.
func about() -> void:
	fresh(99)
	for t: Vector2i in [Vector2i(63, 65), Vector2i(75, 65), Vector2i(210, 195), Vector2i(366, 84), Vector2i(28, 60), MapData.deep(10, 151), Vector2i(63, 65), Vector2i(60, 290)]:
		Game.hp = 9999; p.teleport(t); ticks(2)
		var here := w.map.below(p.tile)
		var missing := w.npcs.filter(func(n: Npc) -> bool:
			var d := n.tile + n.shift - here
			return not n is Adventurer and not n.awake and n.realm == w._realm(p.tile) and absi(d.x) < 40 and absi(d.y) < 40 and (n.present() or n.temp))
		check(missing.is_empty(), "everybody near %s is awake, and not: %s" % [t, missing.map(func(n: Npc) -> String: return n.id).slice(0, 5)])
		var l := w.about(); var all := w.npcs.filter(func(n: Npc) -> bool: return n.awake)
		check(l.size() == all.size() and l.all(func(n: Npc) -> bool: return is_instance_valid(n) and n.awake), "%d people are about at %s, and the list says %d" % [all.size(), t, l.size()])
	var x := w._add_npc("chicken", Vector2i(60, 288), 0); x.temp = true; ticks(1)
	check(x.awake and x in w.about(), "somebody new is on it")
	w.remove_npc(x); check(not x in w.about(), "and somebody who has gone isn't")
	fresh(99)

## A word of warning before something far too strong, and none about what is no danger.
## Nobody with a phone is told to click.
func by_hand() -> void:
	var had := Fingers.used
	Fingers.used = false
	check(Fingers.words("Click the water. It shuts with a click.") == "Click the water. It shuts with a click.", "a mouse clicks")
	Fingers.used = true
	check(Fingers.words("Click the water. It shuts with a click.") == "Tap the water. It shuts with a click.", "a finger taps, and a lock still clicks")
	check(Fingers.words("Right-click her, or click any punt.") == "Press and hold her, or tap any punt.", "and holds")
	check(Fingers.words("Click. You're in.") == "Click. You're in.", "whatever goes click goes click")
	log_lines.clear(); Game.say("You climb aboard. Click the water to set a course.")
	check(log_lines[-1] == "You climb aboard. Tap the water to set a course.", "wherever it's said")
	Fingers.used = had

## What's clicked while somebody is in the middle of something is done afterwards.
func full_hands() -> void:
	fresh(1)
	var at := p.tile
	var there := Vector2i.ZERO
	for d: Vector2i in [Vector2i(4, 0), Vector2i(-4, 0), Vector2i(0, 4), Vector2i(0, -4)]: if there == Vector2i.ZERO and w.find_path(at, at + d).size() in [4, 5]: there = at + d
	p.busy = 3; p.walk_to(there)
	check(p.path.is_empty(), "nobody walks off in the middle of something")
	ticks(3)
	check(p.tile == at and p.busy == 0, "or before it's done")
	until(func() -> bool: return p.tile == there, 12)
	check(p.tile == there, "but then they go where they were asked to")
	var who := w._add_npc("chicken", there + Vector2i(1, 0) if not w.is_blocked(there + Vector2i(1, 0)) else there + Vector2i(0, 1), 0); who.temp = true
	p.busy = 2; p.walk_to(at); p.interact(who, "Attack"); ticks(3)
	check(p.target == who and p.tile == there, "the last thing asked is the one that counts")
	p.stop(); who.queue_free(); w.npcs.erase(who)
	p.busy = 3; p.walk_to(at); p.place(Vector2i(at.x, at.y + 90)); ticks(5)
	check(p.path.is_empty() and p.tile == Vector2i(at.x, at.y + 90), "and it's forgotten if it's a long way off by then")
	p.teleport(at); p.busy = 14; p.walk_to(there); ticks(18)
	check(p.tile == at, "or if it was a long time ago")

func wary() -> void:
	fresh(1)
	var bad := w._add_npc("cutthroat", Vector2i(60, 62), 0); bad.temp = true; bad.awake = true
	# Somewhere in the open, eight to ten paces off, where they can see each other.
	var off := Vector2i.ZERO
	for x in range(-10, 11): for z in range(-10, 11): if off == Vector2i.ZERO and maxi(absi(x), absi(z)) >= 8 and not w.is_blocked(bad.tile + Vector2i(x, z)) and w.clear_line(bad.tile, bad.tile + Vector2i(x, z)) and w.clear_line(bad.tile + Vector2i(x, z), bad.tile): off = Vector2i(x, z)
	check(off != Vector2i.ZERO, "there's somewhere to stand and look")
	p.teleport(bad.tile + off); Wary.reset(); log_lines.clear(); ticks(4)
	check(log_lines.any(func(l: String) -> bool: return l.begins_with("Careful. That's a cutthroat")), "somebody new is warned about a cutthroat before it gets to them: %s" % [log_lines])
	log_lines.clear(); ticks(60)
	check(not log_lines.any(func(l: String) -> bool: return "a cutthroat over there" in l), "and only once")
	w.remove_npc(bad)
	fresh(40); Wary.reset(); log_lines.clear()
	bad = w._add_npc("cutthroat", Vector2i(60, 62), 0); bad.temp = true; bad.awake = true
	p.teleport(bad.tile + off); ticks(6)
	check(not log_lines.any(func(l: String) -> bool: return "a cutthroat over there" in l), "somebody who can look after themselves isn't")
	w.remove_npc(bad)
	# Somebody whose fight is going badly is told what to do, a few times.
	fresh(1); Game.xp["hitpoints"] = float(DB.xp_for(10)); Wary.reset(); Game.flags.erase("sore"); Game.inv.fill(null); Game.add_item("bread"); log_lines.clear()
	var bird := npc("chicken"); Game.hp = 9; p.hurt(1, bird); check(not log_lines.any(func(t: String) -> bool: return "badly hurt" in t), "eight out of ten is nothing to worry about")
	Game.hp = 5; p.hurt(1, bird); check("Click the bread in your satchel" in log_lines[-1], "badly hurt, with bread: %s" % log_lines[-1])
	log_lines.clear(); Game.hp = 4; p.hurt(1, bird); check(log_lines.is_empty(), "and it isn't said again straight away")
	Game.inv.fill(null); Game.ticks += 60; Game.hp = 4; p.hurt(1, bird); check("Walk away" in log_lines[-1], "badly hurt, with nothing to eat: %s" % log_lines[-1])
	for q in 9: Game.ticks += 60; Game.hp = 4; p.hurt(1, bird)
	check(log_lines.filter(func(t: String) -> bool: return "badly hurt" in t).size() == Wary.LESSONS - 1, "six times in all, and then they know")
	p.under_attack_by = null; p.stop()
	fresh(1); Wary.reset(); log_lines.clear()
	var hen := npc("chicken"); near(hen); ticks(10)
	check(not log_lines.any(func(l: String) -> bool: return "chicken" in l and l.begins_with("Careful")), "nobody is warned about a hen")

func test_systems() -> void:
	rooms()
	about()
	wary()
	full_hands()
	by_hand()
	# A game saved underground in a version with other caves.
	fresh()
	p.teleport(MapData.deep(10, 151))
	var old: Dictionary = JSON.parse_string(JSON.stringify(Game.to_dict()))
	check(int(old.layout) == w.map.layout() and int(old.tile[1]) >= MapData.SURFACE_H, "a save remembers how the caves were laid out")
	Game.from_dict(old)
	Game.remains = [["coins", 7, 10, MapData.SURFACE_H + 3, 90], ["coins", 5, 60, 60, 90]]
	Game.bank.clear()
	Game.caves_moved()
	check(Game.saved_tile == Vector2i(63, 65) and Game.remains.size() == 1 and int(Game.bank[0].qty) == 7, "if they move, the player wakes up in town and loses nothing")
	Game.remains = []
	p.teleport(Vector2i(63, 65))
	var hud := Game.hud
	fresh()
	# Inventory and bank
	check(Game.add_item("normal_logs", 32) == 2 and Game.free_slots() == 0, "the satchel holds 30")
	check(Game.add_item("coins", 5) == 5, "full satchel refuses a new stack")
	Game.deposit("normal_logs", 1 << 30)
	check(Game.free_slots() == Game.INV_SIZE and Game.bank[0].qty == Game.INV_SIZE, "bank deposit all")
	Game.withdraw("normal_logs", 5)
	check(Game.count("normal_logs") == 5 and Game.bank[0].qty == Game.INV_SIZE - 5, "bank withdraw 5")
	near(obj("bank_booth")); p.interact(obj("bank_booth"), "Bank"); ticks(3)
	check(hud.windows.win_name == "bank" and hud.mode == "bank", "bank booth opens the bank")
	hud.panels.inv_entries(slot("normal_logs"))[0].fn.call()
	check(Game.count("normal_logs") == 4, "clicking an item deposits it")
	hud.close_windows()
	# Equipment
	fresh(1)
	Game.add_item("steel_sword"); Actions.item_action(0, "Wield")
	check(Game.equip.has("weapon") and "too much for you" in log_lines[-1], "anybody can hold a steel carver, and is told about it: %s" % log_lines[-1])
	fitting()
	fresh()
	for i in ["steel_sword", "steel_shield", "maple_longbow"]: Game.add_item(i)
	Actions.item_action(0, "Wield"); Actions.item_action(1, "Wield"); Actions.item_action(2, "Wield")
	check(Game.equip.weapon.id == "maple_longbow" and not Game.equip.has("shield") and Game.has("steel_sword") and Game.has("steel_shield"), "two-handed bow swaps out sword and shield")
	Game.unequip("weapon")
	check(Game.has("maple_longbow") and Game.equip.is_empty(), "unequip")
	for id: String in DB.items:
		if DB.items[id].has("equip"):
			fresh(); Game.add_item(id); Game.equip_slot(0)
			check(Game.equip.has(DB.items[id].equip.slot), "equip " + id)
	# Food and potions
	fresh(); Game.hp = 50; Game.add_item("shark"); Actions.item_action(0, "Eat")
	check(Game.hp == 50 + int(DB.items.shark.heal) and Game.free_slots() == Game.INV_SIZE, "a grinner heals %d" % DB.items.shark.heal)
	fresh(50); Game.add_item("strength_potion_3"); Actions.item_action(0, "Drink")
	check(Game.cur("strength") == 58 and Game.has("strength_potion_2"), "brawn draught boosts and loses a dose")
	fresh(50); Game.prayer_points = 1; Game.add_item("prayer_potion_1"); Actions.item_action(0, "Drink")
	check(Game.prayer_points > 15 and Game.has("vial"), "candle draught restores")
	# Prayer
	Actions.toggle_prayer("stone_skin"); Actions.toggle_prayer("steel_skin")
	check(Game.active_prayers.size() == 1 and Game.active_prayers.has("steel_skin"), "stronger skin prayer replaces the weaker one")
	Actions.toggle_prayer("titan_might"); Game.prayer_points = 0.5; ticks(10)
	check(Game.active_prayers.is_empty(), "prayers stop when points run out")
	near(obj("altar")); p.interact(obj("altar"), "Pray-at"); ticks(2)
	check(int(Game.prayer_points) == 50, "altar restores prayer")
	# A vow is a promise.
	for q: Dictionary in DB.PRAYERS: check(q.has("ward") or Vows.PROMISES.has(q.get("promise", "")), "%s is a promise" % q.name)
	Game.running = true; Actions.toggle_prayer("rock_skin"); check(not Game.running and Combat.prayer_mult("defence") > 1.1, "the Vow of Stone makes you walk")
	Game.running = true; p.walk_to(p.tile + Vector2i(0, 4)); ticks(3)
	check(not Game.active_prayers.has("rock_skin") and int(Game.prayer_points) <= 45, "running breaks it, and costs a tenth of the candle")
	Actions.toggle_prayer("titan_might"); Game.add_item("bread"); Game.hp = 20; Actions.item_action(Game.inv.find(Game.inv.filter(func(s: Variant) -> bool: return s != null and s.id == "bread")[0]), "Eat")
	check(not Game.active_prayers.has("titan_might"), "eating breaks the Vow of the Giant")
	Actions.toggle_prayer("hawk_eye"); check(Combat.prayer_mult("ranged") > 1.1, "travelling light")
	Game.add_item("normal_logs", Game.free_slots() - 3); check(Combat.prayer_mult("ranged") == 1.0 and Game.active_prayers.has("hawk_eye"), "the Vow of the Kestrel rests while you're loaded down")
	Game.remove_item("normal_logs", 20); check(Combat.prayer_mult("ranged") > 1.1, "and starts again")
	Actions.toggle_prayer("mystic_lore"); Game.equip["body"] = {"id": "iron_platebody", "qty": 1}; check(Combat.prayer_mult("magic") == 1.0, "a mage can't clank"); Game.equip.erase("body"); check(Combat.prayer_mult("magic") > 1.1, "a quiet mage can")
	Game.active_prayers.clear(); Actions.toggle_prayer("perfect_reflex")
	var pair := Game.world.npcs.filter(func(n: Npc) -> bool: return n.id == "cow" and not n.dead)
	p.teleport(pair[0].tile); Vows.hitting(pair[0]); pair[1].tile = pair[0].tile + Vector2i(2, 0); Vows.hitting(pair[0]); check(Game.active_prayers.has("perfect_reflex"), "one at a time")
	Vows.hitting(pair[1]); check(not Game.active_prayers.has("perfect_reflex"), "leaving the first one breaks the Vow of the Adder")
	Game.prayer_points = 20.0; Actions.toggle_prayer("ward_melee"); ticks(40); check(Game.prayer_points == 20.0, "a ward costs nothing by itself")
	check(Vows.warded("melee", 20) == 0 and Game.prayer_points < 18.0 and Vows.warded("magic", 20) == 20, "it stops a blow, and that burns some candle"); Game.active_prayers.clear()
	# Magic
	fresh(); Game.add_item("nature_rune", 90); Game.add_item("mind_rune", 400); Game.add_item("fire_rune", 90); Game.add_item("sunsteel_sword")
	Actions.cast_item("high_alch", slot("sunsteel_sword")); check(not Game.has("sunsteel_sword") and Game.count("nature_rune") == 89, "a carver becomes something else: %s" % log_lines[-1])
	var worth_ := 0.0; var was_ := DB.worth("sunsteel_sword")
	for k in 200:
		var got: Array = Actions.muddled("sunsteel_sword", 0.75, 1.2); worth_ += DB.worth(got[0]) * int(got[1]) / float(was_)
		if k < 40: var small: Array = Actions.muddled("bronze_dagger", 0.5, 0.9); check(DB.items.has(small[0]) and not DB.items[small[0]].get("untradeable", false), "something real: %s" % small[0])
	check(worth_ / 200.0 > 0.8 and worth_ / 200.0 < 1.1, "worth about as much: %.2f" % (worth_ / 200.0))
	for q: Array in [["iron_ore", {"coal": 2}, "steel_bar"], ["raw_trout", {}, "trout"], ["mossleaf", {"vial_water": 1, "spider_fang": 1}, "attack_potion_3"]]:
		p.busy = 0; Game.add_item(q[0]); for e: String in q[1]: Game.add_item(e, q[1][e])
		Actions.cast_item("superheat", slot(q[0])); check(Game.has(q[2]) and not Game.has(q[0]), "Kettle Breath makes %s" % q[2])
	# Each kind of weather has its own way of hitting somebody.
	check(Combat.cast_speed("air_bolt") == 4 and Combat.cast_speed("earth_bolt") == 6 and Combat.heft("magic", "earth_blast") > Combat.heft("magic", "fire_blast"), "breeze is quick and loam is heavy")
	var wet := npc("golem"); near(wet); wet.dead = false; wet.hp = wet.max_hp; Combat._after(p, wet, "water_bolt", 10, 0); Combat._after(p, wet, "fire_bolt", 100, 0); ticks(6)
	check(wet.soaked > Game.ticks and wet.hp < wet.max_hp, "rill soaks and ember burns"); wet.hp = wet.max_hp; wet.soaked = -1; p.stop()
	for s: Dictionary in DB.SPELLS:
		if s.type != "teleport": continue
		fresh(); p.teleport(Vector2i(50, 90)); Game.house.rooms = ["parlour"]; House.refresh()
		for r: String in s.runes: Game.add_item(r, 5)
		if s.has("quest"): Game.quests[s.quest] = 100
		Actions.cast_self(s.id); ticks(13)
		check(p.tile == Vector2i(s.to[0], s.to[1]), "cast " + s.name)
	# Shops
	for sid: String in DB.SHOPS:
		fresh(); Game.add_item("coins", 100000); hud.open_shop(sid)
		var it: String = DB.SHOPS[sid].stock[0][0]
		hud.windows.shop_buy(it, 1)
		check(Game.has(it) and Game.count("coins") == 100000 - hud.windows.buy_price(it), "buy from " + sid)
		hud.windows.shop_sell(it, 1)
		check(not Game.has(it), "sell to " + sid)
		hud.windows.take_back()
		check(Game.has(it) and hud.windows.sold.is_empty() and Game.count("coins") == 100000 - hud.windows.buy_price(it), "and think better of it at " + sid)
		hud.windows.shop_sell(it, 1)
		check(hud.windows.sell_price(it) < hud.windows.buy_price(it), "no profit loop at " + sid)
	hud.close_windows()
	# Exchange
	fresh(); Game.add_item("coins", 100000)
	check(Exchange.place(0, true, "yew_logs", 50, Exchange.guide_price("yew_logs")), "place a buy offer")
	check(until(func() -> bool: return Game.offers[0].done == 50, 300), "buy offer fills")
	Exchange.collect(0)
	check(Game.count("yew_logs") + (int(Game.bank[Game.bank_index("yew_logs")].qty) if Game.bank_index("yew_logs") >= 0 else 0) == 50 and Game.offers[0] == null, "collect bought items")
	var c0 := Game.count("coins")
	Game.add_item("shark", 5); Exchange.place(1, false, "shark", 5, Exchange.guide_price("shark"))
	check(until(func() -> bool: return Game.offers[1].done == 5, 300), "sell offer fills")
	Exchange.collect(1); check(Game.count("coins") > c0, "collect coins")
	c0 = Game.count("coins"); Exchange.place(2, true, "coal", 100, 1); ticks(30); Exchange.cancel(2)
	check(Game.count("coins") == c0, "cancelling refunds the coins")
	# Item on item, ground, wool, water
	fresh(); Game.add_item("shears")
	var sh := npc("sheep"); near(sh); p.interact(sh, "Shear"); ticks(5)
	check(Game.has("wool"), "shear a sheep"); check(sh.model.part_bone.has("body") and sh.model.body.mesh.get_surface_count() > 0, "shorn sheep still has a body")
	Game.add_item("bucket", 2); Game.add_item("vial", 2); near(obj("well")); p.interact(obj("well"), "Fill"); ticks(3)
	check(Game.count("bucket_water") == 2 and Game.count("vial_water") == 2, "fill at the well")
	fresh(); Game.add_item("knife"); Game.add_item("normal_logs"); Actions.use_items(0, 1)
	check(hud.windows.win_name == "make", "knife on logs opens the fletching window"); hud.close_windows()
	Game.add_item("weeds", 3); Game.add_item("bucket"); near(obj("compost_bin")); p.interact(obj("compost_bin"), "Fill"); ticks(3)
	check(Game.has("compost"), "compost bin")
	# Run energy
	fresh(1); Game.running = true; p.walk_to(Vector2i(63, 100)); ticks(10)
	check(Game.energy < 100.0 and p.tile.y >= 80, "running covers 2 tiles a tick and uses energy, at %s" % p.tile)
	p.stop(); var e := Game.energy; ticks(10); check(Game.energy > e, "energy comes back")
	# Skill guides, tabs and windows all open
	for s: String in DB.SKILLS: hud.windows.open_guide(s)
	for t: Array in Hud.TABS: hud.show_tab(t[0])
	for q: String in DB.QUESTS: hud.windows.open_quest(q)
	hud.close_windows(); hud.windows.toggle_map(); check(hud.windows.win_name == "map", "world map opens"); hud.close_windows()
	# Save and load
	fresh(40); Game.player_name = "Testy"
	Game.add_item("shark", 3); Game.add_item("coins", 12345); Game.bank_add("yew_logs", 77); Game.equip["weapon"] = {"id": "steel_sword", "qty": 1}
	Game.quests.cake = 1; Game.tasks["chop"] = true; Game.patches["herb_1"] = {"weeds": 0, "compost": false, "rows": [{"s": "mossleaf_seed", "at": Game.clock, "by": 1.0}, {}, {}]}
	Exchange.place(0, false, "shark", 1, 700); p.teleport(Vector2i(70, 107))
	var before := JSON.stringify(Game.to_dict()["xp"]); check(Game.save_game(), "save")
	Game.new_game(); check(Game.load_game(), "load")
	check(JSON.stringify(Game.to_dict()["xp"]) == before and Game.player_name == "Testy" and Game.count("shark") == 2 and Game.count("coins") == 12345 and Game.bank[0].qty == 77 and Game.equip.weapon.id == "steel_sword", "items and skills survive a save")
	check(Game.quests.cake == 1 and Game.tasks.has("chop") and Game.patches.herb_1.rows[0].s == "mossleaf_seed" and Game.offers[0].id == "shark" and Game.saved_tile == Vector2i(70, 107), "quests, crops, offers and position survive a save")
	check(Game.bank[0].qty is int and Game.quests.cake is int, "numbers load as whole numbers")
	ticks(20)
	# Long soak: 3,000 ticks (30 minutes of play) with the world running.
	fresh(1); Game.new_game(); ticks(3000)
	# Something enormous, or a kettle with snibs after it, may be passing through.
	check(w.npcs.filter(func(n: Npc) -> bool: return not n.temp).size() == w.map.npcs.size(), "no monsters lost after 30 minutes")

func spot(pid: String) -> WorldObject: return w.objects.filter(func(o: WorldObject) -> bool: return o.id == "house_spot" and o.data.pid == pid)[0]
func door(room: String) -> WorldObject: return w.objects.filter(func(o: WorldObject) -> bool: return o.id == "house_door" and o.data.room == room)[0]

func test_house() -> void:
	await late_things()
	Game.hud.auto_choose = 0
	# From a pile of logs to a first chair, as a new player.
	fresh(1)
	Game.new_game()
	Game.inv.fill(null)
	Game.add_item("normal_logs", 6); Game.add_item("coins", 1100); Game.add_item("hammer"); Game.add_item("saw"); Game.add_item("nails", 20)
	var mill := obj("sawmill")
	near(mill); p.interact(mill, "Saw"); ticks(2)
	check(Game.hud.windows.win_name == "make", "the sawmill opens the making window")
	Game.hud.close_windows()
	Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "normal_plank")[0], 6, mill); ticks(30)
	check(Game.count("normal_plank") == 6 and Game.count("coins") == 1200 - 36, "6 planks for 36 coins, have %d and %d" % [Game.count("normal_plank"), Game.count("coins")])
	check(w.is_blocked(door("parlour").tile), "the house is boarded up at first")
	p.teleport(Vector2i(70, 41)); p.interact(door("parlour"), "Open-up"); ticks(3)
	check(House.owned("parlour") and House.owned("garden") and Game.count("coins") == 164, "buy the house for 1,000 coins")
	check(not w.is_blocked(Vector2i(70, 39)) and not door("parlour").visible, "the front door opens")
	p.walk_to(Vector2i(70, 37)); check(until(func() -> bool: return p.tile == Vector2i(70, 37), 20), "walk into the parlour")
	var ch := spot("chair")
	check(not ch.visible and ch.options().is_empty() and not w.is_blocked(Vector2i(72, 39)), "it's empty, and there's nothing in the way")
	near(obj("house_plans")); p.interact(obj("house_plans"), "Look-at-the-plans"); check(until(func() -> bool: return Game.hud.windows.win_name == "plans", 20), "the plans are by the door")
	Game.hud.windows.open_build(ch); check(Game.hud.windows.win_name == "build", "and each of them can be looked at")
	Game.hud.close_windows()
	var x: float = Game.xp.construction
	p.teleport(Vector2i(50, 44)); House.build(ch, 1); ticks(6); check(House.tier("chair") == 0 and "at home" in log_lines[-1], "it's made at home")
	p.teleport(Vector2i(70, 37)); House.build(ch, 1); ticks(6)
	check(House.tier("chair") == 1 and Game.count("normal_plank") == 4 and Game.count("nails") == 18 and is_equal_approx(Game.xp.construction - x, 58.0), "build a chair for 58 xp")
	check(Game.tasks.has("saw") and Game.tasks.has("build"), "starter tasks for Construction")
	House.build(ch, 3); ticks(6)
	check(House.tier("chair") == 1, "a throne is a long way off")
	arrange()
	# Every room and every piece of furniture.
	fresh()
	Game.house.rooms = []
	House.refresh()
	Game.add_item("coins", 1000000)
	for room: String in House.ROOMS:
		if room == "garden": continue
		Game.inv.fill(null)
		for i: String in ["hammer", "saw"]: Game.add_item(i)
		if room == "parlour": Game.add_item("coins", 1000)
		else: check(House.missing(House.ROOMS[room][1]).size() == House.ROOMS[room][1].size(), "nothing to do it with"); for i: String in House.ROOMS[room][1]: Game.add_item(i, House.ROOMS[room][1][i])
		near(door(room)); p.interact(door(room), "Open-up"); ticks(20)
		check(House.owned(room) and not Game.has("coins") and Game.free_slots() >= Game.INV_SIZE - 2, "through to the " + room)
	for pid: String in House.SPOTS:
		var o := spot(pid)
		var k: String = o.data.kind
		var want := maxi(1, House.BUILDS[k].size())
		for t in range(1, want + 1):
			Game.inv.fill(null)
			Game.add_item("hammer"); Game.add_item("saw")
			for i: String in House.BUILDS[k][t - 1][2]: Game.add_item(i, House.BUILDS[k][t - 1][2][i])
			check(House.missing(House.BUILDS[k][t - 1][2]).is_empty(), "%s fits in one satchel" % House.BUILDS[k][t - 1][0])
			p.teleport(Vector2i(70, 37)); House.build(o, t); ticks(6)
			near(o); ticks(1); p.interact(o, "x"); check(p.in_reach(), "can stand at " + pid); p.stop()
			check(House.tier(pid) == t and o.model_id == House.model(k, t), "build " + House.BUILDS[k][t - 1][0])
			check(ResourceLoader.exists("res://assets/icons/%s.png" % House.model(k, t)), "furniture has an icon: " + House.model(k, t))
			Game.inv.fill(null)
			for opt: String in o.options():
				if opt in ["Upgrade", "Remove", "Move"]: continue
				near(o)
				Game.clock += 1000.0
				p.interact(o, opt); ticks(5)
				p.busy = 0
				Game.hud.close_windows()
				p.stop()
	check(House.corner("quiet") and House.altar_power() == 3.75, "two golden lamps and the gilded altar, all together, give 3.75 times the xp, got %s" % House.altar_power())
	# What the furniture does.
	Game.inv.fill(null)
	var al := spot("altar")
	Game.flags.erase("names"); Game.flags.erase("names_xp")
	Game.add_item("big_bones", 4); near(al); x = Game.xp.prayer
	p.interact(al, "Use", slot("big_bones")); ticks(6)
	check(Game.count("big_bones") == 4 and "names" in log_lines[-1], "the altar at home isn't for bones")
	Actions.item_action(slot("big_bones"), "Bury"); ticks(14)
	check(Game.count("big_bones") == 4 and "floorboards" in log_lines[-1], "nor is the floor")
	p.stop(); p.teleport(Vector2i(63, 81))
	Actions.item_action(slot("big_bones"), "Bury"); ticks(14)
	check(not Game.has("big_bones") and Graves.names() == 4, "four long bones are four names")
	x = Game.xp.prayer; near(al); p.interact(al, "Read-names"); ticks(12)
	check(Graves.names() == 0 and is_equal_approx(Game.xp.prayer - x, DB.BONES.big_bones * 2.75 * 4), "reading them out at the best altar gives two and three quarter times as much again, got %s" % (Game.xp.prayer - x))
	Game.clock += 1000.0
	near(spot("larder")); p.interact(spot("larder"), "Take-food"); ticks(3)
	check(Game.count("flour") == 2 and Game.count("egg") == 2, "the oak larder gives two of each")
	Game.inv.fill(null)
	p.interact(spot("larder"), "Take-food"); ticks(3)
	check(not Game.has("flour"), "the larder needs time to fill up")
	Game.add_item("grimy_mossleaf", 3); near(spot("sink")); p.interact(spot("sink"), "Wash-herbs"); ticks(3)
	check(Game.count("mossleaf") == 3, "wash herbs at the sink")
	Game.inv.fill(null); Game.add_item("raw_shrimp", 5); near(spot("stove")); p.interact(spot("stove"), "Cook"); ticks(3)
	check(Game.hud.windows.win_name == "make", "cook at home"); Game.hud.close_windows()
	Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "shrimp")[0], 5, spot("stove")); ticks(30)
	check(Game.count("shrimp") == 5, "a master cook burns nothing at home")
	Game.inv.fill(null); near(spot("anvil")); Game.add_item("hammer"); Game.add_item("bronze_bar", 2)
	Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "nails")[0], 1, spot("anvil")); ticks(8)
	check(Game.count("nails") == 5, "smith nails at home")
	near(spot("strongbox")); p.interact(spot("strongbox"), "Bank"); ticks(3)
	check(Game.hud.windows.win_name == "bank", "bank at home"); Game.hud.close_windows()
	Game.hp = 5; Game.prayer_points = 1; near(spot("bed")); p.interact(spot("bed"), "Sleep-in"); ticks(5)
	check(Game.hp >= 99 and Game.prayer_points >= 99, "sleep restores everything")
	Game.energy = 10.0; near(spot("chair")); p.interact(spot("chair"), "Sit-in"); ticks(4)
	check(Game.energy >= 90.0, "the throne rests your legs")
	# Save and load, then remove.
	Game.save_game(); Game.new_game(); House.refresh()
	check(House.tier("altar") == 0 and w.is_blocked(Vector2i(70, 39)), "a new game has no house")
	Game.load_game(); House.refresh()
	check(House.tier("altar") == 3 and House.owned("chapel") and not w.is_blocked(Vector2i(70, 39)) and spot("altar").model_id == "f_altar_3", "the house survives a save")
	House.remove(spot("altar"))
	check(House.tier("altar") == 0 and spot("altar").options().is_empty() and not spot("altar").visible and not w.is_blocked(Vector2i(74, 30)), "take furniture apart")
	Game.hud.auto_choose = -1
	await talk("sawyer", {"How do I build things?": 1, "What should I build next?": 1})

func test_hunter() -> void:
	# A new player's first bird.
	fresh(1)
	Game.new_game()
	Game.inv.fill(null)
	await talk("trapper", {"teach": 1, "Where are the animals": 1})
	check(Game.has("bird_snare"), "Sable gives you a snare")
	Game.add_item("bird_snare")
	p.teleport(Vector2i(39, 77))
	Actions.item_action(slot("bird_snare"), "Set-out"); ticks(6)
	var tr := Hunter.active_traps()
	check(tr.size() == 1 and Game.count("bird_snare") == 1 and Game.tasks.has("trap"), "lay a bird table")
	p.teleport(Vector2i(42, 74))
	Actions.item_action(slot("bird_snare"), "Set-out"); ticks(6)
	check(Hunter.active_traps().size() == 2 and not Game.has("bird_snare"), "two at once to begin with")
	Game.add_item("bird_snare"); p.teleport(Vector2i(41, 77)); Actions.item_action(slot("bird_snare"), "Set-out"); ticks(6)
	check(Hunter.active_traps().size() == 2 and Game.count("bird_snare") == 1 and log_lines.slice(-6).any(func(l: String) -> bool: return "(2 of 2)" in l), "and not three")
	Hunter.clear(Hunter.active_traps()[1], true)
	# Sitting still, close by, is most of it.
	Hunter.arm(tr[0]); p.teleport(Vector2i(41, 78)); seed(3)
	for i in 8: ticks(1); if tr[0].trap != "set": Hunter.arm(tr[0])
	check(Hunter.settled(tr[0]) and p.model.loop_anim == "sit", "you sit down to wait")
	p.walk_to(Vector2i(43, 79)); ticks(1); check(not Hunter.settled(tr[0]), "and nobody comes near somebody who is walking about"); ticks(6)
	Hunter.arm(tr[0]); Game.add_item("wheat"); check("Put-out-a-treat" in Hunter.options(tr[0]), "finches like wheat")
	for i in 4: if Game.has("wheat"): Hunter.arm(tr[0]); p.interact(tr[0], "Put-out-a-treat"); ticks(6)
	check(not Game.has("wheat") and tr[0].data.treat == "wheat" and not "Put-out-a-treat" in Hunter.options(tr[0]), "a treat goes on the tray")
	var caught := false
	for i in 12:
		if tr.is_empty() or not is_instance_valid(tr[0]) or tr[0].trap == "": break
		until(func() -> bool: return not is_instance_valid(tr[0]) or tr[0].trap != "set", 250)
		if not is_instance_valid(tr[0]): break
		if tr[0].trap == "full": caught = true; break
		p.interact(tr[0], "Set-out-again"); ticks(12)
	check(caught, "a red finch comes to the table")
	if caught:
		p.interact(tr[0], "Greet"); check(until(func() -> bool: return Game.has("raw_bird"), 25), "say hello to it")
		check(Game.xp.hunter >= 34.0 and Game.has("feather") and Game.count("bird_snare") == 3 and Hunter.active_traps().is_empty() and Game.tasks.has("hunt"), "it leaves an egg and some feathers, and you have your table back")
	# Every animal.
	for id: String in Hunter.PREY:
		fresh()
		var q: Dictionary = Hunter.PREY[id]
		var n := npc(id)
		for i in ["bucket_water", "tinderbox", "normal_logs", "bird_snare", "box_trap", "butterfly_net"]: Game.add_item(i)
		Game.add_item("butterfly_jar", 20)
		if q.trap == "":
			check(n.options() == ["Catch"], id + " can be caught by hand")
			var ok := until(func() -> bool:
				if p.busy == 0 and p.target == null and not Game.has(q.loot[0][0]):
					var b := npc(id)
					if b != null: near(b); p.interact(b, "Catch")
				return Game.has(q.loot[0][0]), 80)
			check(ok, "net a " + id)
			if q.get("shake", false): Game.inv.fill(null); continue
			Game.hp = 40
			Actions.item_action(slot(q.loot[0][0]), "Release")
			check(not Game.has(q.loot[0][0]) and (Game.hp > 40 or Game.boosts.values().any(func(v: Variant) -> bool: return int(v) > 0)), "releasing a %s helps you" % id)
			continue
		var o: WorldObject = null
		if q.trap in ["snare", "box"]:
			near(n)
			for r in 5:
				var ids: String = Hunter.TRAPS[q.trap].lay
				Actions.item_action(slot(ids), "Set-out"); ticks(6)
				if not Hunter.active_traps().is_empty(): break
				p.teleport(w.find_path(p.tile, n.spawn + Vector2i(r - 2, 1))[-1] if not w.find_path(p.tile, n.spawn + Vector2i(r - 2, 1)).is_empty() else p.tile)
		else:
			for s in w.objects: if s.id == "trap_" + q.trap and (o == null or s.dist(n.spawn) < o.dist(n.spawn)): o = s
			near(o); p.interact(o, "Make-ready"); ticks(6)
		var l := Hunter.active_traps()
		check(l.size() == 1, "set a %s for %s" % [q.trap, id])
		if l.is_empty(): continue
		o = l[0]
		var got := until(func() -> bool:
			# Another bird may wander into the same snare, so set it again and keep waiting.
			if o.trap == "down" or (o.trap == "full" and o.prey != id): Hunter.arm(o)
			return o.trap == "full", 1500)
		check(got and o.prey == id, "catch a %s, got '%s'" % [id, o.prey])
		if not got: Hunter.clear(o, true); continue
		near(o); p.interact(o, "Greet"); ticks(3)
		check(Game.has(q.loot[0][0]), "%s gives %s" % [id, q.loot[0][0]])
		check(Hunter.active_traps().is_empty(), "the trap is packed up after " + id)
	# Limits, dismantling, expiry and saves.
	for l: Array in [[1, 2], [24, 2], [25, 3], [50, 4], [75, 5]]:
		fresh(l[0]); check(Hunter.limit() == l[1], "an eye on %d things at level %d" % [l[1], l[0]])
	fresh()
	for n in w.npcs: if Hunter.PREY.has(n.id): n.lure = null
	Game.add_item("box_trap", 5)
	var open := range(200).map(func(i: int) -> Vector2i: return Vector2i(46 + i % 14, 24 + i / 14)).filter(func(t: Vector2i) -> bool: return not w.is_blocked(t) and w.object_at(t) == null and w.map.flat[w.map.idx(t.x, t.y)] == 0)
	for i in 5: p.teleport(open[i * 2]); Actions.item_action(slot("box_trap"), "Set-out"); ticks(5)
	check(Hunter.active_traps().size() == 5 and not Game.has("box_trap"), "five at level 100")
	var one := Hunter.active_traps()[0]
	near(one); p.interact(one, "Pack-up"); ticks(4)
	check(Game.has("box_trap"), "pack one up")
	Game.save_game(); Game.load_game()
	check(Game.traps.size() == 4, "they're remembered in the save")
	for o in Hunter.active_traps(): o.trap = ""; w.remove_object(o)
	Hunter.bring_home()
	check(int(Game.bank[Game.bank_index("box_trap")].qty) == 4 and Game.traps.is_empty(), "what is left out goes to the bank")
	Game.inv.fill(null); Game.add_item("bird_snare"); p.teleport(Vector2i(41, 77)); Actions.item_action(0, "Set-out"); ticks(5)
	var s1 := Hunter.active_traps()
	check(s1.size() == 1, "a bird table can stand in the open")
	# A bird that walks in restarts the clock, so wait for the trap to end and look straight away.
	until(func() -> bool: return Hunter.active_traps().is_empty(), 700)
	check(Hunter.active_traps().is_empty() and w.ground_items.any(func(g: GroundItem) -> bool: return g.id == "bird_snare"), "an old one tips over and stays on the ground")
	fresh(); Game.add_item("bird_snare"); p.teleport(Vector2i(63, 65)); Actions.item_action(0, "Set-out"); ticks(5)
	check(Game.has("bird_snare"), "not in the town square")
	# Clicks that arrive too late do nothing.
	fresh()
	for k in ["trap_net", "trap_log"]:
		var site := obj(k)
		var empty := func() -> bool: return not (Game.has("bucket_water") or Game.has("bucket") or Game.has("normal_logs"))
		near(site)
		for opt in ["Greet", "Pack-up", "Set-out-again"]: p.interact(site, opt); ticks(5)
		check(empty.call() and site.trap == "", "an empty %s gives nothing" % k)
		Hunter.arm(site); p.interact(site, "Greet"); ticks(3)
		check(empty.call() and site.trap != "", "a %s with nobody in it gives nothing" % k)
	# Sneezers are pointed at people, and portraits and clothes help.
	fresh(70); Game.add_item("red_hopper", 40); Actions.item_action(0, "Wield")
	check(Game.equip.weapon.id == "red_hopper" and Game.equip.weapon.qty == 40, "wield a stack of sneezers")
	Game.add_item("red_hopper", 5); Actions.item_action(0, "Wield")
	check(Game.equip.weapon.qty == 45, "more sneezers join the stack")
	var rx: float = Game.xp.ranged
	check(fight("cow") and Game.xp.ranged > rx and int(Game.equip.weapon.qty) < 45, "sneezers are thrown and used up")
	fresh(70); Game.equip = {"weapon": {"id": "grey_hopper", "qty": 1}}
	var g := npc("golem"); near(g); p.interact(g, "Attack"); ticks(8)
	check(not Game.equip.has("weapon"), "the last sneezer leaves an empty hand")
	fresh(); var c0 := Hunter.chance("red_hopper")
	for i in ["trapper_cap", "trapper_coat", "trapper_trousers", "lynx_cloak"]: Game.add_item(i); Game.equip_slot(slot(i))
	check(Hunter.chance("red_hopper") > c0, "quiet clothes improve your chances")

	# The more often they come, the better they know you.
	fresh(60); Game.record.erase("hunt"); var before := Hunter.chance("badger"); check(Hunter.knows("badger") == 0, "nobody knows you at first")
	for i in 25: Game.note("hunt", "badger")
	check(Hunter.knows("badger") == 2 and Hunter.chance("badger") > before, "after 25 visits the badgers are %s" % Hunter.KNOWS[Hunter.knows("badger")][1])
	for id: String in Hunter.PREY: if Hunter.PREY[id].trap != "": check(Hunter.LIKES.has(id) and DB.items.has(Hunter.LIKES[id]), "%s likes something" % id)

func sail(to: Vector2i, most := 400) -> bool:
	p.walk_to(to)
	return until(func() -> bool: return w.boat.way.is_empty(), most)

func test_sailing() -> void:
	Game.hud.auto_choose = 0
	var b := w.boat
	# A new player's first voyage.
	fresh(1)
	Game.new_game()
	b.rebuild(); b.moor()
	check(not b.visible and not Sailing.owned(), "no boat to begin with")
	var mo: WorldObject = w.objects.filter(func(o: WorldObject) -> bool: return o.id == "mooring" and o.data.port == "saltwhistle")[0]
	near(mo); p.interact(mo, "Board"); ticks(3)
	check(not Game.aboard, "you need a boat to board")
	await talk("shipwright", {"I'd love a boat": 1})
	check(Sailing.owned() and b.visible, "Merrin gives you a raft")
	near(mo); p.interact(mo, "Board"); ticks(3)
	check(Game.aboard and p.tile == Sailing.berth("saltwhistle"), "board the raft")
	w.open_sea()
	check(sail(Vector2i(100, 122)) and b.tile.distance_to(Vector2i(100, 122)) < 2.0, "sail down the channel, at %s" % b.tile)
	check(Game.tasks.has("sail"), "first voyage ticks the task")
	var gm: WorldObject = w.objects.filter(func(o: WorldObject) -> bool: return o.id == "mooring" and o.data.port == "gull")[0]
	p.interact(gm, "Dock")
	check(until(func() -> bool: return not Game.aboard, 200) and p.tile == Sailing.land("gull") and Game.boat.port == "gull", "dock at Gull Rock, at %s" % p.tile)
	check(w.boat.tile == Sailing.berth("gull"), "the boat waits at the berth")
	# Seas above your level are closed.
	Sailing.board("gull"); w.open_sea()
	p.walk_to(Vector2i(200, 124)); ticks(120)
	check(int(Sea.zone(b.tile.x, b.tile.y)[1]) == 1 and log_lines.any(func(l: String) -> bool: return "wants level 15 Seafaring" in l), "the Palm Strait is closed at level 1, at %s" % b.tile)
	b.halt(); p.interact(npc("wagtail"), "x"); check(p.target == null, "no walking off the boat")
	# Dropping things, teleporting and saving at sea.
	Game.add_item("shark"); Actions.item_action(slot("shark"), "Drop"); check(Game.has("shark"), "nothing goes overboard")
	check(Game.to_dict().tile == [Sailing.land("gull").x, Sailing.land("gull").y], "a save at sea puts you back at the last port")
	p.teleport(Vector2i(63, 65)); check(not Game.aboard and b.tile == Sailing.berth("gull"), "teleporting leaves the boat at the last port")
	near(mo); Game.add_item("coins", 300); p.interact(mo, "Board"); ticks(4)
	check(Game.boat.port == "saltwhistle" and not Game.aboard, "pay to have the boat brought round")
	# Every port, chart, wreck and race can be reached from every hull.
	fresh()
	Game.boat.hull = 4; Game.boat.sail = 3; Game.boat.hook = 3
	b.rebuild(); b.moor(); Sailing.board("saltwhistle"); w.open_sea()
	for q: String in Sea.PORTS.keys().filter(func(k: String) -> bool: return k != "saltwhistle") + ["saltwhistle"]:
		var m: WorldObject = w.objects.filter(func(o: WorldObject) -> bool: return o.id == "mooring" and o.data.port == q)[0]
		p.interact(m, "Dock")
		check(until(func() -> bool: return not Game.aboard, 300) and p.tile == Sailing.land(q), "sail to " + Sea.PORTS[q].name)
		check(not w.is_blocked(p.tile), "step off onto the dock at " + q)
		near(m); p.interact(m, "Board"); ticks(3); check(Game.aboard, "board at " + q)
	for o in w.objects:
		if not o.def.sea: continue
		var path := w.sea_path(Sailing.berth("saltwhistle"), o.tile)
		check(not path.is_empty() and Vector2(path[-1]).distance_to(Vector2(o.tile)) <= (5.0 if o.id.begins_with("wreck_") else 3.5), "a boat can reach %s at %s, gets to %s" % [o.id, o.tile, path[-1] if not path.is_empty() else null])
	var bad := 0
	for i in 60:
		sail(Vector2i(randi_range(0, 255), randi_range(0, 127)), 300)
		if not w.sea_open(b.tile): bad += 1
	check(bad == 0, "the boat never runs aground, %d times" % bad)
	# Charting
	for c: Array in Sea.CHARTS:
		var o: WorldObject = w.objects.filter(func(q: WorldObject) -> bool: return q.id == "chart_spot" and q.data.chart == c[0])[0]
		var x: float = Game.xp.sailing
		p.interact(o, "Chart")
		check(until(func() -> bool: return c[0] in Game.boat.chart, 300) and Game.xp.sailing > x, "chart " + c[0])
	check(Game.has("navigator_cape") and obj("chart_spot").options().is_empty(), "charting everything earns the cape")
	# Salvage
	for k: String in Sea.WRECKS:
		Game.inv.fill(null)
		var o := obj("wreck_" + k)
		p.interact(o, "Salvage")
		check(until(func() -> bool:
			if o.depleted: o = obj("wreck_" + k)
			if not p.activity.is_valid() and b.way.is_empty() and Game.count(k + "_salvage") < 3: p.interact(o, "Salvage")
			return Game.count(k + "_salvage") >= 3, 900), "salvage a %s wreck" % k)
		p.stop()
		var free := Game.free_slots()
		while Game.has(k + "_salvage"): Actions.item_action(slot(k + "_salvage"), "Sort")
		check(Game.inv.any(func(i: Variant) -> bool: return i != null), "sort %s salvage" % k)
	# Trimming
	Game.inv.fill(null)
	b.gust = 0; var tx: float = Game.xp.sailing; b.trim(); check(Game.xp.sailing == tx, "no xp for trimming without wind")
	p.walk_to(Vector2i(20, 122) if b.tile.x > 128 else Vector2i(240, 100))
	check(until(func() -> bool: return b.gust > 0, 40), "gusts blow while sailing")
	var v := b.speed(); b.trim(); check(Game.xp.sailing > tx and b.speed() > v, "trimming gives xp and speed")
	# Races, in the best boat and in the raft.
	for r: String in Sea.RACES: for h in [4, 1]:
		Game.boat.hull = h; Game.boat.sail = 3 if h == 4 else 1; b.rebuild(); Game.boat.medals = {}
		var o: WorldObject = w.objects.filter(func(q: WorldObject) -> bool: return q.id == "race_start" and q.data.race == r)[0]
		p.interact(o, "Start-race")
		check(until(func() -> bool: return b.race == r, 300), "start " + Sea.RACES[r].name)
		var secs := [0.0]
		until(func() -> bool:
			if b.race == "": return true
			secs[0] = b.race_time()
			if b.gust > 0: b.trim()
			if b.way.is_empty(): p.walk_to(Vector2i(Sea.RACES[r].buoys[b.race_next][0], Sea.RACES[r].buoys[b.race_next][1]))
			return false, 500)
		print("    %s in a %s: %.1f s, medal %s" % [Sea.RACES[r].name, Sailing.hull().name, secs[0], Game.boat.medals.get(r, "none")])
		check(b.race == "" and (h == 1 or Game.boat.medals.has(r)), "finish %s" % Sea.RACES[r].name)
	# Port tasks
	fresh()
	Game.boat.hull = 4; Game.boat.sail = 3; b.rebuild(); b.moor()
	p.teleport(Sailing.land("saltwhistle"))
	var board: WorldObject = w.objects.filter(func(q: WorldObject) -> bool: return q.id == "port_board" and q.data.port == "saltwhistle")[0]
	near(board); p.interact(board, "Port-tasks"); ticks(3)
	check(Game.hud.windows.win_name == "port", "the task board opens"); Game.hud.close_windows()
	for i in 7: Sailing.accept("saltwhistle", 0)
	check(Game.boat.jobs.size() == 5, "a brig carries 5 cargo")
	var to: String = Game.boat.jobs[0].to
	Sailing.deliver("saltwhistle"); check(Game.boat.jobs.size() == 5, "cargo must reach its port")
	Sailing.board("saltwhistle")
	p.interact(w.objects.filter(func(o: WorldObject) -> bool: return o.id == "mooring" and o.data.port == to)[0], "Dock")
	until(func() -> bool: return not Game.aboard, 300)
	var sx: float = Game.xp.sailing; Sailing.deliver(to)
	check(Game.boat.jobs.size() < 5 and Game.xp.sailing > sx and Game.has("coins") and Game.tasks.has("port"), "delivering cargo pays")
	for q: String in Sea.PORTS:
		var j: Dictionary = Sailing.offers(q)[2]
		Game.inv.fill(null); Sailing.accept(q, 2); check(not Sailing.offers(q)[2].is_empty(), "supplies are checked at " + q)
		Game.add_item(j.item, j.n); sx = Game.xp.sailing; Sailing.accept(q, 2)
		check(Game.xp.sailing > sx and not Game.has(j.item) and Sailing.offers(q)[2].is_empty(), "hand in supplies at " + q)
	# Shipyard: build every part.
	fresh(); Sailing.give_raft()
	for k: String in ["hull", "sail", "hook"]:
		var l := Sailing.parts(k)
		for i in range(int(Game.boat[k]) + 1, l.size()):
			Game.inv.fill(null)
			Sailing.upgrade(k); check(int(Game.boat[k]) == i - 1, "parts aren't free: " + l[i].name)
			for it: String in l[i].needs: check(Game.add_item(it, l[i].needs[it]) == 0, "%s for a %s fits in one satchel" % [it, l[i].name])
			check(Game.add_item("coins", maxi(1, l[i].coins)) == 0, "coins fit too")
			Sailing.upgrade(k)
			check(int(Game.boat[k]) == i, "build " + l[i].name)
	Game.hud.open_shipyard(); check(Game.hud.windows.win_name == "shipyard", "the shipyard opens when everything is built"); Game.hud.close_windows()
	Game.save_game(); Game.new_game(); check(not Sailing.owned(), "a new game has no boat"); Game.load_game()
	check(Game.boat.hull == 4 and Game.boat.hull is int and Game.boat.sail == 3 and Game.boat.hook == 3, "the boat survives a save")
	# An old save without the new skills still loads.
	var d := Game.to_dict()
	for k in ["house", "boat", "traps"]: d.erase(k)
	for k in ["construction", "hunter", "sailing"]: d.xp.erase(k)
	Game.from_dict(d)
	check(Game.lvl("sailing") == 1 and Game.boat.hull == 0 and Game.house.rooms.is_empty(), "saves from before this version load")
	# Death at sea
	fresh(); Sailing.give_raft(); Sailing.board("saltwhistle"); p.hurt(999); ticks(8)
	check(not Game.aboard and p.tile == Vector2i(63, 65), "dying at sea puts you back in town")
	Game.hud.auto_choose = -1
	await talk("shipwright", {"How do I train": 1})
	await talk("shipwright", {"Show me the shipyard": 1})

## Things that were once wrong. Each check keeps one of them right.
func test_fixes() -> void:
	# Quests move on before the last words, so walking off loses nothing.
	for cut in [1, 2, 3, 4, 5, 6]:
		fresh(20)
		await leave_after("baker", cut, {"Start quest": 1})
		var begun: bool = Quest.started("cake")
		Game.quests.cake = 1
		Game.inv.fill(null)
		for i in ["egg", "egg", "butter", "sugar"]: Game.add_item(i)
		await leave_after("baker", cut, {})
		check((Quest.at("cake", 2) and Game.has("reeve_cake")) or (Game.count("egg") == 2 and Game.has("butter") and Game.has("sugar")), "leaving Marla after %d lines never eats the ingredients (quest had begun: %s)" % [cut, begun])
	fresh(20)
	await leave_after("shipwright", 3, {"I'd love a boat": 1})
	check(Sailing.owned(), "walking off from Merrin still leaves you with a raft")
	# A full bag never loses a reward.
	fresh(50)
	Game.add_item("bread", Game.INV_SIZE)
	Game.give("champion_cape"); Game.give("coins", 5000)
	check(Game.bank_index("champion_cape") >= 0 and int(Game.bank[Game.bank_index("coins")].qty) == 5000 and "went to Left Luggage" in log_lines[-1], "what doesn't fit goes to the bank, with a message")
	fresh(70); Game.quests.king = 100
	await talk("priest", {})
	check(Game.has("champion_cape"), "Father Aldous replaces a lost cape")
	# Monsters go home after a chase, hit back on the way, and heal.
	fresh(10)
	Game.auto_retaliate = false
	var wolf := npc("wolf")
	# Put it a good way outside the ground that it keeps to, somewhere that it can walk back from.
	var out := Vector2i.ZERO
	for r in range(wolf.wander + 4, wolf.wander + 10): for d: Vector2i in Paths.STEPS: if out == Vector2i.ZERO and not w.is_blocked(wolf.spawn + d * r) and w.paths.same_area(wolf.spawn, wolf.spawn + d * r): out = wolf.spawn + d * r
	wolf.place(out)
	p.place(Vector2i(63, 65)); wolf.target = null; wolf.hp = 5
	var far: int = wolf._away()
	wolf.awake = true
	for i in 200: wolf.tick()
	check(far > wolf.wander and wolf._away() <= wolf.wander, "a wolf led %d tiles away walks home again, now %d" % [far, wolf._away()])
	check(wolf.hp > 5, "it gets Health back, %d" % wolf.hp)
	# Things left at death are saved, and quitting does not undo a death.
	fresh(50)
	for i in ["sunsteel_sword", "steel_helm", "bread", "bronze_sword", "cobalt_shield"]: Game.add_item(i)
	p.teleport(Vector2i(30, 40)); p.hurt(999); ticks(8)
	Game.save_game()
	w.remove_object(Fallen.object())
	Game.load_game(); Fallen.show()
	check(Fallen.object() != null and Fallen.object().tile == Vector2i(30, 40) and Fallen.row().items.size() == 5, "a satchel left behind is still there after loading")
	Fallen.hand_in()
	fresh(50); Game.add_item("coins", 1000); Game.add_item("shark", 5); p.teleport(Vector2i(30, 40)); p.hurt(999); Game.save_game()
	check(not p.dying and p.tile == Vector2i(63, 65) and Game.count("shark") < 5, "closing the game while dying doesn't save you")
	ticks(8)
	# The Keeper's Vow
	for on in [false, true]:
		fresh(60)
		for i in ["sunsteel_sword", "cobalt_shield", "steel_helm", "iron_helm", "bread"]: Game.add_item(i)
		if on: Actions.toggle_prayer("protect_item")
		p.hurt(999); ticks(8)
		check(Game.INV_SIZE - Game.free_slots() == (5 if on else 0), "under a Keeper's Vow the satchel comes home too" if on else "without one it stays behind")
		Fallen.hand_in()
	for g in w.ground_items.duplicate(): w.remove_ground(g)
	# The Exchange: no endless money, offers go on while away.
	fresh(50); Game.add_item("coins", 100000)
	seed(9)
	for lap in 60:
		var g := Exchange.guide_price("death_rune")
		var n := mini(5000, Game.count("coins") / maxi(1, int(g * 0.96)))
		if n > 0: Exchange.place(0, true, "death_rune", n, int(ceilf(g * 0.96)))
		ticks(100); Exchange.cancel(0)
		if Game.has("death_rune"): Exchange.place(1, false, "death_rune", Game.count("death_rune"), int(g * 1.03))
		ticks(100); Exchange.cancel(1)
	var worth := Game.count("coins") + Game.count("death_rune") * Exchange.guide_price("death_rune") + (int(Game.bank[Game.bank_index("coins")].qty) if Game.bank_index("coins") >= 0 else 0)
	check(worth < 200000, "two hours of buying low and selling high turns 100,000 into %d" % worth)
	fresh(50); Game.add_item("coins", 100000); Exchange.place(0, true, "coal", 200, int(Exchange.guide_price("coal") * 1.3)); Exchange.catch_up(3600.0)
	check(int(Game.offers[0].done) == 200, "offers fill while the game is closed")
	# Fires, logs, shears, compost, arrows, styles.
	fresh(1); p.teleport(Vector2i(63, 80)); Game.add_item("tinderbox"); Game.add_item("normal_logs"); Actions.item_action(slot("normal_logs"), "Light"); ticks(1); p.stop()
	check(Game.has("normal_logs"), "stopping before the fire catches keeps the log")
	fresh(); p.teleport(Vector2i(63, 80)); w.spawn_fire(Vector2i(63, 81), 12); ticks(1); Game.add_item("raw_shrimp", 20)
	var fire: WorldObject = w.object_at(Vector2i(63, 81))
	Actions.produce(DB.recipes.filter(func(q: Dictionary) -> bool: return q.out == "shrimp")[0], 28, fire); ticks(100)
	check(Game.count("raw_shrimp") > 14, "cooking stops when the fire goes out, %d left raw" % Game.count("raw_shrimp"))
	fresh(); Game.add_item("shears"); var sh := npc("sheep"); near(sh); Actions.shear(sh); Actions.shear(sh); Actions.shear(sh)
	check(Game.count("wool") == 1, "a shorn sheep gives no more wool")
	fresh(); Game.add_item("compost"); var pa: WorldObject = w.objects.filter(func(o: WorldObject) -> bool: return o.id == "patch")[0]; near(pa); p.interact(pa, "Use", slot("compost")); ticks(3)
	check(Game.has("compost") and Farming.state(pa.data.pid) == "weeds", "compost isn't wasted on weeds")
	fresh(); Game.equip["ammo"] = {"id": "bronze_arrow", "qty": 10}; Game.add_item("bronze_arrow", 5); Game.add_item("iron_arrow", 20); Actions.item_action(slot("iron_arrow"), "Wield")
	check(Game.inv.filter(func(i: Variant) -> bool: return i != null and i.id == "bronze_arrow").size() == 1 and Game.count("bronze_arrow") == 15, "arrows taken off join the stack in the bag")
	fresh(); Game.add_item("iron_sword"); Game.equip_slot(0); Game.combat_style = 1; Game.add_item("steel_sword"); Game.equip_slot(slot("steel_sword"))
	check(Game.combat_style == 1, "a different carver, and still cross")
	Game.add_item("maple_shortbow"); Game.equip_slot(slot("maple_shortbow")); check(Game.combat_style == 1, "a bow, and still cross")
	fresh(); Game.equip = {"weapon": {"id": "staff_air", "qty": 1}}; Game.autocast = "air_strike"; p.hurt(999); ticks(8); check(Game.autocast == "", "autocast ends with a death")
	# Windows close when you leave.
	fresh(); near(obj("bank_booth")); Game.hud.open_bank(); p.teleport(Vector2i(100, 28)); check(not Game.hud.windows.any_open() and Game.hud.mode == "", "the bank closes when you teleport")
	Game.hud.open_bank(); Game.hud.windows.open_guide("mining"); check(Game.hud.mode == "", "a skill guide over the bank puts the bag back to normal"); Game.hud.close_windows()
	# The ledger's second page, tools used on the right things, words.
	fresh(30); Game.quests.ledger = 1; w.drop_item("stolen_ledger", 1, p.tile + Vector2i(1, 0)); p.interact(w.ground_items[-1], "Take"); ticks(4); check(Quest.stage("ledger") == 2, "picking up the ledger turns the page")
	fresh(); Game.add_item("net"); var sp := obj("fish_net"); near(sp); p.interact(sp, "Use", slot("net")); ticks(3); check(p.activity.is_valid(), "a net used on a fishing spot fishes")
	fresh(); Game.add_item("sunsteel_pickaxe"); var rk := obj("rock_copper"); near(rk); p.interact(rk, "Use", 0); ticks(3); check(p.activity.is_valid(), "a pickaxe used on a rock mines it")
	check(Ui.an("Attack") == "an Attack" and Ui.an("Mining") == "a Mining", "a and an")
	# A careful beginner can keep fighting chickens.
	fresh(1); Game.new_game(); seed(4)
	var dead := false
	var ck := npc("chicken"); near(ck)
	for i in 1500:
		if p.target == null and p.path.is_empty():
			var best: Npc = null
			for n in w.npcs: if n.id == "chicken" and not n.dead and (best == null or n.dist(p.tile) < best.dist(p.tile)): best = n
			if best != null: p.interact(best, "Attack")
		if Game.hp <= 3 and Game.has("bread"): Actions.item_action(slot("bread"), "Eat")
		w.tick()
		if p.dying: dead = true; break
	check(not dead, "a new character with three loaves fights chickens for 15 minutes and lives, %d killed" % Game.kills.get("chicken", 0))

## Talks to somebody and walks away after so many lines.
func leave_after(id: String, lines: int, picks: Dictionary) -> void:
	var n := npc(id)
	near(n)
	var seen := [0]
	Game.hud.auto_talk = func(opts: Array) -> int:
		for i in opts.size(): for k: String in picks: if k in opts[i] and picks[k] > 0: picks[k] -= 1; return i
		return opts.size() - 1
	p.interact(n, "Talk-to")
	ticks(2)
	for i in lines: await get_tree().process_frame
	Game.hud.auto_talk = Callable()
	Game.hud.close_windows()
	for i in 3: await get_tree().process_frame

## Crabs that look like rocks: they wake beside you, attack together, forget you after ten minutes, and go back to sleep.
func test_crabs() -> void:
	for id in ["sand_crab", "rock_crab"]:
		fresh(99)
		var all := w.npcs.filter(func(n: Npc) -> bool: return n.id == id)
		check(all.size() >= 12, "%s: there are %d" % [id, all.size()])
		var rings := all.size() / 4
		for r in rings:
			var mine: Array = all.slice(r * 4, r * 4 + 4)
			var mid: Vector2i = mine[0].spawn - Vector2i(1, 0)
			check(not w.is_blocked(mid) and mine.all(func(n: Npc) -> bool: return n.spawn != mid and maxi(absi(n.spawn.x - mid.x), absi(n.spawn.y - mid.y)) == 1), "%s ring %d stands round an open tile, %s" % [id, r, mid])
		var four: Array = all.slice(0, 4)
		var mid: Vector2i = four[0].spawn - Vector2i(1, 0)
		p.teleport(mid + Vector2i(0, 6)); ticks(3)
		check(four.all(func(n: Npc) -> bool: return n.hiding and n.options().is_empty() and n.display_name() in ["Sandcastle", "Cairn"]), id + " looks like something else from a distance")
		p.teleport(mid); ticks(2)
		check(four.all(func(n: Npc) -> bool: return not n.hiding and n.target == p and "Attack" in n.options()), "all four %ss wake up and attack, even at level 126" % id)
		for s in ["defence", "hitpoints"]: Game.xp[s] = float(DB.xp_for(20))
		Game.hp = 20
		Game.auto_retaliate = false
		p.stop()
		var low := 20
		for i in 200:
			ticks(1); low = mini(low, Game.hp)
			if low < 16: break
		check(low < 20 and Game.hp > 0, "%ss hit softly but often, health down to %d" % [id, low])
		p.teleport(mid + Vector2i(0, 25) if id == "rock_crab" and not w.is_blocked(mid + Vector2i(0, 25)) else Vector2i(63, 65)); ticks(30)
		check(four.all(func(n: Npc) -> bool: return n.hiding and n.tile == n.spawn), id + " turns back into rocks when you leave")
		fresh(99)
		# Ten minutes in one place: they stop attacking first. Leaving and coming back wakes them.
		Game.auto_retaliate = true
		Game.equip = {"weapon": {"id": "sunsteel_sword", "qty": 1}}
		p.teleport(mid)
		var before: int = Game.kills.get(id, 0)
		for i in 1000: Game.hp = 99; w.tick()
		var got: int = Game.kills.get(id, 0) - before
		check(got >= 25, "standing still for ten minutes kills plenty: %d %ss" % [got, id])
		for i in 400: Game.hp = 99; w.tick()
		check(four.all(func(n: Npc) -> bool: return n.hiding or n.dead) and log_lines.any(func(l: String) -> bool: return "got used to you" in l), id + " gets used to you after ten minutes")
		p.teleport(Vector2i(100, 62)); ticks(3); p.teleport(Vector2i(63, 90)); ticks(3); p.teleport(mid); ticks(30)
		check(four.any(func(n: Npc) -> bool: return n.target == p), id + " wakes again when you come back")
	# What a beginner gets out of it.
	fresh(1); Game.new_game()
	Game.xp["attack"] = float(DB.xp_for(20)); Game.xp["strength"] = float(DB.xp_for(20)); Game.xp["defence"] = float(DB.xp_for(20)); Game.xp["hitpoints"] = float(DB.xp_for(25))
	Game.equip = {"weapon": {"id": "steel_sword", "qty": 1}}
	var c: Npc = w.npcs.filter(func(n: Npc) -> bool: return n.id == "sand_crab")[0]
	p.teleport(c.spawn - Vector2i(1, 0))
	var x: float = Game.xp.attack
	for i in 1000: Game.hp = 25; w.tick()
	print("    sand crabs at level 20 with a steel carver: %d Swordplay XP an hour" % int((Game.xp.attack - x) * 6))

## Every pack's own checks, or only those of one pack.
## Every sound and tune the game asks for has a file, and music follows the place without starting again at every border.
func test_sound() -> void:
	var seek := RegEx.create_from_string("Sfx\\.(play|jingle)\\(\"(\\w+)\"\\s*[,)]")
	var todo: Array = ["res://scripts"]
	var ids := {}
	while not todo.is_empty():
		var d: String = todo.pop_back()
		for q in DirAccess.get_directories_at(d): todo.append(d + "/" + q)
		for f in DirAccess.get_files_at(d): if f.ends_with(".gd"): for m in seek.search_all(FileAccess.get_file_as_string(d + "/" + f)): ids[m.get_string(1) + ":" + m.get_string(2)] = f
	for r in DB.recipes: ids["play:" + r.sfx] = "recipes"
	for n: String in Sfx.VOICES: ids["play:" + Sfx.VOICES[n][0]] = n; check(DB.NPCS.has(n), "voice for somebody who exists: " + n)
	for n: String in Sfx.FIGHT: check(DB.NPCS.has(n), "shout for somebody who exists: " + n)
	for g in ["path", "grass", "sand", "stone", "wood", "snow", "shallows"]: ids["play:step_" + g] = "steps"
	for g: String in Sfx.STEPS.values(): ids["play:step_" + g] = "steps"
	for w: String in ["attack", "hurt", "death"]: ids["play:goblin_" + w] = "goblin"
	for s: String in DB.SKILLS: ids["jingle:level_" + s] = "levels"; ids["jingle:level_" + s + "_new"] = "levels"
	for q in ["quest_small", "quest_medium", "quest_grand", "level_99"]: ids["jingle:" + q] = "rewards"
	for id: String in ids:
		var p := id.split(":")
		check(not Sfx.takes(p[1]).is_empty() if p[0] == "play" else ResourceLoader.exists("res://assets/audio/jingle_%s.ogg" % p[1]), "there's a file for %s, used in %s" % [id, ids[id]])
	for t: String in Sfx.TRACKS: check(ResourceLoader.exists("res://assets/audio/music_%s.ogg" % t), "music for " + t)
	for l: String in Sfx.LOOPS: check(ResourceLoader.exists("res://assets/audio/%s.ogg" % Sfx.LOOPS[l][0]), "loop for " + l)
	for a in w.map.areas + w.map.zones: check(a.track == "" or Sfx.TRACKS.has(a.track), "%s has music that exists: %s" % [a.name, a.track])
	fresh()
	Sfx._want = ""; Sfx.track = ""; Sfx.mode = "area"
	Sfx.music("town"); Sfx._music(0.1)
	check(Sfx.track == "town" and Sfx.unlocked.has("town"), "the first place starts its tune at once")
	Sfx.music("wilds"); Sfx._music(1.0); Sfx.music("town"); Sfx._music(1.0)
	check(Sfx.track == "town", "stepping over a border and back keeps the tune")
	Sfx.music("wilds"); Sfx._music(1.5); Sfx._music(1.6); Sfx._music(0.1)
	check(Sfx.track == "wilds", "staying changes it")
	Game.from_dict(JSON.parse_string(JSON.stringify(Game.to_dict())))
	check(Sfx.unlocked.has("wilds"), "music that has been heard is saved")
	Game.hud.windows.open_music(); check(Game.hud.windows.win_name == "music", "the music list opens"); Game.hud.close_windows()
	p.teleport(MapData.deep(10, 151)); check(Sfx._want == "depths", "the dungeon asks for its own music"); p.teleport(Vector2i(50, 92)); check(Sfx._want == "farm", "and so does the farm, got " + Sfx._want)

## Bank tabs, the journal, area tasks, the collection log and item details.
func test_ui() -> void:
	fresh(1)
	var first := Quest.suggested()
	check(first != "" and DB.QUESTS[first].get("level", "Easy") == "Easy", "a new player is pointed at an easy quest: " + first)
	fresh(99)
	for q: String in DB.QUESTS: Game.quests[q] = 100
	check(Quest.suggested() == "", "nothing to suggest when everything is done")
	fresh(40)
	var hud: Hud = Game.hud
	for i in ["coins", "bronze_sword", "shark", "law_rune"]: Game.add_item(i, 3)
	hud.open_bank()
	Game.deposit_all()
	check(Game.bank.size() == 4 and Game.free_slots() == Game.INV_SIZE, "deposit everything")
	hud.windows.bank_move("shark", 1); hud.windows.bank_move("law_rune", 2); hud.windows.bank_move("coins", 3)
	hud.windows.bank_tab = 2; Game.bank_tab = 2; hud.windows._fill_bank()
	check(hud.windows.bank_grid.get_child_count() == 1, "a tab shows only its own items")
	Game.add_item("trout"); Game.deposit("trout", 1)
	check(int(Game.bank[Game.bank_index("trout")].tab) == 2, "a new kind of item goes to the open tab")
	hud.windows.bank_move("shark", 0)
	check(int(Game.bank[Game.bank_index("law_rune")].tab) == 1 and int(Game.bank[Game.bank_index("coins")].tab) == 2, "an empty tab closes up")
	hud.windows.bank_sort("trout", "bronze_sword")
	check(Game.bank_index("trout") < Game.bank_index("bronze_sword"), "items can be put in order")
	hud.panels.bank_mode = 2
	Game.withdraw("law_rune", hud.panels.bank_mode)
	check(Game.count("law_rune") == 2, "any amount can be taken out")
	hud.panels.bank_mode = 1
	var saved := JSON.stringify(Game.to_dict())
	Game.from_dict(JSON.parse_string(saved))
	check(int(Game.bank[Game.bank_index("coins")].tab) == 2 and Game.found.has("law_rune"), "tabs and the log are saved")
	var copy: Dictionary = JSON.parse_string(saved)
	copy.erase("found")
	for b: Dictionary in copy.bank: b.erase("tab")
	Game.from_dict(copy)
	check(Game.found.has("law_rune") and Game.bank.size() == 5, "a save from before the log counts what is owned")
	hud.close_windows()
	hud.show_tab("quests")
	for j in ["quests", "tasks", "log"]: hud.panels.journal = j; hud.panels.refresh_quests(); check(hud.panels.tabs["quests"].find_children("*", "Button", true, false).size() > 8, "the journal lists " + j)
	for q: String in DB.QUESTS: Game.quests[q] = 0; hud.windows.open_quest(q); check(hud.windows.win_name == "quest", "the page for %s opens" % q)
	for q: String in DB.QUESTS: Game.quests[q] = 100; hud.windows.open_quest(q)
	for q: String in DB.QUESTS: check(w.map.icons.any(func(i: Array) -> bool: return i[0] == "quest" and i[3] == q) or q == "door", "%s has a mark on the map" % q)
	var total := 0
	for c: String in DB.collection():
		hud.windows.open_log(c)
		for id: String in DB.COLLECTION[c]: total += 1; check(DB.items.has(id), "log item exists: " + id)
	check(total > 100, "the keepsake book has %d items" % total)
	for i: Array in w.map.icons: check(i[0] == "quest" or MapView.SYMBOLS.has(i[0]), "the map has a symbol for " + i[0])
	for k: String in MapView.SYMBOLS: check(ResourceLoader.exists("res://assets/icons/%s.png" % MapView.SYMBOLS[k]), "picture for the map symbol " + k)
	for id: String in DB.items: ItemSlot.details(id)
	check(ItemSlot.details("steel_sword").size() > 4, "item details for a sword")
	# Quilts: every patch can be sewn on, any of them will do, and each reward comes once.
	for d: String in DB.DIARIES:
		for tier: String in DB.DIARIES[d].tiers:
			var row: Dictionary = DB.DIARIES[d].tiers[tier]
			for t: Array in row.tasks:
				var what: Variant = t[2].do[1]
				for n in int(t[2].get("n", 1)): Goals.note(t[2].do[0], what[0] if what is Array else what, 1)
				check(Goals.is_done(t[0]), "patch: " + t[1])
				check(DB.icon(Goals.picture(t)) != null, "a picture for it")
			for i: Array in row.rewards.items: check(DB.items.has(i[0]), "area reward exists: " + i[0])
			hud.windows.open_tasks(d)
			check(Goals.claimed(d, tier) and not Goals.claim(d, tier), "%s %s pays by itself, once" % [d, tier])
			check(Goals.pay(d, tier).length() > 5, "and says what: " + Goals.pay(d, tier))
		check(Goals.whole(d) and Goals.short(d) == -1, "a whole quilt: " + d)
	Game.goals.clear()
	var hardest: Array = DB.DIARIES.vale.tiers.hard.tasks + DB.DIARIES.vale.tiers.medium.tasks
	var wants := Goals.wants("vale", "easy")
	for i in wants - 1: Game.goals[hardest[i][0]] = -1
	Goals.settle("vale")
	check(Goals.sewn("vale") == wants - 1 and Goals.short("vale") == 1 and not Goals.claimed("vale", "easy"), "one short of the first reward")
	Game.goals[hardest[wants - 1][0]] = -1
	Goals.settle_all()
	check(Goals.claimed("vale", "easy") and not Goals.claimed("vale", "medium"), "any patches will do, even the hard ones")
	Game.goals = {"claim_vale_medium": true}
	Goals.settle_all()
	check(Goals.claimed("vale", "medium") and not Goals.claimed("vale", "easy"), "nobody loses what they had before")
	Game.goals.clear()
	hud.windows.open_settings()
	hud.close_windows()
	hud.windows.open_map("land"); hud.windows.open_map("sea")
	hud.close_windows()
	hud.panels.journal = "quests"
	hud.show_tab("inv")

func test_packs(only := "") -> void:
	for pk in Packs.all:
		if only != "" and pk.id != only: continue
		var before := passed
		fresh(1)
		Game.new_game()
		await pk.test(self)
		Hazard.clear()
		print("    pack %s: %d checks" % [pk.id, passed - before])

# ---------------------------------------------------------------- simulated adventurers
func crowd(size := "Busy", level := 40) -> void:
	fresh(level)
	Game.crowd_size = size
	Game.crowd_chat = "All"
	Crowd.start()

func test_crowd() -> void:
	seed(11)
	crowd()
	_crowd_data()
	for q: String in DB.QUESTS: Game.quests[q] = 100
	Game.flags["candle_gate"] = true
	w.refresh_conditions()
	_crowd_places()
	_crowd_life()
	_crowd_player()
	Game.crowd_size = "Off"
	Crowd.start()
	check(Crowd.out.is_empty() and not w.npcs.any(func(n: Npc) -> bool: return n is Adventurer), "adventurers can be switched off")

func _crowd_data() -> void:
	var d: Dictionary = Crowd.data
	check(d.names.size() >= 200, "at least 200 names")
	var seen: Dictionary = {}
	for n: String in d.names:
		check(n.length() <= 12 and not seen.has(n), "name is short and used once: " + n)
		seen[n] = true
	var lines := 0
	for t: String in d.lines:
		lines += d.lines[t].size()
		check(d.lines[t].size() >= 4, "enough lines for: " + t)
		for l: String in d.lines[t]:
			var out := Crowd._fill(Crowd.out[0], l, {"item": "iron ore", "price": 17, "n": 5, "name": "Somebody"})
			check(not "{" in out, "every word in braces is filled in: " + l)
	check(lines >= 200, "at least 200 lines")
	for s: String in d.tips:
		check(s in DB.SKILLS, "tips are for a real skill: " + s)
		check(int(d.tips[s][0][0]) == 1, "there's advice for a beginner in " + s)
	for m: Dictionary in Game.folk:
		check(m.xp.size() == DB.SKILLS.size(), "%s has every skill" % m.name)
		for sl: String in m.gear: check(DB.items.has(m.gear[sl]) and Crowd._can_wear(m, m.gear[sl]), "%s may wear the %s" % [m.name, m.gear[sl]])

func _crowd_places() -> void:
	for id: String in Crowd.SITES:
		var s: Dictionary = Crowd.SITES[id]
		var at := Crowd.at(id)
		check(not w.is_blocked(at), "middle of %s is open ground" % id)
		var path := w.find_path(start_for(at), at)
		check(not path.is_empty() and path[-1] == at, "%s can be walked to" % id)
		if s.has("bank") and s.bank != "": check(Crowd.SITES.has("bank_" + s.bank), "%s has a bank" % id)
		if s.act == "fight": check(w.npcs.any(func(n: Npc) -> bool: return n.id == s.what and n.spawn.distance_to(at) <= int(s.r) + 3), "there are monsters at " + id)
		elif not s.act in ["lap", "burn"]:
			check(not Crowd.spots(id).is_empty(), "there's somewhere to stand at " + id)
			for q: Array in Crowd.spots(id): check(not w.is_blocked(q[0]), "standing room at %s is open" % id)
	check(Crowd.course().size() == 6, "the agility course has six obstacles")

func _crowd_life() -> void:
	crowd()
	var start: Dictionary = {}
	for a in Crowd.out: start[a] = a.trips
	var before := 0.0
	for m: Dictionary in Game.folk: before += Crowd._xp_of(m.xp, "")
	log_lines.clear()
	var bad := 0
	var stuck: Dictionary = {}
	var worst := 0
	for i in 5000:
		w.tick()
		if i % 25 != 0: continue
		for a in Crowd.out:
			if a.awake and w.is_blocked(a.tile): bad += 1
			if a.phase == "go" and Game.ticks > a.until + 150:
				stuck[a.me.name] = "%s at %s to %s" % [a.site, a.tile, a.dest]
			if not a.phase in ["go", "hop", "work", "bank", "rest", "team", "race", "down", "off"]: bad += 1
	check(bad == 0, "nobody stands in a wall or in the sea (%d times)" % bad)
	check(stuck.is_empty(), "nobody gets stuck: %s" % str(stuck).left(300))
	var after := 0.0
	for m: Dictionary in Game.folk: after += Crowd._xp_of(m.xp, "")
	check(after > before, "adventurers gain XP")
	var idle := 0
	for a in Crowd.out: if start.has(a) and a.trips == start[a] and a.trips == 0: idle += 1
	check(idle <= 6, "nearly everybody finishes a trip in 50 minutes (%d didn't)" % idle)
	for m: Dictionary in Game.folk:
		for sl: String in m.gear: check(Crowd._can_wear(m, m.gear[sl]), "%s still wears only what their levels allow" % m.name)
	# Talk: not too much, and no line twice in a row.
	var said: Array = log_lines.filter(func(l: String) -> bool: return Crowd.data.names.any(func(n: String) -> bool: return l.begins_with(n + ": ")))
	check(said.size() > 60 and said.size() < 700, "a sensible amount of chat in 50 minutes: %d lines" % said.size())
	var rep := 0
	for i in range(8, said.size()):
		for j in range(i - 8, i): if String(said[i]).get_slice(": ", 1) == String(said[j]).get_slice(": ", 1) and String(said[i]).length() > 24: rep += 1
	check(rep <= 2, "lines don't repeat close together (%d did)" % rep)
	# Places: the player is never alone in town, and never crowded out of a resource.
	for id: String in Crowd.SITES: if Crowd.SITES[id].has("cap"): worst = maxi(worst, Crowd.users(id) - int(Crowd.SITES[id].cap))
	check(worst <= 2, "no place is badly overfull (%d over)" % worst)

## Whatever the player is walking up to is the player's, and half of the snibs are always left for them.
func _crowd_manners() -> void:
	fresh(3); Game.crowd_size = "Busy"; Game.crowd_chat = "All"; Crowd.start()
	var a: Adventurer = null
	for b in Crowd.out: if b.me.kind == "fighter" or a == null: a = b
	var c := Crowd.at("goblins") if Crowd.SITES.has("goblins") else Vector2i(27, 24)
	var camp := func() -> Array: return w.npcs.filter(func(n: Npc) -> bool: return n.id == "goblin" and not n.dead and n.dist(c) < 14)
	p.teleport(w.free_near(c) if w.has_method("free_near") else c); ticks(3)
	var one: Npc = camp.call()[0]
	a.phase = "work"; a.site = Crowd.SITES.keys().filter(func(k: String) -> bool: return Crowd.SITES[k].get("what", "") == "goblin")[0]; a.aim = one; one.foe = a; one.target = null
	p.target = one; p.option = "Attack"
	a._hunt()
	check(a.aim == null and one.foe == null, "%s lets the player have the snib they've picked" % a.me.name)
	check(a._prey(Crowd.SITES[a.site]) != one, "and doesn't pick it again")
	p.stop()
	var took := 0
	for q in 20:
		var n := a._prey(Crowd.SITES[a.site])
		if n == null: break
		n.foe = a; took += 1
	var all: int = camp.call().size()
	check(took <= all / 2 and all - took >= 2, "half the camp is left for the player: they'd take %d of %d" % [took, all])
	for n: Npc in camp.call(): if n.foe == a: n.foe = null
	crowd()

func _crowd_player() -> void:
	# Gathering next to them works as before.
	crowd()
	for t: Array in [["bronze_axe", "tree", "Chop down", "normal_logs"], ["bronze_pickaxe", "rock_iron", "Mine", "iron_ore"]]:
		Game.inv.fill(null)
		Game.add_item(t[0])
		p.teleport(Vector2i(63, 65))
		near(obj(t[1]))
		ticks(60)
		var ok := until(func() -> bool:
			if p.target == null and not p.activity.is_valid():
				var o := obj(t[1])
				if o != null: near(o); p.interact(o, t[2])
			return Game.count(t[3]) >= 5, 700)
		check(ok, "the player can still gather %s with 40 people about" % t[3])
	_crowd_manners()
	# Gaining level after level does not set off a wall of congratulations.
	p.teleport(Vector2i(63, 65))
	ticks(60)
	log_lines.clear()
	for l in range(41, 60):
		Game.add_xp("cooking", float(DB.xp_for(l) - DB.xp_for(l - 1)) + 1.0)
		ticks(6)
	var fuss := log_lines.filter(func(t: String) -> bool: return "Grats Adv" in t or "Well done Adv" in t or "Adventurer" in t).size()
	check(fuss <= 8, "nineteen quick levels aren't nineteen rounds of applause (%d)" % fuss)
	# Left-click never lands on a person.
	p.teleport(Vector2i(63, 64))
	ticks(40)
	var a: Adventurer = null
	for b in Crowd.out: if b.awake and b.phase == "rest" and (a == null or b.dist(p.tile) < a.dist(p.tile)): a = b
	check(a != null, "somebody is resting in town")
	if a == null: return
	check(a.options().slice(0, 3) == ["Talk-to", "Trade with", "Follow"], "adventurers can be talked to, traded with and followed")
	# Talking
	p.interact(a, "Talk-to")
	Game.hud.auto_talk = func(o: Array) -> int: return o.size() - 1
	check(until(func() -> bool: return p.target == null, 80), "the player reaches somebody to talk, and they wait")
	check(Game.hud.cur_talk != null and Game.hud.cur_talk.who == a, "a conversation starts")
	Game.hud.close_windows()
	ticks(5)
	# Trading, both ways, never makes money out of nothing
	a.me.kind = "maker"; a.me.coins = 5000; a.me.traded = -9999.0; a.me.goods = {"id": "iron_ore", "n": 20}
	Game.inv.fill(null)
	Game.add_item("coal", 10)
	var o := Crowd.offer(a)
	check(o.buy and o.id == "coal", "a maker buys coal")
	var purse := int(a.me.coins)
	check(Crowd.deal(a, o, 10) and Game.count("coal") == 0 and Game.count("coins") == 10 * int(o.price) and int(a.me.coins) == purse - 10 * int(o.price), "selling to an adventurer moves the right coins")
	check(Crowd.offer(a).is_empty(), "nobody trades twice in a row")
	a.me.traded = -9999.0
	o = Crowd.offer(a)
	check(not o.buy and o.id == "iron_ore" and int(o.price) <= Exchange.guide_price("iron_ore"), "they sell what they gathered, at or under the guide price")
	Game.add_item("coins", 5000)
	check(Crowd.deal(a, o, 5) and Game.count("iron_ore") == 5 and int(a.me.goods.n) == 15, "buying from an adventurer hands over the goods")
	check(not Crowd.deal(a, {"buy": false, "id": "iron_ore", "n": 5, "price": 99999999}, 5), "no coins, no deal")
	# Following
	p.stop()
	Actions._npc(a, "Follow")
	a.set_out(Vector2i(63, 80), "rest"); a.site = "square"
	until(func() -> bool: return p.tile.y > 70, 40)
	check(p.tile.y > 70 and p.trail == a and p.tile.distance_to(a.tile) < 8.0, "following somebody keeps up with them (%s, they're at %s)" % [p.tile, a.tile])
	p.walk_to(Vector2i(63, 70))
	check(p.trail == null, "walking away stops following")
	# Friends stay
	a.me.friend = true
	a.leaves = 0
	a.phase = "rest"
	Crowd.decide(a)
	check(a.phase != "off", "friends don't log off while you're playing")
	# A race
	crowd("Few")
	p.teleport(Vector2i(100, 57))
	ticks(5)
	var r: Adventurer = Crowd.out[0]
	r.appear(Vector2i(100, 59)); r.wake()
	Crowd.challenge(r)
	check(until(func() -> bool: return Crowd.race.get("state", "") == "run", 80), "the race starts when both are at the log")
	check(until(func() -> bool: return Crowd.race.is_empty(), 400) and log_lines.slice(-12).any(func(l: String) -> bool: return "wins the race" in l), "an adventurer runs the whole course")
	# A team mate helps, and the kill still belongs to the player
	crowd("Few", 60)
	var t: Adventurer = null
	for b in Crowd.out: if t == null or Crowd.combat_level(b.me) > Crowd.combat_level(t.me): t = b
	t.me.kind = "fighter"
	for s: String in ["attack", "strength", "defence", "hitpoints"]: t.me.xp[s] = float(DB.xp_for(70))
	p.teleport(Vector2i(63, 65)); t.appear(Vector2i(63, 66)); t.wake()
	check(Crowd.can_team(t), "a strong adventurer can join the player")
	t.join_team()
	p.teleport(Vector2i(62, 14)); ticks(3)
	check(t.dist(p.tile) <= 3, "team mates keep up with a teleport")
	Game.equip = {"weapon": {"id": "steel_sword", "qty": 1}}
	var kills := int(Game.kills.get("skeleton", 0))
	check(fight("skeleton", 300) and int(Game.kills.get("skeleton", 0)) == kills + 1, "the kill counts for the player")
	t.leave_team()
	check(t.phase != "team", "a team mate can be sent home")
	# Two team mates and the boss
	crowd("Few", 65)
	Game.quests.king = 3
	Game.equip = {"weapon": {"id": "sunsteel_sword", "qty": 1}, "body": {"id": "verdite_platebody", "qty": 1}, "shield": {"id": "verdite_shield", "qty": 1}}
	p.teleport(MapData.deep(99, 142))
	for b in Crowd.out.slice(0, 2):
		b.me.kind = "fighter"
		for s: String in ["attack", "strength", "defence", "hitpoints"]: b.me.xp[s] = float(DB.xp_for(65))
		b.max_hp = 65; b.hp = 65
		b.appear(MapData.deep(100, 143)); b.wake(); b.join_team()
	check(Crowd.team().size() == 2, "two team mates at once")
	check(fight("hollow_king", 400), "a team of three can beat the Hollow King")
	check(Game.quests.king == 4 and Game.has("hollow_crown"), "the crown and the quest step go to the player")
	for b in Crowd.team(): b.leave_team(true)
	# Quiet places fill up as the player walks towards them, always out of sight
	crowd()
	for b in Crowd.out: b.appear(Vector2i(20, 60)); b.sleep(); b.phase = "rest"; b.until = Game.ticks + 99999
	p.teleport(Vector2i(92, 40))
	var seen_near := false
	for i in 40:
		var had: Array = Crowd.out.filter(func(b: Adventurer) -> bool: return b.dist(p.tile) < 17)
		ticks(5)
		for b in Crowd.out: if b.dist(p.tile) < 12 and not b in had and b.phase == "work" and b.tile.distance_to(p.tile) < 6.0: seen_near = true
	check(Crowd.around(p.tile, 36) >= 4 and not seen_near, "a deserted corner fills up out of sight (%d people)" % Crowd.around(p.tile, 36))
	# A small island: they come by ship
	crowd()
	for b in Crowd.out: b.me.xp["sailing"] = float(DB.xp_for(60))
	p.teleport(Vector2i(148, 107))
	var came := 0
	for i in 12: if came < 2: ticks(100); came = maxi(came, Crowd.around(p.tile, 26))
	check(came >= 2, "people turn up on Gull Rock while the player is there (%d)" % came)
	p.teleport(Vector2i(63, 65))
	ticks(2)
	var faces: Dictionary = {}
	for n in w.npcs: if n.id == "villager" and n.model != null: faces[str(n.model.colors)] = true
	check(faces.size() >= 4, "no two villagers look the same")
	# Ships and stairs
	for id: String in ["smugglers", "gull_nets", "cinder_ore", "shades"]:
		crowd("Few")
		var v: Adventurer = Crowd.out[1]
		v.job = id; v.trips = 0; v.stay = 9
		v.appear(Vector2i(63, 66)); v.phase = "rest"
		Crowd.send(v, id, "work")
		check(until(func() -> bool: return v.phase == "work" and v.site == id, 900) and Crowd.region(v.tile) == Crowd.region(Crowd.at(id)), "somebody can travel to %s" % id)
		v.bag = 28
		Crowd.leave(v)
		check(until(func() -> bool: return v.phase == "bank", 900), "and on to a bank with the takings")
	# Rankings
	var l := Crowd.rankings("")
	check(l.size() == Crowd.ROSTER + 1 and l.filter(func(q: Array) -> bool: return q[4]).size() == 1, "the player is in the rankings once")
	for i in range(1, l.size()): check(l[i][2] <= l[i - 1][2], "rankings are in order")
	# Saving
	var txt := JSON.stringify(Game.to_dict())
	var names: Array = Game.folk.map(func(m: Dictionary) -> String: return m.name)
	var xp0 := int(Game.folk[3].xp.mining)
	Game.from_dict(JSON.parse_string(txt))
	Crowd.start()
	check(Game.folk.map(func(m: Dictionary) -> String: return m.name) == names and int(Game.folk[3].xp.mining) == xp0, "the same people come back after loading")
	var was: float = 0.0
	for m: Dictionary in Game.folk: was += Crowd._xp_of(m.xp, "")
	Crowd.catch_up(6.0 * 3600.0)
	var then_xp: float = 0.0
	for m: Dictionary in Game.folk: then_xp += Crowd._xp_of(m.xp, "")
	check(then_xp > was + 10000.0 and Game.folk.all(func(m: Dictionary) -> bool: return m.gear.values().all(func(g: String) -> bool: return Crowd._can_wear(m, g))), "people get on with things while the game is closed")
	check(JSON.stringify(Crowd.pack()).length() < 26000, "saving them stays small: %d bytes" % JSON.stringify(Crowd.pack()).length())
	Game.hud.auto_talk = Callable()

## Somebody who clicks on anything. FUZZ="seed,lives" changes who, and for how long.
func test_fuzz() -> void:
	var env := OS.get_environment("FUZZ").split(",") if OS.has_environment("FUZZ") else PackedStringArray(["1", "2"])
	seed(int(env[0]))
	Game.hud.auto_talk = func(opts: Array) -> int: return randi() % opts.size()
	var ids: Array = DB.items.keys().filter(func(i: String) -> bool: return i != LongCape.ID)  # which nobody has without its bands
	var clicks := 0
	for life in int(env[1]):
		fresh([1, 15, 40, 70, 99].pick_random())
		for q: String in DB.QUESTS: if randf() < 0.3: Game.quests[q] = 100
		elif randf() < 0.2: Game.quests[q] = DB.QUESTS[q].stages.keys().pick_random()
		Game.give("coins", [10, 5000, 5000000].pick_random())
		w.refresh_conditions()
		var all: Array = w.objects.duplicate() + w.npcs.duplicate()
		var did := ""
		for step in 260:
			clicks += 1
			Game.hud.auto_choose = 100
			if Game.hp < Game.max_hp() / 2: Game.hp = Game.max_hp()
			if step % 12 == 0:
				var i: String = ids.pick_random()
				if Game.free_slots() < 4: Game.inv[randi() % Game.INV_SIZE] = null
				Game.add_item(i, 1 if not DB.stackable(i) else randi_range(1, 60))
			var roll := randf()
			if roll < 0.7:
				var e = all.pick_random()
				if not is_instance_valid(e) or e.is_queued_for_deletion() or (e is Npc and (e.dead or not e.present())): continue
				var o: Array = e.options()
				if o.is_empty(): continue
				var opt: String = o.pick_random()
				did = "%s %s at %s" % [opt, e.id, e.tile]
				near(e)
				if randf() < 0.3:
					var full: Array = range(Game.INV_SIZE).filter(func(i: int) -> bool: return Game.inv[i] != null)
					if not full.is_empty(): var s: int = full.pick_random(); did = "use %s on %s at %s" % [Game.inv[s].id, e.id, e.tile]; Actions.use_on(e, s)
				else: p.interact(e, opt)
			elif roll < 0.9:
				var full: Array = range(Game.INV_SIZE).filter(func(i: int) -> bool: return Game.inv[i] != null)
				if full.is_empty(): continue
				var s: int = full.pick_random()
				var o: Array = Actions.item_options(Game.inv[s].id)
				var opt: String = o.pick_random()
				did = "%s %s" % [opt, Game.inv[s].id]
				if opt == "Use" and full.size() > 1: var z: int = full.pick_random(); did += " with " + String(Game.inv[z].id); Actions.use_items(s, z)
				else: Actions.item_action(s, opt)
			else:
				var sp: Dictionary = DB.SPELLS.pick_random()
				did = "wait"
				if sp.type == "teleport": did = "cast " + String(sp.id); Actions.cast_self(sp.id)
			if OS.has_environment("LOUD"): print("DID ", did)
			ticks(randi_range(1, 7))
			for i in 3: await get_tree().process_frame
			# Press a button in whatever window that opened.
			for k in 2:
				var bs: Array = Game.hud.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.is_visible_in_tree() and not b.disabled and not b.text in ["Quit", "New game", "Save and quit to title"])
				if not bs.is_empty() and randf() < 0.5: var b: Button = bs.pick_random(); did += ", press \"%s\"" % b.text; b.pressed.emit()
				ticks(1)
			if randf() < 0.5: Game.hud.close_windows()
			for i in Game.INV_SIZE: if Game.inv[i] != null and (int(Game.inv[i].qty) <= 0 or not DB.items.has(Game.inv[i].id)): check(false, "seed %s: a bad stack in the bag after %s: %s" % [env[0], did, Game.inv[i]]); Game.inv[i] = null
			if Game.hp > Game.max_hp() + 40 or Game.count("coins") < 0: check(false, "seed %s: hp %d of %d, coins %d after %s" % [env[0], Game.hp, Game.max_hp(), Game.count("coins"), did]); Game.hp = Game.max_hp()
			if not Game.aboard and not p.dying and w.is_blocked(p.tile):
				ticks(12)
				if not Game.aboard and not p.dying and w.is_blocked(p.tile): check(false, "seed %s: inside something at %s after %s" % [env[0], p.tile, did]); p.teleport(Vector2i(63, 65))
			for i in range(w.npcs.size() - 1, -1, -1): if not is_instance_valid(w.npcs[i]) or w.npcs[i].is_queued_for_deletion(): check(false, "seed %s: somebody is gone but still on the list after %s" % [env[0], did]); w.npcs.remove_at(i)
			if p.busy > 100: check(false, "seed %s: busy for %d after %s" % [env[0], p.busy, did]); p.busy = 0
			if Game.aboard and randf() < 0.3: w.boat.moor()
		ticks(20)
		# What is saved comes back the same.
		var one: Dictionary = JSON.parse_string(JSON.stringify(Game.to_dict()))
		Game.from_dict(one.duplicate(true))
		var two: Dictionary = JSON.parse_string(JSON.stringify(Game.to_dict()))
		if OS.get_environment("LOUD") != "": for q: String in ["flags", "inv", "look"]: if JSON.stringify(one[q]) != JSON.stringify(two[q]): print("DIFF %s\nDIFF one %s\nDIFF two %s" % [q, JSON.stringify(one[q]), JSON.stringify(two[q])])
		for q: String in one: if not (q == "hp" and int(one.hp) < 1) and not q in ["time", "clock", "folk", "tile", "remains", "offers", "house", "found"]: check(JSON.stringify(one[q]) == JSON.stringify(two.get(q)), "seed %s: %s comes back from a save the same" % [env[0], q])
	Game.hud.auto_talk = Callable()
	Game.hud.auto_choose = -1
	fresh()
	check(clicks > 100, "%d clicks" % clicks)

## Text that does not fit: too wide for its window, lying on other text, or more lines of speech than the box holds.
## Playing with friends, without a service: what is made of the messages, and what is said about the player. service/test.js tests the rooms themselves.
func test_together() -> void:
	var t := Together.one
	var tell := func(m: Dictionary) -> void: t.hear(JSON.parse_string(JSON.stringify(m)))
	fresh(40)
	p.teleport(Vector2i(60, 67)); ticks(2)
	check(t.state == "off" and w.friends.is_empty() and Together.where() == Together.WHERE, "nobody is anywhere to begin with")
	check(Together.tidy(" mvr-2 34\n") == "MVR234" and Together.tidy("O0I1!") == "" and Together.tidy("ABCDEFGHJ").length() == 6, "a code can be written in any way")
	t.code = "MVR234"
	var stood := w.map.blocked.duplicate()
	var money: int = Game.count("coins"); var bag := JSON.stringify(Game.inv); var xp := JSON.stringify(Game.xp)
	tell.call({"t": "you", "id": 1, "who": [{"id": 2, "name": "Tamsin", "rank": 12, "at": [55, 66], "look": {"skin": "#8a5a3a", "style": "hair_curly", "carry": "scarf pack"}, "gear": {"head": "steel_helm", "weapon": "steel_sword"}, "l": "chop", "w": ["bronze_axe", ""]}]})
	check(t.here() and w.friends.size() == 1, "a room with somebody in it")
	var f: Friend = w.friends[0]; ticks(1)
	check(f.called == "Tamsin" and f.tile == Vector2i(55, 66) and f.visible and f.model != null and f.doing == "chop" and f.model.held[0] == "bronze_axe" and f.gear.head.id == "steel_helm", "they're where they are, wearing what they wear, doing what they do")
	tell.call({"t": "s", "id": 2, "m": [[56, 66], [57, 66]], "l": ""}); tell.call({"t": "s", "id": 2, "m": [[58, 66]]}); ticks(1)
	check(f.tile == Vector2i(57, 66), "one walk at a time: %s" % f.tile); ticks(1)
	check(f.tile == Vector2i(58, 66) and f.doing == "", "and then the next")
	check(w.map.blocked == stood, "a friend isn't in anybody's way")
	tell.call({"t": "say", "id": 2, "s": "Hello  there\nyou"}); check(f.overhead == "Hello there you", "what they say is over their head: " + f.overhead)
	t.do(f, "Hush"); f.overhead = ""; tell.call({"t": "say", "id": 2, "s": "Again"}); check(f.overhead == "" and "Listen to" in f.options(), "unless you'd rather not hear it")
	t.do(f, "Listen to"); t.do(f, "Follow"); tell.call({"t": "s", "id": 2, "at": [50, 66]}); ticks(12)
	check(p.tile.distance_to(Vector2i(50, 66)) < 3.0, "a friend can be followed, to %s" % p.tile); p.stop()
	tell.call({"t": "emote", "id": 2, "a": "dance"}); check(f.model.played == "dance", "and seen dancing")
	tell.call({"t": "s", "id": 2, "b": [2, 1, 800, 1240, 90]}); ticks(1); check(f.aboard() and f.tile == Vector2i(80, 124) and f.hull != null, "they can sail")
	tell.call({"t": "s", "id": 2, "b": [], "at": [58, 66]}); ticks(1); check(not f.aboard() and f.tile == Vector2i(58, 66), "and come ashore")
	tell.call({"t": "s", "id": 2, "at": [300, 200]}); ticks(1); check(not f.visible and f.model == null, "far away they cost nothing"); check(FriendsView.place_of(f) != "", "but it's still known where they are: " + FriendsView.place_of(f))
	tell.call({"t": "s", "id": 2, "at": [58, 66]}); ticks(1)
	# Somebody who means no good.
	for m: Dictionary in [{"t": "s", "id": 2, "m": [[-5, 9e9], ["a", {}], null]}, {"t": "s", "id": 2, "m": "x", "at": [1], "l": "res://x", "a": 5, "w": ["no_such_axe", 7], "f": "north", "b": [1, 2]}, {"t": "s", "id": 2, "b": [-4, 999, 1e30, -1e30, "x"]}, {"t": "gear", "id": 2, "gear": {"head": "steel_sword", "weapon": "../../etc", "body": ["x"], "cape": null}, "look": {"skin": "javascript", "style": "no", "carry": 9, "hair": "#zzzzzz", "beard": "yes"}},
		{"t": "say", "id": 2, "s": {"a": 1}}, {"t": "say", "id": "2", "s": "x"}, {"t": "emote", "id": 2, "a": "death"}, {"t": "in", "id": 3}, {"t": "in", "id": 3, "name": "\u200b", "at": [1, 1]}, {"t": "?"}, {"t": "out", "id": 99}, {}, {"t": ["s"]}]: tell.call(m)
	ticks(3)
	check(f.gear.is_empty() and f.look.skin == "#d9a679" and f.look.style == "hair" and w.friends.size() == 1, "nonsense isn't worn, and nobody without a name comes in")
	tell.call({"t": "s", "id": 2, "b": []}); tell.call({"t": "s", "id": 2, "at": [58, 66]}); ticks(2)
	for i in 30: tell.call({"t": "s", "id": 2, "m": [[58 + i % 2, 66]]})
	ticks(8); check(f.todo.is_empty(), "somebody who is behind catches up")
	for i in range(3, 20): tell.call({"t": "in", "id": i, "name": "Tamsin", "at": [62, 66]})
	check(w.friends.size() == 8 and t.names().size() == 8 and "Tamsin 2" in t.names(), "eight at most, and all told apart: %s" % [t.names()])
	check(Game.count("coins") == money and JSON.stringify(Game.inv) == bag and JSON.stringify(Game.xp) == xp and Game.hp == Game.max_hp(), "and none of it's touched anything of yours")
	tell.call({"t": "out", "id": 2}); check(w.friends.size() == 7 and p.trail == null, "people leave")
	# What is said about you.
	t._forget(); p.teleport(Vector2i(60, 67)); ticks(1); t._forget(); t.news(); check(t.news().size() == 1, "somebody who stands still says nothing")
	p.walk_to(Vector2i(56, 67)); var walked: Array = []
	for i in 6: p.tick(); var m := t.news(); if m.has("m"): walked.append_array(m.m)
	check(walked.size() == 4 and int(walked[-1][0]) == 56, "each step is told once: %s" % [walked])
	p.teleport(Vector2i(63, 66)); check(t.news().get("at") == [63, 66], "a jump is told as a jump")
	p.model.loop_anim = "mine"; p.model.hold("iron_pickaxe", ""); p.model.play("wave"); var n := t.news()
	check(n.l == "mine" and n.w == ["iron_pickaxe", ""] and n.a == "wave", "and what is being done: %s" % [n]); p.stop()
	t.emote("sit"); check(t.news().get("l") == "sit", "sitting down"); p.walk_to(Vector2i(60, 66)); check(t.news().get("l") == "", "and getting up")
	var h := t._hello(); check(JSON.stringify(h).length() < 1500 and h.name == Game.player_name and not "email" in JSON.stringify(h), "a hello is short")
	t.state = "again"; t._shut(4007); check(t.state == "off" and w.friends.is_empty() and t.trouble != "", "when it is over, everybody is gone"); t.trouble = ""
	t.state = "calling"; t._shut(1006); check(t.state == "off" and t.trouble != "", "rooms that can't be reached are said to be so"); t.trouble = ""
	# Talking works with nobody there, and says so.
	var told: Array = []; var ear := func(s: String, _c: Color) -> void: told.append(s)
	Game.message.connect(ear); t._said = []; t._alone = -100.0; p.overhead = ""
	t.speak("  Is anybody\nthere?  "); check(p.overhead == "Is anybody there?" and told.size() == 2 and told[0].ends_with(": Is anybody there?") and "Nobody is with you" in told[1], "talking alone is said out loud: %s" % [told])
	t.speak("Hello?"); check(told.size() == 3, "and it isn't explained every time")
	t.speak("   "); check(told.size() == 3, "nothing at all isn't said")
	Game.message.disconnect(ear)
	var hud: Hud = main.hud; FriendsView.open(); check(hud.windows.any_open(), "there's a page for it"); hud.close_windows()

## One world for everybody in a room: what Marigold's game does with what Tamsin's game says, and what it says itself.
func test_company() -> void:
	var t := Together.one
	var tell := func(m: Dictionary) -> void: t.hear(JSON.parse_string(JSON.stringify(m)))
	var says := func(rows: Array, id := 2) -> void: tell.call({"t": "w", "id": id, "e": rows})
	var sent := func(kind: String) -> Array: return Company._out.filter(func(r: Array) -> bool: return r[0] == kind)
	var playing: bool = main.playing; main.playing = true
	fresh(40); Game.crowd_size = "Normal"; Crowd.start()
	check(w.marked.size() == w.map.objects.size() and w.npcs.filter(func(n: Npc) -> bool: return n.mark >= 0).size() == w.map.npcs.size() and Together.world_print().length() <= 16, "everything has its number")
	p.teleport(Vector2i(48, 97)); ticks(2)
	var cow := npc("cow"); p.teleport(cow.tile + Vector2i(1, 0)); ticks(1); check(Company.ours(cow) and Company.help() == 1.0, "alone, everything is yours to look after")
	# In a room that does not pass these things on, each keeps a world of their own.
	t.state = "in"; t.code = "MVR234"
	var pal := {"id": 2, "name": "Tamsin", "rank": 20, "at": [cow.tile.x - 1, cow.tile.y]}
	tell.call({"t": "you", "id": 1, "who": [pal]}); check(not Company.together() and Crowd.out.size() > 5, "an old room is only for looking"); tell.call({"t": "out", "id": 2})
	# Number 1 looks after what is near both.
	tell.call({"t": "you", "id": 1, "co": 1, "who": [pal]}); var f: Friend = w.friends[0]
	check(Company.together() and Company.me == 1 and Crowd.out.is_empty(), "a room with company, and the made-up people have gone home")
	check(Company.keeper(cow) == 1 and Company.ours(cow), "the lowest number looks after it"); cow.hp = cow.max_hp; Company._out.clear(); Company.tick()
	check(not sent.call("n").is_empty() and sent.call("v").size() == 1, "and says how it is"); Company._out.clear(); Company.tick(); check(sent.call("v").is_empty(), "but only what has changed")
	f.tick(); check(is_equal_approx(Company.help(), 1.1), "two learn more than one")
	# Somebody with another version of the game: their list of creatures is not the same as yours.
	f.told_hp = false; f.version = 0; says.call([["v", 40, 40]]); check("an older version" in log_lines[-1], "somebody with an older game is told of: %s" % log_lines[-1])
	f.told_hp = false; var before_it := log_lines.size(); says.call([["w", Company.version()], ["v", 40, 40]]); check(log_lines.size() == before_it and Company.version() >= 60200, "and somebody with the same one isn't")
	says.call([["v", 30, 40]]); check(f.hp == 30 and f.max_hp == 40 and ("Feed" in f.options()) == (Company.food() >= 0), "how a friend is")
	says.call([["h", cow.mark, 3, 0]]); check(cow.hp == cow.max_hp - 3 and cow.target == f, "their blow lands, and it turns on them")
	cow.attack_cd = 0; cow.place(f.tile + Vector2i(1, 0)); Company._out.clear(); for i in 6: cow.tick()
	check(not (sent.call("a") + sent.call("b")).filter(func(r: Array) -> bool: return r[2] == 2).is_empty() and Game.hp == Game.max_hp(), "it hits them and not you: %s" % [Company._out])
	Game.kills.erase("cow"); says.call([["h", cow.mark, 500, 0]]); check(cow.dead and int(Game.kills.get("cow", 0)) == 0, "one they killed alone is theirs")
	cow._respawn(); cow.hp = 5; cow.mine = 2; var before: int = w.ground_items.size(); says.call([["h", cow.mark, 5, 0]]); check(cow.dead and int(Game.kills.get("cow", 0)) == 1 and w.ground_items.size() > before, "one you both hit is both of yours")
	cow._respawn(); ticks(1)
	# Things, and a little help.
	fresh(40); Game.give("coins", 100); Game.give("bread", 2); Company._out.clear(); f.place(p.tile + Vector2i(1, 0))
	Company.give(f, slot("coins"), 40); var g: Array = sent.call("g")[0]; check(Game.count("coins") == 60 and g[3] == "coins" and g[4] == 40, "forty coins are on their way")
	says.call([["y", 1, g[2]]]); check(Company._giving.is_empty() and Game.count("coins") == 60, "and have got there")
	Company._out.clear(); Company.give(f, slot("coins"), 10); says.call([["z", 1, sent.call("g")[0][2]]]); check(Game.count("coins") == 60, "what can't be taken comes back")
	Company.give(f, slot("coins"), 10); for i in 18: Game.ticks += 1; Company.tick()
	check(Game.count("coins") == 60, "and so does what never arrived")
	says.call([["g", 1, 9, "steel_axe", 1]]); check(Game.has("steel_axe") and sent.call("y").size() == 1, "a present")
	says.call([["g", 1, 9, "no_such_thing", 1], ["g", 1, 9, "coins", -50], ["g", 1, 9, "rhea_helm", 1]]); check(Game.count("coins") == 60 and not Game.has("rhea_helm") and not Game.has("no_such_thing"), "nonsense is no present")
	Company._out.clear(); Company.feed(f, slot("bread")); check(Game.count("bread") == 1 and sent.call("e").size() == 1, "something to eat"); Game.hp = 5; says.call([["e", 1, 9999]]); check(Game.hp > 5 and Game.hp <= Game.max_hp(), "and being fed")
	# A tree is everybody's, and so is a fire.
	var tree: WorldObject = w.marked.filter(func(o: WorldObject) -> bool: return o.id == "tree" and not o.depleted)[0]
	Company._out.clear(); says.call([["o", tree.mark, 20]]); check(tree.depleted and sent.call("o").is_empty(), "a tree they cut is down here too"); tree.respawn = 1; tree.tick()
	tree.deplete(10); check(sent.call("o") == [["o", tree.mark, 10]], "and yours is down there"); tree.respawn = 1; tree.tick()
	var chest: Array = w.marked.filter(func(o: WorldObject) -> bool: return not Company._common(o)); says.call([["o", chest[0].mark, 20]]); check(not chest[0].depleted, "but not everything is")
	# Number 2, whose creatures are looked after by number 1.
	t._forget(); tell.call({"t": "out", "id": 2}); tell.call({"t": "you", "id": 2, "co": 1, "who": [{"id": 1, "name": "Marigold", "at": [cow.spawn.x, cow.spawn.y]}]}); f = w.friends[0]; p.teleport(cow.spawn + Vector2i(1, 0)); ticks(1)
	check(Company.keeper(cow) == 1 and not Company.ours(cow), "it's looked after somewhere else")
	var at := cow.tile; for i in 30: cow.tick()
	check(cow.tile == at, "so it does nothing by itself"); says.call([["n", cow.mark, at.x + 1, at.y, 6, 1]], 1); check(cow.tile == at + Vector2i(1, 0) and cow.hp == 6 and cow.target == f, "until it's said to")
	Company._out.clear(); Combat.land(p, cow, 100, "melee", true); check(not cow.dead and sent.call("h").size() == 1, "your blow is sent off, and doesn't decide it")
	Game.kills.erase("cow"); says.call([["n", cow.mark, at.x, at.y, 0, -1]], 1); check(cow.dead and int(Game.kills.get("cow", 0)) == 1, "and then you hear it's down")
	says.call([["n", cow.mark, at.x, at.y, 8, 0]], 1); check(not cow.dead and cow.hp == 8 and cow.mine == 0, "and up again")
	var wolf := npc("wolf"); fresh(10); p.teleport(wolf.tile + Vector2i(1, 0)); f.place(wolf.tile); wolf.attack_cd = 0; Game.hp = Game.max_hp(); var most := Game.hp
	for i in 80:
		Game.ticks += 2; Game.hp = most; says.call([["a", wolf.mark, 2, 0, 100]], 1)
		if Game.hp < most: break
	check(Game.hp < most, "what somebody else looks after can hurt you"); Game.hp = Game.max_hp()
	var rat := npc("rat"); says.call([["a", rat.mark, 2, 0, 100], ["a", -5, 2, 0, 100], ["a", 99999, 2, 9, 1]], 1); check(Game.hp == Game.max_hp(), "but not from the other side of the world")
	# Something that somebody's game has made.
	var many: int = w.npcs.size(); says.call([["+", 100001, "goblin", p.tile.x + 2, p.tile.y, 9], ["+", 100001, "goblin", 60, 60, 9], ["+", 200001, "goblin", 60, 60, 9], ["+", 100002, "no_such", 60, 60, 9]], 1)
	check(w.npcs.size() == many + 1 and w.npcs[-1].borrowed and w.npcs[-1].hp == 9, "a visitor from another game"); var guest: Npc = w.npcs[-1]
	says.call([["-", 100001]], 1); check(w.npcs.size() == many and not guest in w.npcs, "and it goes again")
	for r: Array in [["n"], ["n", "x"], ["n", cow.mark, 1e30, -5, {}, []], ["zz", 1], [], ["h", cow.mark], ["k", cow.mark, 77], ["s", cow.mark, 9e9], ["c"], ["f", -1, -1, -1], ["g"], ["e"], ["v"], ["y", 2, 55], ["+", 1, 2, 3]]: says.call([r], 1)
	ticks(3); check(Game.world.map.inside(cow.tile.x, cow.tile.y), "nonsense does no harm")
	says.call([["c", 5000, 25000]], 1); check(absf(Hours.real() - 0.25) < 0.02 or Hours.held >= 0.0, "it's the same time of day: %.2f" % Hours.real())
	_company_more(f, says, sent, tell)
	# When they go, everything is yours again.
	cow.target = f; tell.call({"t": "out", "id": 1}); check(cow.target == null and Company.ours(cow) and not Company.together() and Crowd.out.size() > 5, "on your own again")
	t.state = "off"; t._drop(); Game.crowd_size = "Off"; Crowd.start(); main.playing = playing; check(not Company.on and Company.hour_off == 0.0, "and out")

## Sparring, pointing, catching up, bad ground, and what the packs tell each other. f is number 1, and you are number 2.
func _company_more(f: Friend, says: Callable, sent: Callable, _tell: Callable) -> void:
	fresh(50); Hazard.clear(); w.boat.visible = false; p.teleport(Vector2i(50, 97)); f.place(Vector2i(51, 97)); Company._out.clear()
	Game.hp = 20; Spar.ask(f); check(sent.call("d") == [["d", 1, 1]] and not Spar.busy(), "asking for a duel"); says.call([["d", 2, 3]], 1); check(Spar.asked == 0, "no is no")
	says.call([["i", 2, 0, 99999, 50]], 1); check(Game.hp == 20, "nobody can hit somebody who hasn't said yes")
	Spar.ask(f); says.call([["d", 2, 2]], 1); check(Spar.busy() and Game.hp == Game.max_hp() and "Attack" in f.options(), "and yes is yes, with full health")
	Company._out.clear(); p.interact(f, "Attack"); for i in 8: Game.ticks += 1; p.tick()
	check(not sent.call("i").is_empty() and sent.call("i")[0][1] == 1, "a blow goes to them")
	for i in 200:
		if not Spar.busy(): break
		Game.ticks += 3; says.call([["i", 2, 0, 150000, 60]], 1)
	check(not Spar.busy() and not p.dying and Game.hp == 20 and Game.flags.spars == [0, 1], "losing costs nothing"); check(sent.call("d").any(func(r: Array) -> bool: return r[2] == 4), "and they're told")
	says.call([["d", 2, 1]], 1); check(Spar.asked == 1 and not Spar.busy(), "being asked"); Spar.asked = 1; Spar._when = Game.ticks; says.call([["d", 2, 2]], 1); says.call([["d", 2, 4]], 1); check(Game.flags.spars == [1, 1], "and winning")
	Game.hud.close() if Game.hud.has_method("close") else null; p.stop(); Game.hp = Game.max_hp()
	# Pointing.
	Company._out.clear(); Company.point(w.map.world_pos(50.0, 90.0)); check(sent.call("p") == [["p", 500, 900]] and Game.hud.overlay.pings.size() == 1, "you point"); says.call([["p", 520, 950]], 1)
	check(Game.hud.overlay.pings.size() == 2 and Game.hud.overlay.pings[1][0] == f.called and absf(Game.hud.overlay.pings[1][1].x - 52.0) < 0.1, "and they do"); Game.hud.overlay.pings = []
	# A cart, to somewhere you have been.
	f.place(Vector2i(24, 115)); check(Company.far(f) and "Catch-up" in f.options(), "a friend a long way off"); Game.record["visit"] = {}; Company._carted = -999; Company.join(f); check(p.tile == Vector2i(50, 97), "not to a place you've never found")
	Game.record["visit"] = {"Pincer Beach": 1}; Company.join(f); for i in 6: w.tick()
	check(p.tile.distance_to(f.tile) < 9.0, "a cart to them, at %s" % p.tile)
	# Bad ground.
	Company._out.clear(); Hazard.clear(); f.place(p.tile + Vector2i(2, 0)); Hazard.strike(Hazard.around(p.tile, 1), 4, 3, 3); check(sent.call("m").size() == 1 and not sent.call("t").is_empty(), "what is coming at you is coming at them")
	var rows: Array = sent.call("m") + sent.call("t"); Hazard.clear(); check(sent.call("u").size() == 1, "and when it is called off"); Company._out.clear(); says.call(rows, 1)
	check(Hazard.live.size() == 1 and sent.call("m").is_empty(), "theirs is here too, and isn't sent back"); says.call([["u"]], 1); check(Hazard.live.is_empty(), "until they say so")
	# Dungeon doors, giants, and Dolly.
	var D: Pack = Packs.named("delves"); var G: Pack = Packs.named("giants"); var K: Pack = Packs.named("runaway")
	D.enter(15); ticks(3); f.place(p.tile + Vector2i(1, 0)); check(D._here == 15 and not D.Tricks.done(), "a door that's shut"); says.call([["x", "delves", "solved", 20, 0, 0, 0]], 1); check(not D.Tricks.done(), "somebody else's door isn't yours")
	Company._out.clear(); says.call([["x", "delves", "solved", 15, 0, 0, 0]], 1); check(D.Tricks.done(), "one opens it for everybody"); Company._out.clear(); says.call([["x", "delves", "in", 15, 0, 0, 0]], 1); check(sent.call("x").size() == 1, "and it's open for whoever comes later"); D.leave()
	G._end(); says.call([["x", "giants", "call", 1, 0, 0, 0]], 1); check(G._now == G.BIG.keys()[1] and G._host == 0, "one Big One for everybody"); says.call([["x", "giants", "here", 1, 0, 0, 0]], 1); check(G._host == 1, "in their game")
	G._hurt = 60.0; var sacks := Game.count("gi_sack"); says.call([["x", "giants", "down", 1, 300, 0, 0]], 1); sacks = Game.count("gi_sack") - sacks; says.call([["x", "giants", "down", 1, 300, 0, 0]], 1); check(sacks > 0 and Game.count("gi_sack") == sacks, "and a share of it, once"); G._end()
	says.call([["x", "runaway", "go", 2, 90, 0, 0]], 1); check(K.on() and int(K.r.host) == 1 and not K.ours(), "Dolly is in their game"); says.call([["x", "runaway", "at", 7, 555, 0, 100]], 1); check(K.r.i == 7 and absf(K.r.steam - 55.5) < 0.1, "and she's where they say")
	K.r.points = 30.0; var chests := Game.count("ra_chest"); says.call([["x", "runaway", "over", 1, 90, 0, 0]], 1); check(Game.count("ra_chest") == chests + 2, "chests for what you did"); K._clear()
	for r: Array in [["x"], ["x", "no_such", "go", 1], ["x", "giants", "here", 99], ["x", "giants", "down", -4, 1], ["x", "delves", "solved"], ["m", 1], ["t", 5, 1, 2], ["p"], ["d", 2, 77], ["d"], ["i"], ["i", 2, 9, -5, -5], ["u"]]: says.call([r], 1)
	ticks(2); check(not Spar.busy() and G._now == "" and not K.on(), "nonsense changes nothing here either"); fresh(40)

## What keeps the game quick, in ways that nobody would see go wrong.
func test_quick() -> void:
	# An animal is one mesh. A new one that is not would be drawn in as many goes as it has parts.
	for f in DirAccess.get_files_at("res://assets/models"):
		if not f.begins_with("char_") or not f.ends_with(".glb") or "person" in f: continue
		var c := CharModel.new(); main.add_child(c); c.setup(f.trim_prefix("char_").trim_suffix(".glb"))
		var n := 0; for m: MeshInstance3D in c.find_children("*", "MeshInstance3D", true, false): n += m.mesh.get_surface_count()
		check(n >= 1 and n <= 4 and c.body.mesh.get_aabb().size.length() > 0.2 and c.part_bone.size() == c.frame.get_bone_count(), "%s is drawn in %d" % [f, n])
		if c.part_bone.has("head"):
			var was := c.frame.get_bone_pose_rotation(c.part_bone.head)
			c.t = 1.0; c.moving = true; c._pose_person(0.5) if c.humanoid else c._pose_animal(0.5)
			check(not c.frame.get_bone_pose_rotation(c.part_bone.head).is_equal_approx(was), "and it moves its head: " + f)
		c.free()
	check(ProjectSettings.get_setting("rendering/driver/depth_prepass/enable") == false, "nothing is drawn twice")
	# Everybody close by is posed in every picture, and so are you.
	var hen: Npc = w.npcs.filter(func(n: Npc) -> bool: return n.model != null and n.model.frame != null)[0]
	check(p.model._step() == 0.0 and hen.model._step() <= 0.2, "nobody stands still for long")

func test_text() -> void:
	# Every script is a resource, and has a signal called "changed", a property called "resource_path" and so on. A static thing of the same name is
	# not what comes back when another script asks for it, and Godot 4.8 can go down over it.
	var clash: Array = []
	var taken := {}
	for q: Dictionary in ClassDB.class_get_signal_list("GDScript") + ClassDB.class_get_property_list("GDScript") + ClassDB.class_get_method_list("GDScript"): taken[String(q.name)] = true
	for c: Dictionary in ProjectSettings.get_global_class_list():
		var scr: GDScript = load(c.path)
		for q: Dictionary in scr.get_script_method_list(): if int(q.flags) & METHOD_FLAG_STATIC and taken.has(String(q.name)): clash.append("%s.%s" % [c.class, q.name])
		var src := FileAccess.get_file_as_string(c.path)
		for m in RegEx.create_from_string("(?m)^(?:static var|const) (\\w+)").search_all(src): if taken.has(m.get_string(1)): clash.append("%s.%s" % [c.class, m.get_string(1)])
	check(clash.is_empty(), "no script has a name that belongs to every script %s" % [clash])
	# What a click will do is said in one sentence, with the name in it once.
	var odd: Array = []
	for e: Variant in w.objects + w.npcs: for o: String in e.options():
		if o == "Attack": continue
		var a := {"verb": o, "target": e.display_name(), "who": "person" if e is Npc else "thing"}
		if e is Npc: a["plain"] = e.plain_name()
		var parts := Phrases.of(a).split("%s")
		var said := parts[0].to_lower()
		if parts.size() != 2 or "rune" in said or "-" in said or (said.get_slice(" ", 0) + " ") in Phrases.named(a).to_lower() + " " and said.count(" ") == 1 and not said.begins_with("pull"): odd.append("%s + %s" % [Phrases.of(a), Phrases.named(a)])
	check(odd.is_empty(), "every label beside the mouse reads as a sentence %s" % [odd.slice(0, 5)])
	# Nothing has quietly gone back to being called what it was called in version 2.
	var old := RegEx.create_from_string("(?i)\\b(kiteshield|tall shield|platebody|breastplate|platelegs|full helm|runes?|battleaxe|greatsword|shortbow|longbow|vambraces|chaps|coif|potion|arrowtips|cape of|goblins?|shrimps?|anchov(y|ies)|sardines?|salmon|tuna|lobsters?|swordfish|sharks?|harpoon|fishing (net|rod|bait)|bird snare|box trap|big bones|cowhide|pay dirt|seed dibber|headless|grimy|uncut|mystic|staff of (air|water|earth|fire)|holy symbol|robe (top|bottom))\\b|\\(\\d\\)|\\(u\\)")
	var back := DB.items.values().filter(func(d: Dictionary) -> bool: return old.search(d.name) != null).map(func(d: Dictionary) -> String: return d.name)
	check(back.is_empty(), "everything goes by its own name: %s" % [back.slice(0, 8)])
	var usual := RegEx.create_from_string("(?i)\\b(goblins?|giant (rat|spider)|cave crawler|teleport|alchemy|superheat|(air|water|earth|fire) (strike|bolt|blast|wave|surge))\\b")
	back = DB.NPCS.values().map(func(d: Dictionary) -> String: return str(d.name)) + (DB.SPELLS + DB.PRAYERS).map(func(d: Dictionary) -> String: return str(d.name))
	back = back.filter(func(n: String) -> bool: return usual.search(n) != null or old.search(n) != null)
	check(back.is_empty(), "so does everybody, and every spell: %s" % [back.slice(0, 8)])
	back = DB.SPELLS.map(func(d: Dictionary) -> String: return "charm_" + d.id) + DB.PRAYERS.map(func(d: Dictionary) -> String: return d.icon)
	back = back.filter(func(n: String) -> bool: return not ResourceLoader.exists("res://assets/icons/%s.png" % n))
	check(back.is_empty(), "every spell has a charm and every vow a seal: %s" % [back.slice(0, 8)])
	var stuck := w.map.npcs.filter(func(n: Dictionary) -> bool: return w.map.blocked[w.map.idx(n.x, n.z)] and not String(n.id).begins_with("ha_")).map(func(n: Dictionary) -> String: return n.id)
	check(stuck.is_empty(), "nobody is standing inside anything: %s" % [stuck.slice(0, 8)])
	check(DB.clashes.is_empty(), "no two things go by one name inside the game: %s" % [DB.clashes.slice(0, 8)])
	# Two people can share a surname, but nobody should have to ask which Nettie. (Colm and the King are each one person twice.)
	var titles := ["Kettlebeck", "Eaveswick", "Somebody", "Colm", "Belshar", "Mr.", "Mrs.", "Dr.", "Sir", "Dame", "Captain", "Old", "Big", "The", "Mother", "Brother", "Sister", "Auntie", "Granny", "King", "Regent", "Warden", "Father", "Professor", "Sergeant", "Serjeant", "Baker", "Lamplighter", "Ratcatcher", "Bosun", "Skipper", "Sexton", "Steward", "Provost", "Reeve", "Prior", "Quiet", "Red", "Young", "Straw", "Miss", "Little", "Ma", "Madame", "Bathkeeper", "Matron", "Unlucky", "Nervous", "Gaffer", "Jarl", "Bridge", "Foundry", "Hollow", "Snib", "Kettle"]
	var whose := {}
	for id: String in DB.NPCS:
		var d: Dictionary = DB.NPCS[id]
		if d.get("model", "") != "human" or not "Talk-to" in d.get("options", []): continue
		for word: String in String(d.name).replace(",", "").split(" "):
			if word in titles or word.left(1) == word.left(1).to_lower(): continue
			if not whose.has(word): whose[word] = {}
			whose[word][d.name] = true
			break
	var shared := whose.keys().filter(func(k: String) -> bool: return whose[k].size() > 1).map(func(k: String) -> String: return ", ".join(whose[k].keys()))
	check(shared.is_empty(), "nobody shares a first name: %s" % [shared.slice(0, 8)])
	# Amounts are said the way that people say them.
	for a: Array in [[Count.beasts("wolf", 3), "3 wolves"], [Count.beasts("wolf", 1), "a wolf"], [Count.many(2, "potato"), "2 potatoes"], [Count.many(12, "oak logs"), "12 oak logs"], [Count.many(1, "elder log"), "an elder log"], [Count.many(5, "coal"), "5 coal"], [Count.many(3, "watchman"), "3 watchmen"], [Count.many(2, "loaf of bread"), "2 loaves of bread"], [Count.many(4, "\"Boxes and Their Lids\""), "4 copies of \"Boxes and Their Lids\""]]: check(a[0] == a[1], "%s, said properly: %s" % [a[1], a[0]])
	var stiff := RegEx.create_from_string("(?i)\\b(doses?|I need another ingredient|cut from a tree|useful herb|useful for|looks valuable|take this to the tannery|a bar of)\\b")
	back = DB.items.values().filter(func(d: Dictionary) -> bool: return stiff.search(d.examine) != null or d.examine == "").map(func(d: Dictionary) -> String: return "%s: %s" % [d.name, d.examine])
	check(back.is_empty(), "everything has something of its own to say: %s" % [back.slice(0, 8)])
	var hud: Hud = main.hud
	var win: Windows = hud.windows
	fresh(99)
	var bad := {}
	var look := func(name: String) -> void:
		var root: Control = win.win
		if root == null: return
		await get_tree().process_frame
		var all: Array = []
		for l: Label in root.find_children("*", "Label", true, false):
			if not l.is_visible_in_tree() or l.text.strip_edges() == "": continue
			var r := l.get_global_rect()
			if l.autowrap_mode == TextServer.AUTOWRAP_OFF: r.size.x = l.get_minimum_size().x
			else:
				r.size.y = l.get_line_count() * l.get_line_height()
				if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT and l.get_line_count() == 1: r.size.x = minf(r.size.x, l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x)
			all.append([l, r])
			var box := root.get_global_rect()
			var up := l.get_parent() as Control
			while up != root and up != null and not up is ScrollContainer: up = up.get_parent() as Control
			if up is ScrollContainer: box.position.y = -9999.0; box.size.y = 99999.0; box.size.x = up.get_global_rect().end.x - box.position.x - 6.0
			# In a list, words that wrap are given the whole width, whether they need it or not.
			if up is ScrollContainer and l.autowrap_mode != TextServer.AUTOWRAP_OFF and l.get_parent() is Container: continue
			if r.end.x > box.end.x + 1.0 or r.position.x < box.position.x - 1.0 or r.end.y > box.end.y + 1.0: bad["%s: out of the window: %s" % [name, l.text.left(70)]] = true
		for i in all.size(): for j in range(i + 1, all.size()):
			if all[i][0].get_parent() != all[j][0].get_parent() or all[i][0].get_parent() is Container: continue
			var o: Rect2 = (all[i][1] as Rect2).intersection(all[j][1])
			if o.size.x > 3.0 and o.size.y > 5.0: bad["%s: on top of each other: %s | %s" % [name, all[i][0].text.left(50), all[j][0].text.left(50)]] = true
		# Anything that can be clicked has to be inside the window, or in a list that scrolls to it.
		for c: Control in root.find_children("*", "Control", true, false):
			if not (c is Button or c is ItemSlot or c is LineEdit) or not c.is_visible_in_tree(): continue
			var up := c.get_parent()
			while up != root and not up is ScrollContainer: up = up.get_parent()
			var r := c.get_global_rect()
			var box: Rect2 = root.get_global_rect() if up == root else (up as Control).get_global_rect()
			if up is ScrollContainer: box.position.y = -99999.0; box.size.y = 999999.0
			if not box.grow(1.5).encloses(r): bad["%s: %s can't be reached at %s" % [name, c.text if c is Button else c.get_class(), r]] = true
		for b: Button in root.find_children("*", "Button", true, false):
			if b.is_visible_in_tree() and b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x > b.size.x - 2.0 and not "\n" in b.text: bad["%s: a button cuts off: %s" % [name, b.text]] = true
	for s: String in DB.SKILLS: win.open_guide(s); await look.call("guide " + s); win.open_guide(s, true); await look.call("ways " + s)
	for q: String in DB.QUESTS:
		Game.quests[q] = 0
		win.open_quest(q); await look.call("quest " + q)
		Game.quests[q] = 100
		win.open_quest(q); await look.call("quest done " + q)
	for d: String in DB.DIARIES: win.open_tasks(d); await look.call("tasks " + d)
	for s: String in DB.collection(): win.open_log(s); await look.call("log " + s)
	for g: Dictionary in Beasts.pages().values():
		for i: String in g.ids: Game.kills[i] = 160
	for g: Dictionary in Beasts.pages().values(): win.open_beasts(g.main); await look.call("book " + g.name)
	for s: String in DB.SHOPS: win.open_shop(s); await look.call("shop " + s)
	win.open_knacks(); await look.call("knacks")
	for lv: int in [1, 12, 30, 50, 75, 99]:
		fresh(lv)
		Packs.named("giants").call_out("gi_goose")
		Field.take("wolf"); Field.open(); await look.call("a page for Rhea"); hud.close_windows()
		win.open_next(); await look.call("what next, level %d" % lv)
		check(Advice.list().size() >= 5 and Advice.list().all(func(q: Array) -> bool: return q[1] != "" and q[2] != "" and DB.icon(q[0]) != null), "there's always something to do at level %d: %d things" % [lv, Advice.list().size()])
		Packs.named("giants")._end()
	fresh(99)
	for s: String in ["attack", "construction", "sailing"]: win.open_rankings(s); await look.call("rankings " + s)
	win.open_music(); await look.call("music")
	win.open_settings(); await look.call("settings")
	Fingers.used = true
	win.open_settings(); await look.call("settings, by touch")
	win.open_shop(DB.SHOPS.keys()[0]); await look.call("a shop, by touch")
	Fingers.used = false
	Game.offers[0] = {"buy": true, "id": "greater_ranging_potion_3", "qty": 12000, "price": 180, "done": 11999, "gold": 0, "items": 40}
	Game.offers[1] = {"buy": false, "id": "tamarisk_shortbow_u", "qty": 90000, "price": 180, "done": 90000, "gold": 90000, "items": 0}
	win.open_exchange(); await look.call("exchange")
	for q: String in ["shrak", "zzzz", "potion"]: win.market.query = q; win.market.fill(); await look.call("exchange, " + q)
	Game.bank_add("coins", 2000000000)
	for buy: bool in [true, false]:
		win.market.side(buy)
		win.market.query = ""
		win.market.fill()
		await look.call("exchange, %s" % buy)
		for q: String in ["greater_ranging_potion_3", "coal", "top_floor_key" if Exchange.tradeable("top_floor_key") else "la_toothpick"]: win.market.pick(q, 99999); await look.call("an offer of " + q)
		win.market.show_list()
	Game.offers.fill(null)
	Game.bank.clear()
	win.open_bank(); await look.call("bank")
	Sailing.give_raft(); win.open_shipyard(); await look.call("shipyard")
	for q: String in Sea.PORTS: win.open_port(q); await look.call("port " + q)
	var by := {}
	for r in DB.recipes: by[r.station] = by.get(r.station, []) + [r]
	for st: String in by:
		if st == "": continue
		var l: Array[Dictionary] = []
		l.assign(DB.recipes_for_station("range" if st == "cook" else st))
		if not l.is_empty(): win.open_make(l, null); await look.call("make " + st)
	hud.close_windows()
	# A long question comes in parts, and a menu in a crowd fits on the screen, with nothing lost.
	var many: Array = range(13).map(func(i: int) -> String: return "Answer %d" % i)
	for want: int in [0, 4, 7, 12]:
		var got := [-1]
		hud.choose("Which?", many, func(i: int) -> void: got[0] = i)
		for turn in 6:
			if hud.cur_talk == null: break
			var at := hud.talk_options.find("Answer %d" % want)
			hud.advance(at if at >= 0 else hud.talk_options.size() - 1)
			await get_tree().process_frame
		check(got[0] == want, "answer %d of 13 can be given, got %d" % [want, got[0]])
	var clicked := {}
	var rows: Array = range(90).map(func(i: int) -> Dictionary: return {"verb": "Do", "target": str(i), "col": "#ffffff", "ui": true, "fn": func() -> void: clicked[i] = true})
	hud.menu.open(Vector2(300, 300), rows)
	for turn in 9:
		check(hud.menu.size.y <= hud.menu.get_viewport_rect().size.y, "the menu fits: %d high" % hud.menu.size.y)
		var last: Dictionary = {}
		for e: Dictionary in hud.menu.list:
			if e.verb == "Do": e.fn.call()
			if e.has("more"): last = e
		if last.is_empty(): break
		last.fn.call()
		await get_tree().process_frame
		await get_tree().process_frame
	check(clicked.size() == 90, "all 90 things in a crowd can be clicked: %d" % clicked.size())
	hud.menu.visible = false
	# Nothing in a side tab hangs over the edge of it, where nobody could click it.
	hud.show_game_ui(true)
	var looked := 0
	for tab: String in hud.panels.tabs:
		hud.show_tab(tab)
		var pages := Panels.PAGES.size() if tab == "magic" else 1
		for k in pages:
			hud.panels.magic_page = k
			hud.panels.refresh_magic()
			await get_tree().process_frame
			for c: Control in hud.panels.tabs[tab].find_children("*", "Control", true, false):
				if not c.is_visible_in_tree() or c.get_parent() is ScrollContainer or c.get_parent() is Container: continue
				looked += 1
				var r := Rect2(c.global_position - hud.panels.tabs[tab].global_position, c.size)
				if r.end.y > Hud.SIDE_H + 6.0 or r.end.x > Hud.SIDE_W + 6.0: bad["the %s tab: %s hangs over the edge, at %s" % [tab, c.get_class(), r.end]] = true
	hud.panels.magic_page = 0
	hud.show_tab("inv")
	hud.show_game_ui(false)
	check(looked > 150, "%d things in the side tabs were measured" % looked)
	# What people say, straight from the scripts.
	var f: Font = Ui.font
	var lines := func(t: String, wide: float) -> int: return roundi(f.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, wide, 20).y / f.get_height(20))
	var say := RegEx.create_from_string("\\bt\\.(npc|me|note|other|item)\\((?:\"[a-z0-9_]+\", )?\"((?:[^\"\\\\]|\\\\.)*)\"")
	var ask := RegEx.create_from_string("\\.ask\\(\\[((?:\"(?:[^\"\\\\]|\\\\.)*\"(?:, )?)+)\\]")
	var one := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	var said := 0
	var todo: Array = ["res://scripts"]
	while not todo.is_empty():
		var dir: String = todo.pop_back()
		for d in DirAccess.get_directories_at(dir): todo.append(dir + "/" + d)
		for file in DirAccess.get_files_at(dir):
			if not file.ends_with(".gd"): continue
			var text := FileAccess.get_file_as_string(dir + "/" + file)
			for m in say.search_all(text):
				var t := m.get_string(2).c_unescape()
				said += 1
				var n: int = lines.call(t, {"note": 380.0, "item": 380.0}.get(m.get_string(1), 380.0))
				if n > 6: bad["%s: %d lines of speech: %s" % [file, n, t.left(80)]] = true
			for m in ask.search_all(text):
				for o in one.search_all(m.get_string(1)):
					said += 1
					if f.get_string_size(o.get_string(1).c_unescape(), HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x > 476.0: bad["%s: an answer is too wide: %s" % [file, o.get_string(1).left(90)]] = true
	print("    %d spoken lines and answers measured" % said)
	for b: String in bad: check(false, b)
	check(said > 2000, "%d lines were found" % said)

func _dps(kind: String, spell: String, def_roll: float) -> float:
	var top := Combat.max_hit(kind, spell)
	var speed: float = float(Combat.cast_speed(spell)) if kind == "magic" else float(Game.weapon().get("speed", 4)) 
	Game.combat_style = 0
	var more := {"burn": 1.4}.get(DB.spell(spell).get("hedge", ""), 1.16 if Combat.element(spell) == "fire" else 1.0) as float if spell != "" else 1.0
	return more * Combat.hit_chance(Combat.attack_roll(kind), def_roll) * (1.0 + top) / 2.0 / (speed * 0.6)
## A warrior, an archer and a mage of the same level, each in the best that they can wear, against something of their own size.
func test_styles() -> void:
	var by_slot := {}
	for id: String in DB.items:
		var it: Dictionary = DB.items[id]
		if it.has("equip"): by_slot[it.equip.slot] = by_slot.get(it.equip.slot, []) + [id]
	for lv: int in [10, 20, 30, 40, 50, 60, 70, 80, 90, 99]:
		fresh(lv)
		for q: String in DB.QUESTS: Game.quests[q] = 100
		var def_roll := (lv * 0.72 + 9.0) * 64.0
		var line := "    level %2d" % lv
		var got := {}
		for kind: String in ["melee", "ranged", "magic"]:
			var best := {}
			var top := 0.0
			var weapons: Array = by_slot.weapon.filter(func(i: String) -> bool:
				var e: Dictionary = DB.items[i].equip
				for r: String in e.req: if Game.lvl(r) < int(e.req[r]): return false
				return (kind == "ranged") == DB.items[i].has("range") if kind != "magic" else e.bonus.get("atk_magic", 0) > 0)
			var spells: Array = [""]
			if kind == "magic": spells = DB.SPELLS.filter(func(s: Dictionary) -> bool: return s.type == "combat" and int(s.level) <= lv).map(func(s: Dictionary) -> String: return s.id)
			# weapons first, with the rest of the gear chosen round each of the most promising
			weapons.sort_custom(func(a: String, b: String) -> bool: return _promise(a, kind) > _promise(b, kind))
			for wp: String in weapons.slice(0, 9):
				Game.equip = {"weapon": {"id": wp, "qty": 1}}
				for pass_i in 2:
					for sl: String in ["head", "body", "legs", "shield", "hands", "feet", "neck", "ring", "cape", "ammo"]:
						if not by_slot.has(sl) or sl == "shield" and DB.items[wp].get("two_handed", false) or sl == "ammo" and (kind != "ranged" or DB.items[wp].get("thrown", false)): continue
						var keep := ""
						var m := -1.0
						for i: String in by_slot[sl]:
							var e: Dictionary = DB.items[i].equip
							var ok := true
							for r: String in e.req: if Game.lvl(r) < int(e.req[r]): ok = false
							if not ok: continue
							Game.equip[sl] = {"id": i, "qty": 1}
							Game.equip_changed.emit()
							for sp: String in [spells[-1]]:
								var d := _dps(kind, sp, def_roll)
								if d > m: m = d; keep = i
						if keep != "": Game.equip[sl] = {"id": keep, "qty": 1}
				for sp: String in spells:
					var d := _dps(kind, sp, def_roll)
					if d > top: top = d; best = {"w": wp, "s": sp, "max": Combat.max_hit(kind, sp), "gear": Game.equip.values().map(func(x: Dictionary) -> String: return x.id)}
			got[kind] = top
			line += " | %s %.2f (%s%s, max %d)" % [kind, top, best.get("w", "-"), " " + best.get("s", "") if best.get("s", "") != "" else "", best.get("max", 0)]
		print(line)
		var most: float = got.values().max()
		for kind: String in got: check(got[kind] > most * 0.68, "%s keeps up at level %d: %.2f, and the best is %.2f" % [kind, lv, got[kind], most])
	Game.equip.clear()
	Game.equip_changed.emit()
	fresh()
func _promise(i: String, kind: String) -> float:
	var b: Dictionary = DB.items[i].equip.bonus
	var sp := float(DB.items[i].get("speed", 4))
	match kind:
		"melee": return (b.get("atk_melee", 0) + 40.0) * (b.get("str", 0) + 40.0) / sp
		"ranged": return (b.get("atk_ranged", 0) + 40.0) * (b.get("rstr", 0) + 60.0) / sp
	return b.get("atk_magic", 0) + b.get("mdmg", 0) * 4.0

## Everything in the world, looked at from beside it: can the mouse pick it out? Three of each kind are tried, from four sides.
func test_clicks() -> void:
	var tried := {}
	var lost: Array = []
	var n := 0
	fresh(99)
	for q: String in DB.QUESTS: Game.quests[q] = 100
	w.refresh_conditions()
	w._wake()
	for e: Entity in w.objects + w.npcs:
		if int(tried.get(e.id, 0)) >= 3 or not e.active() or e is Adventurer: continue
		if e is Npc and not (e as Npc).present(): continue
		if e.options().is_empty() or e.def.get("sea", false) or e.id.begins_with("house_"): continue
		near(e)
		if e.dist(p.tile) > maxi(1, int(e.def.get("far", 1))): continue
		tried[e.id] = int(tried.get(e.id, 0)) + 1
		n += 1
		p.stop()
		w._wake()
		main.focus = p.position
		var seen := false
		for turn in 4:
			main.yaw = turn * 90.0
			main.pitch = 45.0
			main.zoom = 13.0
			main._aim(p.position, main.yaw, main.pitch, main.zoom)
			var b: AABB = e.pick_box()
			for q: Vector3 in [Vector3(0.5, 0.5, 0.5), Vector3(0.5, 0.85, 0.5), Vector3(0.5, 0.2, 0.5), Vector3(0.2, 0.6, 0.5), Vector3(0.8, 0.6, 0.5), Vector3(0.5, 0.6, 0.2), Vector3(0.5, 0.6, 0.8)]:
				var at: Vector2 = main.cam.unproject_position(b.position + b.size * q)
				if not main.get_viewport().get_visible_rect().has_point(at): continue
				if e in main.pick(at).ents: seen = true; break
			if seen: break
		if not seen: lost.append("%s at %s, from %s" % [e.id, e.tile, p.tile])
	for l: String in lost: check(false, "the mouse finds " + l)
	check(n > 900, "%d things were looked at, %d kinds" % [n, tried.size()])
	fresh()

## The Exchange: everything can be found, whatever is typed, and coins and goods in the bank count.
func test_exchange() -> void:
	fresh()
	Game.offers.fill(null)
	var all: Array = DB.items.keys().filter(func(i: String) -> bool: return Exchange.tradeable(i))
	var got: Array = Exchange.search("").ids
	check(got.size() == all.size() and all.size() > 800, "all %d things are in the list: %d" % [all.size(), got.size()])
	var by_kind := 0
	for k: String in Exchange.KINDS.slice(1):
		var n: int = Exchange.search("", k).ids.size()
		check(n > 10, "%d things under %s" % [n, k])
		by_kind += n
	check(by_kind == all.size(), "each thing is under one heading: %d of %d" % [by_kind, all.size()])
	for id: String in all:
		var nm := DB.item_name(id)
		var r: Array = Exchange.search(nm).ids
		check(not r.is_empty() and DB.item_name(r[0]) == nm, "typing \"%s\" puts it first, not %s" % [nm, "nothing" if r.is_empty() else DB.item_name(r[0])])
		check(Ui.font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, ExchangeView.Cells.size_for(nm)).x <= ExchangeView.CELL.x - 48, "there's room for the name " + nm)
	for q: Array in [["logs yew", "yew_logs"], ["YEW LOGS ", "yew_logs"], ["shrak", "shark"], ["grinnr", "shark"], ["lobster", "lobster"], ["sunsteal sword", "sunsteel_sword"], ["laws", "law_rune"], ["pray pot", "prayer_potion_3"], ["cobolt bar", "cobalt_bar"], ["hush mo", "death_rune"], ["hush mote", "death_rune"], ["steel hearthplate", "steel_platebody"], ["steel_platebody", "steel_platebody"], ["steel hearthplate", "steel_platebody"], ["steel pot lid", "steel_shield"], ["death_rune", "death_rune"], ["steel helmet", "steel_helm"], ["mote ess", "rune_essence"], ["abbess beads", "abbess_bead"]]:
		var r: Array = Exchange.search(q[0]).ids
		check(q[1] in r.slice(0, 8), "\"%s\" finds %s: %s" % [q[0], q[1], r.slice(0, 5)])
	check(Exchange.search("armor").ids.size() > 100 and Exchange.search("helmet").ids.size() > 5, "other spellings work")
	check(Exchange.search("zzzz").ids.is_empty() and Exchange.search("()'%-").ids.size() == all.size(), "nonsense finds nothing, and does no harm")
	check(Exchange.search("greatsword", "Food").ids.is_empty(), "a heading keeps to its own")
	for q: Array in [["12", 12], ["1,250", 1250], ["2k", 2000], ["1.5m", 1500000], ["", 0], ["abc", 0], ["-5", 0]]: check(Exchange.number(q[0]) == q[1], "\"%s\" is read as %d" % [q[0], Exchange.number(q[0])])
	# The bank counts, and the bag goes first.
	Game.add_item("coins", 100)
	Game.bank_add("coins", 5000)
	Game.add_item("shark", 3)
	Game.bank_add("shark", 20)
	check(Exchange.search("", "All", false).ids.has("shark") and not Exchange.search("", "All", false).ids.has("coins"), "what is in the bank can be sold")
	check(not Exchange.place(0, true, "coal", 100, 52), "5,200 coins is more than there is")
	check(Game.owned("coins") == 5100, "and nothing was taken")
	check(Exchange.place(0, true, "coal", 100, 51), "5,100 isn't")
	check(Game.owned("coins") == 0 and Game.bank_index("coins") < 0, "and it all went")
	check(Exchange.place(1, false, "shark", 10, 900) and Game.count("shark") == 0 and Game.owned("shark") == 13, "ten grinners go, from the bag first")
	check(not Exchange.place(2, false, "shark", 14, 900) and Game.owned("shark") == 13, "more than there are can't")
	check(not Exchange.place(-1, false, "shark", 1, 900), "nor with no offer free")
	Exchange.cancel(0)
	check(Game.owned("coins") == 5100, "cancelling gives it all back")
	Exchange.cancel(1)
	check(Game.owned("shark") == 23, "and the grinners")
	var g := Exchange.guide_price("shark")
	check(Exchange.chance("shark", true, int(g * 0.9)) == 0.0 and Exchange.chance("shark", true, int(g * 1.2)) > 0.8, "a low price is refused, and a high one is quick")
	fresh()
	Game.offers.fill(null)

## The rhythm of a fight: heavy blows that can be answered, and no harder than before for somebody who does not.
func test_beat() -> void:
	fresh(70)
	Game.auto_retaliate = false
	p.teleport(Vector2i(63, 73))
	var n: Npc = w._add_npc("la_ogre", Vector2i(63, 72), 0)
	n.temp = true
	n.max_hp = 100000; n.hp = 100000; n.awake = true
	n.def = n.def.duplicate()
	n.def["atk"] = 200; n.def["max"] = 20
	check(Beat.fights(n), "an ogre is enough of a fighter")
	# Damage for the same number of blows, with nobody answering, against what it would be if every blow were an ordinary one.
	var took := 0.0
	var plain := 0.0
	for i in 900:
		Game.hp = 5000
		if Beat.due(n): n.tell = {"kind": "melee", "lands": Game.ticks, "of": 2, "answer": "", "good": 0.0}; Beat.lands(n, p)
		else: Combat.npc_attack(n, p, "melee", Beat.LIGHT)
		took += 5000 - Game.hp
		Game.hp = 5000
		Combat.npc_attack(n, p, "melee")
		plain += 5000 - Game.hp
	check(absf(took / plain - 1.0) < 0.12, "a fight is as hard as it was for somebody who answers nothing: %.2f" % (took / plain))
	# Each answer, by what is coming.
	var cost := func(kind: String, how: String, good: float) -> float:
		var sum := 0.0
		for i in 150:
			Game.hp = 5000; Game.energy = 100.0; p.stunned = 0; n.stun = 0
			n.tell = {"kind": kind, "lands": Game.ticks + 2, "of": 2, "answer": "", "good": 0.0}
			if how != "":
				Beat.answer(how)
				n.tell.good = good
			Beat.lands(n, p)
			for k in w.timers.duplicate(): if k is Array and k[-1] is Callable: k[-1].call()
			w.timers.clear()
			sum += 5000 - Game.hp
		return sum / 150.0
	var all: float = cost.call("melee", "", 0.0)
	check(cost.call("melee", "brace", 1.0) == 0.0 and cost.call("melee", "brace", 0.0) < all * 0.5, "bracing takes most of a blade, and all of it when it is just in time")
	check(cost.call("melee", "step", 1.0) == 0.0, "so does stepping aside, just in time")
	Game.energy = 3.0
	n.tell = {"kind": "melee", "lands": Game.ticks + 2, "of": 2, "answer": "", "good": 0.0}
	Beat.answer("step")
	check(n.tell.answer == "", "nobody steps aside without any breath")
	Beat.answer("brace")
	Beat.answer("strike")
	check(n.tell.answer == "brace", "there's one answer to each blow")
	n.tell = {}
	# The swing of it, and an opening.
	Beat.reset()
	for i in 3:
		n.tell = {"kind": "melee", "lands": Game.ticks, "of": 2, "answer": "brace", "good": 1.0}
		Beat.lands(n, p)
	check(Beat.swing == Beat.FULL and n.open > Game.ticks, "three good answers put you in the swing of it: %d" % Beat.swing)
	var r := Beat.reward(n)
	check(r[1] and r[0] > 2.0 and Beat.swing == 2 and Beat.reward(n)[0] < 1.2, "and that's worth one very good blow: %.2f" % r[0])
	for i in 60: Beat.tick(); Game.ticks += 1
	check(Beat.swing == 0, "it fades")
	n.tell = {"kind": "melee", "lands": Game.ticks, "of": 2, "answer": "", "good": 0.0}
	p.teleport(Vector2i(63, 80))
	Game.hp = 50
	Beat.lands(n, p)
	check(Game.hp == 50, "whoever has walked off isn't hit")
	# In a real fight, by the clock.
	p.teleport(Vector2i(63, 73))
	n.target = p
	n.attack_cd = 0
	var seen := 0
	for i in 60:
		Game.hp = 5000
		w.tick()
		if not n.tell.is_empty() and n.tell.answer == "": seen += 1; Beat.answer("brace")
	check(seen >= 2 and seen <= 5, "it draws back %d times in 60 ticks" % seen)
	check(not Beat.fights(npc("chicken")), "chickens don't go in for that")
	w.remove_npc(n)
	fresh()

## The weather: it changes by itself, belongs to the place, and is good for something.
func test_weather() -> void:
	fresh(50)
	p.teleport(Vector2i(63, 65)); w.region_check(true)
	# What people do about it.
	var out: Array = w.npcs.filter(func(n: Npc) -> bool: return n.awake and n.max_hp == 0 and n.model != null and n.model.sk != null and n.model.held[1] == "" and not n.model.stance in ["two", "staff", "bow"] and Life.outdoors(n.tile) and not n is Adventurer)
	check(out.size() > 6, "people in the square: %d" % out.size())
	Weather.held = "rain"; Weather.much = 1.0; Hours.held = 0.35; for n: Npc in out: n._mind_the_weather()
	var over := out.filter(func(n: Npc) -> bool: return n.model.carrying != "").size(); check(over >= out.size() / 2, "most of them put something over their heads (%d)" % over)
	check(Life.wants(Vector2i(63, 65), 0) != "" and Life.wants(Vector2i(63, MapData.SURFACE_H + 5), 0) == "", "but not under the ground")
	Weather.held = "fair"; for n: Npc in out: n._mind_the_weather()
	check(out.all(func(n: Npc) -> bool: return n.model.carrying == ""), "and put it away"); Hours.held = 0.75; for n: Npc in out: n._mind_the_weather()
	check(out.any(func(n: Npc) -> bool: return n.model.carrying == "life_lantern"), "after dark they have lanterns"); Hours.held = 0.35
	var bare: Array = out.filter(func(n: Npc) -> bool: return not n.model.outfit.has("scarf")); var size_: int = bare[0].model.outfit.size(); Weather.held = "snow"; for n: Npc in out: n._mind_the_weather()
	check(out.any(func(n: Npc) -> bool: return n.model.lent) and bare.all(func(n: Npc) -> bool: return n.model.wrapped), "and in the snow, scarves"); Weather.held = "fair"; for n: Npc in out: n._mind_the_weather()
	check(bare[0].model.outfit.size() == size_ and not bare[0].model.lent, "which they give back"); Hours.held = -1.0
	for k: String in Life.OVER + ["life_lantern"]: check(k == "" or Models.prop(k) != null, "there's a %s" % k); check(Life.says(k) != "", "and something to say about it")
	Weather.held = ""
	Game.clock = 100.0
	check(Weather.now() == "fair", "a new game begins fair")
	var seen := {}
	for i in 400: Game.clock = 900.0 + i * Weather.SPELL; var k := Weather.now(); seen[k] = int(seen.get(k, 0)) + 1
	check(seen.size() == 5 and not seen.has("snow") and int(seen.fair) > 120 and int(seen.storm) in range(15, 75), "every kind comes round on the moor: %s" % [seen])
	for l: Array in [["snow", ["fair", "snow"]], ["desert", ["fair", "haze", "dust"]], ["cave", [""]], ["attic", [""]]]:
		if not World.CLIMATES.has(l[0]): continue
		var was := w.climate
		w.climate = l[0]
		var odd := []
		for i in 120: Game.clock = 900.0 + i * Weather.SPELL; if not Weather.now() in l[1]: odd.append(Weather.now())
		check(odd.is_empty(), "%s has weather of its own: %s" % [l[0], odd])
		w.climate = was
	Settings.write("weather", false)
	check(Weather.now() == "" and Weather.help("fish") == 1.0, "it can be turned off")
	Settings.write("weather", true)
	for k: String in Weather.KINDS:
		Weather.held = k
		check(Weather.HELP.has(k) and Weather.title() != "", "%s does something" % k)
	Weather.held = "rain"
	Game.patches = {"x": {"weeds": 0, "rows": [{"s": "potato_seed", "at": 500.0, "by": 1.0}, {}, {}]}}
	for i in 10: Game.ticks += 1; Weather.tick()
	check(float(Game.patches.x.rows[0].at) == 497.0, "rain brings on the crops")
	Game.patches = {}
	Weather.held = "storm"
	Weather.shown = "storm"; Weather.much = 1.0
	check(Weather.sound("loop_rain") > 0.5 and Weather.sound("loop_wind") > 0.5, "a storm is loud")
	# However far the lens is drawn back, and whatever the weather, the player can be seen.
	var was: String = w.climate
	var thick: Array = []
	for c: String in w.CLIMATES:
		# Under the ground, and in a few places with a mood of their own, there is no weather.
		for k: String in ["fair", "mist", "haze", "storm", "dust", "snow"] if c in Weather.WET + Weather.COLD + Weather.DRY else ["fair"]:
			for far: float in [11.5, 24.0]:
				Weather.held = k; Weather.shown = k; Weather.much = 1.0
				main.focus = p.position
				main._aim(p.position, 0.0, 34.0, far)
				w.set_climate(c, true)
				var f := smoothstep(w.env.fog_depth_begin, w.env.fog_depth_end, far)
				if f > 0.15: thick.append("%s in %s at %d: %.2f" % [k, c, int(far), f])
	check(thick.is_empty(), "the mist never swallows the player: %s" % [thick.slice(0, 5)])
	w.set_climate(was, true)
	Weather.much = 0.0; Weather.shown = "fair"
	Weather.held = "fair"
	fresh()

## The rhythm of work: an extra go for whoever is paying attention, and nothing lost for whoever is not.
func test_stroke() -> void:
	fresh(60)
	Game.give("steel_axe")
	var tree := obj("tree")
	near(tree)
	check(not Stroke.strike() and not Stroke.working(), "nothing to do when nobody is working")
	p.interact(tree, "Chop down")
	until(func() -> bool: return p.activity.is_valid(), 20)
	check(p.model.loop_anim == "chop" and Stroke.working(), "somebody is chopping")
	for a: String in Stroke.WORK: check(Stroke.WORK[a][0] != "" and not (Stroke.WORK[a][1] as Array).is_empty(), "%s has its words" % a)
	var came := 0
	for i in 600:
		Stroke.frame(0.1)
		if Stroke.left == Stroke.OPEN: came += 1
	check(came >= 3 and came <= 8, "a ring every ten or fifteen seconds: %d in a minute" % came)
	check(Stroke.row == 0, "missing them costs nothing")
	# With a stand-in for the work, so that the goes can be counted.
	var goes := [0]
	p.start("chop", 4, func() -> bool: goes[0] += 1; return true)
	Stroke.left = 1.2
	check(not Stroke.strike() and goes[0] == 0, "too soon")
	Stroke.left = 0.2
	check(Stroke.strike() and goes[0] == 1, "just right is an extra go")
	for i in 4: Stroke.left = 0.2; Stroke.strike()
	check(goes[0] == 7 and Stroke.row == 0, "and three for the fifth in a row: %d" % goes[0])
	p.start("chop", 4, func() -> bool: return false)
	Stroke.left = 0.2
	Stroke.strike()
	check(not p.activity.is_valid(), "work that's finished stays finished")
	Settings.write("strokes", false)
	p.start("chop", 4, func() -> bool: return true)
	check(not Stroke.working(), "it can be turned off")
	Settings.write("strokes", true)
	p.stop_activity()
	Stroke.reset()
	fresh()

# ---------------------------------------------------------------- a controller
## Everything in there can be got to with the cross, starting from where the frame starts. Returns what can't.
func _out_of_reach(roots: Array, kind: String) -> Array:
	var l := Pad.spots(roots)
	if l.is_empty(): return []
	var got := {}
	var todo: Array = [Pad.one._first(l, kind)]
	got[[todo[0].c, todo[0].i]] = true
	while not todo.is_empty():
		var at: Dictionary = todo.pop_back()
		for d: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			var to := Pad.beyond(l, at, d)
			if to.is_empty() or got.has([to.c, to.i]): continue
			got[[to.c, to.i]] = true
			todo.append(to)
	return l.filter(func(s: Dictionary) -> bool: return not got.has([s.c, s.i])).map(func(s: Dictionary) -> String: return "%s '%s' at %s%s" % [s.c.get_class(), s.c.text if "text" in s.c else (s.c.item if s.c is ItemSlot else ""), s.r.position, "" if s.seen else " (further down)"])

func _shown(n: int) -> void: for i in n: await get_tree().process_frame

func test_pad() -> void:
	var hud: Hud = Game.hud
	var wn: Windows = hud.windows
	fresh(60)
	hud.show_game_ui(true)
	hud.root.size = Vector2(1024, 640)
	hud._layout()
	for id: String in DB.items:
		if Game.bank.size() < 90: Game.bank.append({"id": id, "qty": 7, "tab": Game.bank.size() % 4})
	for id: String in ["bread", "bones", "iron_sword", "oak_logs", "coins", "potato_seed", "hammer", "iron_bar", "tinderbox"]: Game.add_item(id, 1)
	for id: String in ["steel_helm", "steel_platebody", "steel_sword"]: Game.equip[DB.items[id].equip.slot] = {"id": id, "qty": 1}
	Game.inv_changed.emit(); Game.equip_changed.emit()
	# The pages.
	for t: Array in Hud.TABS:
		hud.show_tab(t[0])
		await _shown(3)
		var out := _out_of_reach([hud.side], "pages")
		check(out.is_empty(), "the cross gets to everything on the page %s, but not to %s" % [t[0], out])
		check(not Pad.spots([hud.side]).is_empty(), "there's something on the page %s for a controller" % t[0])
	# And the windows.
	var opens := {
		"bank": wn.open_bank, "day": wn.open_day, "shop": wn.open_shop.bind("general"), "exchange": wn.open_exchange, "guide": wn.open_guide.bind("smithing"), "ways": wn.open_guide.bind("smithing", true),
		"next": wn.open_next, "favours": wn.open_favours, "beasts": wn.open_beasts, "knacks": wn.open_knacks, "rankings": wn.open_rankings.bind("mining"), "quest": wn.open_quest.bind(DB.QUESTS.keys()[0]), "tasks": wn.open_tasks.bind(Goals.order()[0]),
		"log": wn.open_log.bind(DB.COLLECTION.keys()[0]), "music": wn.open_music, "records": wn.open_records, "settings": wn.open_settings, "map": wn.open_map.bind("land"), "sea": wn.open_map.bind("sea"), "plans": wn.open_plans,
		"wardrobe": wn.open_wardrobe, "shipyard": wn.open_shipyard, "port": wn.open_port.bind(Sea.PORTS.keys()[0]), "friends": FriendsView.open}
	opens["unders"] = Packs.named("delves").window
	for id: String in opens:
		hud.close_windows()
		await opens[id].call()
		await _shown(4)
		if wn.win == null: check(false, "the window %s opens" % id); continue
		var out := _out_of_reach([wn.win] + ([hud.side] if hud.side.visible else []), "window")
		check(out.is_empty(), "the cross gets to everything in the window %s, but not to %s" % [id, out.slice(0, 6)])
	hud.close_windows()
	# The letters.
	Pad.on = true
	hud.open_bank()
	Pad.one.keys.open(wn.win.find_children("*", "LineEdit", true, false)[0])
	await _shown(2)
	var left := _out_of_reach([Pad.one.keys], "keys")
	check(left.is_empty(), "the cross gets to every letter, but not to %s" % [left])
	Pad.one.keys.type("Q")
	Pad.one.keys.type("w")
	Pad.one.keys.rub()
	check(wn.bank_search == "q", "letters go into the box: %s" % wn.bank_search)
	Pad.one.keys.done()
	hud.close_windows()
	# Making somebody new.
	hud.show_title()
	await _shown(3)
	if hud.title != null:
		left = _out_of_reach([hud.title], "title")
		check(left.is_empty(), "the cross gets to everything on the title page, but not to %s" % [left])
		for b: Button in hud.title.find_children("*", "Button", true, false): if b.text.begins_with("New"): b.pressed.emit(); break
		await _shown(3)
		left = _out_of_reach([hud.title], "title")
		check(left.is_empty(), "and to everything while making somebody, but not to %s" % [left])
		hud.title.queue_free()
		hud.title = null
	# What's said.
	check(Fingers.words("Click the water, or right-click it.") == "Press A on the water, or press X on it.", "it's told in buttons: %s" % Fingers.words("Click the water, or right-click it."))
	check(Fingers.words("Click again to stop.") == "Press A again to stop.", "again as well: %s" % Fingers.words("Click again to stop."))
	Pad.on = false
	# Walking goes round a tree, and stops at the edge of the world.
	var stuck := 0
	var spots: Array[Vector2i] = [Vector2i(63, 65), Vector2i(65, 68)]
	for q: String in Sea.PORTS: spots.append(Sailing.land(q))
	for at: Vector2i in spots: for a in 16:
		var d := Vector2.from_angle(a * TAU / 16.0)
		var l := Pad.steps(at, d, Vector2(at))
		var t := at
		for s in l:
			if not w.can_step(t, s - t): stuck += 1
			t = s
		if not l.is_empty() and (Vector2(t) - Vector2(at)).dot(d) < 0.4: stuck += 1
	check(stuck == 0, "every step can be taken, and leads that way: %d can't" % stuck)
