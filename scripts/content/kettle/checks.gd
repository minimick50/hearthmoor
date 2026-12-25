extends RefCounted
## Plays the Kettle Hills from start to finish.
const Map := preload("map.gd")
const Clinker := preload("clinker.gd")
const Folk := preload("folk.gd")

static func _obj(id: String, key := "", want: Variant = null) -> WorldObject:
	var land := Rect2i(Map.AT.x - 20, Map.AT.y, 132, 102)
	var other: WorldObject = null
	for o in Game.world.objects:
		if o.id != id or (key != "" and o.data.get(key) != want): continue
		if land.has_point(o.tile): return o
		other = o
	return other

static func _use(t: Node, o: WorldObject, opt: String) -> void:
	t.near(o)
	Game.player.interact(o, opt)
	t.ticks(2)

static func _orders(left: Array, so_far: Array, out: Array) -> void:
	if left.is_empty(): out.append(so_far); return
	for v: Variant in left: _orders(left.filter(func(q: Variant) -> bool: return q != v), so_far + [v], out)

static func _make(t: Node, out: String) -> void:
	var r: Dictionary = DB.recipes.filter(func(q: Dictionary) -> bool: return q.out == out)[0]
	for i: String in r["in"]: if not Game.has(i, r["in"][i]): Game.give(i, r["in"][i])
	for i: String in r.tools: if not Game.has(i): Game.give(i)
	var x: float = Game.xp[r.skill]
	Actions.produce(r, 1)
	t.ticks(int(r.ticks) + 3)
	t.check(Game.has(out) and Game.xp[r.skill] > x, "make %s at level %d" % [out, r.level])

static func run(k: Pack, t: Node) -> void:
	await _pressure(k, t)
	await _suitor(k, t)
	await _kettle(k, t)
	_works(k, t)
	_fights(k, t)
	_tasks(k, t)

# ---------------------------------------------------------------- Under Pressure
static func _pressure(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(75)
	k.started()
	w.refresh_conditions()
	var road := Vector2i(147, 202)
	var town: Vector2i = k.at(49, 45)
	var out: Array = w.find_path(road, town)
	t.check(out.is_empty() or out.back() != town, "nobody walks through the steam")
	await t.talk("wilf_road", {"open the road": 1})
	t.check(not Quest.started("pressure"), "the Low Road comes first")
	Game.quests["low_road"] = 100
	Game.flags["candle_gate"] = true
	w.refresh_conditions()
	await t.talk("wilf_road", {"open the road": 1})
	t.check(Quest.at("pressure", 1), "Rafe asks for help")
	_make(t, "boiler_plate")
	_use(t, _obj("split_pipe"), "Look-at")
	t.check(Quest.at("pressure", 1), "one plate isn't enough")
	Game.give("boiler_plate", 1)
	_use(t, _obj("split_pipe"), "Look-at")
	t.check(Quest.at("pressure", 2) and not Game.has("boiler_plate") and _obj("split_pipe").model_id == "mended_pipe", "the pipe is mended")
	var all: Array = []
	_orders(["red", "green", "brass", "black", "blue"], [], all)
	var good: Array = all.filter(func(o: Array) -> bool: return k.pressure(o) == 60)
	print("    orders of the valves that end at 60: %d of %d, %s" % [good.size(), all.size(), good])
	t.check(good.size() == 3 and ["black", "brass", "green", "blue", "red"] in good, "three orders work")
	for v: String in ["black", "brass", "red"]: _use(t, _obj("valve_" + v), "Turn")
	t.check(k._turned.is_empty() and Quest.at("pressure", 2), "over 90, it blows and starts again")
	for v: String in ["black", "brass", "green", "blue", "red"]: _use(t, _obj("valve_" + v), "Turn")
	t.check(Quest.at("pressure", 3), "sixty, exactly")
	out = w.find_path(road, town)
	t.check(not out.is_empty() and out.back() == town, "the road is open")
	out = w.find_path(k.city_gate(), town)
	t.check(not out.is_empty() and out.back() == town, "you can walk from Tallowgate's square to Kettlebeck")
	k.bathe(_obj("bath_pool"))
	t.check(int(Game.record.get("open", {}).get("hot_spring", 0)) == 0, "the baths are cold")
	await t.talk("umber", {"But the road": 1, "I'm sorry": 1})
	t.check(Quest.done("pressure"), "Basil accepts an apology")
	t.check(t.npc("wilf_town").present() and not t.npc("wilf_road").present(), "Rafe gets there")
	Game.hp = 5
	Game.energy = 3.0
	_use(t, _obj("bath_pool"), "Bathe")
	t.check(Game.hp == Game.max_hp() and Game.energy > 99.0, "a bath mends you and rests you")
	Game.hp = 5
	_use(t, _obj("hot_spring"), "Bathe")
	t.check(Game.hp == Game.max_hp(), "so does a spring")
	Game.give("bath_salts")
	k.use_on(_obj("hot_spring"), "bath_salts", t.slot("bath_salts"))
	t.check(Game.cur("strength") == 75 + 13 and not Game.has("bath_salts"), "bath salts give %d levels" % (Game.cur("strength") - 75))
	Game.give("coins", 100)
	t.check(Travel.go("cart", "kettlebeck") and not w.is_blocked(p.tile), "the cart runs to Kettlebeck")
	for q: Array in [[k.at(54, 100), "the Glassmoor"], [k.at(100, 100), "the Forfeit"]]:
		out = w.find_path(town, q[0])
		t.check(not out.is_empty() and out.back() == q[0], "the road runs to the edge, for " + q[1])

# ---------------------------------------------------------------- The Clockwork Suitor
static func _suitor(k: Pack, t: Node) -> void:
	var all: Array = []
	_orders(CardsPanel.RIGHT, [], all)
	t.check(all.filter(func(o: Array) -> bool: return CardsPanel.fits(o)) == [CardsPanel.RIGHT], "the notes on the cards allow one order")
	for end: int in [2, 3, 1]:
		Game.quests["suitor"] = 0
		Game.inv.fill(null)
		await t.talk("nib", {"find out who": 1})
		t.check(Quest.at("suitor", 1), "Nib asks for help")
		_use(t, _obj("letter_boiler"), "Look-in")
		t.check(Quest.at("suitor", 2) and Game.has("love_letters"), "four hundred letters")
		await t.talk("nine_loose", {"Open the hatch": 1})
		var c: CardsPanel = k.panel
		t.check(is_instance_valid(c), "the hatch opens")
		c.shut()
		t.check(Quest.at("suitor", 2) and is_instance_valid(k.panel), "the cards start in the wrong order")
		for i in 6: if c.cards[i] != CardsPanel.RIGHT[i]: c.click(i); c.click(c.cards.find(CardsPanel.RIGHT[i]))
		Game.hud.auto_talk = func(_o: Array) -> int: return 0
		c.shut()
		for i in 20: await t.get_tree().process_frame
		Game.hud.auto_talk = Callable()
		t.check(Quest.at("suitor", 3), "Model Nine wakes up")
		await t.talk("nib", {["Give me one", "all four hundred", "tell her yourself"][end - 1]: 1})
		t.check(Quest.at("suitor", 4) and k.flag("suitor_end") == end, "advice for Nib, number %d" % end)
		await t.talk("gerda", {})
		t.check(Quest.done("suitor") and not Game.has("love_letters"), "Gerda answers")
	await t.talk("nib", {})
	t.check(t.npc("nine").present() and t.npc("nine_home").present() and not t.npc("nine_loose").present(), "Model Nine is employed")
	Game.inv.fill(null)
	Game.give("coins", 1000)
	Game.give("oak_logs", 3); Game.give("raw_trout", 2)
	k.nine_saw()
	t.check(Game.count("oak_plank") == 3 and Game.count("coins") == 1000 - 75, "it saws logs")
	k.nine_cook()
	t.check(Game.count("trout") == 2 and Game.count("coins") == 1000 - 115, "it cooks fish")
	k.nine_bank()
	t.check(Game.count("coins") == 785 and Game.hud.windows.win_name == "bank", "it fetches Left Luggage")
	Game.hud.close_windows()
	_make(t, "spring_gloves")

# ---------------------------------------------------------------- A Watched Kettle
static func _kettle(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	Game.inv.fill(null)
	await t.talk("gerda", {"something wrong": 1, "find out why": 1})
	t.check(not Quest.started("kettle"), "Old Maud comes first")
	Game.quests["bell"] = 100
	k.pour_metal("verdite")
	t.check(not is_instance_valid(k.panel), "nightsteel waits for the fire to be dealt with")
	await t.talk("gerda", {"something wrong": 1, "find out why": 1})
	t.check(Quest.at("kettle", 1), "Gerda has done the sums")
	for b: String in ["births", "complaints", "debts"]: _use(t, _obj("archive_shelf", "book", b), "Search")
	t.check(Quest.at("kettle", 1), "three books aren't enough")
	_use(t, _obj("archive_shelf", "book", "weather"), "Search")
	t.check(Quest.at("kettle", 2), "the debts and the weather are")
	await t.talk("gerda", {})
	t.check(Quest.at("kettle", 3), "Gerda has a plan")
	k._pipes()
	t.check(not is_instance_valid(k.panel), "a dry board tells you nothing")
	_use(t, _obj("fire_door"), "Go-through")
	t.check(not Clinker.box().has_point(p.tile), "the firebox is shut")
	_use(t, _obj("cold_spring"), "Turn")
	t.check(k.flag("spring_open") == 1, "the cold spring runs")
	var lost := 0
	for i in 12:
		_use(t, _obj("pipe_board"), "Turn-pipes")
		var b: PipesPanel = k.panel
		var how := [""]
		if i < 11:
			b.done = func(h: String) -> void: how[0] = h
			b.solve()
			for s in 3000: if how[0] == "": b.step(0.1)
			t.check(how[0] == "won", "a board that has been put right lets the water through")
			b = PipesPanel.new()
			Game.hud.root.add_child(b)
			b.start(func(h: String) -> void: how[0] = h)
			how[0] = ""
			for s in 3000: if how[0] == "": b.step(0.1)
			if how[0] == "spilt": lost += 1
			k.shut_panel()
		else:
			b.solve()
			for s in 3000: if is_instance_valid(k.panel): b.step(0.1)
	t.check(lost >= 9, "a board that's left alone spills: %d of 11" % lost)
	t.check(Quest.at("kettle", 4) and k.flag("pipes_done") == 1, "the fire has noticed")
	# The fight: somebody at level 75 in sunsteel, who does or does not step off the marks.
	for dodge: bool in [true, false]:
		Game.quests["kettle"] = 4
		_dress()
		_use(t, _obj("fire_door"), "Go-through")
		t.check(Clinker.box().has_point(p.tile), "through the round door")
		t.ticks(5)
		t.check(Clinker.awake(), "she gets up")
		if dodge:
			p.teleport(k.at(49, 45))
			t.ticks(2)
			t.check(not Clinker.awake(), "leaving puts her back to sleep")
			_use(t, _obj("fire_door"), "Go-through")
			t.ticks(5)
		_fight(k, t, "clinker_first", dodge, false, false)
		t.check(Quest.at("kettle", 5), "Old Clinker can be beaten")
		t.ticks(14)
	for home: bool in [false, true]:
		Game.quests["kettle"] = 5
		await t.talk("ember_small", {"Come home" if home else "bath-house": 1})
		t.check(Quest.done("kettle") and k.flag("brenna") == (2 if home else 1), "Brenna goes to %s" % ("Hearthmoor" if home else "the baths"))
		var o := _obj("ember_hearth" if home else "ember_bath")
		t.check(o.visible and not _obj("ember_bath" if home else "ember_hearth").visible, "and there she is")
		Game.hud.auto_talk = func(_o: Array) -> int: return 0
		_use(t, o, "Talk-with")
		for i in 10: await t.get_tree().process_frame
		Game.hud.auto_talk = Callable()
		Game.inv.fill(null)
		Game.give("raw_shark", 20)
		Game.xp["cooking"] = float(DB.xp_for(80))
		t.near(o)
		p.interact(o, "Cook")
		t.ticks(2)
		t.check(Game.hud.windows.win_name != "", "she lets you cook")
		var r: Dictionary = DB.recipes.filter(func(q: Dictionary) -> bool: return q.out == "shark")[0].duplicate()
		r.erase("burn")
		Game.hud.close_windows()
		Actions.produce(r, 20, o)
		t.ticks(90)
		t.check(Game.count("shark") == 20, "and nothing burns: %d of 20" % Game.count("shark"))
		if not home:
			Game.prayer_points = 1.0
			k.bathe(_obj("bath_pool"))
			t.check(Game.prayer_points >= Game.lvl("prayer"), "her baths are good for the soul")

static func _dress() -> void:
	Game.hp = Game.max_hp()
	Game.equip = {"weapon": {"id": "sunsteel_sword", "qty": 1}, "body": {"id": "sunsteel_platebody", "qty": 1}, "legs": {"id": "sunsteel_platelegs", "qty": 1}, "head": {"id": "sunsteel_helm", "qty": 1}, "shield": {"id": "sunsteel_shield", "qty": 1}}

## Fights her to the end. dodge: steps off the marks. kindly: stops when she does. water: uses nothing but buckets.
static func _fight(k: Pack, t: Node, id: String, dodge: bool, kindly: bool, water: bool) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	var lost := [0]
	var ticks := [0]
	Game.hp = Game.max_hp()
	Game.auto_retaliate = not water
	t.until(func() -> bool:
		ticks[0] += 1
		lost[0] += Game.max_hp() - Game.hp
		Game.hp = Game.max_hp()
		var m: Npc = Clinker.boss
		if not is_instance_valid(m) or m.dead: return true
		var bad := {}
		for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
		if dodge and bad.has(p.tile):
			var best := p.tile
			for z in range(-5, 6): for x in range(-5, 6):
				var q := p.tile + Vector2i(x, z)
				if not bad.has(q) and not w.is_blocked(q) and (best == p.tile or Vector2(q - p.tile).length() < Vector2(best - p.tile).length()): best = q
			if best != p.tile and p.path.is_empty(): p.walk_to(best)
		elif (kindly or water) and Clinker.tired > 0: p.stop()
		elif water:
			if Clinker.heat >= 2 and p.target == null:
				if not Game.has("bucket_water"): Game.give("bucket_water")
				p.interact(m, "Use", t.slot("bucket_water"))
		elif p.target == null and p.path.is_empty(): p.interact(m, "Attack")
		return false, 3000)
	Game.auto_retaliate = true
	print("    %s, %s%s%s: %d damage in %d seconds" % [id, "stepping off" if dodge else "standing in it", ", kindly" if kindly else "", ", with water" if water else "", lost[0], int(ticks[0] * 0.6)])

# ---------------------------------------------------------------- things to do
static func _works(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	t.fresh(75)
	k.started()
	for q: String in ["low_road", "pressure", "suitor", "bell", "kettle"]: Game.quests[q] = 100
	Game.world.refresh_conditions()
	for s: String in ["smithing", "crafting"]: Game.xp[s] = float(DB.xp_for(99))
	for i: String in ["steel_boots", "cobalt_boots", "verdite_boots", "sunsteel_boots", "clinker_helm", "clinker_shield", "clinker_platelegs", "clinker_platebody", "stone_brick", "bath_salts", "stout"]:
		Game.inv.fill(null)
		_make(t, i)
	var before := Game.cur("strength")
	k.item_act("stout", t.slot("stout"), "Sup")
	t.check(Game.cur("strength") - before == 9 and Game.cur("attack") == 73, "stout: %d Brawn, %d Swordplay" % [Game.cur("strength") - before, Game.cur("attack") - 75])
	Game.auto_retaliate = false
	for q: Array in [["rock_limestone", "Mine", "limestone"], ["rock_verdite", "Mine", "verdite_ore"], ["kettle_pine", "Chop down", "maple_logs"], ["fish_poach", "Dip-net", "poached_perch"]]:
		Game.inv.fill(null)
		for i: String in ["net", "sunsteel_axe", "sunsteel_pickaxe"]: Game.give(i)
		p.teleport(k.at(49, 45))
		p.interact(_obj(q[0]), q[1])
		t.until(func() -> bool: Game.hp = Game.max_hp(); return Game.has(q[2]), 900)
		t.check(Game.has(q[2]), "%s gives %s" % [q[0], q[2]])
	Game.inv.fill(null)
	Game.give("sunsteel_pickaxe")
	Game.xp["mining"] = float(DB.xp_for(90))
	for o in Game.world.objects:
		if o.id != "rock_sunsteel" or not Game.world.map.zone_at(o.tile).get("name", "") == "The Old Works": continue
		t.near(o)
		p.interact(o, "Mine")
		t.until(func() -> bool: Game.hp = Game.max_hp(); return o.depleted, 1500)
	t.check(Goals.is_done("kettle_h6"), "three sunsteel rocks in the Old Works")
	p.stop()
	Game.auto_retaliate = true
	Game.inv.fill(null)
	var plot := _obj("patch", "pid", "kettle_allotment")
	Game.patches["kettle_allotment"] = Farming.fresh(); Game.patches["kettle_allotment"].weeds = 0
	Game.give("hops_seed", 3); Game.give("seed_dibber")
	t.near(plot)
	Actions.plant(plot, "hops_seed")
	t.check(Farming.bed("kettle_allotment").rows.all(func(r: Dictionary) -> bool: return r.get("s", "") == "hops_seed"), "hops grow on the south slope")
	# The pouring floor
	for metal: Array in k.METALS:
		Game.inv.fill(null)
		Game.give(metal[0] + "_bar", 10); Game.give("coal", 5)
		_use(t, _obj("casting"), "x")
		k.pour_metal(metal[0])
		var secs := _pour(k.panel, true)
		t.check(Game.count(metal[0] + "_platebody") == 2 and not Game.has("coal"), "pour two %s hearthplates in %d seconds" % [metal[0], int(secs)])
	Game.inv.fill(null)
	Game.give("steel_bar", 10); Game.give("coal", 5)
	k.pour_metal("steel")
	_pour(k.panel, false)
	t.check(not Game.has("steel_platebody") and Game.count("steel_bar") == 5, "nobody watching: it cracks, and half the bars are saved")
	Game.give("steel_bar", 5); Game.give("coal", 5)
	k.pour_metal("steel")
	p.teleport(k.at(49, 45))
	t.ticks(2)
	t.check(not is_instance_valid(k.panel) and Game.count("steel_bar") == 5, "walking away cracks it")
	# The geyser steps
	var x: float = Game.xp["agility"]
	var ticks := [0]
	p.teleport(k.at(74, 71))
	for i in Map.STEPS.size() - 1:
		var o := _obj("geyser_step", "step", i)
		# Go just after it has blown, not just before it blows again.
		while not k.erupting(i): t.ticks(1); ticks[0] += 1
		while k.erupting(i): t.ticks(1); ticks[0] += 1
		p.interact(o, "Hop-over")
		t.check(t.until(func() -> bool: ticks[0] += 1; return p.busy == 0 and p.tile == Vector2i(o.data.to[0], o.data.to[1]), 12), "jump %d lands" % (i + 1))
	t.ticks(1)
	print("    a lap of the geyser steps: %d XP, about %d ticks" % [int(Game.xp["agility"] - x), ticks[0]])
	t.check(int(Game.record.lap.get("geyser", 0)) == 1 and Game.xp["agility"] - x == 24.0 * 8 + 220.0, "a lap of the geyser steps")
	p.teleport(k.at(74, 71))
	while not k.erupting(0): t.ticks(1)
	var hp := Game.hp
	k._hop(_obj("geyser_step", "step", 0))
	t.check(Game.hp < hp and p.tile == k.at(74, 71), "a geyser that's going off throws you back")
	p.stunned = 0
	# The lift
	Game.inv.fill(null)
	Game.give("boiler_plate", 6); Game.give("sprocket", 4); Game.give("rope", 2); Game.give("hammer")
	k.mend_lift()
	t.check(k.flag("tor_lift") == 1 and not Game.has("rope") and _obj("tor_lift").model_id == "lift", "the lift is mended")
	for end: String in ["low", "high"]:
		var o := _obj("tor_lift", "end", end)
		_use(t, o, "Ride")
		t.check(p.tile == Vector2i(o.data.to[0], o.data.to[1]) and not Game.world.is_blocked(p.tile), "ride from the %s end" % end)
	Game.energy = 10.0
	k._coffee(); k._coffee()
	t.check(Game.energy == 60.0, "one coffee is enough")
	t.check(k.use_on(_obj("cold_tap"), "bucket", 0), "the tap fills buckets")

## Keeps the heat in the middle, as a person would, or does nothing.
static func _pour(q: PourPanel, careful: bool) -> float:
	var secs := 0.0
	var wait := 0.0
	while is_instance_valid(q) and q.done.is_valid() and secs < 120.0:
		q.step(0.05)
		secs += 0.05
		wait -= 0.05
		if not careful or wait > 0.0: continue
		if q.heat > 0.59: q.water(); wait = 0.6
		elif q.heat < 0.49: q.coal(); wait = 0.6
	return secs

# ---------------------------------------------------------------- Old Clinker at her best
static func _fights(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	t.fresh(88)
	for q: String in ["low_road", "pressure", "bell", "kettle"]: Game.quests[q] = 100
	Game.world.refresh_conditions()
	p.teleport(Clinker.box().position + Vector2i(12, 20))
	k._stoke()
	t.check(not Clinker.awake(), "no coal, no fight")
	for how: Array in [[false, false], [true, false], [true, true]]:
		_dress()
		Game.give("coal", 20)
		p.teleport(Clinker.box().position + Vector2i(12, 20))
		Game.hud.auto_choose = 0
		_use(t, _obj("coal_hopper"), "Stoke")
		Game.hud.auto_choose = -1
		t.check(Clinker.awake() and Clinker.boss.id == "old_clinker", "20 coal wakes her")
		_fight(k, t, "old_clinker", true, how[0], how[1])
		t.check(not Clinker.awake(), "and she can be put out")
		t.ticks(14)
	t.check(int(Game.record.kill.get("old_clinker", 0)) == 3, "three fights are three fights, got %d" % int(Game.record.kill.get("old_clinker", 0)))
	t.check(int(Game.record.kill.get("old_clinker_kind", 0)) >= 2 and int(Game.record.kill.get("old_clinker_water", 0)) == 1, "stopping when she stops, and using only water, both count")
	_dress()
	Game.inv.fill(null)
	Game.hud.auto_choose = 0
	Game.give("coal", 20)
	_use(t, _obj("coal_hopper"), "Stoke")
	Game.hud.auto_choose = -1
	t.check(Clinker.awake(), "once more")
	p.teleport(k.at(49, 45))
	t.ticks(2)
	t.check(not Clinker.awake() and Hazard.live.is_empty(), "leaving ends it")
	Game.equip.clear()

# ---------------------------------------------------------------- area tasks
static func _tasks(k: Pack, t: Node) -> void:
	for tier: String in DB.DIARIES.kettle.tiers:
		for q: Array in DB.DIARIES.kettle.tiers[tier].tasks: Game.goals[q[0]] = -1
		t.check(Goals.claim("kettle", tier) or Goals.claimed("kettle", tier), "claim the %s tasks" % tier)
	k.bathe(_obj("hot_spring"))
	t.check(Game.hp == Game.max_hp() + 10, "a soak leaves 10 more")
	Game.inv.fill(null)
	Game.give("steel_bar", 10); Game.give("coal", 5)
	k.poured("steel", "good")
	t.check(Game.count("steel_bar") == 1, "one bar comes back")
	for m: String in ["kettle_sprite", "cinder_moth", "geyser_lizard", "slag_hound", "automaton", "tor_giant", "stoker"]:
		t.fresh(90)
		t.check(t.fight(m, 900), "%s can be beaten" % m)
	Game.player.stop()
