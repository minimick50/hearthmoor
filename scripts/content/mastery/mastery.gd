extends Pack
## Madame Selvedge, who sews the Long Cape (see LongCape), and the quilt for growing up.
func _init() -> void: id = "mastery"

func tables() -> Dictionary:
	return {"NPCS": {"selvedge": {"name": "Madame Selvedge", "examine": "She's measured you already.", "model": "human", "look": "selvedge", "options": ["Talk-to", "Cape"]}},
		"LOOKS": {"selvedge": {"skin": "#d9a679", "hair": "#e8e4dc", "shirt": "#5a2a4a", "legs": "#3a1f34", "trim": "#e8c860", "feet": "#2a231c", "cape": "#8a2f4a", "show": [], "parts": ["hair_bun", "bodice", "sleeves", "skirt", "shoes", "necklace", "cape"]}},
		"DIARIES": {"growing": {"name": "Getting Better", "giver": "selvedge", "tiers": {
			"easy": {"tasks": [["gb_e1", "Learn your first knack", {"do": ["knack", ""]}], ["gb_e2", "Learn 5 ranks of knacks", {"do": ["knack", ""], "n": 5}], ["gb_e3", "Gain 100 levels", {"do": ["level", ""], "n": 100}]], "rewards": {"items": [["advice_1", 3], ["coins", 3000]]}},
			"medium": {"tasks": [["gb_m1", "Learn 20 ranks of knacks", {"do": ["knack", ""], "n": 20}], ["gb_m2", "Gain 500 levels", {"do": ["level", ""], "n": 500}], ["gb_m3", "Finish 25 quests", {"do": ["quest", ""], "n": 25}]], "rewards": {"items": [["advice_2", 3], ["coins", 25000]]}},
			"hard": {"tasks": [["gb_h1", "Have a band sewn into the Long Cape", {"do": ["cape", ""]}], ["gb_h2", "Gain a level of mastery", {"do": ["mastery", ""]}], ["gb_h3", "Learn 40 ranks of knacks", {"do": ["knack", ""], "n": 40}]], "rewards": {"items": [["advice_2", 8], ["coins", 250000]]}},
			"elite": {"tasks": [["gb_x1", "Finish the Long Cape, all the way to the floor", {"do": ["cape", "cape_max"]}], ["gb_x2", "Gain 50 levels of mastery", {"do": ["mastery", ""], "n": 50}]], "rewards": {"items": [["advice_2", 20], ["coins", 2000000]]}}}}},
		"COLLECTION": {"The Long Cape": ["cape_max"]}}

func gifts() -> Array: return ["cape_max"]

func build_late(m: MapData) -> void:
	var at: Vector2i = preload("res://scripts/content/vale/rows.gd").clear(m, 73, 67)
	m.npc("selvedge", at.x, at.y, 0)

func npc_act(n: Npc, opt: String) -> bool:
	if n.id != "selvedge" or opt != "Cape": return false
	_sell()
	return true

func _sell() -> void:
	var l := LongCape.waiting()
	if l.is_empty():
		if not LongCape.sewn().is_empty() and not Game.owns(LongCape.ID): Game.give(LongCape.ID); Game.say("\"You lost it.\" She's already made you another one. She doesn't say anything else, and it's worse."); return
		Game.say("There's nothing more to sew on. A band is for a skill that has reached level %d." % DB.TOP if not LongCape.whole() else "It's finished. She walks round it twice, and can't find anything wrong."); return
	var names: Array = l.map(func(s: String) -> String: return DB.skill_name(s))
	Game.hud.choose("%s: %s coins. She charges %s a band." % [", ".join(names) if l.size() < 6 else "%d bands" % l.size(), Ui.commas(LongCape.PRICE * l.size()), Ui.commas(LongCape.PRICE)], ["Sew them on" if l.size() > 1 else "Sew it on", "Not today"], func(i: int) -> void: if i == 0: sew())

func sew() -> bool:
	var before := LongCape.sewn().size()
	var n := LongCape.sew()
	if n == 0: Game.say("You need %s coins for a band. She doesn't do instalments." % Ui.commas(LongCape.PRICE)); return false
	Sfx.jingle("treasure")
	if before == 0: Game.say("It's only a collar, for now. It fits. Of course it fits. She's been watching you for years.", Color("#7f0000"))
	elif LongCape.whole(): Game.say("The last band goes on, and it touches the floor. She sits down. She looks as if she'd like to cry, and is too busy.", Color("#7f0000"))
	else: Game.say("%s sewn on. It's down to your %s." % ["A band" if n == 1 else "%d bands" % n, ["shoulders", "elbows", "waist", "knees", "ankles"][mini(4, LongCape.sewn().size() / 5)]], Color("#7f0000"))
	return true

func talk(t: Talk, who: String, _opt: String) -> bool:
	if who != "selvedge": return false
	var done: Array = DB.SKILLS.filter(func(s: String) -> bool: return Game.lvl(s) >= DB.TOP)
	if done.is_empty():
		await t.npc("Stand still. Hm. No. Not yet.")
		await t.me("Not yet what?")
		await t.npc("I make a cape for people who've finished something. Properly finished. A hundred levels of it. You're all beginnings.")
	else: await t.npc("There you are. %s. I dyed the wool last spring. I could see it was going to happen." % DB.skill_name(done[0]))
	while true:
		match await t.ask(["Show me the cape.", "What's a knack?", "What comes after a hundred?", "Goodbye."]):
			0: t.leave(); _sell(); return true
			1:
				await t.npc("It's something your hands do without asking you. You get a point for every twenty levels in anything. Spend them on whatever you like. The button's under your skills.")
				await t.npc("Three ranks to each. The third one costs as much as a hat. Wear the cape, and it's as if you'd learned two more in everything that's sewn into it.")
			2:
				await t.npc("Mastery. A hundred and one, a hundred and two. It goes up to a hundred and twenty, and then even I run out of thread.")
				await t.npc("It won't open any more doors. But you get more points, and people go quiet when you walk past.")
			_: return true
	return true

func shots(t: Node) -> void:
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for([DB.TOP, 85, 62][DB.SKILLS.find(s) % 3]))
	Game.xp.fishing = 30000000.0
	Game.knacks = {"attack": 2, "mining": 1, "fishing": 3}
	Game.equip["cape"] = {"id": LongCape.ID, "qty": 1}
	Game.flags["cape"] = DB.SKILLS.slice(0, 14)
	LongCape.fit()
	var n: Npc = null
	for q: Npc in Game.world.npcs: if q.id == "selvedge": n = q
	t.go(n.tile.x, n.tile.y + 1, 180, 35, 7)
	Game.hud.show_tab("stats")
	await t.snap("selvedge", 1.5)
	Game.hud.windows.open_knacks()
	await t.snap("knacks", 0.5)
	Game.hud.close_windows()

func test(t: Node) -> void:
	t.fresh(1)
	t.check(Knacks.earned() == 0 and Knacks.why_not("mining") != "", "nobody starts with a knack")
	Game.add_xp("mining", DB.xp_for(20))
	t.check(Knacks.points() == 1 and Knacks.buy("mining") and Knacks.points() == 0 and Knacks.percent("mining") == 4, "level 20 pays for the first rank")
	t.check(not Knacks.buy("mining"), "the second one costs two")
	t.fresh(99)
	t.check(Knacks.earned() == 5 * DB.SKILLS.size(), "five points for each skill at the top")
	for s: String in DB.SKILLS:
		t.check(Knacks.ROWS.has(s) and DB.SKILL_COL.has(s), "%s has a knack, and a colour" % s)
		t.check(not "%s" in Knacks.text(s, 2), "%s reads well: %s" % [s, Knacks.text(s, 2)])
	for i in 3: Knacks.buy("strength")
	var bare := Combat.max_hit("melee")
	Game.knacks.clear()
	t.check(bare >= Combat.max_hit("melee"), "Follow Through doesn't make anybody weaker")
	Game.flags["cape"] = ["mining"]; LongCape.fit()
	Game.equip["cape"] = {"id": LongCape.ID, "qty": 1}
	t.check(Knacks.rank("mining") == 2 and Knacks.rank("fishing") == 0, "the cape is worth two ranks of whatever is sewn into it")
	t.check(Game.bonus("def_melee") == 9 and Game.bonus("str") == 0, "a collar is worth what a cape for one skill was")
	Game.flags["cape"] = DB.SKILLS.duplicate(); LongCape.fit()
	t.check(Knacks.rank("fishing") == 2 and Game.bonus("def_melee") == 12 and Game.bonus("str") == 4 and LongCape.whole(), "and the whole of it is worth more")
	var parts: Array = People.dressed(Game.equip, Game.look)[0]
	t.check(parts.has("band_24") and People.parts.has("band_24") and People.parts.has("clasp"), "it reaches the floor")
	t.check(LongCape.read("zz<aab") == "ab" and LongCape.read(7) == "", "what a friend sends is looked at first")
	Game.equip.clear()
	# Mastery
	Game.xp.fishing = float(DB.xp_for(DB.TOP))
	Game.add_xp("fishing", float(DB.xp_table[105]) - float(DB.xp_for(DB.TOP)))
	t.check(Knacks.mastery("fishing") == 105 and Game.lvl("fishing") == DB.TOP and Knacks.earned() == 5 * DB.SKILLS.size() + 1, "mastery 105, and another point")
	Game.xp.fishing = 200000000.0
	t.check(Knacks.mastery("fishing") == 120, "mastery stops at 120")
	# More from the ground
	Game.knacks = {"woodcutting": 3}
	Game.inv.fill(null)
	var more := 0
	for i in 400:
		Knacks.noted("chop", "oak_logs")
		more += Game.count("oak_logs"); Game.inv.fill(null)
	t.check(more > 20 and more < 90, "Clean Cut gives about one in eight: %d of 400" % more)
	# The Long Cape
	Game.knacks.clear()
	Game.inv.fill(null); Game.bank.clear(); Game.flags.erase("cape"); LongCape.fit()
	t.check(LongCape.waiting().size() == DB.SKILLS.size() and not sew(), "no coins, no cape")
	Game.give("coins", LongCape.PRICE * 3)
	t.check(sew() and LongCape.sewn().size() == 3 and Game.has(LongCape.ID), "three bands, for as many coins as there were")
	Game.remove_item(LongCape.ID); _sell()
	Game.remove_item("coins", Game.count("coins"))
	# The quilt has been paid for all it can be, so that the coins can be counted.
	for q: Array in Goals.patches("growing"): Game.goals[q[0]] = -1
	for tier: String in Goals.TIERS: Game.goals["claim_growing_" + tier] = true
	Game.give("coins", LongCape.PRICE * 40)
	t.check(sew() and LongCape.whole() and Game.count(LongCape.ID) == 1 and Game.count("coins") == LongCape.PRICE * 18, "the rest, and still only one cape")
	_sell()
	# What people had before
	var was: Dictionary = JSON.parse_string(JSON.stringify(Game.to_dict()))
	was.flags.erase("cape"); was.inv.fill(null); was.inv[3] = {"id": "cape_mining", "qty": 1}; was.bank = [{"id": "coins", "qty": 5}, {"id": "cape_fishing", "qty": 1}]; was.equip = {"cape": {"id": "cape_magic", "qty": 1}}; was.found = {"cape_mining": true}
	Game.from_dict(was)
	t.check(LongCape.sewn().size() == 3 and LongCape.has("magic") and LongCape.has("mining") and LongCape.has("fishing") and LongCape.worn() and Game.inv[3] == null and Game.bank.size() == 1, "three old capes are three bands: %s" % [LongCape.sewn()])
	was.flags.erase("cape"); was.inv.fill(null); was.bank = [{"id": "cape_max", "qty": 1}]; was.equip = {}
	Game.from_dict(was)
	t.check(LongCape.whole() and Game.owns(LongCape.ID), "whoever had the Long Cape has all of it")
	was = JSON.parse_string(JSON.stringify(Game.to_dict())); was.flags.cape = ["mining"]
	Game.from_dict(was)
	t.check(LongCape.sewn() == ["mining"], "and it's only done once")
	t.fresh(99)
	Game.give("coins", 500000)
	Game.knacks = {"mining": 1}
	t.check(Knacks.forget() and Knacks.bought("mining") == 0, "knacks can be forgotten")
	await t.talk("selvedge", {})
	# Knacks are in the save, and old saves have none.
	Game.knacks = {"magic": 2}
	var d: Dictionary = JSON.parse_string(JSON.stringify(Game.to_dict()))
	Game.knacks = {}
	Game.from_dict(d)
	t.check(int(Game.knacks.get("magic", 0)) == 2 and Knacks.percent("magic") == 10, "knacks are saved")
	d = JSON.parse_string(JSON.stringify(Game.to_dict()))
	d.erase("knacks")
	Game.from_dict(d)
	t.check(Knacks.spent() >= 0 and Knacks.points() > 0, "an old save gets its points for the levels it already has")
	Game.hud.windows.open_knacks()
	t.check(Game.hud.windows.win_name == "knacks", "the knacks window opens")
	Game.hud.close_windows()
	Game.knacks.clear()
