extends RefCounted
## Plays everything in this pack from start to finish.

static func run(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	var city := func(x: int, z: int) -> Vector2i: return k.city(x, z)
	# The gate is shut and the tide washes people back.
	w.refresh_conditions()
	t.check(w.find_path(Vector2i(63, 65), city.call(39, 11)).back() == city.call(39, 11), "the causeway joins the isle to the mainland")
	t.check(w.is_blocked(city.call(39, 14)), "the city gate is shut at first")
	var inside: Array = w.find_path(city.call(39, 11), city.call(52, 47))
	t.check(inside.is_empty() or inside.back() != city.call(52, 47), "there's no other way into the city")
	Game.quests["cake"] = 100
	await t.talk("guide", {"past the beach": 1, "Start quest": 1})
	t.check(not Quest.started("low_road"), "the Low Road needs 2 favours")
	Game.quests["ledger"] = 100
	await t.talk("guide", {"past the beach": 1, "Start quest": 1})
	t.check(Quest.at("low_road", 1), "Tobin starts the Low Road")
	await t.talk("fisher", {})
	t.check(Quest.at("low_road", 2), "Old Pike explains the tide")
	Game.hp = 10
	p.teleport(Vector2i(28, 115))
	Game.ticks = 125 * 40 + 20
	t.ticks(1)
	p.teleport(Vector2i(26, 124))
	t.ticks(30)
	t.check(p.tile == Vector2i(28, 115) and Game.hp < 10, "the tide washes you back, ended at %s" % p.tile)
	Game.hp = 10; Game.ticks = 125 * 45 + 60
	p.walk_to(Vector2i(28, 122)); t.ticks(12)
	t.check(p.tile == Vector2i(28, 115) or p.dist(Vector2i(28, 115)) <= 2 and Game.hp == 10, "somebody who only gets their feet wet turns round, at %s" % p.tile)
	t.check(w.npcs.all(func(n: Npc) -> bool: return n.def.get("level", 0) < 2 or maxi(absi(n.spawn.x - 28), absi(n.spawn.y - 115)) > 4), "and nothing bites while they wait")
	Game.ticks = 125 * 50 - 1
	Game.energy = 100.0
	Game.running = true
	p.walk_to(Vector2i(35, 139))
	t.until(func() -> bool: return p.path.is_empty(), 60)
	t.check(p.tile == Vector2i(35, 139), "a runner reaches the rock in one tide, ended at %s" % p.tile)
	t.ticks(130)
	t.check(p.tile == Vector2i(35, 139), "the rock stays dry")
	await t.talk("hale", {"sandwich": 1})
	t.check(Quest.at("low_road", 3) and k.flag("hale_truth") == 1, "Hale gives his word")
	k._gate()
	t.check(not Game.flags.get("candle_gate", false), "the gate needs a candle")
	Game.give("coins", 40)
	var before := Game.count("coins")
	await t.talk("candle_boy", {"Forty": 1})
	t.check(Game.count("candle") == 1 and before - Game.count("coins") == 40, "the boy sells a candle")
	k._gate()
	t.check(Quest.done("low_road") and not w.is_blocked(city.call(39, 14)), "one candle opens the city")
	var way: Array = w.find_path(Vector2i(63, 65), city.call(52, 47))
	t.check(not way.is_empty() and way.back() == city.call(52, 47), "you can walk from Hearthmoor to the square")
	p.teleport(Vector2i(26, 124))
	t.ticks(130)
	t.check(p.tile == Vector2i(26, 124), "after the quest the tide leaves you alone")
	Game.give("coins", 100)
	t.check(Travel.go("cart", "tallowgate") and not w.is_blocked(p.tile), "the cart goes to Tallowgate")
	t.check(Travel.go("cart", "hearthmoor") and not w.is_blocked(p.tile), "and back")
	# Candles from cows
	Game.inv.fill(null)
	Game.xp.crafting = float(DB.xp_for(5))
	Game.give("fat", 2)
	Game.give("thread", 2)
	var made: Dictionary = DB.recipes_for_station("fire").filter(func(r: Dictionary) -> bool: return r.out == "tallow")[0]
	Actions.produce(made, 2)
	t.ticks(12)
	Actions.produce(DB.recipes_for_items("tallow", "thread")[0], 2)
	t.ticks(12)
	t.check(Game.count("candle") == 4, "fat melts to tallow and dips into candles, have %d" % Game.count("candle"))
	# The Night Shift
	Game.xp.firemaking = float(DB.xp_for(20))
	Game.inv.fill(null)
	await t.talk("jory", {"Start quest": 1})
	await t.talk("jory", {})
	t.check(Quest.at("night", 1), "Jory wants six candles")
	Game.give("candle", 6)
	await t.talk("jory", {})
	t.check(Quest.at("night", 2) and Game.count("candle") == 0, "Jory takes them")
	var lamp := func(c: String) -> void: k.act(w.objects.filter(func(o: WorldObject) -> bool: return o.id == "row_lamp" and o.data.corner == c)[0], "Light")
	for c: String in ["A", "B", "A"]: lamp.call(c)
	t.check(k._row.is_empty() and Quest.at("night", 2), "the same street twice puts the lamps out")
	for c: String in ["A", "B", "C", "F", "E", "A", "D", "E", "B"]: lamp.call(c)
	t.check(Quest.at("night", 3), "every street once lights the Row")
	await t.talk("evening_staff", {})
	await t.talk("jory", {"soft shoes": 1})
	t.check(Quest.done("night"), "The Night Shift is finished")
	Game.give("tinderbox")
	Game.give("candle", 24)
	var fx: float = Game.xp.firemaking
	for o: WorldObject in w.objects.filter(func(o: WorldObject) -> bool: return o.id == "city_lamp"): k.act(o, "Light")
	t.check(Game.count("candle") == 0 and Game.xp.firemaking - fx == 24 * 60.0 + 600.0, "the round of 24 lamps pays")
	# The Rat Ambassador, both ways
	t.ticks(4)
	for way_out in 2:
		Game.quests.erase("rats")
		for s: String in ["attack", "strength", "defence", "hitpoints"]: Game.xp[s] = float(DB.xp_for(60))
		Game.hp = 60
		await t.talk("moll", {"Start quest": 1})
		await t.talk("crisp", {})
		t.check(Quest.at("rats", 2), "the Provost names her terms")
		if way_out == 0:
			p.teleport(k.court().tile + Vector2i(0, 3))
			await t.talk("excellency_court", {"write a treaty": 2, "All the cheese": 1, "No cheese": 1, "with bells": 2, "without a vote": 2})
			t.check(Quest.at("rats", 3) and Game.has("rat_treaty"), "the only fair treaty is signed")
		else:
			k._duel()
			t.check(k.fighting(), "you can fight him instead")
			t.until(func() -> bool:
				Game.hp = 60
				if k.fighting() and p.target == null: p.interact(k._fight.who, "Attack")
				return not k.fighting(), 900)
			t.check(Quest.at("rats", 3) and Game.has("tiny_crown"), "beating him gives the crown")
		await t.talk("crisp", {})
		t.check(Quest.done("rats"), "The Rat Ambassador is finished")
	t.ticks(12)
	t.check(k.court_open(), "His Excellency goes back to work")
	k._duel()
	Game.give("coins", 5)
	var coins := Game.count("coins")
	p.hurt(999)
	t.ticks(8)
	t.check(Game.count("coins") == coins and Game.hp == Game.max_hp() and not k.fighting(), "losing a duel costs nothing")
	# The Pit
	k.bout(1)
	t.until(func() -> bool:
		Game.hp = 60
		if k.fighting() and p.target == null: p.interact(k._fight.who, "Attack")
		return not k.fighting(), 600)
	t.check(k.flag("pit_rank") == 1 and Game.count("pit_mark") == 4, "the first bout pays four marks")
	k.bout(3)
	t.ticks(4)
	p.teleport(city.call(70, 65))
	t.ticks(2)
	t.check(not k.fighting() and k.flag("pit_rank") == 1, "walking out ends the bout")
	Game.flags["pit_rank"] = 9
	for s: String in ["attack", "strength", "defence", "hitpoints"]: Game.xp[s] = float(DB.xp_for(99))
	Game.equip = {"weapon": {"id": "sunsteel_sword", "qty": 1}}
	k.bout(10)
	t.until(func() -> bool:
		Game.hp = 99
		if k.fighting() and p.target == null: p.interact(k._fight.who, "Attack")
		return not k.fighting(), 900)
	t.check(Game.has("pit_cape"), "the champion gets a cape")
	Game.equip.clear()
	Game.give("pit_mark", 30)
	await t.talk("holt", {"What do I get": 1, "Pit wraps": 1})
	t.check(Game.has("pit_wraps"), "marks buy pit wraps")
	# An Evening at Crumb's
	Game.xp.cooking = float(DB.xp_for(40))
	Game.inv.fill(null)
	Game.give("trout"); Game.give("onion"); Game.give("strawberry", 3)
	var K: GDScript = preload("kitchen.gd")
	var cook := func(opts: Array) -> int:
		for i in opts.size():
			if String(opts[i]) in K.DISHES:
				for j in opts.size(): if K.clue in K.DISHES[opts[j]]: return j
				return 0
			for s: String in ["Start quest", "Open the doors", "Start the shift", "work a shift"]:
				if s in opts[i] and int(Game.flags.get("dishes", 0)) < 24: return i
		return opts.size() - 1
	var n: Npc = t.npc("crumb")
	for go in 3:
		t.near(n)
		Game.hud.auto_talk = cook
		p.interact(n, "Talk-to")
		t.ticks(3)
		for i in 160: await t.get_tree().process_frame
		Game.hud.auto_talk = Callable()
	t.check(Quest.done("crumb"), "An Evening at Crumb's is finished, stage %d, %d dishes" % [Quest.stage("crumb"), K.served()])
	t.check(K.served() >= 6, "dishes are counted, have %d" % K.served())
	# A Stick with Notches
	await t.talk("thackle", {"mislaid": 1, "Start quest": 1})
	t.check(Quest.at("notches", 2) and Game.has("notched_stick"), "Thackle hands over the stick")
	k.act(t.obj("museum_drawers"), "Search")
	t.check(Quest.at("notches", 2), "the drawers ask which number")
	Game.hud.close_over()
	Quest.to("notches", 3)
	await t.talk("quill", {"Keep the stick": 1, "chicken": 1})
	t.check(Quest.at("notches", 4) and k.flag("quill_signed") == 0, "Mr. Quill gets a chicken")
	await t.talk("crisp", {})
	t.check(Quest.done("notches"), "A Stick with Notches is finished")
	for r: String in ["law_rune", "air_rune", "fire_rune"]: Game.give(r, 5)
	Game.xp.magic = float(DB.xp_for(40))
	p.teleport(Vector2i(63, 65))
	Actions.cast_self("tallow_tele")
	t.ticks(6)
	t.check(p.tile == city.call(44, 27), "the teleport works, ended at %s" % p.tile)
	# Odd jobs
	var J: GDScript = preload("jobs.gd")
	var list: Array = J.offers()
	t.check(list.size() == 3 and J.JOBS[list[0].row][0] != J.JOBS[list[1].row][0], "three jobs for different skills")
	J.take(list[0])
	var r: Array = J.JOBS[list[0].row]
	Game.note(r[1], r[2], 99)
	J.board()
	t.check(Game.count("wax_seal") >= 2 and k.flag("jobs_done") == 1, "an odd job pays seals")
	for q: Array in J.JOBS:
		if q[1] in ["kill", "steal", "lap"]: continue
		t.check(DB.items.has(q[2]), "odd job item %s exists" % q[2])
	Game.give("bank_scroll")
	k.item_act("bank_scroll", 0, "Read")
	t.check(not Game.has("bank_scroll") and Game.hud.windows.win_name == "bank", "a luggage ticket opens Left Luggage")
	Game.hud.close_windows()
	# The endless Pit
	t.fresh(99)
	Game.flags["pit_rank"] = 10
	Game.equip = {"weapon": {"id": "sunsteel_sword", "qty": 1}, "body": {"id": "sunsteel_platebody", "qty": 1}}
	k.wave(1)
	t.until(func() -> bool:
		Game.hp = 99
		if k.fighting() and p.target == null and is_instance_valid(k._fight.who) and not k._fight.who.dead: p.interact(k._fight.who, "Attack")
		return k.flag("pit_waves") >= 3, 700)
	t.check(k.flag("pit_waves") >= 3 and Game.count("pit_mark") >= 4, "waves follow one another, reached %d" % k.flag("pit_waves"))
	p.teleport(city.call(70, 65))
	t.ticks(2)
	t.check(not k.fighting(), "walking out ends the waves")
	Game.equip.clear()
	# One Careful Owner
	Game.quests["night"] = 100
	await t.talk("harriet", {"arrive": 1})
	t.check(Quest.at("heist", 1), "Harriet has a plan")
	await t.talk("bartram", {})
	await t.talk("osgood", {})
	t.check(Quest.at("heist", 2), "both guards count")
	Game.inv.fill(null)
	Game.give("honey"); Game.give("thread")
	Actions.produce(DB.recipes_for_items("honey", "thread")[0], 1)
	t.ticks(6)
	t.check(Game.has("wax_candle") and Game.has("pot"), "dip a better candle")
	await t.talk("harriet", {"tonight": 1})
	var H: GDScript = preload("heist.gd")
	var box: Rect2i = H.floor_box()
	t.check(Quest.at("heist", 3) and box.size == Vector2i(14, 12), "night falls on the museum")
	for lap: Array in H.ROUNDS:
		for i in lap.size():
			var a := Vector2i(lap[i][0], lap[i][1])
			var b := Vector2i(lap[(i + 1) % lap.size()][0], lap[(i + 1) % lap.size()][1])
			t.check(a.x == b.x or a.y == b.y, "guards walk in straight lines")
			while a != b: t.check(not w.is_blocked(box.position + a), "nothing in the guards' way at %s" % a); a += (b - a).sign()
	p.teleport(box.position + Vector2i(6, 3))
	t.ticks(12)
	t.check(p.tile == Vector2i(114, 181), "standing in front of a guard gets you shown out")
	# Somebody who looks where the guards look can get to the case: search every step in time.
	var stairs: WorldObject = null
	for o: WorldObject in w.of("stairs_down"): if box.has_point(o.tile): stairs = o
	p.teleport(box.position + Vector2i(12, 3))
	Game.hud.auto_choose = 0
	var route := _sneak(H, w, box, box.position + Vector2i(12, 3))
	t.check(not route.is_empty(), "there's a way past the guards, %d ticks long" % route.size())
	k.act(w.objects.filter(func(o: WorldObject) -> bool: return o.id == "candle_case")[0], "Open")
	t.check(Quest.at("heist", 4) and Game.has("first_candle") and not Game.has("wax_candle"), "the candles are swapped")
	await t.talk("harriet", {})
	await t.talk("thackle", {"won't tell": 1})
	t.check(Quest.done("heist") and k.flag("thackle_kept") == 1, "One Careful Owner is finished")
	Game.hud.auto_choose = -1
	var safe: WorldObject = t.obj("wall_safe")
	Game.xp.thieving = float(DB.xp_for(99))
	Game.hp = 99
	for i in 12:
		if safe.depleted: break
		p.busy = 0
		k.act(safe, "Crack")
		t.ticks(6)
	t.check(safe.depleted, "a wall safe opens")
	for id: String in DB.items: if Game.found.size() < 20 and DB.is_collected(id): Game.found[id] = true
	k.act(t.obj("museum_case"), "Donations")
	t.check(k.flag("museum_paid") == 1, "the museum pays for the first fifteen")
	# Weakness
	var golem: Npc = t.npc("tallow_golem")
	t.check(Combat.weak_to(golem, "fire_strike") and not Combat.weak_to(golem, "water_strike"), "tallow melts")
	t.check(Combat.npc_def_roll(golem, "ranged") > Combat.npc_def_roll(golem, "melee"), "arrows sink into tallow")
	# A save in the middle of all this comes back.
	Game.quests["low_road"] = 100
	Game.flags["candle_gate"] = true
	Game.flags["job"] = {"row": 1, "n": 9, "left": 4, "big": false}
	var copy: Dictionary = JSON.parse_string(JSON.stringify(Game.to_dict()))
	Game.from_dict(copy)
	t.check(Quest.done("low_road") and Game.flags.candle_gate and int(J.now().left) == 4, "progress is saved")

## Tries every way through the museum, tick by tick, with the guards on their rounds. Returns the tiles of the quickest one.
static func _sneak(H: GDScript, w: World, box: Rect2i, from: Vector2i) -> Array:
	var where := func(g: int, tick: int) -> Array:
		var r: Array = H.ROUNDS[g]
		var tiles: Array = []
		for i in r.size():
			var a := Vector2i(r[i][0], r[i][1])
			var b := Vector2i(r[(i + 1) % r.size()][0], r[(i + 1) % r.size()][1])
			while a != b: tiles.append([box.position + a, (b - a).sign()]); a += (b - a).sign()
		return tiles[(tick / 2) % tiles.size()]
	var open: Array = [[from, 0, []]]
	var seen := {}
	while not open.is_empty():
		var s: Array = open.pop_front()
		if s[0].distance_to(box.position + Vector2i(1, 8)) <= 1.5: return s[2] + [s[0]]
		if int(s[1]) > 240: continue
		for d: Vector2i in Paths.STEPS + [Vector2i.ZERO]:
			var at: Vector2i = s[0] + d
			var k := int(s[1]) + 1
			if (d != Vector2i.ZERO and not w.can_step(s[0], d)) or not box.has_point(at) or seen.has([at, k]): continue
			var bad := false
			for g in 2: var q: Array = where.call(g, k); bad = bad or H.sees(q[0], q[1], at) or q[0] == at
			if bad: continue
			seen[[at, k]] = true
			open.append([at, k, s[2] + [s[0]]])
	return []
