extends Pack
## Madame Selvedge, who sells capes to people who have finished a skill, and the area tasks for growing up.
func _init() -> void: id = "mastery"

func tables() -> Dictionary:
	var capes: Array = DB.SKILLS.map(func(s: String) -> String: return "cape_" + s)
	return {"NPCS": {"selvedge": {"name": "Madame Selvedge", "examine": "She has measured you already.", "model": "human", "look": "selvedge", "options": ["Talk-to", "Capes"]}},
		"LOOKS": {"selvedge": {"skin": "#d9a679", "hair": "#e8e4dc", "shirt": "#5a2a4a", "legs": "#3a1f34", "trim": "#e8c860", "feet": "#2a231c", "cape": "#8a2f4a", "show": [], "parts": ["hair_bun", "bodice", "sleeves", "skirt", "shoes", "necklace", "cape"]}},
		"DIARIES": {"growing": {"name": "Getting Better", "giver": "selvedge", "tiers": {
			"easy": {"tasks": [["gb_e1", "Learn your first knack", {"do": ["knack", ""]}], ["gb_e2", "Learn 5 ranks of knacks", {"do": ["knack", ""], "n": 5}], ["gb_e3", "Gain 100 levels", {"do": ["level", ""], "n": 100}]], "rewards": {"items": [["advice_1", 3], ["coins", 3000]]}},
			"medium": {"tasks": [["gb_m1", "Learn 20 ranks of knacks", {"do": ["knack", ""], "n": 20}], ["gb_m2", "Gain 500 levels", {"do": ["level", ""], "n": 500}], ["gb_m3", "Finish 25 quests", {"do": ["quest", ""], "n": 25}]], "rewards": {"items": [["advice_2", 3], ["coins", 25000]]}},
			"hard": {"tasks": [["gb_h1", "Buy a skill cape", {"do": ["cape", ""]}], ["gb_h2", "Gain a level of mastery", {"do": ["mastery", ""]}], ["gb_h3", "Learn 40 ranks of knacks", {"do": ["knack", ""], "n": 40}]], "rewards": {"items": [["advice_2", 8], ["coins", 250000]]}},
			"elite": {"tasks": [["gb_x1", "Wear the Long Cape", {"do": ["cape", "cape_max"]}], ["gb_x2", "Gain 50 levels of mastery", {"do": ["mastery", ""], "n": 50}]], "rewards": {"items": [["advice_2", 20], ["coins", 2000000]]}}}}},
		"COLLECTION": {"Skill capes": capes + ["cape_max"]}}

func gifts() -> Array: return DB.SKILLS.map(func(s: String) -> String: return "cape_" + s) + ["cape_max"]

func build_late(m: MapData) -> void:
	var at: Vector2i = preload("res://scripts/content/vale/rows.gd").clear(m, 69, 67)
	m.npc("selvedge", at.x, at.y, 0)

func npc_act(n: Npc, opt: String) -> bool:
	if n.id != "selvedge" or opt != "Capes": return false
	_sell()
	return true

func _sell() -> void:
	var l: Array = DB.SKILLS.filter(func(s: String) -> bool: return Game.lvl(s) >= DB.TOP and not Game.owns("cape_" + s)).map(func(s: String) -> String: return "cape_" + s)
	if Game.total_level() >= DB.TOP * DB.SKILLS.size() and not Game.owns("cape_max"): l.push_front("cape_max")
	if l.is_empty(): Game.say("She has nothing for you today. A cape is for somebody who has reached level 100."); return
	Game.hud.pick("Which one?", l.map(func(c: String) -> String: return "%s - %s coins" % [DB.item_name(c), Ui.commas(int(DB.items[c].value))]), func(i: int) -> void: buy(l[i]))

func buy(c: String) -> bool:
	if not Game.remove_item("coins", int(DB.items[c].value)): Game.say("You need %s coins for that. She does not do instalments." % Ui.commas(int(DB.items[c].value))); return false
	Game.give(c)
	Game.note("cape", c)
	Sfx.jingle("treasure")
	Game.say("It fits. Of course it fits. She has been watching you for years.", Color("#7f0000"))
	return true

func talk(t: Talk, who: String, _opt: String) -> bool:
	if who != "selvedge": return false
	var done: Array = DB.SKILLS.filter(func(s: String) -> bool: return Game.lvl(s) >= DB.TOP)
	if done.is_empty():
		await t.npc("Stand still. Hm. No. Not yet.")
		await t.me("Not yet what?")
		await t.npc("I make capes for people who have finished something. Properly finished. Ninety-nine levels of it. You're all beginnings.")
	else: await t.npc("There you are. %s. I cut the cloth last spring. I could see that it was going to happen." % DB.skill_name(done[0]))
	while true:
		match await t.ask(["Show me the capes.", "What is a knack?", "What comes after ninety-nine?", "Goodbye."]):
			0: t.leave(); _sell(); return true
			1:
				await t.npc("Something that your hands do without asking you. You get a point for every twenty levels in anything. Spend them on whatever you like. The button's under your skills.")
				await t.npc("Three ranks to each. The third one costs as much as a hat. Wear the right cape and it's as if you'd learned two more.")
			2:
				await t.npc("Mastery. A hundred, a hundred and one. It goes up to a hundred and twenty, and then even I run out of thread.")
				await t.npc("It won't open any more doors. But you get more points, and people go quiet when you walk past.")
			_: return true
	return true

func shots(t: Node) -> void:
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for([DB.TOP, 85, 62][DB.SKILLS.find(s) % 3]))
	Game.xp.fishing = 30000000.0
	Game.knacks = {"attack": 2, "mining": 1, "fishing": 3}
	Game.equip["cape"] = {"id": "cape_fishing", "qty": 1}
	Game.player.refresh_gear()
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
		t.check(Knacks.ROWS.has(s) and DB.items.has("cape_" + s) , "%s has a knack and a cape" % s)
		t.check(not "%s" in Knacks.text(s, 2), "%s reads well: %s" % [s, Knacks.text(s, 2)])
	for i in 3: Knacks.buy("strength")
	var bare := Combat.max_hit("melee")
	Game.knacks.clear()
	t.check(bare >= Combat.max_hit("melee"), "Follow Through does not make anybody weaker")
	Game.equip["cape"] = {"id": "cape_mining", "qty": 1}
	t.check(Knacks.rank("mining") == 2 and Knacks.rank("fishing") == 0, "a cape is worth two ranks of its own knack")
	Game.equip["cape"] = {"id": "cape_max", "qty": 1}
	t.check(Knacks.rank("fishing") == 1, "the Long Cape is worth one of each")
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
	# Capes
	Game.knacks.clear()
	Game.inv.fill(null)
	t.check(not buy("cape_mining"), "no coins, no cape")
	Game.give("coins", 2700000)
	t.check(buy("cape_mining") and buy("cape_max") and Game.has("cape_max"), "and with coins, two")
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
