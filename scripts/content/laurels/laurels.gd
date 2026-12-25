extends Pack
## The Laurels: what is left to learn between level 80 and 99, taught by people who have stopped.
## map.gd is the island and the cellar, rows.gd the tables, grizel.gd the dragon.
const Map := preload("res://scripts/content/laurels/map.gd")
const Rows := preload("res://scripts/content/laurels/rows.gd")
const Grizel := preload("res://scripts/content/laurels/grizel.gd")
## Statues for the avenue: [who, Construction level, what it takes, XP]
const STATUES := [["Sir Roderick, killing something", 80, {"kingswood_plank": 4, "limestone": 10}, 5200.0], ["Dame Philippa, about to say it", 84, {"kingswood_plank": 6, "limestone": 12}, 7600.0], ["Old Nock, and a fly", 87, {"kingswood_plank": 8, "gold_bar": 4, "limestone": 12}, 10200.0],
	["Fingers Mabel, from behind", 90, {"laurel_plank": 4, "gold_bar": 6, "limestone": 14}, 13500.0], ["Bosun Crabtree, going the other way", 94, {"laurel_plank": 6, "gloam_bar": 1, "limestone": 14}, 18000.0], ["Grizelda, reading", 97, {"laurel_plank": 8, "gloam_bar": 2, "limestone": 14}, 24000.0]]
const LAP := 75
const BRISK := 90
## Ticks in which somebody brisk goes round.
const QUICK := 82

func _init() -> void: id = "laurels"
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))

func tables() -> Dictionary: return Rows.tables()

func recipes() -> void:
	var saw := {"ticks": 2, "event": "saw", "verb": "saw", "anim": "use", "sfx": "saw"}
	DB.recipe("construction", 1, 0.0, {"kingswood_logs": 1, "coins": 450}, "kingswood_plank", 1, "sawmill", [], saw)
	DB.recipe("construction", 1, 0.0, {"laurel_logs": 1, "coins": 700}, "laurel_plank", 1, "sawmill", [], saw)
	var melt := {"ticks": 5, "event": "smelt", "verb": "smelt", "anim": "use", "sfx": "fire"}
	DB.recipe("smithing", 91, 85.0, {"gloam_ore": 1, "coal": 8}, "gloam_bar", 1, "furnace", [], melt)
	DB.recipe("smithing", 91, 85.0, {"gloam_ore": 1, "tr_charcoal": 7}, "gloam_bar", 1, "furnace", [], melt)
	var beat := {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"}
	DB.recipe("smithing", 93, 260.0, {"gloam_bar": 2, "kingswood_logs": 1}, "gloam_axe", 1, "anvil", ["hammer"], beat)
	DB.recipe("smithing", 94, 260.0, {"gloam_bar": 2, "kingswood_logs": 1}, "gloam_pickaxe", 1, "anvil", ["hammer"], beat)
	DB.recipe("smithing", 97, 560.0, {"gloam_bar": 4}, "gloam_shield", 1, "anvil", ["hammer"], beat)
	var carve := {"event": "fletch", "verb": "carve"}
	DB.recipe("fletching", 88, 112.0, {"kingswood_logs": 1}, "la_kingsbow_u", 1, "", ["knife"], carve)
	DB.recipe("fletching", 88, 112.0, {"la_kingsbow_u": 1, "bowstring": 1}, "la_kingsbow", 1, "", [], {"event": "fletch", "verb": "string"})
	DB.recipe("fletching", 93, 138.0, {"laurel_logs": 1, "kingswood_logs": 1}, "la_kingslong_u", 1, "", ["knife"], carve)
	DB.recipe("fletching", 93, 138.0, {"la_kingslong_u": 1, "bowstring": 1}, "la_kingslong", 1, "", [], {"event": "fletch", "verb": "string"})
	var cook := {"ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"}
	DB.recipe("cooking", 89, 252.0, {"raw_dozer": 1}, "dozer", 1, "cook", [], cook.merged({"burn": 104}))
	DB.recipe("cooking", 96, 330.0, {"raw_regal": 1}, "regal", 1, "cook", [], cook.merged({"burn": 108}))
	DB.recipe("cooking", 92, 340.0, {"la_onion": 2, "raw_hare": 1, "potato": 1, "bucket_water": 1}, "la_stew", 1, "cook", [], cook.merged({"burn": 106, "verb": "stew", "returns": ["bucket"]}, true))
	var brew := {"ticks": 2, "event": "brew", "verb": "mix"}
	DB.recipe("herblore", 91, 300.0, {"vial_water": 1, "evenbell": 1, "la_onion": 1}, "greater_cordial_potion_3", 1, "", [], brew)
	DB.recipe("herblore", 96, 350.0, {"greater_magic_potion_3": 1, "greater_ranging_potion_3": 1, "evenbell": 1, "gloam_bones": 1}, "greater_evening_potion_3", 1, "", [], brew.merged({"returns": ["vial"]}))
	DB.recipe("crafting", 91, 620.0, {"la_velvet": 6, "dusk_rune": 50, "thread": 1}, "la_cloak", 1, "", ["needle"], {"event": "craft", "verb": "sew"})
	DB.recipe("crafting", 95, 740.0, {"la_brush": 5, "la_velvet": 2, "thread": 1}, "la_mitts", 1, "", ["needle"], {"event": "craft", "verb": "sew"})

func gifts() -> Array:
	var out: Array = ["la_wreath", "evenbell"]
	for q: String in ["greater_cordial", "greater_evening"]: for d in 2: out.append("%s_potion_%d" % [q, d + 1])
	return out

func build(m: MapData) -> void: Map.build(m)
func build_late(m: MapData) -> void: Map.build_late(m)

# ---------------------------------------------------------------- the Constitutional
var _next := 0
var _began := 0

func started() -> void:
	_next = 0
	Grizel.reset()
	for o in Game.world.objects: if o.id == "la_plinth": _statue(o)

func _step(o: WorldObject) -> void:
	var i := int(o.data.step)
	var s: Array = Map.COURSE[i]
	if not Actions.need("agility", LAP, "take the Constitutional"): return
	if i != _next and i != 0: Game.say("One goes round in order, dear. The %s is next." % String(Map.COURSE[_next][5]).to_lower()); return
	if i == 0: _began = Game.ticks; Rounds.reset()
	var p: Player = Game.player
	var to := Map.at(s[2], s[3])
	p.stop()
	p.busy = 3
	p.play({"jump": "jump", "climb": "climb", "balance": "balance"}[s[4]], 3 * DB.TICK)
	Sfx.play("jump", 0.6)
	Game.world.glide(p, to, 3, s[4])
	_next = i + 1
	Rounds.over("laurels", "The Constitutional", i, Map.COURSE.size(), {"jump": "jump", "climb": "climb", "balance": "balance"}[s[4]])
	Game.world.later(3, func() -> void:
		Game.add_xp("agility", 34.0)
		var worth := Rounds.done(i)
		if i < Map.COURSE.size() - 1: return
		_next = 0
		var took := Game.ticks - _began
		var brisk := Game.lvl("agility") >= BRISK and took <= QUICK
		Game.add_xp("agility", (520.0 if not brisk else 760.0) * maxf(1.0, worth))
		Game.flags["la_laps"] = flag("la_laps") + 1
		Game.event("lap")
		Game.note("lap", "laurels")
		if brisk: Game.note("lap", "laurels_brisk")
		Game.say("Once round the island, %s. Laps so far: %d.%s" % ["and briskly" if brisk else "at a civil pace", flag("la_laps"), "" if Game.lvl("agility") < BRISK or brisk else " Somebody your age ought to manage it in %d seconds. That was %d." % [int(QUICK * DB.TICK), int(took * DB.TICK)]], Color("#7f0000")))

# ---------------------------------------------------------------- statues
func _built(k: int) -> bool: return Game.flags.get("la_statues", {}).has(str(k))
func _statue(o: WorldObject) -> void:
	var k := int(o.data.k)
	o.set_model("la_statue_%d" % k if _built(k) else "la_plinth")
	o.def.name = STATUES[k][0] if _built(k) else "Empty plinth"
	o.def.options = ["Look-at"] if _built(k) else ["Work-on", "Look-at"]

func _carve(o: WorldObject) -> void:
	var k := int(o.data.k)
	var s: Array = STATUES[k]
	if _built(k): return
	if not Actions.need("construction", s[1], "make something worth looking at"): return
	for t: String in ["hammer", "saw", "chisel"]: if not Game.has_tool(t): Game.say("You need a %s for this." % t); return
	var miss: Array = []
	for i: String in s[2]: if not Game.has(i, s[2][i]): miss.append(Count.items(i, int(s[2][i])))
	if not miss.is_empty(): Game.say("This one is to be %s. It needs %s." % [s[0], ", ".join(miss)]); return
	Game.player.face_target = o
	Game.player.start("smith", 8, func() -> bool:
		if _built(k): return Actions._end_gather()
		for i: String in s[2]: if not Game.has(i, s[2][i]): return Actions._end_gather()
		for i: String in s[2]: Game.remove_item(i, s[2][i])
		var d: Dictionary = Game.flags.get("la_statues", {})
		d[str(k)] = true
		Game.flags["la_statues"] = d
		Game.add_xp("construction", s[3])
		Game.note("statue", str(k))
		Game.note("build", "la_statue_%d" % k)
		Sfx.jingle("task_done")
		_statue(o)
		Game.say("%s. It's very like, and nobody will ever say so." % s[0], Color("#7f0000"))
		return Actions._end_gather())

# ---------------------------------------------------------------- what is clicked
func act(o: WorldObject, opt: String) -> bool:
	if o.id.begins_with("la_step_"):
		if opt == "Look-at": Game.say(o.def.examine)
		else: _step(o)
		return true
	match o.id:
		"fish_doze", "fish_regal": Actions.fish(o, opt)
		"la_plinth":
			if opt == "Work-on": _carve(o)
			else: Game.say(("%s." % STATUES[int(o.data.k)][0]) if _built(int(o.data.k)) else "It's waiting for: %s. Level %d Building." % [STATUES[int(o.data.k)][0], STATUES[int(o.data.k)][1]])
		"la_bed":
			var p: Player = Game.player
			p.stop()
			p.busy = 6
			Game.hud.fade()
			Game.heal(Game.max_hp())
			Game.energy = 100.0
			Game.stats_changed.emit()
			Game.note("rest", "laurels")
			Game.say("You close your eyes for a moment. It's six o'clock. It was six o'clock before, too.")
		"la_bell": Game.say("\"Lovely afternoon. Lost my eyebrows. Would recommend.\" That's the most recent one, from %d years ago." % (40 if Quest.stage("laurels") < 4 else 0))
		_: return false
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if e.id == "la_plinth" and item in ["kingswood_plank", "laurel_plank", "chisel", "hammer", "limestone"]: _carve(e as WorldObject); return true
	return false

func npc_act(n: Npc, opt: String) -> bool:
	if n.id != "la_grizelda" or opt != "Spar": return false
	_spar()
	return true

func _spar() -> void:
	if Quest.stage("laurels") < 3: Game.say("She looks at you over her glasses. You haven't even been introduced."); return
	Game.hud.choose("She's level 158. She breathes, she sits on people, and the grandchildren are visiting.", ["Put your knitting down.", "On second thoughts."], func(i: int) -> void: if i == 0: Grizel.start())

func tick() -> void: Grizel.tick()

func killed(n: Npc) -> void:
	if not Grizel.killed(n): return
	if Quest.at("laurels", 3): Quest.to("laurels", 4)

# ---------------------------------------------------------------- talk
func _heard(bit: int) -> void:
	Game.flags["la_heard"] = flag("la_heard") | bit
	if flag("la_heard") == 7 and Quest.at("laurels", 1): Quest.to("laurels", 2)

func talk(t: Talk, who: String, _opt: String) -> bool:
	match who:
		"la_matron": await _matron(t)
		"la_barnaby":
			if Quest.at("laurels", 1):
				await t.npc("Sit with them? I will not. I killed Grizelda. Me. One thrust, under the wing. I've dined out on it for forty years.")
				await t.npc("And Philippa tells people that it was a SPELL. A spell! And Nock says she was dead before I got my helmet on. The helmet was stiff.")
				_heard(1)
			elif Quest.done("laurels"): await t.npc("She let me win at cards last night. I think. It's hard to tell, with dragons. Nine I killed, you know. Well. Eight.")
			else: await t.npc("Nine dragons. The first was no bigger than a dog. It may have been a dog. But the LAST one, now...")
		"la_hesper":
			if Quest.at("laurels", 1):
				await t.npc("I said one word, and the sky opened, and that was the end of Grizelda. It is in two of the better songs.")
				await t.npc("Roderick was behind a rock at the time. Nock had shot the rock. I will not sit between them and be told about helmets.")
				_heard(2)
			elif Quest.done("laurels"): await t.npc("We compared notes. It turns out that my word means \"bless you\" in Dragon. She had been about to sneeze.")
			else: await t.npc("The well behind me does dusk motes, if you have the level. It's never been known to do anything in a hurry.")
		"la_nock":
			if Quest.at("laurels", 1):
				await t.npc("One arrow. Four hundred paces, into the wind. She dropped like a sack. Then THEY turn up, shouting, and stab a thing that's already lying down.")
				await t.npc("I'm not having dinner with that. I'll have it here. With the fish. The fish were never at the battle, and don't pretend to have been.")
				_heard(4)
			elif Quest.done("laurels"): await t.npc("She showed me the arrow. She'd kept it. Said it was the only one that itched.")
			else: await t.npc("Fish here are asleep. You put your line in, shut your eyes, and wait for one of you to wake up. Level 86. It isn't as easy as it looks.")
		"la_mabel": await t.npc("Lovely to meet you, dear. That's a nice purse. Would you like it back?")
		"la_steward": await t.npc("Very good to see somebody with both knees. The shop is on trust. I count it twice a day.")
		"la_loam": await t.npc("Golden onions, from level 85. Evenbells, from 90. I once talked a forest into going home. An onion is harder. An onion has nothing to lose.")
		"la_crabtree": await t.npc("I rowed round the world to get away from the sea. Then I found out what's round the world. It's more of it."); t.leave(); Travel.open("ship", "laurels")
		"la_mate": await t.npc("The Laurels, is it? Five days. It's where they go when they've finished. You don't have to have finished to visit."); t.leave(); Travel.open("ship", "saltwhistle")
		"la_knight": await t.npc(["Is it dinner?", "I'm not asleep. I'm guarding this chair.", "In my day the monsters had manners.", "I had a horse, you know. Better company than most people. Worse at cards.", "Wake me if there's a war. No, don't."].pick_random())
		"la_grizelda": await _grizelda(t)
		_: return false
	return true

func _matron(t: Talk) -> void:
	match Quest.stage("laurels"):
		0:
			await t.npc("Wipe your feet. Are you retiring, or visiting?")
			await t.me("Visiting.")
			await t.npc("Shame. You've the look of somebody who could do with a sit down. It's the Founders' Dinner this week, and I've nine places laid, and nobody who'll sit in them.")
			await Quest.offer(t, "laurels", "What's the matter with them?", "I'll leave you to it.")
		1: await t.npc("Sir Roderick's on the lawn. Dame Philippa's up by the altar. Old Nock's at the pond, sulking. Find out what it is this time.")
		2:
			await t.me("They all say they killed the same dragon.")
			await t.npc("Grizelda. Yes.")
			await t.npc("Do you know, in forty years, not one of them has thought to go and ask her?")
			await t.me("Ask her? But she's...")
			await t.npc("Down the cellar steps, in the north-west. The very large door. Knock loudly. She'll have her wireless on.")
		3: await t.npc("A match? At her age? ...Go on, then. It'll do her good. Do mind the rug.")
		4:
			await t.npc("I heard. The whole island heard. She's been humming. Now, I've a dinner for nine, and one of them eats like a dragon.")
			if await t.take([["cake", 3], ["shark", 3]]):
				Quest.to("laurels", 5)
				await t.npc("Three cakes and three grinners. That's her starter. Give me a moment, and then come and tell me when you're ready to sit down.")
			else: await t.npc("Three cakes and three cooked grinners, please. The onions I've got.")
		5:
			if await t.ask(["I'm ready.", "I need to wash my hands."]) != 0: return
			await t.note("The clubhouse is full. Sir Roderick is at one end of the table, and Dame Philippa is at the other. Old Nock has brought a fish. Then the floor shakes, and the door opens, and has to be opened again, wider.")
			await t.other("la_grizelda", "Good evening. I believe you have all been telling people I'm dead.")
			await t.note("Nobody has ever heard anything as quiet as that room.")
			await t.other("la_barnaby", "...Madam. You look very well.")
			await t.other("la_grizelda", "The bread knife tickled. The word was kind. The arrow itched for a month. I went to sleep, because it was a Tuesday and I was tired, and when I woke up there was a SONG.")
			await t.other("la_hesper", "Two songs.")
			await t.other("la_nock", "...I've still got my bow. If you ever wanted. For old times.")
			await t.other("la_grizelda", "Pass the grinner, dear.")
			await t.note("Later there's singing. They change the words.")
			await t.npc("Nine sat down, and nine got up again. That's never happened before. They've had a whip-round. It's leaves, mostly, but they mean it.")
			Quest.finish("laurels")
		_:
			await t.npc("They've put her name on the rota. Thursdays. Sir Roderick does the washing up, and she dries.")
			if not Game.owns("la_wreath") and await t.ask(["I've lost my wreath.", "I'm glad."]) == 0: Game.give("la_wreath"); await t.npc("They grow on trees, dear. Here.")

func _grizelda(t: Talk) -> void:
	match Quest.stage("laurels"):
		0, 1: await t.npc("Whatever you are selling, I have one.")
		2:
			await t.npc("Yes? Speak up. If it's about the smoke, it's a kettle.")
			await t.me("Are you Grizelda? The dead one?")
			await t.npc("Ha! Is THAT what they're saying? Forty years I've lived under their feet. I knock on the ceiling when they sing. They think it's the pipes.")
			await t.me("They won't have dinner together. Each of them says they killed you.")
			await t.npc("Nobody has so much as given me a proper fight. They poked me, they shouted, and I had a nap.")
			await t.npc("I'd come to dinner. I'd like that. But I'd want to arrive as somebody who had LOST to somebody, and could be gracious about it.")
			await t.npc("Bring food. Your own, I mean. I hit quite hard. Then ask me for a match.")
			Quest.to("laurels", 3)
		3: await t.npc("When you're ready, dear. Say the word, and I'll move the good vase.")
		4, 5: await t.npc("You were WONDERFUL. That thing you did with your feet. I haven't been so out of breath since the Third Age. What does one wear, to a dinner?")
		_: await t.npc("Another match? I'd love one. The grandchildren are here, so do forgive the noise.")

func gaffer() -> Array: return [["laurels", "I hear you had dinner with a dragon. My aunt did that once. It was a short dinner."]]

func shots(t: Node) -> void: await load("res://scripts/content/laurels/shots.gd").run(t, self)
func test(t: Node) -> void: await load("res://scripts/content/laurels/checks.gd").run(t, self)
