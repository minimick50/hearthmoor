extends RefCounted
## The Hearth, from cold ashes to a copper roof.

static func _obj(id: String) -> WorldObject:
	for o in Game.world.objects: if o.id == id: return o
	return null

static func run(t: Node, k: Pack) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(5)
	k.started()
	var hub := Vector2i(63, 65)
	await k.arrive()
	t.check(not Scene.playing and p.tile == Vector2i(60, 63) and Game.hud.fader.color.a == 0.0, "somebody comes up the road")
	# ---------------- Keeping the Fire
	Game.add_xp("mining", 10.0)
	t.check(int(Hearth.all().day.mining) == 1 and Hearth.warmth() == 0.0, "the ashes keep count, but do not burn")
	for i in 9: Game.add_xp("mining", 1.0)
	Hearth.all().date = Hearth.today() - 1
	Game.add_xp("fishing", 1.0)
	t.check(int(Hearth.all().ever.mining) == 10, "and they still have it the day after")
	t.near(k.hearth())
	t.check(k.hearth().options() == ["Look-at"] and k.hearth().model_id == "ha_cold", "it is out")
	await t.talk("ha_wilf", {"something to burn": 1})
	t.check(Quest.at("keeping", 1), "Wilf is given a hand")
	await t.talk("ha_wilf", {})
	t.check(Quest.at("keeping", 1), "but he wants to hear about something")
	for s: String in ["mining", "cooking", "attack"]: for i in 10: Game.add_xp(s, 1.0)
	await t.talk("ha_wilf", {})
	t.check(Quest.at("keeping", 2) and "Light" in k.hearth().options(), "three things are enough")
	Game.give("tinderbox")
	t.near(k.hearth())
	k.act(k.hearth(), "Light"); t.ticks(6)
	t.check(Quest.at("keeping", 2), "it wants a log")
	Game.give("oak_logs")
	k.act(k.hearth(), "Light"); t.ticks(6)
	t.check(Quest.done("keeping") and Hearth.lit() and Hearth.step() == 1 and k.hearth().model_id == "ha_1", "and then it burns, for the first time in eighty years")
	t.check(Hearth.owed() == 1, "the town would like to make something")
	# ---------------- what feeds it
	var was := Hearth.warmth()
	for i in 200: Game.add_xp("fishing", 1.0)
	var same := Hearth.warmth() - was
	was = Hearth.warmth()
	for s: String in ["fletching", "crafting", "smithing", "hunter", "farming"]: for i in 40: Game.add_xp(s, 1.0)
	t.check(Hearth.warmth() - was > same * 1.8, "a change feeds it better than more of the same: %.0f against %.0f" % [Hearth.warmth() - was, same])
	was = Hearth.warmth()
	Game.add_xp("hitpoints", 1.0)
	t.check(Hearth.warmth() == was, "being hurt is not a skill")
	# ---------------- making things
	t.check(Hearth.offers() == ["table", "lamps", "beds"], "three things to choose from")
	t.check(not Hearth.begin("hood") and Hearth.begin("table"), "one of them is begun")
	var site: WorldObject = k._thing("table")
	t.check(site.visible and site.model_id == "ha_site" and w.is_blocked(site.tile), "and there is a building site")
	Game.inv.fill(null)
	Game.give("normal_plank", 1); Game.give("oak_plank", 1); Game.give("steel_platebody", 1)
	t.near(site)
	k.act(site, "Give")
	t.check(Hearth.short("plank") == 6 and Game.has("steel_platebody"), "planks go in, and nothing else")
	for i in 6: Game.give("normal_plank")
	for i in 12: Game.give("bread")
	k.act(site, "Give")
	t.check(Hearth.has("table") and Game.count("bread") == 2 and Hearth.site() == "" and site.model_id == "ha_table", "it is finished, and the rest is still yours")
	Game.hp = 1; Game.energy = 5.0
	k.act(site, "Eat")
	t.check(Game.hp == Game.max_hp() and Game.energy == 100.0, "a good meal")
	Game.hp = 1
	k.act(site, "Eat")
	t.check(Game.hp == 1, "once a day")
	Game.clock += Hours.LONG
	k.act(site, "Eat")
	t.check(Game.hp > 1, "and again the next day: %d, %s, day %d, dying %s" % [Game.hp, Hearth.all().once, Hearth.today(), p.dying])
	# ---------------- sitting by it
	k.act(k.hearth(), "Sit-by"); t.ticks(3); p.stop()
	var fav: Array = Hearth.favoured().duplicate()
	t.check(fav.size() == 3 and not "fishing" in fav, "it favours three neglected skills: %s" % [fav])
	var had := float(Game.xp[fav[0]])
	Game.add_xp(fav[0], 100.0)
	t.check(is_equal_approx(float(Game.xp[fav[0]]) - had, 125.0), "which are learned faster")
	t.check(not Hearth.sit(), "once a day as well")
	Game.clock += Hours.LONG + 1.0
	t.check(Hearth.favoured().is_empty() and Hearth.sit() and not Hearth.favoured().any(func(s: String) -> bool: return s in fav), "the next day it is something else")
	# ---------------- everything
	Game.xp = Game.xp.duplicate()
	var paid := false
	for i in 40:
		Hearth.warm(400.0)
		if Hearth.owed() > 0 and Hearth.site() == "" and not Hearth.offers().is_empty(): Hearth.begin(Hearth.offers()[-1])
		if Hearth.site() != "":
			Game.inv.fill(null)
			Game.give("coins", Hearth.price() - 1)
			if not paid: t.check(not Hearth.pay(), "it has to be paid for in full"); paid = true
			Game.give("coins", 1)
			t.check(Hearth.pay(), "paid for")
	t.check(Hearth.all().made.size() == Hearth.MAKE.size() and Hearth.owed() == 0 and Hearth.offers().is_empty(), "everything gets made: %d" % Hearth.all().made.size())
	t.check(int(Hearth.all().gifts) > 0 and Game.bank.size() + Game.inv.filter(func(i) -> bool: return i != null).size() > 0, "and after that there are presents")
	t.check(k.hearth().model_id in ["ha_4", "ha_3"], "with a roof on")
	# Everybody can still get everywhere.
	for m: String in k.PLACES:
		var o: WorldObject = k._thing(m)
		t.check(o.visible and o.model_id == k.PLACES[m][2], "%s is there" % m)
		if o.def.free: continue
		var path := w.path_to_entity(hub, o, 1)
		t.check(not path.is_empty() and o.beside(path[-1]) or o.beside(hub), "and can be reached: %s" % m)
	# Somebody who was standing there when it went up takes a step to the side.
	var oven: WorldObject = k._thing("oven")
	var by: Npc = t.npc("ha_wilf"); var was_at := by.tile; var from := by.spawn
	Hearth.all().made.erase("oven"); k.dress()
	by.place(oven.tile); p.place(oven.tile); by.spawn = oven.tile + Vector2i(1, 0)
	Hearth.all().made.append("oven"); k.dress()
	t.check(oven.visible and by.tile != oven.tile and not w.is_blocked(by.tile) and not w.is_blocked(p.tile) and w.is_blocked(oven.tile), "nobody is walled in by the oven")
	# And the same for things that come and go by themselves, such as the beehive.
	var hive: WorldObject = null
	for o in w.objects: if o.id == "ha_hive": hive = o
	Hearth.all().made.erase("beds"); k.dress()
	by.place(hive.tile); p.place(hive.tile)
	t.check(not hive.visible and not w.is_blocked(hive.tile), "no beds, no bees")
	Hearth.all().made.append("beds"); k.dress()
	t.check(hive.visible and w.is_blocked(hive.tile) and by.tile != hive.tile and not w.is_blocked(by.tile) and not w.is_blocked(p.tile), "nor by the bees")
	by.spawn = from; by.place(was_at)
	for n in w.npcs:
		if not Hearth.in_town(n.tile) or k.PLAYERS.has(n.id): continue
		if n.id == "ha_ned" or n.max_hp <= 0 and n.present(): t.check(not w.is_blocked(n.tile), "%s is not built into anything" % n.def.name)
	for q: Array in [["bank", 51, 55], ["bakery", 76, 56], ["smithy", 51, 68], ["shop", 76, 68], ["chapel", 62, 50], ["tower", 60, 76], ["tannery", 68, 76], ["herbs", 50, 77], ["archers", 76, 48], ["Rhea", 50, 47], ["west", 40, 62], ["south", 63, 84], ["east", 92, 62]]:
		var way := w.find_path(hub, Vector2i(q[1], q[2]))
		t.check(not way.is_empty() and way[-1] == Vector2i(q[1], q[2]), "the way to the %s is open" % q[0])
	var ring := w.find_path(hub, Vector2i(70, 49))
	t.check(not ring.is_empty() and ring[-1] == Vector2i(70, 49), "and into the practice ring")
	# ---------------- what they are good for
	for m: String in ["beds", "tree"]:
		Game.inv.fill(null)
		k.act(k._thing(m), k.PLACES[m][3][0])
		t.check(Hearth.used(m), "%s can be used" % m)
	t.check(int(Game.flags.get("lucky", 0)) == 1, "a wish")
	for lv: int in [1, 30, 100]:
		Game.xp.farming = float(DB.xp_for(lv))
		t.check(k._bunch().all(func(i: Array) -> bool: return DB.items.has(i[0])), "there is something to pick at level %d" % lv)
	p.teleport(hub); Game.energy = 50.0; Game.running = true
	p.walk_to(Vector2i(56, 62)); t.ticks(4)
	t.check(Game.energy >= 50.0, "running costs nothing by lantern light")
	t.check(Actions._care(k._thing("oven")) == 0.0, "nothing burns in the town oven")
	Game.inv.fill(null)
	Game.give("steel_sword")
	t.check(not HearthView.finds(DB.worth("steel_sword")).is_empty(), "there is always something on the shelf")
	Game.hud.auto_choose = 0
	k.act(k._thing("swap"), "Swap")
	t.check(not Game.has("steel_sword") and Game.free_slots() == Game.INV_SIZE - 1, "leave one, take one")
	Game.hud.auto_choose = 3
	k.act(k._thing("clock"), "Wait")
	for i in 6: await Game.hud.get_tree().process_frame
	t.check(absf(Hours.now() - 0.60) < 0.01 and k.evening(), "you can wait for dusk")
	Game.hud.auto_choose = -1
	k._tray = -1; k._pedlar()
	t.check(DB.SHOPS.ha_pedlar.stock.size() == 10, "the pedlar has ten things")
	for id: String in k.FOLK: await t.talk(id, {})
	for id: String in ["ha_fiddle", "ha_drum", "ha_pipe", "ha_pedlar"]: await t.talk(id, {})
	await t.talk("ha_old", {})
	await t.talk("ha_wilf", {"favour": 1})
	# Straw Ned
	p.teleport(Vector2i(70, 49))
	var ned: Npc = null
	for n in w.npcs: if n.id == "ha_ned": ned = n
	Game.hp = Game.max_hp()
	ned.awake = true
	p.interact(ned, "Attack")
	var seen := 0
	for i in 60:
		w.tick()
		if not ned.tell.is_empty() and ned.tell.answer == "": seen += 1; Beat.answer("brace")
	t.check(seen >= 1 and Game.hp >= Game.max_hp() and ned.tile == Vector2i(70, 48), "Ned swings %d heavy blows, and nobody is hurt" % seen)
	p.stop()
	# Words for everything
	for s: String in DB.SKILLS: t.check(s == "hitpoints" or k.Words.SAYS.has(s), "there is something to say about %s" % s)
	var d := JSON.parse_string(JSON.stringify(Game.to_dict())) as Dictionary
	Game.from_dict(d)
	k.started()
	t.check(Hearth.all().made.size() == Hearth.MAKE.size() and Hearth.step() == 12 and w.is_blocked(k._thing("clock").tile), "all of it is saved")
	t.fresh(60)
	k.started()
	t.check(not w.is_blocked(k._thing("clock").tile) and not k._thing("clock").visible, "a new game has an empty square")
	# Somebody who has been playing for months
	Game.quests["keeping"] = 2
	for q: String in DB.QUESTS.keys().slice(0, 40): if q != "keeping": Game.quests[q] = 100
	t.check(Hearth.start_from() > 900.0, "an old hand's fire starts high: %.0f" % Hearth.start_from())
	t.fresh()

static func shots(t: Node, k: Pack) -> void:
	for n: int in [0, 1, 5, 12]:
		if n > 0: k.show_all(n)
		Hours.held = 0.62
		t.go(63, 65, 0, 34, 13)
		await t.snap("hearth_%d" % n, 1.2)
