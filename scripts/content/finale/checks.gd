extends RefCounted
## Plays the Forfeit and the end of the story from start to finish.
const Map := preload("map.gd")
const Rent := preload("arrears.gd")
const Siege := preload("siege.gd")
const Settle := preload("settle.gd")
const Table := preload("table.gd")
const Folk := preload("folk.gd")

const BEFORE := ["cake", "ledger", "king", "low_road", "notches", "gap", "bell", "kettle", "pressure", "water", "oriel", "post", "jarl"]
const PLATE := {"weapon": "bellmetal_sword", "body": "bellmetal_platebody", "legs": "bellmetal_platelegs", "head": "bellmetal_helm", "shield": "bellmetal_shield", "feet": "bellmetal_boots", "neck": "ruby_amulet", "cape": "champion_cape"}

static func _obj(id: String) -> WorldObject:
	for o in Game.world.objects: if o.id == id: return o
	return null

static func _wear(set_: Dictionary) -> void:
	Game.equip.clear()
	for s: String in set_: if DB.items.has(set_[s]): Game.equip[s] = {"id": set_[s], "qty": 1 if s != "ammo" else 400}

static func _marked() -> Dictionary:
	var bad := {}
	for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
	return bad

## Moves off the marks if the player stands on one. Returns true if it had to.
static func _dodge() -> bool:
	var p: Player = Game.player
	var bad := _marked()
	if not bad.has(p.tile): return false
	var best := p.tile
	for z in range(-7, 8): for x in range(-7, 8):
		var q := p.tile + Vector2i(x, z)
		if not bad.has(q) and not Game.world.is_blocked(q) and (best == p.tile or maxi(absi(q.x - p.tile.x), absi(q.y - p.tile.y)) < maxi(absi(best.x - p.tile.x), absi(best.y - p.tile.y))): best = q
	if best != p.tile: p.walk_to(best)
	return true

static func _ward(kind: String) -> void:
	for a: String in ["ward_magic", "ward_melee", "ward_ranged"]: Game.active_prayers.erase(a)
	if kind != "" and Game.prayer_points > 0.0: Game.active_prayers["ward_" + kind] = true

## One go at the Tallyman, by somebody who knows how. Returns [won, food left, ticks].
static func _bout(t: Node, dodge: bool, food: int, wards: bool) -> Array:
	var p: Player = Game.player
	Game.inv.fill(null)
	for i in food: Game.give("shark")
	for i in 3: Game.give("prayer_potion_3")
	Game.give("greater_strength_potion_3"); Game.give("greater_attack_potion_3")
	Game.hp = Game.max_hp(); Game.prayer_points = Game.lvl("prayer"); Game.energy = 100.0; Game.running = true
	Game.combat_style = 0
	Game.active_prayers.clear()
	p.dying = false
	p.teleport(Settle.office(11, 12))
	Actions.drink(t.slot("greater_strength_potion_3"), DB.items["greater_strength_potion_3"]); Actions.drink(t.slot("greater_attack_potion_3"), DB.items["greater_attack_potion_3"])
	p.eat_cd = 0
	Settle.fight()
	var from: int = Game.ticks
	t.until(func() -> bool:
		if not Settle.fighting() or p.dying: return true
		var n: Npc = Settle._b.n
		if wards: _ward("magic" if Settle._b.phase < 3 else Settle._b.kind)
		if Game.prayer_points < 12 and p.eat_cd == 0:
			for d in [3, 2, 1]: if t.slot("prayer_potion_%d" % d) >= 0: Actions.item_action(t.slot("prayer_potion_%d" % d), "Drink"); break
		if Game.hp < 45 and p.eat_cd == 0 and Game.has("shark"): Actions.item_action(t.slot("shark"), "Eat")
		if dodge and _dodge(): return false
		if int(Settle._b.interest) >= 6 and Settle._b.phase == 2:
			var g: WorldObject = null
			for o in Game.world.objects: if o.id == "office_grate" and Game.ticks >= int(Settle._b.cool[0 if o.tile.x < Settle.office(10, 0).x else 1]) and (g == null or o.dist(p.tile) < g.dist(p.tile)): g = o
			if g != null and p.target != g: p.interact(g, "Burn-interest"); return false
			if g != null: return false
		if p.target == null and p.path.is_empty(): p.interact(n, "Attack")
		return false, 900)
	var out := [not Settle.fighting() and not p.dying, Game.count("shark"), Game.ticks - from]
	Game.active_prayers.clear()
	if p.dying: t.ticks(8)
	t.ticks(12)
	return out

static func run(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	await _straw(k, t)
	_arrears(k, t)
	_gather(k, t)
	await _demand(k, t)
	await _settle(k, t)
	_dinner(k, t)
	await _letter(k, t)
	Game.equip.clear()
	Game.inv.fill(null)
	Rent._close()
	k.started()
	t.check(not w.is_blocked(p.tile), "everything is put back")

# ---------------------------------------------------------------- the inn at the line
static func _straw(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(80)
	w.refresh_conditions()
	t.check(Packs.all[0] == k, "this pack is asked first")
	t.check(not Travel.go("coach", "straw"), "the coach doesn't take just anybody")
	for q: String in BEFORE: Game.quests[q] = 100
	Game.flags["candle_gate"] = true
	w.refresh_conditions()
	t.check(not Travel.go("coach", "straw"), "nobody rides for nothing")
	Game.give("coins", 2000)
	t.check(Travel.go("coach", "straw") and not w.is_blocked(p.tile) and p.tile == k.at(14, 56), "Crispin's coach goes to the Last Straw")
	t.check(Travel.go("coach", "tallowgate") and not w.is_blocked(p.tile), "and back to the city")
	var square: Array = w.find_path(p.tile, Vector2i(84, 193))
	t.check(not square.is_empty() and square.back() == Vector2i(84, 193), "the stop in Tallowgate is on the square")
	await t.talk("norris", {})
	for from: Vector2i in [Vector2i(228, 295), Vector2i(252, 248)]:
		var road: Array = w.find_path(from, k.at(14, 46))
		t.check(not road.is_empty() and road.back() == k.at(14, 46), "there's a road to the inn from %s" % from)
	p.teleport(k.at(16, 41))
	t.ticks(1)
	p.walk_to(k.at(27, 44))
	t.ticks(9)
	t.check(not Rent.inside(p.tile), "without an account you're put back over the line")
	Game.xp["strength"] = float(DB.xp_for(50))
	await t.talk("bettany", {"find out how": 1})
	t.check(not Quest.started("straw"), "Bettany wants somebody stronger")
	Game.xp["strength"] = float(DB.xp_for(80))
	await t.talk("bettany", {"find out how": 1})
	t.check(Quest.at("straw", 1) and Game.has("old_deed"), "Bettany hands over the deed")
	t.check(k.item_act("old_deed", t.slot("old_deed"), "Read"), "the deed can be read")
	# The puzzle has one answer, and it is the one in the deed.
	var off: Array = []
	for i in 7: if Folk.DEED[i] != Folk.NOW[i]: off.append(i)
	t.check(off == Map.MOVED, "the deed gives away exactly three stones")
	for i in 7: Folk.stone(i, "Pace-out")
	await t.talk("bettany", {"I know which": 1, "The first": 1, "The second": 1, "The third": 1})
	t.check(Quest.at("straw", 1), "the wrong three stones get you sent out again")
	await t.talk("bettany", {"I know which": 1, "The second": 1, "The fourth": 1, "Somebody else": 1, "The seventh": 1})
	for i in 40: await t.get_tree().process_frame
	t.check(Quest.at("straw", 3) and not Scene.playing, "a night of watching bailiffs in slippers")
	t.check(not w.npcs.any(func(n: Npc) -> bool: return n.id == "slipper_bailiff"), "and they go home again")
	var before := Rent.line(42)
	Game.hud.auto_choose = 0
	Folk.stone(0, "Push")
	t.check(Quest.at("straw", 3), "a stone that hasn't moved stays where it is")
	Folk.stone(1, "Push")
	Folk.stone(6, "Push")
	Game.hud.auto_choose = 1
	Folk.stone(3, "Push")
	Game.hud.auto_choose = -1
	t.check(Quest.at("straw", 4) and Rent.line(42) > before + 10.0, "the stones go back, and one of them a little further")
	p.busy = 0
	await t.talk("bettany", {})
	t.check(Quest.done("straw") and Game.has("carpet_bag") and Rent.garden(), "The Last Straw has a garden again")
	for id: String in ["bound_0", "bound_1_1", "bound_3_2"]:
		var o := _obj(id)
		t.check(o.visible and w.is_blocked(o.tile), "%s stands where it was put" % id)
	t.check(not _obj("bound_3_0").visible and not w.is_blocked(_obj("bound_3_0").tile), "and leaves a gap where it was")
	Game.flags["stone_3"] = 1
	t.check(Rent.by_the_deed() and is_equal_approx(Rent.rate(), 0.02), "a line that follows the deed costs less")
	Game.flags["stone_3"] = 2
	w.refresh_conditions()

static func _arrears(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(90)
	for q: String in BEFORE + ["straw"]: Game.quests[q] = 100
	for i: int in Map.MOVED: Game.flags["stone_%d" % i] = 1
	k.started()
	Game.give("coins", 5000); Game.give("shark", 3); Game.give("carpet_bag"); Game.give("prayer_potion_3")
	p.teleport(k.at(20, 45))
	t.ticks(1)
	t.check(not Rent.open(), "the inn's side is free")
	p.teleport(k.at(29, 45))
	t.ticks(1)
	t.check(Rent.open() and Rent.haul().is_empty(), "over the line, an account is opened, and what you brought is yours")
	k.killed(t.npc("bailiff"))
	Actions.item_action(t.slot("prayer_potion_3"), "Drink")
	t.ticks(1)
	t.check(Rent.haul().is_empty(), "drinking isn't finding")
	Game.give("uncut_diamond", 3)
	t.ticks(1)
	t.check(Rent.haul().get("uncut_diamond", 0) == 3 and int(Game.flags.rent.v) == 3 * int(DB.items.uncut_diamond.value), "finds go on the account")
	Game.flags.rent.n = 455.0
	Rent._next = 0
	t.ticks(2)
	t.check(Rent.notices() == 3 and DB.NPCS.bailiff.acc == 95, "three notices, and everybody hits a little more often")
	t.check(Rent.collectors().size() >= 1, "somebody comes to collect")
	# Magic does not work with the account like this.
	var here := p.tile
	p.teleport(Vector2i(63, 65))
	Game.note("teleport", "home")
	t.check(p.tile == here, "you can't leave with the account open")
	Game.note("chop", "elder_logs"); Game.note("mine", "sunsteel_ore"); Game.note("harvest", "black_apple")
	Game.give("sunsteel_platebody")
	t.ticks(1)
	var coins := Game.count("coins")
	var v := Rent.value(Rent.haul())
	p.teleport(k.at(20, 45))
	t.ticks(1)
	t.check(not Rent.open() and Rent.collectors().is_empty() and DB.NPCS.bailiff.acc == 80, "back over the line, it's over")
	t.check(coins - Game.count("coins") == ceili(v * 0.02 * 3), "the fee is what the sign says: %d for a haul of %d" % [coins - Game.count("coins"), v])
	t.check(Game.has("forfeit_crate"), "three notices and a real haul earn a crate")
	for id: String in ["ff_e1", "ff_e2", "ff_m1", "ff_m3"]: t.check(Goals.is_done(id), "area task done: " + id)
	k.item_act("forfeit_crate", t.slot("forfeit_crate"), "Open")
	t.check(not Game.has("forfeit_crate"), "the crate opens")
	# Dying there.
	Game.inv.fill(null)
	_wear(PLATE)
	Game.give("carpet_bag"); Game.give("shark", 4); Game.give("coins", 90000)
	p.teleport(k.at(29, 45))
	t.ticks(1)
	Game.give("uncut_ruby", 9); Game.give("greater_strength_potion_3")
	t.ticks(1)
	p.hurt(999)
	t.ticks(8)
	t.check(p.tile.x < k.at(24, 0).x and not p.dying and Game.hp == Game.max_hp(), "you wake up at the inn")
	t.check(Game.count("uncut_ruby") == 6 and not Game.has("greater_strength_potion_3"), "the carpet bag keeps the six best finds, and he keeps the other three and the potion")
	t.check(Game.flags.has("pawn") and Game.equip.has("body") and not Game.has("shark"), "what you had on stays on, and what was in your satchel goes to Bettany's back room")
	t.check(Game.has("carpet_bag"), "nobody can take the carpet bag")
	var price := Rent.pawn_price()
	Game.give("coins", price)
	var list: Array = Game.flags.pawn
	Rent.pay(price)
	Game.flags.erase("pawn")
	t.check(price > 100 and not list.is_empty(), "it costs %d coins to get them back" % price)

static func _gather(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(99)
	for q: String in BEFORE + ["straw", "demand", "settle", "goose"]: Game.quests[q] = 100
	Game.flags["tally_end"] = 3
	for i: int in Map.MOVED: Game.flags["stone_%d" % i] = 2
	k.started()
	for q: Array in [["rock_starstone", "Mine", "uncut_starstone"], ["rock_sunsteel", "Mine", "sunsteel_ore"], ["elder", "Chop down", "elder_logs"], ["fish_carp", "Tempt", "raw_carp"], ["black_tree", "Pick", "black_apple"], ["black_tree", "Take-cutting", "black_cutting"]]:
		Game.inv.fill(null)
		for i: String in ["sunsteel_axe", "sunsteel_pickaxe", "fishing_rod"]: Game.give(i)
		Game.give("fishing_bait", 50)
		var o: WorldObject = null
		for x in w.objects: if x.id == q[0] and Rect2i(Map.AT, Vector2i(128, 112)).has_point(x.tile) and not x.depleted: o = x; break
		p.teleport(k.at(60, 60))
		p.busy = 0
		p.interact(o, q[1])
		t.until(func() -> bool: Game.hp = 99; _calm(); return Game.has(q[2]), 900)
		t.check(Game.has(q[2]), "%s gives %s" % [q[0], q[2]])
	p.stop()
	Game.inv.fill(null)
	var l := _obj("lot_lockers")
	p.teleport(l.tile + Vector2i(0, 1))
	t.until(func() -> bool:
		Game.hp = 99
		_calm()
		if not p.activity.is_valid() and not l.depleted: k.act(l, "Crack")
		return Game.record.get("steal", {}).has("lot_lockers"), 900)
	t.check(Game.record.get("steal", {}).has("lot_lockers"), "a locker can be opened")
	p.stop()
	# Farming the black apples, and the garden
	Game.inv.fill(null)
	Rent._dismiss()
	for i: String in ["rake", "seed_dibber", "spade"]: Game.give(i)
	Game.give("black_cutting", 3)
	for o in w.objects:
		if o.id != "patch" or o.data.pid != "orchard_bed_1": continue
		p.teleport(o.tile + Vector2i(0, 2))
		Game.patches["orchard_bed_1"] = Farming.fresh(); Game.patches["orchard_bed_1"].weeds = 0
		Actions.plant(o, "black_cutting")
		Game.clock += 1000.0
		Actions.farm(o, "Harvest")
		t.until(func() -> bool: Game.hp = 99; _calm(); return Game.count("black_apple") >= 5, 60)
		t.check(Game.count("black_apple") >= 5, "a black apple tree grows and is picked")
	p.stop()
	p.teleport(k.at(10, 40))
	Rent._dismiss()
	for q: Array in [[{"raw_carp": 1}, "gilt_carp"], [{"black_apple": 2, "flour": 1, "sugar": 1}, "black_crumble"], [{"iron_ledger": 4, "sunsteel_bar": 2, "hammer": 1}, "ledger_shield"]]:
		Game.inv.fill(null)
		for i: String in q[0]: Game.give(i, q[0][i])
		var r: Dictionary = DB.recipes.filter(func(x: Dictionary) -> bool: return x.out == q[1])[0]
		Actions.produce(r, 1)
		t.ticks(8)
		t.check(Game.has(q[1]) or (r.has("burn") and Game.has("burnt_food")), "make %s" % q[1])
	Game.inv.fill(null)
	Game.give("rune_essence", 5)
	for o in w.objects: if o.id == "rune_altar" and o.data.rune == "bond": k.act(o, "Craft-rune")
	t.check(Game.count("bond_rune") == 5 and not w.is_blocked(_obj("altar_gate").tile), "the bond altar signs for five motes")
	# Gear that does something
	Game.equip = {"weapon": {"id": "quill", "qty": 1}}
	t.check(Combat.max_hit("magic", "foreclose") == int(32 * 1.16), "Foreclose hits %d with the Quill" % Combat.max_hit("magic", "foreclose"))
	Game.give("death_rune", 9); Game.give("air_rune", 40)
	t.check(Actions.can_cast("foreclose", true), "Foreclose can be cast")
	Game.quests["settle"] = 0
	t.check(not Actions.can_cast("foreclose", true), "but not before Settling Up")
	Game.active_prayers["open_account"] = true
	t.ticks(1)
	t.check(not Game.active_prayers.has("open_account"), "nor is there an account to open")
	Game.quests["settle"] = 100
	for s: String in ["final_notice", "last_word"]: t.check(DB.SPECIALS.has(DB.items[s].special), "%s has a flourish" % s)
	Game.equip.clear()
	# A monster of each kind can be fought and beaten.
	for id: String in Rent.LOCAL + ["final_reminder"]:
		_wear(PLATE)
		var n: Npc = t.npc(id)
		if n.hiding: n.reveal()
		p.teleport(n.tile + Vector2i(0, 3) if not w.is_blocked(n.tile + Vector2i(0, 3)) else n.tile)
		p.interact(n, "Attack")
		t.until(func() -> bool:
			Game.hp = 99
			for o in w.npcs: if o != n and o.target == p: o.target = null
			if p.target == null and not n.dead: p.interact(n, "Attack")
			return n.dead, 700)
		t.check(n.dead, "%s can be beaten" % id)
	Game.player.stop()
	Rent._close()

static func _calm() -> void:
	for n in Game.world.npcs: if n.target == Game.player: n.target = null
	Game.player.under_attack_by = null

# ---------------------------------------------------------------- the night in Hearthmoor
static func _demand(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(75)
	for q: String in BEFORE: Game.quests[q] = 100
	k.started()
	t.check(Quest.needs("demand").size() >= 5 and int(DB.QUESTS.demand.needs.points) >= 20, "Final Demand asks for %d favours" % int(DB.QUESTS.demand.needs.points))
	t.check(Siege.friends().size() >= 6, "%d friends come with only the quests you must have done" % (Siege.friends().size() + 1))
	Game.quests["straw"] = 100
	var few := Siege.friends().size()
	for q: String in ["witch", "pike", "goose", "rats", "crumb", "night", "magpie"]: Game.quests[q] = 100
	t.check(Siege.friends().size() >= few + 7, "and %d after the side quests" % Siege.friends().size())
	for f: Array in Siege.FRIENDS: t.check(not DB.QUESTS.has(f[0]) or DB.NPCS.has(f[1]), "a friend from %s is somebody who exists: %s" % [f[0], f[1]])
	for q: String in ["witch", "pike", "goose", "rats", "crumb", "night", "magpie"]: Game.quests[q] = 0
	DB.QUESTS.demand.needs["points"] = 0
	w.refresh_conditions()
	p.teleport(Vector2i(63, 65))
	Game.ticks = Game.ticks / 20 * 20
	t.ticks(21)
	t.check(k.flag("tickets_told") == 1, "everybody has a ticket on")
	await t.talk("baker", {})
	t.check(k.flag("ticket_baker") == 1, "Marla is LOT 4")
	var picks := {"shut the gates": 1, "Granny Sedge": 1, "Captain Rhea": 1, "Tam Founder": 1, "Corwin Punt": 1, "Warden Hale": 1, "Crispin Dole": 1, "Somebody else": 40, "Tell everybody": 1}
	Game.hud.auto_talk = func(opts: Array) -> int:
		for q: String in picks: if q != "Somebody else": for i in opts.size(): if q in opts[i] and picks[q] > 0: picks[q] -= 1; return i
		return opts.size() - 1
	t.near(_obj("reeve_door"))
	p.interact(_obj("reeve_door"), "Knock")
	t.ticks(3)
	for i in 220: await t.get_tree().process_frame
	Game.hud.auto_talk = Callable()
	t.check(Quest.at("demand", 2) and Siege.points("north") == 2 and Siege.points("farm") == 2 and Siege.points("docks") == 2, "six friends, each where they are needed: %s" % str(Siege.posts()))
	t.check(_obj("barricade").visible, "there are barricades on the roads")
	# The night, for somebody at combat 95.
	_wear(PLATE)
	for i in 20: Game.give("shark")
	var ate := [0]
	p.teleport(Vector2i(63, 55))
	t.ticks(2)
	t.check(World.CLIMATES.mild[0] == "#0f1430", "it's dark")
	for g in 3:
		var d: Dictionary = Siege.PLACE[Siege.GATES[g]]
		var at := Vector2i(d.at)
		var way: Array = w.find_path(p.tile, at)
		t.check(not way.is_empty() and way.back() == at, "you can walk to %s" % d.name)
		p.teleport(at)
		var from: int = Game.ticks
		t.until(func() -> bool:
			if Game.hp < 35 and p.eat_cd == 0 and Game.has("shark"): Actions.item_action(t.slot("shark"), "Eat"); ate[0] += 1
			if p.target == null and not Siege._w.is_empty():
				for n: Variant in Siege._w.live: if is_instance_valid(n) and not n.dead: p.interact(n, "Attack"); break
			return int(Game.flags.get("gate", 0)) > g or p.dying, 1200)
		t.check(int(Game.flags.get("gate", 0)) > g and not p.dying, "%s holds, after %d seconds" % [d.name, int((Game.ticks - from) * 0.6)])
	print("    the night in Hearthmoor, combat %d: %d grinners" % [Game.combat_level(), ate[0]])
	t.check(Quest.at("demand", 3) and World.CLIMATES.mild[0] != "#0f1430", "morning comes")
	t.check(not w.npcs.any(func(n: Npc) -> bool: return n.id == "town_bailiff"), "and the bailiffs are gone")
	# Falling down only costs the wave.
	Game.quests["demand"] = 2
	Game.flags["gate"] = 1
	p.teleport(Vector2i(63, 84))
	t.ticks(12)
	p.hurt(999)
	t.ticks(8)
	t.check(Quest.at("demand", 2) and not p.dying and Game.equip.has("body") and int(Game.flags.gate) == 1, "falling down loses nothing but the wave")
	Game.quests["demand"] = 3
	Siege.reset()
	Game.hud.auto_talk = func(_o: Array) -> int: return 1
	t.near(_obj("reeve_door"))
	p.interact(_obj("reeve_door"), "Knock")
	t.ticks(3)
	for i in 60: await t.get_tree().process_frame
	Game.hud.auto_talk = Callable()
	t.check(Quest.done("demand") and Game.has("page_seven") and Game.flags.statue == "sedge" and _obj("statue_plinth").visible, "page seven, and a statue of %s" % str(Game.flags.get("statue")))
	t.check(t.npc("reeve_out").present() and not t.npc("reeve_shop").present(), "the Reeve is out of doors")
	Folk.plaque()
	await t.talk("reeve_out", {})
	await t.talk("baker", {})
	t.check(k.flag("after_baker") == 1, "Marla has something to say about it")

# ---------------------------------------------------------------- the Counting House
static func _settle(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	for s: String in ["attack", "strength", "defence", "hitpoints", "ranged", "magic", "prayer"]: Game.xp[s] = float(DB.xp_for(75))
	Game.xp["firemaking"] = float(DB.xp_for(70)); Game.xp["crafting"] = float(DB.xp_for(65))
	Game.flags["quill_stick"] = 2; Game.flags["quill_signed"] = 0
	p.teleport(k.at(86, 25))
	Rent._close()
	var way: Array = w.find_path(k.at(14, 46), k.at(85, 21))
	t.check(not way.is_empty() and way.back() == k.at(85, 21), "there's a road from the inn to the Counting House")
	Game.hud.auto_talk = func(_o: Array) -> int: return 0
	Settle.enter(_obj("counting_door"))
	for i in 20: await t.get_tree().process_frame
	Game.hud.auto_talk = Callable()
	var hall := Settle.zone("The Counting House").position
	t.check(Quest.at("settle", 1) and Settle.zone("The Counting House").has_point(p.tile), "in at the front door")
	await t.talk("quill_desk", {})
	Settle.number()
	Game.hud.auto_choose = 0
	Settle.thirty_nine()
	Game.hud.auto_choose = -1
	await t.talk("quill_desk", {})
	t.check(Quest.at("settle", 1) and k.flag("number") == 2, "number 40 still needs the six halves")
	await t.talk("crispin", {})
	t.check(Game.has("tally_bundle"), "Crispin emptied the drawer")
	t.check(w.is_blocked(hall + Vector2i(14, 39)), "the way in is shut")
	await t.talk("quill_desk", {})
	t.check(Quest.at("settle", 2) and not w.is_blocked(hall + Vector2i(14, 39)), "number 40 may go through")
	# The halves: every pair fits by break and grain, and only that one does.
	var pairs := {}
	for i in 6: pairs[str(MatchPanel.BREAK[i]) + str(MatchPanel.GRAIN[i])] = true
	t.check(pairs.size() == 6 and MatchPanel.BREAK[0] == MatchPanel.BREAK[2], "six different sticks, some of which break the same way")
	p.teleport(hall + Vector2i(14, 33))
	Settle.match_halves()
	var panel: MatchPanel = Game.hud.root.find_children("*", "MatchPanel", true, false)[0]
	t.check(not panel.choose(panel.mine.find(2)), "a break that fits isn't enough")
	for i in 6: panel.choose(panel.mine.find(i))
	await t.get_tree().process_frame
	t.check(Quest.at("settle", 3) and not Game.has("tally_bundle") and not w.is_blocked(hall + Vector2i(14, 21)), "six debts are closed")
	# The sums
	var bad := 0
	for i in Settle.SUMS.size():
		var q: PackedStringArray = Settle.SUMS[i].split(" ")
		if int(q[0]) * int(q[2]) != int(q[4]): bad += 1; t.check(i == Settle.WRONG, "the wrong sum is the one that counts")
	t.check(bad == 1, "one sum of twelve is wrong")
	p.teleport(hall + Vector2i(14, 13))
	Settle.knock(_obj("office_door"))
	t.check(Settle.zone("The Counting House").has_point(p.tile), "he won't see you until you've read it")
	Settle._checked(0)
	t.check(w.npcs.any(func(n: Npc) -> bool: return n.id == "c_auditor"), "a wrong answer is looked into")
	Rent._dismiss()
	Settle._checked(Settle.WRONG)
	t.check(Quest.at("settle", 4), "ten over")
	await t.talk("quill_desk", {})
	Settle.knock(_obj("office_door"))
	t.check(Settle.zone("The Tallyman's Office").has_point(p.tile) and t.npc("tallyman_seat").present(), "he's in")
	await t.talk("tallyman_seat", {"nobody I know": 1})
	t.check(Settle.fighting() and not t.npc("tallyman_seat").present(), "the Tallyman stands up")
	p.teleport(hall + Vector2i(14, 8))
	t.ticks(2)
	t.check(not Settle.fighting(), "leaving the room ends it")
	var seen := {}
	for i in 12: for q: Vector2i in Settle._part(i): seen[q] = true
	var free := 0
	for z in range(3, 19): for x in range(2, 22): if not w.is_blocked(Settle.office(x, z)) and not seen.has(Settle.office(x, z)): free += 1
	t.check(free == 0, "no part of his floor is left out of the contract")
	# The fight, for somebody at combat 95 in armour they could make: with care, without wards, and standing on the marks.
	var wins := 0
	var left := 0
	for i in 6:
		Game.quests["settle"] = 4
		_wear(PLATE)
		var r := _bout(t, true, 17, true)
		wins += 1 if r[0] else 0
		left += r[1]
		print("    the Tallyman, combat %d, careful: %s in %d seconds, %d of 17 grinners left" % [Game.combat_level(), "won" if r[0] else "lost", int(r[2] * 0.6), r[1]])
		t.check(Game.equip.has("weapon"), "losing for the first time costs nothing")
	t.check(wins >= 2, "a careful player at combat %d can win (%d of 6)" % [Game.combat_level(), wins])
	var lost := 0
	for i in 2:
		Game.quests["settle"] = 4
		_wear(PLATE)
		var r := _bout(t, false, 17, false)
		lost += 0 if r[0] else 1
		print("    the Tallyman, combat %d, careless: %s in %d seconds" % [Game.combat_level(), "won" if r[0] else "lost", int(r[2] * 0.6)])
	t.check(lost == 2, "somebody who stands on the marks doesn't")
	# The three endings
	for e in 3:
		Game.quests["settle"] = 5
		Game.flags.erase("tally_end")
		Settle._fell = -99
		p.teleport(Settle.office(11, 9))
		w.refresh_conditions()
		await t.talk("tallyman_seat", {["leave. For good", "let you off", "the book"][e]: 1, "Yes.": 1})
		t.check(Quest.done("settle") and k.flag("tally_end") == e + 1, "ending %d" % (e + 1))
		t.check(_obj("new_grass").visible == (e == 0) and t.npc("tally_stall").present() == (e == 1) and _obj("change_stall").visible == (e == 1), "and the world shows it")
	t.check(Game.owns("tally_cape"), "the book comes with a cape")
	t.check(t.npc("tally_paper").present() and not t.npc("quill_desk").present(), "a copy sits in his chair, and Mr. Quill has gone out")
	Settle.fight()
	t.check(Settle.fighting(), "he can be fought again")
	Settle.dismiss()

static func _dinner(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	for s: String in ["attack", "strength", "defence", "hitpoints", "ranged", "magic", "prayer"]: Game.xp[s] = float(DB.xp_for(85))
	p.teleport(Settle.zone("The Counting House").position + Vector2i(24, 46))
	Table.door(_obj("table_door"))
	t.check(Settle.zone("The Long Table").has_point(p.tile), "the dining room is open")
	_wear(PLATE.merged({"weapon": "final_notice", "ring": "ring_slag", "neck": "starstone_amulet"}, true))
	Game.combat_style = 0
	for go in 3:
		if int(Game.flags.get("table_wins", 0)) > 0: break
		p.dying = false
		p.teleport(Table.room(13, 18))
		Game.inv.fill(null)
		for i in 22: Game.give("shark")
		for i in 2: Game.give("prayer_potion_3")
		Game.hp = Game.max_hp()
		Game.prayer_points = Game.lvl("prayer")
		Game.hud.auto_choose = 0
		Table.begin()
		var from: int = Game.ticks
		var last := [0]
		t.until(func() -> bool:
			if not Table.dining() or p.dying: return true
			last[0] = int(Table._d.i) + 1
			if is_instance_valid(Table._d.n): _ward(Table._d.n.def.get("style", "melee"))
			if Game.prayer_points < 12 and p.eat_cd == 0:
				for d in [3, 2, 1]: if t.slot("prayer_potion_%d" % d) >= 0: Actions.item_action(t.slot("prayer_potion_%d" % d), "Drink"); break
			if Game.hp < 45 and p.eat_cd == 0 and Game.has("shark"): Actions.item_action(t.slot("shark"), "Eat")
			if _dodge(): return false
			if is_instance_valid(Table._d.n) and not Table._d.n.dead and p.target == null and p.path.is_empty() and Game.ticks >= int(Table._d.quiet): p.interact(Table._d.n, "Attack")
			return false, 2600)
		Game.hud.auto_choose = -1
		Game.active_prayers.clear()
		print("    the Long Table, combat %d: %s, %d seconds, %d of 22 grinners left" % [Game.combat_level(), "all seven" if not p.dying else "fell at course %d" % last[0], int((Game.ticks - from) * 0.6), Game.count("shark")])
		if p.dying: t.ticks(8)
	t.check(int(Game.flags.get("table_wins", 0)) == 1 and Game.owns("forfeit_crate") and Game.owns("place_card") and _obj("your_chair").visible, "seven courses, and a chair with your name on it")
	# Every guest has manners of their own, and falling down only ends the dinner.
	p.teleport(Table.room(13, 18))
	Table.begin()
	for i in 7:
		Table._d.i = i
		if is_instance_valid(Table._d.n): w.remove_npc(Table._d.n)
		Table._d.n = null
		Table._serve()
		Table._d.mark = 0
		var n: Npc = Table._d.n
		t.check(Table.brain(n), "%s does something of their own" % n.def.name)
		Hazard.clear()
	p.hurt(999)
	t.ticks(8)
	t.check(not Table.dining() and not p.dying and Game.equip.has("body"), "you wake up with a napkin on")

# ---------------------------------------------------------------- the last line
static func _letter(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	Rent._close()
	Game.inv.fill(null)
	Game.bank.clear()
	Game.quests["letter"] = 0
	w.refresh_conditions()
	p.teleport(Map.BENCH + Vector2i(-1, 0))
	t.ticks(2)
	var first := ""
	for l: String in ["In a cold bowl, beat the butter.", "Whisk in the sugar.", "Add the eggs, one at a time.", "Introduce the flour as if it were shy.", "Tin, oven, forty minutes.", "Eat none of it.", "Deliver it warm."]: first += l[0]
	t.check(first == "IWAITED", "the card says what it always said")
	t.check(FileAccess.get_file_as_string("res://scripts/content/vale/vale.gd").contains("Introduce the flour as if it were shy.") or not FileAccess.file_exists("res://scripts/content/vale/vale.gd"), "and it's the same card that Marla gave you")
	await t.talk("quill_bench", {"find out": 1})
	t.check(Quest.at("letter", 1), "Mr. Quill is on the bench")
	await t.talk("quill_bench", {})
	await t.talk("baker", {})
	t.check(Game.has("recipe_card"), "a lost card can be written out again")
	await t.talk("baker", {})
	t.check(k.flag("edda_asked") == 1, "Marla knows whose oven it is")
	await t.talk("quill_bench", {"Show him": 1, "she was cross": 1})
	t.check(Quest.at("letter", 1), "that isn't the last line")
	await t.talk("quill_bench", {"Show him": 1, "Read down": 1})
	t.check(Quest.done("letter") and Game.has("old_letter"), "I waited")
	t.ticks(8)
	t.check(not t.npc("quill_bench").present() and t.npc("reeve_shop").present(), "the bench is empty, and the Reeve is behind the counter")
	k.item_act("old_letter", t.slot("old_letter"), "Read")
	Game.clock += 200.0
	w.refresh_conditions()
	t.check(_obj("bench_slice").visible, "somebody has left a slice of cake")
	k.act(_obj("bench_slice"), "Take")
	t.check(Game.has("birthday_slice") and not _obj("bench_slice").visible, "it can be taken")
	Game.clock += 4000.0
	w.refresh_conditions()
	t.check(_obj("bench_slice").visible, "and there's another, in the end")
	k.act(_obj("quill_seat"), "Sit")
	t.check(p.tile == Map.BENCH, "you can sit on the bench")
	await t.talk("reeve_shop", {})
	for who: String in ["gaffer", "villager", "guide", "trader", "priest", "smith", "wizard"]: await t.talk(who, {})

static func pictures(k: Pack, t: Node) -> void:
	for q: String in BEFORE + ["straw", "demand"]: Game.quests[q] = 100
	for i: int in Map.MOVED: Game.flags["stone_%d" % i] = 2
	Game.flags["statue"] = "sedge"
	k.started()
	for a: Array in [["inn", 20, 46, 0, 40, 17], ["stacks", 48, 20, 0, 38, 22], ["house", 86, 30, 0, 24, 24], ["row", 84, 54, 0, 40, 20]]:
		t.go(k.at(a[1], a[2]).x, k.at(a[1], a[2]).y, a[3], a[4], a[5])
		await t.snap(a[0], 1.2)
	Game.quests["settle"] = 4
	Game.world.refresh_conditions()
	t.go(Settle.office(11, 11).x, Settle.office(11, 11).y, 0, 44, 15)
	Settle.fight()
	Settle._b.mark = 0
	await t.snap("fight", 2.0)
	Settle.dismiss()
	Game.quests["settle"] = 100
	Game.world.refresh_conditions()
	t.go(Map.STATUE.x + 1, Map.STATUE.y + 4, -15, 30, 8)
	await t.snap("statue", 5.0)
	t.go(Map.BENCH.x + 1, Map.BENCH.y + 5, -20, 34, 9)
	await t.snap("bench", 2.0)
	Game.quests["letter"] = 100
	Game.world.refresh_conditions()
	await t.snap("bench_after", 2.0)
