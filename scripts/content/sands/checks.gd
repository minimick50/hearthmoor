extends RefCounted
## Plays the Long Dry from start to finish.

static func _obj(id: String, n := -1) -> WorldObject:
	for o in Game.world.objects: if o.id == id and (n < 0 or int(o.data.get("n", -1)) == n): return o
	return null

static func _flush(t: Node, frames := 40) -> void: for i in frames: await t.get_tree().process_frame

static func _armour() -> void: Game.equip = {"weapon": {"id": "sunsteel_sword", "qty": 1}, "body": {"id": "sunsteel_platebody", "qty": 1}, "legs": {"id": "sunsteel_platelegs", "qty": 1}, "head": {"id": "sunsteel_helm", "qty": 1}, "shield": {"id": "sunsteel_shield", "qty": 1}}

static func run(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(70)
	k.started()
	await _ship(k, t, w, p)
	await _supper(k, t, w, p)
	await _camel(k, t, w, p)
	await _sunset(k, t, w, p)
	await _latecomer(k, t, w, p)
	_gather(k, t, w, p)
	await _races(k, t, w, p)
	await _dig(k, t, w, p)
	_perks(k, t)
	Game.equip.clear()
	p.stop()

static func _ship(k: Pack, t: Node, w: World, p: Player) -> void:
	Game.quests.erase("low_road")
	Game.give("coins", 1000)
	t.check(not Travel.go("ship", "tamarisk"), "the ship wants somebody who has walked the Low Road")
	Game.quests["low_road"] = 100
	for s: String in ["tamarisk", "saltwhistle", "tallowgate", "tamarisk"]:
		var had := Game.count("coins")
		t.check(Travel.go("ship", s) and not w.is_blocked(p.tile) and Game.count("coins") < had, "the Eventually sails to %s, for coins" % s)
	for i in 3:
		p.teleport(Vector2i(k.Map.SHIP_AT[i][0], k.Map.SHIP_AT[i][1]))
		var sign: WorldObject = null
		var marl: Npc = null
		for o in w.objects: if o.id == "ship_sign" and o.dist(p.tile) < 9: sign = o
		for n in w.npcs: if n.id == "marl" and n.dist(p.tile) < 9: marl = n
		t.check(sign != null and marl != null and not w.path_to_entity(p.tile, sign).is_empty() and k.Words._stop(marl) == sign.data.travel[1], "a sign and the captain wait at harbour %d" % i)
	t.check(w.find_path(Vector2i(63, 65), Vector2i(70, 109)).back() == Vector2i(70, 109), "you can walk to the ship from Hearthmoor")
	for i in 9: await t.talk("marl", {"a story": 1})
	t.check(int(Game.flags.marl_tale) == 1, "she has a story for every trip")
	p.teleport(k.at(20, 72))
	for q: Array in [[66, 62, "the palace square"], [115, 86, "the Long Halt"], [142, 103, "the White Acre"], [98, 17, "the canyon"], [130, 139, "the road to the south"], [63, 112, "the Dust Ring"]]:
		var way: Array = w.find_path(k.at(20, 72), k.at(q[0], q[1]))
		t.check(not way.is_empty() and way.back() == k.at(q[0], q[1]), "you can walk from the harbour to %s" % q[2])
	var over: Array = w.find_path(k.at(115, 86), k.at(158, 64))
	t.check(over.is_empty() or over.back() != k.at(158, 64), "nobody gets over the dunes without a camel")

static func _supper(k: Pack, t: Node, w: World, p: Player) -> void:
	k.act(_obj("palace_well"), "Climb-down")
	await t.talk("dosh", {"find out who": 1})
	t.check(Quest.at("supper", 1), "Steward Dosh has a problem with supper")
	k._table()
	t.check(Quest.at("supper", 2), "there are notes under the plate")
	Game.inv.fill(null)
	k._table()
	t.check(Quest.at("supper", 2), "no fish, no supper")
	Game.give("trout")
	k._lay([1, 0, 2, 3, 4])
	t.check(Quest.at("supper", 2) and Game.has("trout"), "a badly laid table isn't his table")
	# The three notes allow exactly one way to lay it: spoon 0, napkin 1, plate 2, knife 3, cup 4.
	var ways := 0
	for n in 3125:
		var a: Array = []
		var q := n
		for i in 5: a.append(q % 5); q /= 5
		if a.any(func(v: int) -> bool: return a.count(v) > 1): continue
		if a[4] == 4 and absi(a.find(3) - 4) == 1 and a[2] == 2 and absi(a.find(0) - a.find(3)) == a.filter(func(v: int) -> bool: return v != 3).map(func(v: int) -> int: return absi(a.find(v) - a.find(3))).max(): ways += 1
	t.check(ways == 1, "the notes allow one way to lay the table, found %d" % ways)
	k._lay([0, 1, 2, 3, 4])
	await _flush(t)
	t.check(Quest.at("supper", 3) and not Game.has("trout") and not Scene.playing, "midnight comes and goes")
	t.check(not w.npcs.any(func(n: Npc) -> bool: return n.id == "sands_nine" and n.temp), "the actor has left the stage")
	Actions.perform(_obj("palace_well"), "Climb-down")
	t.check(p.tile.y >= MapData.SURFACE_H, "the well leads down")
	await t.talk("sands_nine", {})
	t.check(Quest.at("supper", 4), "Nine explains, in capitals")
	k._slot("Go-through")
	t.check(p.tile.y >= MapData.SURFACE_H, "the stone door is shut")
	await t.talk("dosh", {})
	t.check(Quest.done("supper") and Game.has("tagine_pot"), "Supper for Nobody is finished")
	w.refresh_conditions()
	t.check(_obj("kitchen_chest").visible, "there's a shelf in the pantry")

static func _camel(k: Pack, t: Node, w: World, p: Player) -> void:
	await t.talk("regent", {"take it to her": 1})
	t.check(Quest.at("camel", 1) and Game.has("clay_ticket"), "the Regent hands over the ticket")
	Game.remove_item("clay_ticket")
	await t.talk("regent", {})
	t.check(Game.has("clay_ticket"), "a lost ticket can be had again")
	await t.talk("sool", {})
	t.check(Quest.at("camel", 2), "Dagmar Sool knows a camel")
	Game.give("leather", 3); Game.give("thread", 3); Game.give("needle")
	Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "waterskin")[0], 3)
	t.ticks(12)
	t.check(Game.count("waterskin") == 3, "three waterskins, sewn")
	k.act(_obj("sands_well"), "Fill")
	t.check(Game.count("waterskin_full") == 3, "and filled at a well")
	await t.talk("sool", {})
	t.check(Quest.at("camel", 3) and not Game.has("waterskin_full"), "Dagmar takes the water")
	p.teleport(k.at(k.Map.CAIRNS[0][0], k.Map.CAIRNS[0][1] + 1))
	t.ticks(3)
	t.check(is_instance_valid(k._regret), "Regret comes along")
	k._cairn(_obj("dune_cairn", 2))
	t.check(k.flag("camel_at") == 0, "the cairns are taken in order")
	# Each answer follows the rule that Dagmar gives.
	for i in 5:
		p.teleport(k.at(k.Map.CAIRNS[i][0], k.Map.CAIRNS[i][1] + 1))
		var way: Array = w.find_path(k.at(k.Map.CAIRNS[0][0], k.Map.CAIRNS[0][1] + 1), p.tile)
		t.check(i == 0 or not way.is_empty() and way.back() == p.tile, "cairn %d can be walked to" % (i + 1))
		if i == 1:
			Game.hud.auto_choose = 2
			k._cairn(_obj("dune_cairn", i))
			t.check(k.flag("camel_at") == 0 and p.tile == k.at(k.Map.CAIRNS[0][0], k.Map.CAIRNS[0][1] + 1), "the wrong way leads back to the start")
			Game.hud.auto_choose = k.READING[0][1]
			k._cairn(_obj("dune_cairn", 0))
		Game.hud.auto_choose = k.READING[i][1]
		k._cairn(_obj("dune_cairn", i))
	Game.hud.auto_choose = -1
	t.check(k._ambush.size() == 3 and Quest.at("camel", 3), "raiders wait at the far side")
	p.teleport(k.at(66, 62))
	t.ticks(2)
	t.check(k._ambush.is_empty(), "they don't follow you home")
	p.teleport(k.at(k.Map.CAIRNS[4][0], k.Map.CAIRNS[4][1] + 1))
	Game.hud.auto_choose = k.READING[4][1]
	k._cairn(_obj("dune_cairn", 4))
	Game.hud.auto_choose = -1
	_armour()
	t.until(func() -> bool:
		Game.hp = Game.max_hp()
		if p.target == null and not k._ambush.is_empty(): p.interact(k._ambush[0], "Attack")
		return Quest.at("camel", 4), 900)
	t.check(Quest.at("camel", 4), "three raiders fall over")
	var on: Array = w.find_path(k.at(145, 55), k.at(158, 64))
	t.check(not on.is_empty() and on.back() == k.at(158, 64), "the way to the dig is open")
	await t.talk("sprake", {})
	t.check(Quest.at("camel", 5), "Dr. Sprake reads the ticket")
	await t.talk("regent", {})
	t.check(Quest.done("camel"), "The Camel Is Never Wrong is finished")
	for s: String in DB.TRAVEL.caravan.stops: t.check(Travel.go("caravan", s) and not w.is_blocked(p.tile), "a camel goes to " + s)

static func _sunset(k: Pack, t: Node, w: World, p: Player) -> void:
	await t.talk("sprake", {"Where do we look": 1})
	t.check(Quest.at("sunset", 1), "Dr. Sprake has found a door")
	k.act(_obj("gnomon_plate"), "Read")
	k.act(_obj("gate_rule"), "Read")
	k.act(w.object_at(k.at(47, 84)), "Read")
	t.check(k.flag("sunset_know") == 7, "three old stones know which night it was")
	await t.talk("quarter", {})
	Game.hud.auto_choose = 2
	k._shelf()
	t.check(Quest.at("sunset", 1), "the wrong night was a quiet one")
	Game.hud.auto_choose = -1
	k._shelf()
	Game.hud.advance(1); Game.hud.advance(2); Game.hud.advance(2)
	t.check(Quest.at("sunset", 2) and Game.has("night_page"), "the twelfth year, the month of Dust, sunset")
	await t.talk("sprake", {})
	t.check(Quest.at("sunset", 3), "he was one minute late")
	Game.give("silver_bar", 3)
	await t.talk("sprake", {})
	t.check(Quest.at("sunset", 4) and not Game.has("silver_bar"), "the mirrors are bright again")
	k._tomb("Enter")
	t.check(p.tile.y < MapData.SURFACE_H, "the door opens in the morning")
	t.check(not k.Light.lit(), "the light doesn't reach it at first")
	var good: Array = []
	for bits in 64:
		Game.flags["sands_mirrors"] = bits
		if k.Light.lit(): good.append(bits)
	t.check(good.size() > 0 and good.size() <= 4, "a few ways to set the mirrors work: %s" % [good])
	Game.flags["sands_mirrors"] = 51
	var turns := 0
	for i in 6:
		if ((51 ^ int(good[0])) & (1 << i)) == 0: continue
		k._mirror(_obj("sun_mirror", i))
		turns += 1
	t.check(Quest.at("sunset", 5), "after %d turns it's morning" % turns)
	await t.talk("sprake", {})
	t.check(Quest.done("sunset"), "Not After Sunset is finished")
	p.teleport(k.at(174, 45))
	k._tomb("Enter")
	t.check(p.tile.y >= MapData.SURFACE_H and w.map.zone_at(p.tile).name == "The Waiting City", "and the tomb is open")
	Actions.perform(_obj("tomb_steps"), "Climb-up")
	t.check(p.tile.y < MapData.SURFACE_H and not w.is_blocked(p.tile), "the steps lead back up")
	k._slot("Go-through")
	t.check(w.map.zone_at(p.tile).get("name", "") == "The Waiting City", "there's a short cut from the palace")

static func _latecomer(k: Pack, t: Node, w: World, p: Player) -> void:
	var inside: Vector2i = k.Temper.hall().position + Vector2i(11, 11)
	var hall: Vector2i = k.Temper.hall().position + Vector2i(9, 41)
	Game.quests.erase("latecomer")
	w.refresh_conditions()
	Game.inv.fill(null)
	await t.talk("regent", {"bring him back": 1})
	t.check(Quest.at("latecomer", 1) and Game.has("clay_ticket"), "the Regent wants to go home")
	var way: Array = w.find_path(hall, inside)
	t.check(way.is_empty() or way.back() != inside, "nobody gets past the rope")
	await t.talk("clerk_hours", {})
	await t.talk("clerk_names", {"same thing": 1})
	t.check(k.flag("sands_stamps") == 0, "every desk wants another desk")
	k.act(_obj("queue_rules"), "Read")
	await t.talk("clerk_names", {"Rule three": 1})
	t.check(k.flag("sands_stamps") == 0, "the queue doesn't start at a wall")
	await t.talk("clerk_hours", {"Rule three": 1})
	await t.talk("clerk_names", {})
	await t.talk("clerk_reasons", {"urgent": 1})
	t.check(k.flag("sands_stamps") == 3, "a mood isn't a reason")
	await t.talk("clerk_reasons", {"morning": 1})
	t.check(Quest.at("latecomer", 2) and Game.has("stamped_ticket"), "three stamps")
	way = w.find_path(hall, inside)
	t.check(not way.is_empty() and way.back() == inside, "the rope comes down")
	t.check(not Actions.can_make(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "sunbaked_helm")[0]), "no royal clay yet")
	p.teleport(inside)
	await t.talk("old_king", {})
	t.check(Quest.at("latecomer", 3) and k.Temper.here(), "his temper stands up")
	p.teleport(k.at(66, 62))
	t.ticks(2)
	t.check(not is_instance_valid(k.Temper.foe), "leaving makes it sit down again")
	# A fair fight, at level 75 in good armour, with and without stepping off the marks, and with four buckets of water.
	for how: Array in [[true, 0], [false, 0], [true, 4]]:
		_level(75)
		Game.quests["latecomer"] = 3
		_armour()
		Game.inv.fill(null)
		if how[1] > 0: Game.give("bucket_water", how[1])
		p.teleport(inside)
		k._seat("Disturb")
		t.check(k.Temper.here(), "the chair can be disturbed")
		var lost := [0]
		var ticks := [0]
		Game.hp = Game.max_hp()
		t.until(func() -> bool:
			ticks[0] += 1
			lost[0] += Game.max_hp() - Game.hp
			Game.hp = Game.max_hp()
			var m: Npc = k.Temper.foe
			if not is_instance_valid(m) or m.dead: return true
			if Game.has("bucket_water") and k.Temper._wet == 0: k.use_on(m, "bucket_water", 0)
			var bad := {}
			for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
			if how[0] and bad.has(p.tile):
				var best := p.tile
				for z in range(-4, 5): for x in range(-4, 5):
					var q := p.tile + Vector2i(x, z)
					if not bad.has(q) and not w.is_blocked(q) and (best == p.tile or Vector2(q - p.tile).length() < Vector2(best - p.tile).length()): best = q
				if best != p.tile: p.walk_to(best)
			elif p.target == null and p.path.is_empty(): p.interact(m, "Attack")
			return false, 1500)
		print("    The King's Temper, level 75, %s the marks, %d buckets: %d damage in %d seconds, touched by a hand: %s" % ["stepping off" if how[0] else "standing in", how[1], lost[0], int(ticks[0] * 0.6), k.Temper.touched])
		t.check(Quest.at("latecomer", 4), "the King's Temper can be beaten")
		t.ticks(14)
	await t.talk("old_king", {"Four hundred": 1})
	t.check(k.flag("king_told") == 2, "he asks how late he is")
	Game.inv.fill(null)
	Game.hud.auto_choose = 0
	k._rule()
	t.check(Quest.at("latecomer", 4), "the rule needs a chisel")
	Game.give("chisel")
	k._rule()
	Game.hud.auto_choose = -1
	t.check(Quest.at("latecomer", 5) and k.flag("sands_rule") == 1, "NOT EVEN MICE")
	p.teleport(inside)
	await t.talk("old_king", {})
	await _flush(t, 160)
	t.check(Quest.done("latecomer") and not Scene.playing, "the King comes home")
	t.check(w.npcs.any(func(n: Npc) -> bool: return n.id == "king_ghost" and n.present() and not n.temp), "he's at his supper")
	await t.talk("king_ghost", {})
	Game.hud.close_windows()
	p.teleport(inside)
	k._seat("Disturb")
	t.check(k.Temper.here(), "his temper can be disturbed again, for sport")
	k.Temper.dismiss()
	Game.xp.magic = float(DB.xp_for(60))
	t.check(DB.spell("tamarisk_tele").quest == "latecomer" and not w.is_blocked(Vector2i(DB.spell("tamarisk_tele").to[0], DB.spell("tamarisk_tele").to[1])), "the teleport lands in the square")

static func _level(n: int) -> void:
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(n))
	Game.hp = Game.max_hp()
	Game.stats_changed.emit()

static func _gather(k: Pack, t: Node, w: World, p: Player) -> void:
	_level(75)
	for q: Array in [["fish_dune", "Spear", "raw_sand_carp"], ["fish_noon", "Noon-line", "raw_noonfish"], ["tamarisk", "Chop down", "tamarisk_logs"], ["rock_desert_salt", "Mine", "desert_salt"], ["rock_turquoise", "Mine", "turquoise"], ["rock_fine_clay", "Mine", "fine_clay"], ["date_palm", "Pick-dates", "dates"]]:
		Game.inv.fill(null)
		Game.equip.clear()
		for i: String in ["harpoon", "fishing_rod", "sunsteel_axe", "sunsteel_pickaxe"]: Game.give(i)
		Game.give("fishing_bait", 60)
		var o := _obj(q[0])
		t.near(o)
		p.interact(o, q[1])
		t.until(func() -> bool: return Game.has(q[2]), 500)
		t.check(Game.has(q[2]), "%s gives %s" % [q[0], q[2]])
		p.stop()
	# A whole dinner, from the desert to the table.
	Game.inv.fill(null)
	for i: String in ["sand_carp", "onion", "desert_salt", "cardamom", "tagine_pot"]: Game.give(i)
	var tag: Dictionary = DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "royal_tagine")[0]
	var range_ := _obj("range")
	t.near(range_)
	for i in 8:
		if Game.has("royal_tagine"): break
		for q: String in ["sand_carp", "onion", "desert_salt", "cardamom"]: if not Game.has(q): Game.give(q)
		Actions.produce(tag, 1, range_)
		t.ticks(6)
	t.check(Game.has("royal_tagine") and Game.has("tagine_pot"), "the King's own recipe works")
	Game.inv.fill(null)
	Game.give("ranging_potion_3"); Game.give("scorpion_sting", 2)
	Actions.produce(DB.recipes_for_items("ranging_potion_3", "scorpion_sting")[0], 1)
	t.ticks(6)
	var before := Game.cur("ranged")
	Actions.drink(t.slot("greater_ranging_potion_3"), DB.items["greater_ranging_potion_3"])
	t.check(Game.cur("ranged") - before == 5 + 11, "a greater archer's draught gives %d levels" % (Game.cur("ranged") - before))
	Game.inv.fill(null)
	Game.energy = 10.0
	p.eat_cd = 0
	Game.give("cardamom_coffee")
	k.item_act("cardamom_coffee", t.slot("cardamom_coffee"), "Drink")
	t.check(Game.energy == 50.0 and not Game.has("cardamom_coffee"), "coffee wakes your legs up")
	p.eat_cd = 0
	Game.give("waterskin_full")
	k.item_act("waterskin_full", t.slot("waterskin_full"), "Drink")
	t.check(Game.energy == 65.0 and Game.has("waterskin"), "water helps, and leaves the skin")
	Game.inv.fill(null)
	Game.equip.clear()

static func _races(k: Pack, t: Node, _w: World, p: Player) -> void:
	_level(70)
	Game.inv.fill(null)
	p.teleport(k.at(63, 111))
	t.check(not k.Race.begin(0), "a race costs coins")
	Game.give("coins", 5000)
	var wins := [0, 0, 0]
	for cup in 3:
		for i in 6:
			var xp: float = Game.xp.agility
			t.check(k.Race.begin(cup), "race %d of the cup %d starts" % [i, cup])
			var n := 0
			while k.Race.racing() and n < 400:
				n += 1
				var now: Dictionary = k.Race.now
				var way: Array = now.lanes[0]
				now.urge = not k.Race.corner(way[k.Race._index(0) % way.size()], 0) and float(now.temper) < 88.0
				t.ticks(1)
			if i == 0: print("    ", k.Race.CUPS[cup][0], ": ", int(n * 0.6), " seconds, ", int(Game.xp.agility - xp), " XP")
			t.check(not k.Race.racing() and Game.xp.agility > xp and p.busy == 0, "it ends, with experience")
		wins[cup] = int(Game.record.get("race", {}).get("camel_win", 0)) - (wins[0] + wins[1] if cup == 2 else (wins[0] if cup == 1 else 0))
	print("    races won by somebody careful, out of 6: ", wins)
	t.check(wins[0] >= 4 and Game.has("rosette"), "a careful rider wins the Dust Cup")
	# Whoever only shouts at her comes last.
	k.Race.begin(0)
	while k.Race.racing(): k.Race.now.urge = true; t.ticks(1)
	t.check(int(Game.record.race.get("camel_win", 0)) == wins[0] + wins[1] + wins[2], "shouting at a camel doesn't win races")
	k.Race.begin(0)
	t.ticks(12)
	Game.give("camel_treat")
	var treats := Game.count("camel_treat")
	k.Race.now.temper = 80.0
	k.Race.treat()
	t.check(float(k.Race.now.temper) == 0.0 and Game.count("camel_treat") == treats - 1, "a treat calms her")
	k.Race._stop()
	Game.give("rosette", 45)
	Game.hud.auto_choose = 1
	k.Race.shop()
	Game.hud.auto_choose = -1
	t.check(Game.has("racing_cape"), "rosettes buy racing silks")
	await _flush(t, 2)

static func _dig(k: Pack, t: Node, w: World, p: Player) -> void:
	Game.inv.fill(null)
	Game.give("spade")
	var o := _obj("dig_spot")
	t.near(o)
	for i in 20:
		p.interact(o, "Sift")
		t.until(func() -> bool: return o.depleted, 60)
		t.until(func() -> bool: return not o.depleted, 60)
	t.check(int(Game.record.get("search", {}).get("dig", 0)) >= 18, "the dig gives things up")
	for s: String in ["sherd_a", "sherd_b", "sherd_c"]: Game.give(s, 2)
	Game.give("teaspoon", 15)
	var xp: float = Game.xp.crafting
	await t.talk("sprake", {})
	t.check(Game.xp.crafting > xp and Game.has("dig_hat") and not Game.has("teaspoon"), "sherds make jars, and teaspoons make friends")
	Game.give("clay_jar", 3)
	var c := Game.count("coins")
	await t.talk("kesh", {"old jars": 1, "Sell him": 1})
	t.check(Game.count("coins") == c + 330, "Kesh buys antiques")

static func _perks(k: Pack, t: Node) -> void:
	for tier: String in ["easy", "medium", "hard"]: Game.goals["claim_sands_" + tier] = true
	k.noted("diary", "sands_easy", 1)
	Game.inv.fill(null)
	t.check(Travel.go("ship", "saltwhistle") and Travel.go("ship", "tamarisk"), "after the easy tasks the ship costs nothing")
	for tier: String in ["easy", "medium", "hard"]: Game.goals.erase("claim_sands_" + tier)
	k._fares()
	t.check(not Travel.go("ship", "saltwhistle"), "and before them it doesn't")
	# No line is too long to read, and everybody who should talk does.
	for id: String in ["bassa", "zaffer", "fig", "oum", "hamm", "dray", "tibb", "wadi", "harbourmaster", "noon", "brine", "halfpenny", "gate_guard", "digger", "sands_folk", "sands_merchant", "sands_noble", "pock", "regret"]: await t.talk(id, {})
