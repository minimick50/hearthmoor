extends RefCounted
## Carrying Coals: every way to lose an ember, and what grows where one gets through.

static func run(t: Node, k: Pack) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(40)
	# The ground is free, and every stone can be walked to, before and after.
	for town: String in Embers.TOWNS:
		var q: Dictionary = Embers.TOWNS[town]
		t.check(q.land.has_point(q.at), "%s is in its own land" % town)
		for a: Array in [[q.soup, Vector2i(2, 1)], [q.thing[1], Vector2i(2, 2)]]:
			for j in a[1].y: for i in a[1].x:
				var at: Vector2i = a[0] + Vector2i(i, j)
				t.check(not w.is_blocked(at), "%s: %s is free" % [town, at])
				var there := w.object_at(at)
				t.check(there == null or there.id.begins_with("em_"), "%s: nothing else stands on %s: %s" % [town, at, there.id if there != null else ""])
		# The road to Tallowgate comes and goes with the tide.
		var from: Vector2i = t.start_for(q.at + Vector2i(0, 2)) if town != "tallow" else Vector2i(84, 196)
		t.check(not w.path_to_entity(from, k.stone(town)).is_empty(), "%s: the stone can be reached" % town)
	var wilf: Npc = null
	for n in w.npcs: if n.id == "ha_wilf": wilf = n
	Game.quests["keeping"] = 100
	Hearth.all().step = 3
	await t.talk("ha_wilf", {"carry it": 1})
	t.check(not Quest.started("coals"), "not until the Hearth is a good fire")
	Hearth.all().step = 4
	Hearth.all().made = ["table", "lamps", "beds", "oven"]
	await t.talk("ha_wilf", {"carry it": 1})
	t.check(Quest.at("coals", 1) and Game.has("ember_pot") and Embers.left() == Embers.LASTS, "a pot of embers")
	# Losing it
	k.noted("teleport", "home", 1)
	t.check(not Game.has("ember_pot") and Embers.left() == 0.0, "a teleport blows it out")
	k._give()
	Weather.held = "rain"
	p.teleport(Vector2i(63, 65)); w.region_check(true)
	for i in 100: Game.ticks += 1; k.tick()
	t.check(absf(Embers.LASTS - Embers.left() - 100 * DB.TICK * 2.5) < 0.1, "rain is bad for it")
	Weather.held = "fair"
	var n := 0
	while Game.has("ember_pot") and n < 3000: k.tick(); n += 1
	t.check(not Game.has("ember_pot") and n > 1000, "it lasts a while, and then it does not")
	await t.talk("ha_wilf", {})
	t.check(Game.has("ember_pot"), "Wilf has more")
	Game.remove_item("ember_pot"); k.tick()
	t.check(not Game.flags.has("ember"), "putting it down is the end of it")
	# On foot, against the clock
	var way: Array = w.find_path(Vector2i(63, 64), Embers.TOWNS.tallow.at + Vector2i(0, 2))
	t.check(way.size() > 60 and way.size() * DB.TICK < Embers.LASTS * 0.5, "Tallowgate is %d steps away, at a walk %d seconds" % [way.size(), int(way.size() * DB.TICK)])
	# Lighting them
	for town: String in Embers.TOWNS:
		k._give()
		var o: WorldObject = k.stone(town)
		t.check("Light" in o.options(), "%s can be lit" % town)
		t.near(o)
		k.act(o, "Light"); t.ticks(5); p.stop()
		t.check(Embers.lit(town) and not Game.has("ember_pot") and o.model_id == "em_1", "%s has a fire" % town)
	t.check(Quest.done("coals") and Embers.count() == 5, "Carrying Coals")
	# What they burn on
	Game.clock += Hours.LONG
	p.teleport(Vector2i(63, 65)); w.region_check(true)
	var before := [Embers.warmth("tallow"), Embers.warmth("kettle")]
	for i in 60: Game.add_xp("mining", 1.0)
	t.check(Embers.warmth("tallow") == before[0], "not on what is done somewhere else")
	p.teleport(Embers.TOWNS.tallow.at + Vector2i(0, 3)); w.region_check(true)
	for s: String in ["cooking", "fishing", "crafting", "thieving", "smithing"]: for i in 30: Game.add_xp(s, 1.0)
	t.check(Embers.step("tallow") == 2 and Embers.warmth("kettle") == before[1], "but on what is done there: %d" % int(Embers.warmth("tallow")))
	var soup: WorldObject = k._thing("em_soup_tallow")
	t.check(soup.visible and w.is_blocked(soup.tile) and w.object_at(soup.tile) == soup, "there is soup")
	Game.hp = 1
	k.act(soup, "Eat")
	t.check(Game.hp > 1, "which does you good")
	Game.hp = 1; k.act(soup, "Eat")
	t.check(Game.hp == 1, "once a day")
	k.show_all(600.0)
	t.check(is_equal_approx(Embers.bonus(), 1.05), "the land thinks well of you")
	for town: String in Embers.TOWNS:
		var th: WorldObject = k._thing(Embers.TOWNS[town].thing[0])
		t.check(th.visible and not w.path_to_entity(Embers.TOWNS[town].at + Vector2i(0, 2), th).is_empty(), "%s: %s is there" % [town, th.def.name])
		var was := float(Game.xp[Embers.TOWNS[town].thing[4]])
		k.act(th, Embers.TOWNS[town].thing[3]); k.act(th, Embers.TOWNS[town].thing[3])
		t.check(float(Game.xp[Embers.TOWNS[town].thing[4]]) > was and Hearth.used("proud_" + town), "%s: and it is good for something" % town)
		var out := w.find_path(Embers.TOWNS[town].at + Vector2i(0, 2), Embers.TOWNS[town].at + Vector2i(0, -3))
		t.check(not out.is_empty(), "%s: there is a way round it" % town)
	# The smoke
	p.teleport(Vector2i(63, 64)); p.under_attack_by = null
	t.check("Follow-the-smoke" in Packs.named("hearth").call("hearth").options(), "the Hearth's smoke goes somewhere")
	Game.hud.auto_choose = 1
	k.smoke("")
	for i in 12: await Game.hud.get_tree().process_frame
	t.check(p.tile == Embers.TOWNS.kettle.at + Vector2i(0, 2), "to Kettlebeck")
	Game.hud.auto_choose = 0
	k.smoke("kettle")
	for i in 12: await Game.hud.get_tree().process_frame
	t.check(p.tile == Vector2i(63, 64), "and home")
	Game.hud.auto_choose = -1
	Hours.held = 0.7
	for town: String in Embers.TOWNS: await t.talk("em_folk_%s_0" % town, {})
	await t.talk("ha_wilf", {"Something else": 1})
	Hours.held = -1.0
	HearthView.open_far(); HearthView.open()
	var d := JSON.parse_string(JSON.stringify(Game.to_dict())) as Dictionary
	Game.from_dict(d); k.started()
	t.check(Embers.proud("roof") and k.stone("roof").model_id == "em_3", "they are saved")
	t.fresh(); k.started()
	t.check(k.stone("roof").model_id == "em_cold" and not w.is_blocked(Embers.TOWNS.roof.soup), "and a new game starts cold")
