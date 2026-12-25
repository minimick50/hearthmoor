extends RefCounted
## Plays the Vale quests from start to finish.
const Rows := preload("rows.gd")
const Hunts := preload("hunts.gd")
const Doors := preload("doors.gd")
const Duke := preload("duke.gd")
const Helpers := preload("helpers.gd")

static func _obj(id: String, key := "", val := "") -> WorldObject:
	for o in Game.world.objects: if o.id == id and (key == "" or o.data[key] == val): return o
	return null

static func run(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	Game.quests["cake"] = 100
	Game.inv.fill(null)
	# Duchess and the Shinies
	await t.talk("pip", {"ask around": 1})
	for who: String in ["baker", "smith", "priest", "slayer_master"]: await t.talk(who, {})
	t.check(Quest.at("magpie", 2), "asking four people moves Duchess on, stage %d" % Quest.stage("magpie"))
	await t.talk("pip", {})
	t.check(Quest.at("magpie", 3) and Game.has("spade"), "Pip hands over a spade and the first scrap")
	var dig := func(x: int, z: int) -> void: p.busy = 0; p.teleport(Vector2i(x, z)); k.item_act("spade", 0, "Dig"); t.ticks(3)
	dig.call(68, 75)
	t.check(Quest.at("magpie", 3), "digging in the wrong place finds nothing")
	dig.call(71, 68)
	t.check(Quest.at("magpie", 4) and Game.has("silver_spoon"), "the spoon is south of the well")
	k.act(_obj("millstone"), "Grind")
	t.check(Quest.at("magpie", 5) and Game.has("tiny_tongs"), "the tongs are under the millstone")
	t.check(not k.act(_obj("millstone"), "Grind"), "and then the millstone is a millstone again")
	dig.call(54, 34)
	t.check(Quest.at("magpie", 6) and Game.has("bravery_medal"), "the medal is behind the timber yard")
	await t.talk("pip", {})
	t.check(not Quest.done("magpie"), "Pip waits until everything is back")
	for who: String in ["baker", "smith", "priest"]: await t.talk(who, {})
	await t.talk("slayer_master", {"Say nothing": 1})
	t.check(Helpers.flag("peck_asked") == 0 and not Game.has("bravery_medal"), "Rhea takes the medal")
	await t.talk("pip", {})
	t.check(Quest.done("magpie") and Game.has("scrap_easy"), "Duchess and the Shinies is finished")
	# Treasure hunts: every step of both kinds can be done.
	var lands: Dictionary = t.lands()
	Game.flags["candle_gate"] = true
	var kept: Dictionary = Game.quests.duplicate()
	for q: String in DB.QUESTS: Game.quests[q] = 100
	w.refresh_conditions()
	for tier: String in Hunts.DIG:
		for r: Array in Hunts.DIG[tier]:
			var ok := false
			for z in range(-1, 2): for x in range(-1, 2):
				var at := Vector2i(r[0] + x, r[1] + z)
				if not w.is_blocked(at) and w.paths.same_area(t.start_for(at), at): ok = true
			t.check(ok, "she can sit at %d,%d for \"%s\"" % [r[0], r[1], r[2]])
		for r: Array in Hunts.SHOW[tier]: t.check(_obj(r[0]) != null or t.npc(r[0]) != null, "%s is in the world for the scraps" % r[0])
	t.check(lands.size() > 0, "lands are known")
	Game.quests = kept
	w.refresh_conditions()
	for tier: String in Hunts.DIG: for r: Array in Hunts.DIG[tier]:
		var stand := Vector2i(r[0], r[1])
		for z in range(-1, 2): for x in range(-1, 2): if w.is_blocked(stand) and not w.is_blocked(Vector2i(r[0] + x, r[1] + z)): stand = Vector2i(r[0] + x, r[1] + z)
		p.teleport(stand)
		var none := 0
		for i in 6: var at_ := Hunts._landing(p.tile, 4, 7); if at_ == Vector2i(-1, -1) or maxi(absi(at_.x - p.tile.x), absi(at_.y - p.tile.y)) < 3: none += 1
		t.check(none == 0, "there's always somewhere for her to come down near \"%s\"" % r[2])
	seed(11)
	# Her best places are in hard country, and a beginner dies there now and then, which is no fault of hers.
	for sk: String in ["hitpoints", "defence"]: Game.xp[sk] = float(DB.xp_for(DB.TOP))
	for tier: String in Hunts.DIG:
		p.teleport(Vector2i(63, 76)); t.ticks(2)
		Game.inv.fill(null)
		Game.give("scrap_" + tier)
		k.item_act("scrap_" + tier, 0, "Read")
		t.check(Hunts.following() and Hunts.bird.dist(p.tile) <= 8, "Duchess comes to see who's got her scrap")
		var steps := 0
		var hops := 0
		while Game.has("scrap_" + tier) and steps < 24:
			steps += 1
			# Some of her places are bad ones to stand about in, and this isn't about that.
			Game.hp = Game.max_hp(); p.dying = false
			var h: Dictionary = Hunts.now(tier)
			match h.kind:
				"fight":
					t.check(w.npcs.any(func(n: Npc) -> bool: return n.id == "rival_" + tier), "somebody was waiting")
					for n: Npc in w.npcs.duplicate(): if n.id == "rival_" + tier: n.die(); k.killed(n); w.remove_npc(n)
				"show":
					var id: String = Hunts.SHOW[tier][h.n][0]
					k.use_on(_obj(id) if _obj(id) != null else t.npc(id), "scrap_" + tier, 0)
				"perch":
					var r: Array = Hunts.DIG[tier][int(h.n)]
					# As soon as she's there. In rough places somebody picks a fight, and by the time that's over she has moved on.
					var there := false
					p.teleport(Vector2i(r[0], r[1])); for i in 6: if not there: Game.hp = Game.max_hp(); p.dying = false; t.ticks(1); there = Hunts.following() or Hunts.now(tier).get("kind", "") != "perch"
					t.check(there, "she's sitting where the scrap said: %s" % r[2])
					if not there: break
				"follow":
					if not Hunts.following(): p.teleport(Vector2i(63, 76)); t.ticks(2); k.item_act("scrap_" + tier, 0, "Read")
					for go in 16:
						if not Hunts.following(): break
						var from: Vector2i = Hunts.bird.tile
						Game.hp = Game.max_hp(); p.teleport(from); t.ticks(1)
						if Hunts.following(): hops += 1; t.check(Hunts.bird.tile != from and w.paths.same_area(from, Hunts.bird.tile) and not w.is_blocked(Hunts.bird.tile), "she lands where you can walk to")
		t.check(Game.has("casket_" + tier) and steps >= 2 and steps <= 16 and hops >= 5, "a %s hunt ends with a stash, after %d steps and %d hops" % [tier, steps, hops])
		k.item_act("casket_" + tier, t.slot("casket_" + tier), "Open")
		t.check(not Game.has("casket_" + tier) and Game.free_slots() < Game.INV_SIZE, "the stash has something in it")
		for f: Array in Hunts.PLAIN[tier]: t.check(DB.items.has(f[0]), "stash item exists: " + f[0])
	# She gets bored, and she comes back, and she remembers how far you had got.
	p.teleport(Vector2i(63, 76)); Game.inv.fill(null); Game.give("scrap_easy"); Game.flags["hunt_easy"] = {"left": 2, "kind": "follow", "n": 0, "hops": 3}
	k.item_act("scrap_easy", 0, "Read"); p.teleport(Hunts.bird.tile); t.ticks(1); t.check(int(Hunts.now("easy").hops) == 2, "two more hops")
	p.teleport(Vector2i(125, 60)); t.ticks(2); t.check(not Hunts.following(), "she doesn't wait for ever")
	p.teleport(Vector2i(63, 76)); t.ticks(1)
	k.item_act("scrap_easy", 0, "Read"); t.check(Hunts.following() and Hunts._hops == 2, "but she'll come back"); Hunts.send_away()
	Game.flags["hunt_easy"] = {"left": 2, "kind": "dig", "n": 0}; k.item_act("scrap_easy", 0, "Read"); t.check(Hunts.following(), "a hunt from before 6.5 goes on with Duchess")
	Hunts.send_away(); Game.flags.erase("hunt_easy"); Game.inv.fill(null)
	# The Goose Problem. Whoever was guarding the last casket stays behind.
	for n in Game.world.npcs: n.target = null
	Game.world.timers.clear()
	Game.player.dying = false
	Game.player.teleport(Vector2i(63, 65))
	Game.inv.fill(null)
	Game.hp = 10
	await t.talk("gardener", {"all right on the farm": 1, "deal with a goose": 1})
	var g: Npc = k._goose()
	k.npc_act(g, "Shoo")
	t.check(Quest.at("goose", 2) and Game.hp == 9, "the goose wins")
	for who: String in ["gaffer", "fisher", "archer"]: await t.talk(who, {})
	t.check(Quest.at("goose", 3), "three facts about geese")
	Game.give("feather", 15); Game.give("ball_of_wool"); Game.give("needle")
	Actions.produce(DB.recipes_for_items("feather", "ball_of_wool")[0], 1)
	t.ticks(6)
	t.check(Game.has("goose_costume"), "sew the costume")
	k.npc_act(g, "Honk-at")
	t.check(not k._leading, "the goose only follows a goose")
	Game.equip_slot(t.slot("goose_costume"))
	Game.running = false
	p.teleport(g.tile + Vector2i(0, 1))
	k.npc_act(g, "Honk-at")
	t.check(k._leading, "the goose follows")
	Game.running = true
	t.ticks(1)
	t.check(not k._leading and g.tile == g.spawn, "running loses it")
	Game.running = false
	k.npc_act(g, "Honk-at")
	p.walk_to(Vector2i(36, 105))
	t.until(func() -> bool: return Quest.done("goose") or not k._leading, 120)
	t.check(Quest.done("goose"), "walking to the pond finishes The Goose Problem, player %s goose %s" % [p.tile, g.tile])
	t.ticks(8)
	t.check(g.dist(g.spawn) <= 1 and not g.scripted, "the goose goes back to work")
	Game.running = true
	Game.equip.clear()
	Game.xp.farming = float(DB.xp_for(20))
	Game.give("pot")
	var hive := _obj("beehive")
	k.act(hive, "Take-honey")
	t.check(Game.has("honey") and hive.depleted, "honey from the hive")
	for pid: String in ["herb_1", "tallow_herb"]: Game.patches[pid] = {"weeds": 0, "compost": false, "rows": [{"s": "mossleaf_seed", "at": 0.0, "by": 1.0}, {"s": "emberroot_seed", "at": 0.0, "by": 1.0}, {}]}
	t.check(Farming.mood("tallow_herb", 0) == -1 and Farming.mood("herb_1", 0) == 0, "nothing quarrels where the goose can see it")
	# A Door in a Field
	Game.inv.fill(null)
	var door := _obj("old_door", "door", "vale")
	k.act(door, "Knock")
	t.check(not Quest.started("door"), "the door needs the notched stick first")
	Game.quests["notches"] = 100
	Game.xp.magic = float(DB.xp_for(20))
	k.act(door, "Knock")
	t.check(Quest.at("door", 1), "something knocks back")
	await t.talk("wizard", {})
	t.check(Quest.at("door", 2), "Maelis knows about doors")
	Game.give("bucket_water"); Game.give("tallow")
	k.use_on(door, "bucket_water", 0)
	k.act(_obj("small_headstone"), "Read")
	k.act(_obj("museum_painting"), "Look-behind")
	k.act(_obj("cupboard"), "Read-note")
	t.check(Helpers.flag("door_rules") == 15 and Game.has("bucket"), "four rules are found")
	k.use_on(door, "tallow", 0)
	var fits := 0
	for n in 16:
		var a := [n >> 3 & 1, n >> 2 & 1, n >> 1 & 1, n & 1]
		var shorts := false
		for i in 3: if a[i] == 0 and a[i + 1] == 0: shorts = true
		if a[0] == a[3] and not shorts and a.count(1) > 2 - (1 if a.count(1) > a.count(0) else 0) and a.count(1) > a.count(0) and a[1] == 0: fits += 1; t.check(a == Doors.RIGHT, "the only knock that fits the rules is the right one")
	t.check(fits == 1, "the riddle has one answer, not %d" % fits)
	Doors._ask([1, 1, 1, 1])
	t.check(Quest.at("door", 2), "a wrong knock does nothing")
	Game.hud.auto_talk = func(_o: Array) -> int: return 0
	Doors._ask(Doors.RIGHT.duplicate())
	for i in 40: await t.get_tree().process_frame
	Game.hud.auto_talk = Callable()
	t.check(Quest.done("door") and Doors.known() == ["vale"] and Game.hud.cur_talk == null, "the door opens")
	for d: Array in Rows.DOORS: k.act(_obj("old_door", "door", d[0]), "Knock"); Game.hud.close_over()
	t.check(Doors.known().size() == Rows.DOORS.size(), "every door can be learned")
	for d: Array in Rows.DOORS.slice(0, 3): t.check(Doors.go(d[0]) and not w.is_blocked(p.tile), "through the door to " + d[1])
	Game.remove_item("coins", Game.count("coins"))
	t.check(not Doors.go("frost"), "the fourth trip in a day costs sixty coins")
	Game.give("coins", 60)
	t.check(Doors.go("frost") and Game.count("coins") == 0 and p.tile.x > 190, "and then it goes to Frostholm")
	# Do Not Open the Cupboard
	Game.xp.runecraft = float(DB.xp_for(15))
	k.act(_obj("cupboard"), "Open")
	t.check(Quest.at("cupboard", 1) and p.tile.y >= MapData.SURFACE_H, "you open the cupboard")
	k.act(_obj("rune_door", "rune", "fire"), "Use")
	k.act(_obj("rune_door", "rune", "air"), "Use")
	t.check(Doors._gone.is_empty(), "the wrong order opens them all again")
	for r: String in Rows.RUNES: k.act(_obj("rune_door", "rune", r), "Use")
	t.check(Quest.at("cupboard", 2), "all nine doors shut")
	await t.talk("wizard", {})
	t.check(Quest.done("cupboard"), "Do Not Open the Cupboard is finished")
	var was := p.tile
	k.act(_obj("rune_door", "rune", "death"), "Use")
	t.check(p.tile == was, "a door above your level stays shut")
	k.act(_obj("rune_door", "rune", "earth"), "Use")
	t.check(p.tile.distance_to(_obj("rune_altar", "rune", "earth").tile) < 5.0, "the earth door leads to the earth altar")
	# The One That Got Away
	Game.xp.fishing = float(DB.xp_for(40))
	Game.xp.fletching = float(DB.xp_for(20))
	await t.talk("fisher", {"biggest fish": 1, "Let me try": 1})
	for who: String in ["shipwright", "gaffer", "baker"]: await t.talk(who, {})
	t.check(Quest.at("pike", 2), "three parts of a lure, stage %d" % Quest.stage("pike"))
	Game.give("silver_bar"); Game.give("feather"); Game.give("strawberry"); Game.give("knife")
	Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "silver_lure")[0], 1)
	t.ticks(6)
	await t.talk("fisher", {"Cast the line": 1})
	t.check(is_instance_valid(Duke.panel), "the line is out")
	if is_instance_valid(Duke.panel):
		Duke.panel.pulling = false
		for i in 400: if is_instance_valid(Duke.panel): Duke.panel.step(0.1)
		t.check(Quest.at("pike", 2) and Game.has("silver_lure"), "doing nothing loses him, and the lure comes back")
	Duke.cast()
	for i in 2000:
		if not is_instance_valid(Duke.panel) or not Duke.panel.done.is_valid(): break
		if i % 5 == 0: Duke.panel.pulling = Duke.panel.tight < 0.5     # somebody who looks at the line twice a second
		Duke.panel.step(0.1)
	t.check(Quest.at("pike", 3) and Game.has("wedding_ring"), "pulling and letting go at the right time lands the Duke")
	Game.hud.close_over()
	await t.talk("fisher", {})
	await t.talk("edna", {})
	t.check(Quest.at("pike", 5), "Edna has the ring")
	await t.talk("fisher", {})
	t.check(Quest.done("pike"), "The One That Got Away is finished")
	for i in 3000: Duke.weigh("raw_trout")
	t.check(float(Game.flags.weights.raw_trout) > Duke.pikes_best("raw_trout") and Game.count("coins") > 0, "a record trout pays, %s kg" % Game.flags.weights.raw_trout)
	await t.talk("gaffer", {})
	t.check(Combat.roll_drops({"rare": [["scrap_easy", 1]]})[0].size() == 3, "rare drops are announced")
