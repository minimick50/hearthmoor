extends RefCounted
## Plays the Sallowfen from start to finish.

static func _obj(id: String) -> WorldObject:
	for o in Game.world.objects: if o.id == id: return o
	return null

static func run(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(75)
	w.refresh_conditions()
	var out: Array = w.find_path(k.at(84, 1), k.at(48, 35))
	t.check(out.is_empty() or out.back() != k.at(48, 35), "nobody gets into the fen before the boards are mended")
	await t.talk("corwin", {"help you mend": 1})
	t.check(not Quest.started("gap"), "the Low Road comes first")
	Game.quests["low_road"] = 100
	Game.flags["candle_gate"] = true
	w.refresh_conditions()
	await t.talk("corwin", {"help you mend": 1})
	Game.give("oak_plank", 12); Game.give("nails", 24)
	await t.talk("corwin", {})
	t.check(Quest.at("gap", 2) and not Game.has("oak_plank"), "Corwin takes twelve planks")
	# The rule he gives allows exactly one way over.
	var ways := 0
	for n in 729:
		var a: Array = []
		var q := n
		for i in 6: a.append(q % 3); q /= 3
		var ok := true
		for i in 6:
			var g: Array = k.GROUND[i]
			var here: String = g[a[i]]
			var near: bool = (a[i] > 0 and g[a[i] - 1] == "rushes") or (a[i] < 2 and g[a[i] + 1] == "rushes")
			if here == "cotton" or (here == "moss" and not near) or (i > 0 and absi(a[i] - a[i - 1]) > 1): ok = false
		if ok: ways += 1
		if a == k.WAY: t.check(ok, "the right way follows the rule")
	print("    ways over the bog that follow the rule: ", ways)
	Game.hud.auto_choose = 0
	k._gap()
	t.check(Quest.at("gap", 2), "cotton drowns")
	Game.hud.auto_choose = -1
	k._step(6)
	t.check(Quest.done("gap") and not w.is_blocked(k.at(84, 7)), "the boards are mended")
	var way: Array = w.find_path(k.city_road(), k.at(48, 35))
	t.check(not way.is_empty() and way.back() == k.at(48, 35), "you can walk from Tallowgate to Stiltwick")
	for s: String in DB.TRAVEL.punt.stops: t.check(Travel.go("punt", s) and not w.is_blocked(p.tile), "a punt goes to " + s)
	# The Witch Is Not In
	await t.talk("hesper_frog", {"turn you back": 1, "I know which": 1, "Red: spider": 1})
	t.check(Quest.at("witch", 1), "the wrong jars go grey")
	await t.talk("hesper_frog", {"red jar": 1, "with legs": 1, "I know which": 1, "Red: cranberry": 1, "Green: mossleaf": 1, "White: goose": 1})
	t.check(Quest.done("witch") and t.npc("hesper").present(), "Hesper is in")
	# Gathering
	for q: Array in [["fish_eel", "Trap-eels", "raw_eel", "fishing"], ["fish_pike", "Cast-line", "raw_pike", "fishing"], ["bog_oak", "Chop down", "bog_oak_logs", "woodcutting"]]:
		Game.inv.fill(null)
		for i: String in ["lobster_pot", "fly_rod", "sunsteel_axe"]: Game.give(i)
		Game.give("feather", 50)
		var o := _obj(q[0])
		p.teleport(k.at(60, 81))
		p.interact(o, q[1])
		t.until(func() -> bool: return Game.has(q[2]), 400)
		t.check(Game.has(q[2]), "%s gives %s" % [q[0], q[2]])
	p.stop()
	Game.inv.fill(null)
	Game.give("attack_potion_3"); Game.give("hag_hair", 2)
	Actions.produce(DB.recipes_for_items("attack_potion_3", "hag_hair")[0], 1)
	t.ticks(6)
	t.check(Game.has("greater_attack_potion_3"), "mix a greater swordplay draught")
	var before := Game.cur("attack")
	Actions.drink(t.slot("greater_attack_potion_3"), DB.items["greater_attack_potion_3"])
	t.check(Game.cur("attack") - before == 5 + 11 and Game.has("greater_attack_potion_2"), "it gives %d levels" % (Game.cur("attack") - before))
	# Old Maud
	Game.quests["king"] = 100; Game.quests["notches"] = 100; Game.quests["ledger"] = 100; Game.quests["rats"] = 100; Game.quests["crumb"] = 100; Game.quests["cake"] = 100; Game.quests["night"] = 100
	await t.talk("sedge", {"stay the night": 1})
	t.check(Quest.at("bell", 1), "Granny Sedge asks for help, with %d points" % Game.quest_points())
	Game.give("copper_ore", 4); Game.give("tin_ore", 4); Game.give("bell_shard")
	for s: String in ["smithing", "crafting"]: Game.xp[s] = float(DB.xp_for(99))
	var bar: Dictionary = DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "bellmetal_bar")[0]
	Actions.produce(bar, 1)
	t.ticks(8)
	t.check(not Game.has("bellmetal_bar"), "bellmetal is a secret until the quest is done")
	Game.inv.fill(null)
	Game.give("candle", 2)
	await t.talk("sedge", {})
	t.check(Quest.at("bell", 2), "a night in Stiltwick")
	for i in [1, 2, 3]: k._diary(i)
	t.check(Quest.at("bell", 3), "three parts of a diary")
	await t.talk("tam", {})
	t.check(Quest.at("bell", 4), "Tam knows the rhyme")
	var pit: Rect2i = k._pit()
	p.teleport(pit.position + Vector2i(13, 21))
	k._ring([0, 1, 2, 0, 3])
	t.check(not is_instance_valid(k._maud), "forwards does nothing")
	Game.equip = {"weapon": {"id": "sunsteel_sword", "qty": 1}, "body": {"id": "sunsteel_platebody", "qty": 1}, "legs": {"id": "sunsteel_platelegs", "qty": 1}, "head": {"id": "sunsteel_helm", "qty": 1}, "shield": {"id": "sunsteel_shield", "qty": 1}}
	k._ring(k.PEAL.duplicate())
	t.check(is_instance_valid(k._maud), "backwards brings her up")
	p.teleport(Vector2i(63, 65))
	t.ticks(2)
	t.check(not is_instance_valid(k._maud), "leaving sends her back down")
	# A fair fight: somebody at level 75 in good armour, who does or does not step off the marks.
	for dodge: bool in [true, false]:
		if dodge: Quest.to("bell", 4)
		Game.quests["bell"] = 4
		p.teleport(pit.position + Vector2i(13, 20))
		k._ring(k.PEAL.duplicate())
		var lost := [0]
		var ticks := [0]
		Game.hp = Game.max_hp()
		t.until(func() -> bool:
			ticks[0] += 1
			lost[0] += Game.max_hp() - Game.hp
			Game.hp = Game.max_hp()
			var m: Npc = k._maud
			if not is_instance_valid(m) or m.dead: return true
			var bad := {}
			for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
			if dodge and bad.has(p.tile):
				var best := p.tile
				for z in range(-4, 5): for x in range(-4, 5):
					var q := p.tile + Vector2i(x, z)
					if not bad.has(q) and not w.is_blocked(q) and (best == p.tile or Vector2(q - p.tile).length() < Vector2(best - p.tile).length()): best = q
				if best != p.tile: p.walk_to(best)
			elif p.target == null and p.path.is_empty(): p.interact(m, "Attack")
			return false, 1500)
		print("    Old Maud, level 75, %s the rings: %d damage in %d seconds" % ["stepping off" if dodge else "standing in", lost[0], int(ticks[0] * 0.6)])
		t.check(Quest.at("bell", 5), "Old Maud can be beaten")
		t.ticks(14)
	await t.talk("sedge", {"ordinary bell": 1})
	t.check(Quest.done("bell") and k.flag("maud_hung") == 1, "Granny Sedge did wonder about the damp")
	Game.inv.fill(null)
	Game.give("copper_ore", 4); Game.give("tin_ore", 4); Game.give("bell_shard")
	Actions.produce(bar, 1)
	t.ticks(8)
	t.check(Game.has("bellmetal_bar"), "and now bellmetal can be made")
	Game.equip.clear()
