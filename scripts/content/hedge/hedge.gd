extends Pack
## Hedge magic: the other book. Twelve spells that do something besides hurt, and the old woman in the hedge who will teach them.
const TIERS := [[50, 0], [66, 1], [82, 2]]
const FAMILIES := {
	"burn": {"names": ["Nettle", "Nettlebed", "Stinging Acre"], "max": [12, 17, 23], "col": "#b8c83a", "icon": "hd_nettle", "runes": {"fire_rune": 3}, "text": "Goes on stinging, for nearly half as much again."},
	"chill": {"names": ["Hoarfrost", "Hard Frost", "Long Winter"], "max": [12, 18, 25], "col": "#a8e0f4", "icon": "hd_frost", "runes": {"water_rune": 3}, "text": "Makes its next blow slower."},
	"spread": {"names": ["Thistledown", "Bramble", "Hedgerow"], "max": [11, 17, 24], "col": "#d8b8e8", "icon": "hd_down", "runes": {"air_rune": 3}, "text": "Catches up to five of the same kind standing next to it."},
	"drain": {"names": ["Dodder", "Mistletoe", "Old Ivy"], "max": [11, 17, 23], "col": "#5aa86a", "icon": "hd_ivy", "runes": {"earth_rune": 3}, "text": "A quarter of the damage comes back to you as Health."}}
## What grows where, what it takes to gather, and what is said about it: item, place on the map, what is needed, and the words.
const PLANTS := {
	"hd_nettle_bed": {"item": "hd_nettle", "place": "Millbrook Farm", "name": "Nettle bed", "model": "patch_weeds", "opt": "Pick", "ex": "They have been here longer than the farm has."},
	"hd_frost_gate": {"item": "hd_frost", "place": "", "name": "Frost that has not melted", "model": "frost_patch", "opt": "Scrape", "ex": "It is the middle of the day, and it has not noticed."},
	"hd_thistles": {"item": "hd_down", "place": "The Ogre Hills", "name": "Seeding thistles", "model": "j_flower_tall", "opt": "Catch", "ex": "The down goes up when you come near, and watches you from above."},
	"hd_ivy_stump": {"item": "hd_ivy", "place": "Greyoak Forest", "name": "Stump, mostly ivy", "model": "stump_big", "opt": "Cut", "ex": "The tree died two hundred years ago. The ivy has been holding it up, out of politeness."}}
const ORDER := ["hd_nettle", "hd_frost", "hd_down", "hd_ivy"]

func _init() -> void: id = "hedge"

func tables() -> Dictionary:
	var spells: Array = []
	for k in 3:
		for f: String in FAMILIES:
			var d: Dictionary = FAMILIES[f]
			var runes := {["chaos_rune", "death_rune", "death_rune"][k]: [1, 1, 2][k], "nature_rune": k + 1}
			for r: String in d.runes: runes[r] = int(d.runes[r]) + k * 2
			spells.append({"id": "hedge_%s_%d" % [f, k], "name": d.names[k], "level": TIERS[k][0] + FAMILIES.keys().find(f) * 2, "runes": runes, "xp": [30.0, 40.0, 50.0][k], "type": "combat", "max": d.max[k], "col": d.col, "icon": d.icon, "hedge": f, "text": d.text, "quest": "hedge"})
	var things := {}
	for o: String in PLANTS: things[o] = {"name": PLANTS[o].name, "model": PLANTS[o].model, "opt": [PLANTS[o].opt, "Look-at"], "ex": PLANTS[o].ex, "h": 1.4}
	return {
		"NPCS": {"hd_quickset": {"name": "Mother Quickset", "examine": "There is a woman in the hedge. She seems to be the hedge's idea.", "model": "human", "look": "hd_quickset", "options": ["Talk-to"]}},
		"LOOKS": {"hd_quickset": {"skin": "#a87a54", "hair": "#c8ccc0", "shirt": "#4a5a34", "legs": "#3a3226", "feet": "#2a2018", "trim": "#c8a868", "show": [], "parts": ["hair_long", "tunic", "sleeves", "skirt", "boots"]}},
		"OBJECTS": things, "SPELLS": spells,
		"QUESTS": {"hedge": {"giver": "hd_quickset", "name": "The Other Book", "points": 2, "region": "The Vale", "level": "Medium", "length": "Medium", "start": "Talk to Mother Quickset, in the hedge by Millbrook Farm.", "needs": {"skills": {"magic": 45}}, "icon": "hd_book",
			"stages": {1: "Mother Quickset will teach me hedge magic if I bring her four things. Nettles, from the bed at Millbrook Farm: I should wear gloves. Frost that has not melted, from beside the frozen gate in Hearthmoor: I need a knife. Thistledown, from the Ogre Hills: I need something to catch it in. Ivy, from an old stump in Greyoak Forest: I need an axe.", 2: "I have all four. They have to go between the pages in the right order. \"The one that stings was first awake. The cold came next, for the first one's sake. What flies was sown when both were done, and what holds on outlived each one.\""},
			"rewards": {"xp": {"magic": 9000, "farming": 2500}, "items": [["hd_book", 1], ["nature_rune", 60], ["chaos_rune", 60]], "text": ["Hedge magic: twelve spells, on a page of their own among your spells"]}}},
		"COLLECTION": {"The hedge": ["hd_book"]}}

func gifts() -> Array: return ORDER + ["hd_book"]

func build_late(m: MapData) -> void:
	var clear: Callable = preload("res://scripts/content/vale/rows.gd").clear
	var gate := Vector2i(80, 44)
	for o: Dictionary in m.objects: if o.id == "jk_gate": gate = Vector2i(o.x, o.z)
	for id_: String in PLANTS:
		var c := gate + Vector2i(-3, 2)
		for l: Array in m.labels: if PLANTS[id_].place != "" and l[0] == PLANTS[id_].place: c = Vector2i(int(l[1]) + 4, int(l[2]) + 3)
		var at: Vector2i = clear.call(m, c.x, c.y)
		m.obj(id_, at.x, at.y)
	var farm := Vector2i(50, 92)
	for l: Array in m.labels: if l[0] == "Millbrook Farm": farm = Vector2i(int(l[1]) - 6, int(l[2]) - 3)
	var q: Vector2i = clear.call(m, farm.x, farm.y)
	m.npc("hd_quickset", q.x, q.y, 0)
	for d: Vector2i in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1)]: if not m.blocked[m.idx(q.x + d.x, q.y + d.y)]: m.put("hedge", q.x + d.x + 0.5, q.y + d.y + 0.5, 0, 1, 0, true)

func act(o: WorldObject, opt: String) -> bool:
	if not PLANTS.has(o.id): return false
	var item: String = PLANTS[o.id].item
	if opt == "Look-at": Game.say(o.def.examine); return true
	if not Quest.at("hedge", 1): Game.say("You would not know what to do with it."); return true
	if Game.has(item): Game.say("You have enough of that."); return true
	match o.id:
		"hd_nettle_bed":
			if not Game.equip.has("hands"): Game.player.hurt(3); Game.say("OW. You could do with some gloves."); return true
		"hd_frost_gate": if not Game.has_tool("knife"): Game.say("Your nails are not up to it. A knife would do."); return true
		"hd_thistles": if not ["butterfly_net", "butterfly_jar", "bucket", "vial"].any(func(i: String) -> bool: return Game.has(i)): Game.say("It goes straight through your fingers. You want a net, a jar, a bucket or a vial."); return true
		"hd_ivy_stump": if Game.best_tool("axe", "woodcutting") < 0: Game.say("It does not want to let go. An axe would help it decide."); return true
	Game.player.start("bend", 3, func() -> bool:
		Game.give(item)
		Sfx.play("pickup")
		Game.say({"hd_nettle": "They sting the gloves. They mean it.", "hd_frost": "It does not melt in your hand. It looks at your hand.", "hd_down": "One tuft comes down to see what you are doing. Got it.", "hd_ivy": "The stump leans over with a sigh. It had been waiting for somebody to ask."}[item])
		if ORDER.all(func(i: String) -> bool: return Game.has(i)): Quest.to("hedge", 2)
		return false)
	return true

func talk(t: Talk, who: String, _opt: String) -> bool:
	if who != "hd_quickset": return false
	match Quest.stage("hedge"):
		0:
			await t.npc("Don't mind me. I'm only the hedge.")
			await t.me("You're a woman in a hedge.")
			await t.npc("It's a matter of where you start counting. You've a wizard's look about you. Balls of fire. Very tidy. Very LOUD.")
			await t.npc("There's another book, you know. The wizards had it, and they gave it back, because none of it goes bang. It stings, and it creeps, and it holds on.")
			if await Quest.offer(t, "hedge", "I'd like to read that book.", "I like it when it goes bang."):
				await t.npc("Then you'll need to put it back together. Four things that nobody planted. Nettles, there, by the farm. Frost, by that cold gate in town. Down, off the Ogre Hills. And ivy, from the oldest stump in Greyoak.")
		1:
			var left := ORDER.filter(func(i: String) -> bool: return not Game.has(i)).map(func(i: String) -> String: return DB.item_name(i).to_lower())
			if left.is_empty(): Quest.to("hedge", 2); return await talk(t, who, _opt)
			await t.npc("Still to come: %s. Take your time. I've been here since the wall." % ", ".join(left))
		2:
			await t.npc("Now. Between the pages, one at a time, and in the order that they came into the world. The book will know.")
			await t.note("\"The one that stings was first awake. The cold came next, for the first one's sake. What flies was sown when both were done, and what holds on outlived each one.\"")
			for k in 4:
				var pick := await t.ask(["Nettles.", "Frost.", "Thistledown.", "Ivy."])
				if pick != k:
					Game.player.hurt(randi_range(1, 4))
					await t.npc("It bit you. It does that. From the beginning, then, when you've stopped swearing.")
					return true
				await t.note(["The page curls, and lies flat.", "The ink goes white, and then black again.", "Something writes a line by itself, very small.", "The spine creaks, like a gate, and holds."][k])
			for i: String in ORDER: Game.remove_item(i)
			Quest.finish("hedge")
			await t.npc("There. It's yours. Well, you're its. It burns, it chills, it spreads and it drinks. It's never the biggest. It's only ever still there afterwards.")
		_: await t.npc(["Still tidy, are you? Good. Somebody has to be.", "I heard you from here, last week. I didn't hear a bang. I was very proud.", "The ivy says hello. It said it on Tuesday. It takes a while to arrive."].pick_random())
	return true

func gaffer() -> Array: return [["hedge", "There's a woman in the hedge down at Millbrook. Has been since I was a boy. She was older then."]]

func shots(t: Node) -> void:
	for n in Game.world.npcs: if n.id == "hd_quickset": t.go(n.tile.x, n.tile.y + 1, 0, 36, 8)
	await t.snap("h_witch", 1.5)
	for o: WorldObject in Game.world.objects.filter(func(q: WorldObject) -> bool: return PLANTS.has(q.id)):
		t.go(o.tile.x, o.tile.y + 1, 0, 40, 9)
		await t.snap(o.id, 1.5)
	for q: String in DB.QUESTS: Game.quests[q] = 100
	Game.xp["magic"] = float(DB.xp_for(84))
	for r: String in ["air", "water", "earth", "fire", "nature", "chaos", "death", "law", "mind"]: Game.add_item(r + "_rune", 500)
	Game.hud.show_tab("magic")
	for k in 4: Game.hud.panels.magic_page = k; Game.hud.panels.refresh_magic(); await t.snap("h_page%d" % k, 0.6)

func test(t: Node) -> void:
	t.fresh(60)
	Game.auto_retaliate = false
	# Every spell can be reached on its page of the book.
	var all := {}
	for s: Dictionary in DB.SPELLS:
		var c: SpellCell = Game.hud.panels.spell_cells[s.id]
		t.check(c.position.y + c.size.y <= Hud.SIDE_H and c.position.x + c.size.x <= Hud.SIDE_W, "%s is on the page, at %s" % [s.name, c.position])
		var key := "%d %s" % [Panels.page_of(s), c.position]
		t.check(not all.has(key), "%s has a square to itself" % s.name)
		all[key] = true
	await t.talk("hd_quickset", {"read that book": 1})
	t.check(Quest.at("hedge", 1), "The Other Book begins")
	for id_: String in PLANTS:
		var o: WorldObject = t.obj(id_)
		t.near(o)
		act(o, PLANTS[id_].opt)
		t.ticks(6)
		t.check(not Game.has(PLANTS[id_].item), "%s is not to be had with bare hands" % PLANTS[id_].name)
		Game.hp = Game.max_hp()
		Game.equip["hands"] = {"id": "leather_vambraces", "qty": 1}
		for i: String in ["knife", "bucket", "bronze_axe"]: Game.give(i)
		act(o, PLANTS[id_].opt)
		t.ticks(6)
		t.check(Game.has(PLANTS[id_].item), "but it is with the right thing: %s" % PLANTS[id_].item)
		if id_ != "hd_ivy_stump": Game.equip.clear(); for i: String in ["knife", "bucket", "bronze_axe"]: Game.remove_item(i)
	t.check(Quest.at("hedge", 2), "all four")
	await t.talk("hd_quickset", {"Frost": 1})
	t.check(Quest.at("hedge", 2), "the wrong order bites")
	Game.hud.auto_talk = func(opts: Array) -> int: return _reading(opts)
	_line = 0
	t.near(t.npc("hd_quickset"))
	Game.player.interact(t.npc("hd_quickset"), "Talk-to")
	t.ticks(3)
	for i in 80: await t.get_tree().process_frame
	Game.hud.auto_talk = Callable()
	t.check(Quest.done("hedge") and Game.has("hd_book") and not Game.has("hd_ivy"), "and the right one opens it")
	Game.auto_retaliate = true
	# What each family does
	t.fresh(90)
	Game.quests["hedge"] = 100
	for r: String in ["air", "water", "earth", "fire", "nature", "chaos", "death"]: Game.add_item(r + "_rune", 5000)
	for f: String in FAMILIES:
		var n: Npc = Game.world._add_npc("la_ogre" if f != "spread" else "cow", Vector2i(63, 70), 0)
		var pal: Npc = Game.world._add_npc("cow", Vector2i(64, 70), 0)
		for q: Npc in [n, pal]: q.temp = true; q.max_hp = 5000; q.hp = 5000; q.awake = true; q.def = q.def.duplicate(); q.def["def"] = 1; q.def["max"] = 1
		Game.player.teleport(Vector2i(63, 73))
		Game.hp = 20
		var hp := n.hp
		var slow := 0
		for i in 12:
			# They stay side by side, as they would around somebody that they are all hitting.
			for q: Array in [[n, 63], [pal, 64]]: q[0].tile = Vector2i(q[1], 70); q[0].target = null; q[0].hp = maxi(q[0].hp, 2000)
			n.attack_cd = 0
			Combat.player_attack(Game.player, n, "hedge_%s_2" % f)
			slow = maxi(slow, n.attack_cd)
			for z in 5: Game.world.tick(); Game.player.stop(); n.target = null
			Game.hp = 20 if f != "drain" else Game.hp
		t.check(n.hp < hp, "%s hurts: %d in twelve" % [FAMILIES[f].names[2], hp - n.hp])
		match f:
			"chill": t.check(slow >= 3, "and slows")
			"spread": t.check(pal.hp < 5000, "and reaches the one next to it: %d" % (5000 - pal.hp))
			"drain": t.check(Game.hp > 30, "and comes back to you: %d" % Game.hp)
			_: t.check(pal.hp == 5000, "and leaves the neighbours alone")
		Game.world.remove_npc(n)
		Game.world.remove_npc(pal)
	t.fresh()
var _line := 0
func _reading(opts: Array) -> int:
	if not "Nettles." in opts: return 0
	_line += 1
	return _line - 1
