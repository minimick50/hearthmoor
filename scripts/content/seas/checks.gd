extends RefCounted
## Plays all six quests from start to finish, every new spot and recipe, and the three bosses.

static func _obj(id: String, key := "", val: Variant = null) -> WorldObject:
	for o in Game.world.objects: if o.id == id and o.tile.y < MapData.SURFACE_H and (key == "" or o.data.get(key) == val): return o
	for o in Game.world.objects: if o.id == id and (key == "" or o.data.get(key) == val): return o
	return null

static func _make(t: Node, out: String, at: String, bring: Dictionary, tools: Array = []) -> void:
	Game.player.stop()
	Game.inv.fill(null)
	for i: String in bring: Game.give(i, bring[i])
	for i: String in tools: Game.give(i)
	# Other packs have harder ways to make some of these, so this takes the easiest that uses just what was brought.
	var ways: Array = DB.recipes.filter(func(q: Dictionary) -> bool: return q.out == out and q["in"].size() == bring.size() and bring.keys().all(func(i: String) -> bool: return q["in"].has(i)) and q.tools.all(func(i: String) -> bool: return i in tools))
	ways.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.level < b.level)
	var r: Dictionary = ways[0]
	if r.has("burn"): r = r.merged({"burn": 1}, true)
	Actions.produce(r, 1)
	t.ticks(9)
	t.check(Game.has(out), "make %s%s" % [out, " at a " + at if at != "" else ""])

## Fights a boss at a sensible level, stepping off the marks or not. Returns the damage taken.
static func _bout(t: Node, k: Pack, start: Callable, dodge: bool, secs := 1500) -> int:
	var p: Player = Game.player
	var w: World = Game.world
	Game.hp = Game.max_hp()
	start.call()
	var n: Npc = k.Bosses.boss()
	if not is_instance_valid(n): return -1
	var lost := [0]
	var time := [0]
	t.until(func() -> bool:
		time[0] += 1
		lost[0] += Game.max_hp() - Game.hp
		Game.hp = Game.max_hp()
		if not is_instance_valid(n) or n.dead: return true
		var bad := {}
		for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
		if dodge and bad.has(p.tile):
			var best := p.tile
			for z in range(-9, 10): for x in range(-9, 10):
				var q := p.tile + Vector2i(x, z)
				if not bad.has(q) and not w.is_blocked(q) and (best == p.tile or Vector2(q - p.tile).length() < Vector2(best - p.tile).length()) and not w.find_path(p.tile, q).is_empty() and w.find_path(p.tile, q).back() == q: best = q
			if best != p.tile: p.walk_to(best)
		elif not dodge or (p.path.is_empty() and p.target == null): if p.target == null: p.interact(n, "Attack")
		return false, secs)
	print("    %s, combat %d, %s the marks: %d damage in %d seconds" % [n.def.name, Game.combat_level(), "off" if dodge else "on", lost[0], int(time[0] * 0.6)])
	t.check(not is_instance_valid(n) or n.dead, "%s can be beaten" % n.def.name)
	t.ticks(12)
	return lost[0]

static func _arm(tier: String) -> void: Game.equip = {"weapon": {"id": tier + "_sword", "qty": 1}, "body": {"id": tier + "_platebody", "qty": 1}, "legs": {"id": tier + "_platelegs", "qty": 1}, "head": {"id": tier + "_helm", "qty": 1}, "shield": {"id": tier + "_shield", "qty": 1}}

static func run(k: Pack, t: Node) -> void:
	seed(5)
	_land(k, t)
	await _pieces(k, t)
	await _lorn(k, t)
	await _light(k, t)
	await _trade(k, t)
	await _jarl(k, t)
	await _cole(k, t)
	_gather(k, t)
	_extras(k, t)
	Game.equip.clear()

static func _size(names: Array) -> int:
	var m: MapData = Game.world.map
	var n := 0
	for r: Array in names: for z in range(r[1], r[1] + r[3]): for x in range(r[0], r[0] + r[2]): if not m.g(x, z) in [MapData.T.WATER, MapData.T.DOCK, MapData.T.LAVA]: n += 1
	return n

static func _land(k: Pack, t: Node) -> void:
	print("    land: Gull Rock %d, Coconut Key %d, Frostholm %d, Cinder Isle %d tiles" % [_size([[131, 88, 38, 32], [127, 126, 44, 22]]), _size([[178, 90, 47, 31], [230, 93, 23, 22]]), _size([[200, 16, 44, 42], [252, 1, 48, 50]]), _size([[144, 4, 42, 44], [134, 46, 26, 20]])])
	var m: MapData = Game.world.map
	for l: Array in [Sea.CHARTS.map(func(c: Array) -> Vector2i: return Vector2i(c[1], c[2])), Sea.PORTS.values().map(func(q: Dictionary) -> Vector2i: return Vector2i(q.berth[0], q.berth[1])), Sea.RACES.sound.buoys.map(func(b: Array) -> Vector2i: return Vector2i(b[0], b[1])), Sea.RACES.ice.buoys.map(func(b: Array) -> Vector2i: return Vector2i(b[0], b[1]))]:
		for c: Vector2i in l: t.check(m.g(c.x, c.y) == MapData.T.WATER, "still open water at %s" % c)

# ---------------------------------------------------------------- the Ashfields
static func _pieces(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	t.fresh(14)
	await t.talk("mabry", {"sort them out": 1})
	t.check(not Quest.started("pieces"), "Mabry wants somebody with a little candlelight")
	t.fresh(50)
	k.refresh()
	await t.talk("mabry", {"sort them out": 1})
	t.check(Quest.at("pieces", 1), "Rest in Pieces starts")
	k.Ash.lay("bones")
	_arm("steel")
	var kills := 0
	while kills < 30 and not k.Ash.GRAVES.values().all(func(g: Array) -> bool: return Game.owns(g[0])): t.fight("skeleton"); kills += 1; t.ticks(3); p.stop()
	t.check(kills < 14, "all four sets of bones in %d skeletons" % kills)
	for g: String in k.Ash.GRAVES: if not Game.has(k.Ash.GRAVES[g][0]): Game.withdraw(k.Ash.GRAVES[g][0], 1)
	Game.hud.auto_choose = 0
	for g: String in k.Ash.GRAVES:
		var o := _obj("open_grave", "grave", g)
		var have: Array = k.Ash.GRAVES.values().filter(func(q: Array) -> bool: return Game.has(q[0])).map(func(q: Array) -> String: return q[0])
		if have[0] != k.Ash.GRAVES[g][0]:
			k.Ash.grave(o, "Lay-to-rest")
			t.check(Game.has(have[0]), "the wrong grave hands them back")
		t.near(o); p.interact(o, "Read"); t.ticks(3)
		k.Ash._words(o, k.Ash.GRAVES[g])
	Game.hud.auto_choose = -1
	t.check(Quest.at("pieces", 2) and Game.free_slots() > 20, "four people are where they belong")
	var c := _obj("fifth_coffin"); t.near(c); p.interact(c, "Open-lid"); t.ticks(4)
	t.check(Quest.at("pieces", 3) and Game.has("half_tally"), "nobody in the fifth coffin")
	var x: float = Game.xp.prayer
	await t.talk("mabry", {})
	t.check(Quest.done("pieces") and Game.xp.prayer - x >= 3000.0, "Rest in Pieces is finished")
	Game.inv.fill(null); Game.give("bones", 3); Game.give("big_bones", 2)
	var os := _obj("ossuary"); t.near(os); x = Game.xp.prayer; p.interact(os, "Lay-bones")
	t.until(func() -> bool: return not Game.has("big_bones"), 40)
	t.check(is_equal_approx(Game.xp.prayer - x, 6.0 * DB.BONES.big_bones), "the ossuary pays three times, got %.1f" % (Game.xp.prayer - x))
	p.stop()
	for i in 8: k.Ash.brush(_obj("worn_stone", "stone", i)); t.ticks(8)
	t.check(k.flag("stones") == 255, "eight names come back")
	Game.give("bucket_water"); var ke := _obj("mabry_kettle"); t.near(ke); p.interact(ke, "Make-tea"); t.ticks(3)
	Game.energy = 10.0; k.item_act("mug_tea", t.slot("mug_tea"), "Drink")
	t.check(Game.energy > 30.0 and Game.has("bucket"), "tea helps")
	Game.give("candle"); k.Ash.votive(); t.check(not Game.has("candle"), "a candle is lit")
	# The vow
	Actions.toggle_prayer("steady_hand"); t.check(Game.active_prayers.has("steady_hand") and Combat.prayer_mult("steady") == 2.0, "the Vow of the Steady Hand works")
	Game.active_prayers.clear()
	Game.quests.pieces = 0; Actions.toggle_prayer("steady_hand"); t.check(not Game.active_prayers.has("steady_hand"), "and needs the quest"); Game.quests.pieces = 100

static func _lorn(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	var w: World = Game.world
	t.fresh(65)
	k.refresh()
	k.Ash.stairs(_obj("king_stairs"))
	t.check(p.tile == Vector2i(63, 65), "nobody gets into the lower crypt uninvited")
	Game.quests.cake = 100; Game.quests.ledger = 100; Game.quests.king = 100; Game.quests.pieces = 100
	for i in 40: k.Ash.acolyte_down()
	t.check(Game.count("plea_note") == 1, "an acolyte drops one note")
	Game.hud.auto_choose = 0
	k.item_act("plea_note", 0, "Read")
	Game.hud.auto_choose = -1
	t.check(Quest.at("lorn", 1) and t.npc("lorn").present(), "the note starts the quest")
	await t.talk("lorn", {})
	t.check(Quest.at("lorn", 1), "he does want socks")
	_make(t, "woolly_socks", "", {"ball_of_wool": 2}, ["needle"])
	await t.talk("lorn", {})
	t.check(Quest.at("lorn", 2) and Game.has("borrowed_robe"), "socks for a robe")
	var st := _obj("king_stairs"); t.near(st); p.interact(st, "Climb-down"); t.ticks(4)
	t.check(not k.Bosses.inside("The King's Road"), "not without the robe on")
	Game.equip_slot(t.slot("borrowed_robe"))
	p.interact(st, "Climb-down"); t.ticks(6)
	t.check(k.Bosses.inside("The King's Road"), "down into the lower crypt")
	await t.talk("precentor", {"Listen": 1, "Take my place": 1})
	t.check(Quest.at("lorn", 2), "the wrong answer is noticed")
	await t.talk("precentor", {"Take my place": 1, "Deep sleeps": 1, "Fall shall": 1, "Low burn": 1, "Stairs the": 1})
	t.check(Quest.at("lorn", 3), "every answer right")
	for i in k.Ash.SONG.size():
		var words: PackedStringArray = String(k.Ash.SONG[i][0]).to_lower().replace("\"", "").replace(".", "").split(" ")
		t.check(String(k.Ash.SONG[i][1][k.Ash.ANSWER[i]]).to_lower().replace("\"", "").replace(".", "") == words[-1] + " " + words[-2], "answer %d is the last two words turned round" % i)
	var gate: Vector2i = k.spot("The King's Road", 21, 19)
	t.check(w.is_blocked(gate), "the arch is barred")
	_arm("sunsteel")
	k.Ash.candles()
	t.check(k.Ash._choir.size() == 3, "the choir objects")
	for id: String in ["choir_acolyte", "choir_acolyte", "choir_guard"]:
		var n: Npc = t.npc(id)
		t.until(func() -> bool:
			Game.hp = 65
			if p.target == null and is_instance_valid(n) and not n.dead: p.interact(n, "Attack")
			return not is_instance_valid(n) or n.dead, 500)
		t.ticks(6)
	t.check(Quest.at("lorn", 4), "the choir is silenced")
	await t.talk("lorn", {})
	t.check(Quest.done("lorn") and not w.is_blocked(gate) and t.npc("lorn_home").present(), "Brother Lorn goes home")
	var way: Array = w.find_path(k.spot("The King's Road", 18, 20), k.spot("The King's Road", 68, 19))
	t.check(not way.is_empty() and way.back() == k.spot("The King's Road", 68, 19), "the King's Road is open from end to end")
	Game.inv.fill(null)
	k.Ash.coffer(); t.check(Game.free_slots() == Game.INV_SIZE, "the coffer waits for quiet")
	for i in 8: var g := w._add_npc("ghoul", k.spot("The King's Road", 40, 19), 2); g.temp = true; k.Ash.road_down(g); w.remove_npc(g)
	k.Ash.coffer(); t.check(Game.free_slots() < Game.INV_SIZE and k.flag("road") == 0, "and then pays")
	for r: String in DB.spell("ash_tele").runes: Game.give(r, 5)
	Actions.cast_self("ash_tele"); t.ticks(8); t.check(p.tile == Vector2i(61, 25), "Road to the Ashfields")
	Actions.toggle_prayer("second_wind")
	Game.hp = 3; t.ticks(1); var up := Game.hp; Game.hp = 3; t.ticks(1)
	t.check(up > 15 and Game.hp < 10, "a second wind, once: %d and then %d" % [up, Game.hp])
	Game.active_prayers.clear(); Game.hp = Game.max_hp()

# ---------------------------------------------------------------- Gull Rock
static func _light(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	t.fresh(30)
	k.refresh()
	k.act(_obj("undertow"), "Climb-down"); t.check(p.tile == Vector2i(63, 65), "the Undertow is boarded up")
	await t.talk("keeper", {"about the light": 1, "go up and look": 1})
	t.check(Quest.at("light", 1), "Keeping the Light starts")
	var d := _obj("light_door"); t.near(d); p.interact(d, "Climb-up"); t.ticks(4)
	t.check(k.Bosses.inside("The Gull Rock Light"), "up a hundred and twelve steps")
	var lamp := _obj("lens_lamp")
	p.interact(lamp, "Tend"); t.ticks(6)
	t.check(Quest.at("light", 2), "the lens is cracked")
	await t.talk("keeper", {})
	Game.inv.fill(null); Game.give("bucket", 2)
	var sh := _obj("sand_heap"); t.near(sh); p.interact(sh, "Fill-buckets"); t.ticks(4)
	var kh := _obj("kelp_heap"); t.near(kh); p.interact(kh, "Gather"); t.ticks(4)
	t.check(Game.count("sand") == 2 and Game.has("kelp"), "sand and kelp")
	_make(t, "kelp_ash", "fire", {"kelp": 1})
	_make(t, "molten_glass", "furnace", {"sand": 1, "kelp_ash": 1})
	t.check(Game.has("bucket"), "and the bucket comes back")
	_make(t, "lens", "furnace", {"molten_glass": 1})
	p.teleport(k.spot("The Gull Rock Light", 8, 9))
	k.Isles.tend(); t.check(Quest.at("light", 3), "a new lens")
	k.Isles.tend(); t.ticks(5); p.walk_to(k.spot("The Gull Rock Light", 6, 9)); t.ticks(50)
	t.check(Quest.at("light", 3), "a boot scrapes")
	Game.hud.auto_talk = func(o: Array) -> int: return o.size() - 1
	k.Isles.tend(); t.ticks(45)
	for i in 40: await t.get_tree().process_frame
	Game.hud.auto_talk = Callable()
	t.check(Quest.at("light", 4), "it's the gull")
	var hv := _obj("wild_hive"); t.near(hv); p.interact(hv, "Take-wax"); t.ticks(4); t.check(Game.has("beeswax"), "wax from the hive")
	_make(t, "wax_candle", "", {"beeswax": 1, "thread": 1})
	k.Isles.tend(); t.check(Quest.at("light", 5), "he hates beeswax")
	await t.talk("keeper", {})
	t.check(Quest.done("light") and Game.has("signal_lamp"), "Keeping the Light is finished")
	_make(t, "vial", "furnace", {"molten_glass": 1})
	# The Undertow
	Game.xp.defence = float(DB.xp_for(60))
	var un := _obj("undertow"); t.near(un); p.interact(un, "Climb-down"); t.ticks(4)
	t.check(k.Bosses.inside("The Undertow"), "down into the Undertow")
	Game.ticks = 40 * 300 - 1
	p.teleport(k.spot("The Undertow", 20, 12)); Game.hp = 30; t.ticks(8)
	t.check(p.tile.y > k.spot("The Undertow", 0, 18).y and Game.hp < 30, "the sea comes through")
	var ways := 0
	for wait in 40:
		Game.ticks = 40 * 300 + wait; Hazard.clear(); Game.running = true; Game.energy = 100.0; Game.hp = 30
		p.teleport(k.spot("The Undertow", 20, 19)); p.walk_to(k.spot("The Undertow", 20, 5)); t.ticks(9)
		if p.tile.y <= k.spot("The Undertow", 0, 5).y: ways += 1
	t.check(ways > 20 and ways < 40, "a runner gets through at %d moments out of 40" % ways)
	Hazard.clear()
	for id: String in ["squid"]: pass
	var up := _obj("shoal_ladder")
	for o in Game.world.objects: if o.id == "ladder_up" and Vector2i(o.data.to[0], o.data.to[1]) == up.tile + Vector2i(0, 1): p.teleport(o.tile + Vector2i(0, 1)); p.interact(o, "Climb-up")
	t.ticks(4)
	t.check(Game.world.is_in("The Long Shoal"), "the far end comes out on the Long Shoal, at %s" % p.tile)
	Game.inv.fill(null)
	var fl := _obj("washed_up"); t.near(fl); p.interact(fl, "Search"); t.ticks(5); t.check(Game.free_slots() < Game.INV_SIZE and fl.depleted, "wreckage")
	# The signal lamp
	Sailing.give_raft(); Game.boat.port = "gull"; Game.world.boat.moor(); Sailing.board("gull"); Game.world.open_sea()
	p.walk_to(Vector2i(100, 122)); t.ticks(40)
	k.Isles.shine(); t.check(not Game.aboard and p.tile == Sailing.land("gull"), "the light brings you home")

# ---------------------------------------------------------------- Coconut Key
static func _trade(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	t.fresh(72)
	k.refresh()
	Game.quests.light = 100
	await t.talk("islander", {"took your goat": 1, "get Biscuit back": 1})
	t.check(Quest.at("trade", 1), "Fair Trade starts")
	k.act(_obj("cove_mouth"), "Climb-down"); t.check(p.tile.y < MapData.SURFACE_H, "there's no cove")
	Game.give("coconut")
	await t.talk("keeper", {"Swap you": 1})
	t.check(Game.has("rope") and not Game.has("coconut"), "a rope for a coconut")
	await t.talk("lookout", {"Here's a rope": 1})
	t.check(Quest.at("trade", 2), "the lookout looks away")
	var cm := _obj("cove_mouth"); t.near(cm); p.interact(cm, "Climb-down"); t.ticks(4)
	t.check(k.Bosses.inside("The Smugglers' Cove"), "into the Cove")
	Game.give("badger_fur")
	await t.talk("cove_cook", {"badger fur": 1})
	await t.talk("mate", {"What is she like": 1})
	await t.talk("mate", {"Let me write": 1, "very lonely": 1})
	t.check(k.flag("mate_letter") == 0, "a letter about himself won't do")
	await t.talk("mate", {"Let me write": 1, "no flowers": 1, "two pencils": 1, "beat me at everything": 1})
	t.check(Quest.at("trade", 3), "fur and letter are done")
	Game.hud.auto_talk = func(o: Array) -> int: return 0
	k.Isles.window("Ask-about")
	for i in 30: await t.get_tree().process_frame
	t.check(not Game.has("bess_boot"), "Pike wants a grinner for it")
	Game.give("raw_shark")
	k.Isles.window("Ask-about")
	for i in 30: await t.get_tree().process_frame
	Game.hud.auto_talk = Callable()
	t.check(Game.has("bess_boot") and not Game.has("raw_shark"), "one grinner, one boot")
	# Both ways: first the fight, then the boot.
	_arm("sunsteel")
	Game.xp.attack = float(DB.xp_for(60)); Game.xp.strength = float(DB.xp_for(60)); Game.xp.defence = float(DB.xp_for(60)); Game.xp.hitpoints = float(DB.xp_for(60))
	for dodge: bool in [true, false]:
		Game.quests.trade = 3
		p.teleport(k.spot("The Smugglers' Cove", 20, 12))
		_bout(t, k, k.Isles.challenge, dodge)
		t.check(Quest.at("trade", 4), "Bess gives up the goat")
	Game.quests.trade = 3
	k.refresh()
	await t.talk("bess", {"Here's your boot": 1})
	t.check(Quest.at("trade", 4) and k.flag("bess_friend") == 1 and not Game.owns("bess_boot"), "Left comes home")
	await t.talk("biscuit", {})
	await t.talk("islander", {})
	t.check(Quest.done("trade"), "Biscuit has been promoted")
	p.teleport(k.spot("The Smugglers' Cove", 20, 12))
	k.Isles.challenge(); t.check(k.Bosses.busy(), "she'll fight again"); p.teleport(Vector2i(63, 65)); t.ticks(2)
	t.check(not k.Bosses.busy(), "leaving ends the fight")
	Game.inv.fill(null); Game.give("silk", 10); Game.give("uncut_diamond")
	var got: int = k.Isles.fence(); t.check(got == Game.count("coins") and got == 10 * int(DB.worth("silk") * 0.72) + int(DB.worth("uncut_diamond") * 0.72), "smugglers' prices: %d" % got)
	await _run(k, t)

static func _run(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	var b: Boat = Game.world.boat
	Game.boat.hull = 2; Game.boat.sail = 2; b.rebuild()
	Game.boat.port = "coconut"; b.moor()
	await t.talk("mate", {"Any cargo": 1, "Load it up": 1})
	t.check(not k.Run.cargo().is_empty(), "a crate under a blanket")
	var c: Dictionary = k.Run.cargo()
	for dawdle: bool in [true, false]:
		Game.flags["contraband"] = c.duplicate()
		Game.boat.port = "coconut"; b.moor(); Sailing.board("coconut"); Game.world.open_sea()
		var moor: WorldObject = _obj("mooring", "port", c.to)
		p.interact(moor, "Dock")
		var seen := [false]
		var had := Game.count("coins")
		t.until(func() -> bool:
			if k.Run.chased():
				if not seen[0] and dawdle: b.halt()
				seen[0] = true
			return not Game.aboard or k.Run.cargo().is_empty(), 400)
		t.ticks(2)
		t.check(seen[0], "customs gives chase")
		if dawdle: t.check(k.Run.cargo().is_empty() and Game.aboard, "somebody who stops is caught"); Sailing.dock("coconut")
		else: t.check(k.Run.cargo().is_empty() and Game.count("coins") - had >= int(c.coins), "somebody who doesn't is paid %d" % int(c.coins))

# ---------------------------------------------------------------- Frostholm
static func _jarl(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	var w: World = Game.world
	t.fresh(74)
	k.refresh()
	Game.quests.light = 100; Game.quests.bell = 100; Game.quests.notches = 100; Game.quests.trade = 100
	k.North.into_hall(_obj("hall_door")); t.check(p.tile == Vector2i(63, 65), "the hall is shut")
	await t.talk("furrier", {"a village here": 1, "wake him up": 1})
	t.check(Quest.at("jarl", 1), "Peace and Quiet starts")
	t.check(w.is_blocked(_obj("snow_house").tile), "the houses are under snow")
	Game.give("sunsteel_pickaxe")
	var hd := _obj("hall_door"); t.near(hd); p.interact(hd, "Go-in"); t.ticks(4)
	t.check(Quest.at("jarl", 2) and k.Bosses.inside("The Quiet Hall"), "dug out")
	p.teleport(Vector2i(63, 65)); k.North.into_hall(_obj("hall_chimney")); t.check(k.Bosses.inside("The Quiet Hall"), "or down the chimney")
	Game.running = false
	p.walk_to(k.spot("The Quiet Hall", 12, 6)); t.ticks(30)
	t.check(Quest.at("jarl", 2) and p.tile.y > k.spot("The Quiet Hall", 0, 12).y, "straight up the middle wakes the hall")
	# Find the quiet way by looking for boards without frost.
	var from: Vector2i = k.spot("The Quiet Hall", 12, 18)
	var prev := {from: from}
	var queue: Array = [from]
	var goal := Vector2i.ZERO
	while not queue.is_empty():
		var q: Vector2i = queue.pop_front()
		if q.y - k.spot("The Quiet Hall", 0, 0).y <= 6: goal = q; break
		for s: Vector2i in Paths.STEPS:
			if not prev.has(q + s) and w.can_step(q, s) and not k.Bosses.frosted(q + s): prev[q + s] = q; queue.append(q + s)
	t.check(goal != Vector2i.ZERO, "there's a quiet way across")
	var steps: Array = []
	while goal != from: steps.push_front(goal); goal = prev[goal]
	p.teleport(from); k.North._last = from; k.North._creaks = 0
	for s: Vector2i in steps: p.walk_to(s); t.ticks(1); if not Quest.at("jarl", 2): break
	t.ticks(2)
	t.check(Quest.at("jarl", 3), "across without a sound, in %d steps" % steps.size())
	await t.talk("trapper", {})
	t.check(Game.has("knots_book"), "Sable lends the book")
	_make(t, "warm_milk", "fire", {"bucket_milk": 1})
	Game.give("knots_book")
	await t.talk("jarl_asleep", {"Read to him": 1, "wolves": 1})
	t.check(Quest.at("jarl", 3) and Game.has("warm_milk"), "wolves aren't restful")
	# Fight first, then the book.
	_arm("sunsteel")
	for dodge: bool in [true, false]:
		Game.quests.jarl = 3
		p.teleport(k.spot("The Quiet Hall", 12, 10))
		_bout(t, k, k.North.fight, dodge)
		t.check(Quest.at("jarl", 4), "the Jarl can be knocked out")
	Game.quests.jarl = 3
	k.refresh()
	p.teleport(k.spot("The Quiet Hall", 12, 8))
	k.North.fight(); k.Bosses.noise = 5; t.ticks(2)
	var frost_safe := true
	for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: if h.tiles.size() > 60 and k.Bosses.frosted(q): frost_safe = false
	t.check(frost_safe and Hazard.live.any(func(h: Dictionary) -> bool: return h.tiles.size() > 60), "frost keeps the roar out")
	p.teleport(Vector2i(63, 65)); t.ticks(2)
	await t.talk("jarl_asleep", {"Read to him": 1, "history of string": 1, "five parts": 1, "table eleven": 1})
	t.check(Quest.at("jarl", 4) and k.flag("jarl_read") == 1, "or read to sleep")
	Game.hud.auto_choose = 0; k.North.statue(_obj("frost_child")); t.check(Quest.at("jarl", 4), "they're taking turns")
	Game.hud.auto_choose = 1; k.North.statue(_obj("frost_child_b")); Game.hud.auto_choose = -1
	t.check(Quest.at("jarl", 5), "there are two windows")
	await t.talk("furrier", {})
	t.check(Quest.done("jarl"), "Peace and Quiet is finished")
	t.check(not w.is_blocked(_obj("snow_house").tile) and not _obj("snow_house").visible and t.npc("asta").present() and t.npc("frost_folk").present(), "Frostholm thaws")
	for h: Array in [[209, 49], [222, 21], [232, 23], [238, 28]]:
		var way: Array = w.find_path(Sailing.land("frost"), Vector2i(h[0], h[1])); t.check(not way.is_empty() and way.back() == Vector2i(h[0], h[1]), "you can walk into the house at %s" % [h])
	for f: String in ["salmon", "tuna", "swordfish", "sturgeon", "shark"]:
		Game.xp.cooking = float(DB.xp_for(90)); _make(t, "smoked_" + f, "smokehouse", {"raw_" + f: 1, "salt": 1})
	p.teleport(k.spot("The Quiet Hall", 16, 6)); k.North.gong(); t.check(k.Bosses.out("jarl"), "the gong works"); p.teleport(Vector2i(63, 65)); t.ticks(2)

# ---------------------------------------------------------------- Cinder Isle
static func _cole(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	var w: World = Game.world
	t.fresh(82)
	k.refresh()
	Game.quests.trade = 100; Game.quests.light = 100
	k.North.into_tubes(_obj("tube_mouth")); t.check(p.tile == Vector2i(63, 65), "not yet")
	await t.talk("hermit", {"ask it to stop": 1})
	t.check(Quest.at("cole", 1), "Old Cole's Noisy Neighbour starts")
	_make(t, "cooling_potion_3", "", {"vial_water": 1, "silverthyme": 1, "rime_dust": 1})
	var tm := _obj("tube_mouth"); t.near(tm); p.interact(tm, "Climb-down"); t.ticks(4)
	t.check(Quest.at("cole", 2) and k.Bosses.inside("The Lava Tubes"), "down the hole")
	Game.hp = 60; Game.ticks = 1000; t.ticks(21); var hot := Game.hp
	Actions.item_action(t.slot("cooling_potion_3"), "Drink"); Game.hp = 60; t.ticks(21)
	t.check(hot < 60 and Game.hp >= 60 and Game.has("cooling_potion_2"), "hot, and then not: %d and %d" % [hot, Game.hp])
	var far: Vector2i = k.spot("The Lava Tubes", 28, 18)
	var cross := func() -> bool: var q: Array = w.find_path(k.spot("The Lava Tubes", 28, 40), far); return not q.is_empty() and q.back() == far
	t.check(not cross.call(), "lava in the way")
	k.North.push(3); t.check(k.flag("tubes") == 0 and not k.North.block_here(3), "too long, and it jams"); t.ticks(36); t.check(k.North.block_here(3), "but it comes back")
	var b1 := _obj("block_1"); t.near(b1); p.teleport(b1.tile + Vector2i(0, 1)); p.interact(b1, "Push"); t.ticks(3); t.check(k.flag("tubes") == 1, "one")
	k.North.push(2); t.check(k.flag("tubes") == 1, "too short, and it sinks"); t.ticks(36)
	k.North.push(3); k.North.push(2)
	t.check(k.flag("tubes") == 3 and cross.call(), "one, three, two")
	p.teleport(k.spot("The Lava Tubes", 14, 14))
	await t.talk("matriarch_song", {})
	t.check(Quest.at("cole", 3), "it's a lullaby")
	t.check(_obj("cole_stool").visible, "Cole is sitting down")
	await t.talk("hermit", {"taking it back": 1})
	t.check(Quest.at("cole", 4) and Game.has("ember_egg") and not _obj("cole_stool").visible, "Cole stands up")
	# Selling it, and then the other way.
	await t.talk("hermit", {"Sell it to": 1, "Yes. Sell it": 1})
	t.check(Quest.at("cole", 5) and Game.has("coins", 50000) and not k.North.mild(), "the museum pays")
	Game.quests.cole = 4; Game.give("ember_egg"); Game.flags["egg_sold"] = 0
	await t.talk("matriarch_song", {"Put the egg back": 1})
	t.check(Quest.at("cole", 5) and k.North.mild() and _obj("ember_nest").model_id == "nest_egg", "the egg goes home")
	await t.talk("hermit", {})
	t.check(Quest.done("cole"), "it has a chorus now")
	var east: Array = w.find_path(far, k.spot("The Lava Tubes", 49, 33)); t.check(not east.is_empty() and east.back() == k.spot("The Lava Tubes", 49, 33), "the way to the Clinker")
	_arm("sunsteel")
	Game.equip.weapon.id = "sunsteel_sword"
	Game.xp.slayer = float(DB.xp_for(60)); p.teleport(k.spot("The Lava Tubes", 14, 14)); k.North.challenge(); t.check(not k.Bosses.busy(), "she needs level 70 Lore")
	Game.xp.slayer = float(DB.xp_for(82))
	for dodge: bool in [true, false]:
		p.teleport(k.spot("The Lava Tubes", 14, 14))
		k.Bosses.cool_until = Game.ticks + 2000
		_bout(t, k, k.North.challenge, dodge)

# ---------------------------------------------------------------- the rest
static func _gather(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	t.fresh(92)
	for q: String in ["light", "trade", "jarl", "cole", "pieces", "lorn", "king", "bell", "notches"]: Game.quests[q] = 100
	k.refresh()
	for q: Array in [["fish_squid", "Jig", "raw_squid", "fishing"], ["fish_sturgeon", "Gaff", "raw_sturgeon", "fishing"], ["salt_pan", "Rake-salt", "salt", "mining"]]:
		p.stop(); Game.inv.fill(null)
		for i: String in ["fishing_rod", "harpoon", "rake"]: Game.give(i)
		Game.give("fishing_bait", 50)
		t.gather(_obj(q[0]), q[1], q[2], q[3])
	# Moonfish, from the boat
	p.stop(); Game.inv.fill(null); Game.give("harpoon")
	Sailing.give_raft(); Game.boat.hull = 4; Game.boat.sail = 3; Game.world.boat.rebuild(); Game.boat.port = "cinder"; Game.world.boat.moor(); Sailing.board("cinder"); Game.world.open_sea()
	p.interact(_obj("fish_moon"), "Troll")
	t.check(t.until(func() -> bool: return Game.has("raw_moonfish"), 500), "a moonfish, from the boat")
	p.stop(); Sailing.dock("cinder")
	for r: Array in [["crab", "fire", {"raw_crab": 1}, []], ["squid", "fire", {"raw_squid": 1}, []], ["sturgeon", "fire", {"raw_sturgeon": 1}, []], ["moonfish", "fire", {"raw_moonfish": 1}, []], ["captains_curry", "fire", {"squid": 1, "baked_potato": 1, "spice": 1}, []], ["butterfly_jar", "furnace", {"molten_glass": 1}, []], ["lantern_glass", "furnace", {"molten_glass": 1}, []], ["storm_lantern", "", {"lantern_glass": 1, "cobalt_bar": 1, "wax_candle": 1}, ["hammer"]], ["shell_shield", "", {"crab_shell": 6, "rope": 1}, ["hammer"]], ["mammoth_cloak", "", {"mammoth_hide": 3, "thread": 3}, ["needle"]], ["tusk_spear", "", {"mammoth_tusk": 1, "elder_plank": 1}, ["knife"]]]: _make(t, r[0], r[1], r[2], r[3])
	Game.equip = {"weapon": {"id": "tusk_spear", "qty": 1}}
	t.check(Combat.special().get("name", "") == "Skewer", "the tusk spear has a flourish")
	for m: String in ["gull", "reef_crab", "ghoul", "bone_hound", "hollow_guard", "rimeling", "snow_ogre", "mammoth", "ember_hound"]: t.check(t.fight(m, 900), "defeat a " + m); p.stop()

static func _extras(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	var w: World = Game.world
	# What the area tasks give
	t.fresh(60); k.refresh()
	t.check(DB.NPCS.ghoul.has("aggro"), "the dead bite first")
	for d: String in ["ashfields", "isles"]: for tier: String in ["easy", "medium", "hard"]: Game.goals["claim_%s_%s" % [d, tier]] = true
	k.Ash.peace(); t.check(not DB.NPCS.ghoul.has("aggro") and k.Ash.power() == 3.25, "until they know you")
	_arm("sunsteel"); t.fight("ghoul"); t.ticks(3); t.check(Game.has("bones"), "bones walk into your satchel")
	Sailing.give_raft(); Game.inv.fill(null); k.act(_obj("mooring", "port", "gull"), "Board"); t.check(Game.boat.port == "gull", "the boat is brought for nothing")
	var salt := 0
	for i in 10: Game.inv.fill(null); k.noted("cook", "smoked_tuna", 1); salt += Game.count("salt")
	t.check(salt == 5, "every second fish needs no salt")
	p.teleport(Vector2i(150, 104)); var two := 0
	for i in 400: Game.inv.fill(null); k.noted("fish", "raw_squid", 1); two += Game.count("raw_squid")
	t.check(two > 15 and two < 75, "one catch in ten is two: %d in 400" % two)
	Game.goals.clear(); k.Ash.peace(); t.check(DB.NPCS.ghoul.has("aggro"), "and a new game starts again")
	for s: String in ["gull_tele", "frost_tele", "ash_tele"]: t.check(DB.spell(s).has("quest"), s + " comes from a quest")
	for f: String in ["ashfields", "isles"]: for tier: String in DB.DIARIES[f].tiers: t.check(DB.DIARIES[f].tiers[tier].tasks.size() >= 4, "%s %s has tasks" % [f, tier])
	Game.inv.fill(null)
