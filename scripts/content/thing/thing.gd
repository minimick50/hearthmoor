extends Pack
## Who Ate the Fire? For eighty years everybody has known what happened to the Hearth: something came down off the moor and ate it. The Keeper of the
## time said so, and said it to the ashes. The Hearth burns on what it is told, and it was told a lie, and the lie has been hungry ever since.

const QUEST := "ate"
## Who saw it, or whose grandmother did: what they say it was. Each one is a shape that it can take: [model, scale, how it hits, how fast, a word for it].
const SEEN := {
	"gaffer": [["It was a GOOSE. My grandad saw it. It was the size of a barn, and it had a look in its eye.", "It put its head down the hearth, and it swallowed, and that was that. You could see the glow going down its neck.", "Don't tell Tansy. She'll want to keep it."], ["goose", 3.2, "melee", 4, "goose"]],
	"baker": [["All mouth. My great-aunt always said so. No legs, no tail. It was a mouth, and it was coming up through the cobbles.", "It ate the fire, and then it ate four loaves, and then it said EXCUSE ME.", "So we've always been a bit careful, as a family, about what we leave out overnight."], ["sands_maw", 1.5, "magic", 5, "mouth"]],
	"smith": [["Iron. It was made of iron, and it rang when it walked. My grandfather hit it with a hammer.", "He said that it was a good note. A sort of an E.", "Took the fire in both hands, like a loaf, and put it in its chest. That's how I was told it."], ["golem", 1.5, "melee", 5, "iron man"]],
	"priest": [["It is written down, in fact. My predecessor saw it from the porch. It had wings, he says, and a very disapproving face.", "It perched on the edge, and breathed in.", "He preached about it every week for a year. The chapel was never so full. ...I do sometimes wonder about that."], ["gargoyle", 1.5, "magic", 4, "angel"]]}
const NAMES := {"gaffer": "Gaffer Bly", "baker": "Marla", "smith": "Garrick", "priest": "Father Aldous"}

func _init() -> void: id = "thing"

func tables() -> Dictionary:
	return {
		"NPCS": {
			"wh_thing": {"name": "The Thing That Ate the Fire", "examine": "It is whatever they said it was.", "model": "goose", "scale": 3.2, "level": 60, "hp": 200, "atk": 60, "def": 50, "max": 12, "speed": 4, "aggressive": true, "style": "melee", "respawn": 9999, "size": 1, "boss": true, "called": true, "every": 3, "always": [], "drops": [], "brain": func(n: Npc) -> bool: return _brain(n)},
			"wh_fib": {"name": "The Fib", "examine": "It is about as big as a cat, and it is not telling you the truth about that either.", "model": "dust_sheet", "tint": {"body": "#6a5c84", "wing": "#8a7aa6"}, "scale": 0.5, "options": ["Talk-to"], "if": func() -> bool: return Quest.done(QUEST)}},
		"QUESTS": {"ate": {"giver": "ha_wilf", "name": "Who Ate the Fire?", "points": 3, "region": "Hearthmoor", "level": "Hard", "length": "Medium", "start": "Talk to Wilf Tallow, by the Hearth, once it has become a very good fire.",
			"needs": {"quests": ["keeping"], "combat": 35},
			"stages": {1: "Something is walking round the Hearth at night, leaving sooty footprints. Wilf thinks that it is the Thing That Ate the Fire, eighty years ago. I should ask the oldest families in Hearthmoor what it looked like: Gaffer Bly, Marla the baker, Garrick the smith and Father Aldous.",
				2: "Four people, and four completely different monsters. I should tell Wilf.", 3: "Wilf's grandmother was the Keeper that night, and there is a page torn out of her book. She never threw anything away. She used to say that a loose stone was as good as a drawer. I should look under the Hearth.",
				4: "The page says that nothing ate the fire. Gran Tallow was making soup, and it boiled over. She told the town a story, and she told it to the ashes, and it has been true ever since. After dark, I should read out what really happened, by the Hearth, where it can hear. I do not think that it is going to like it.",
				5: "The Thing is much smaller now. I should talk to Wilf."},
			"rewards": {"xp": {"firemaking": 6000, "attack": 5000, "defence": 5000, "slayer": 4000}, "items": [["keeper_coat", 1], ["gran_ladle", 1]], "text": ["Wilf's coat. He says that you've earned it more than he has"]}}},
		"COLLECTION": {"Hearthmoor's Own": ["keeper_coat", "gran_ladle"]}}

func gifts() -> Array: return ["torn_page", "keeper_coat", "gran_ladle"]

func build_late(m: MapData) -> void:
	m.npc("wh_fib", 60, 63, 1)
	m.icons.append(["quest", 65, 62, QUEST])

static func told() -> Array: return Game.flags.get("wh_told", [])
static func shape(k: int) -> Array: return SEEN[SEEN.keys()[k % 4]][1]

# ---------------------------------------------------------------- the fight
var _foe: Npc = null
var _form := -1
var _wait := 0
func out() -> bool: return is_instance_valid(_foe) and not _foe.dead

func begin() -> void:
	stop()
	var lv := clampi(Game.combat_level(), 30, 110)
	_form = -1
	_foe = Game.world._add_npc("wh_thing", Vector2i(63, 65), 7)
	_foe.temp = true
	_foe.def = _foe.def.duplicate()
	_foe.def["level"] = lv
	_foe.def["atk"] = lv
	_foe.def["def"] = int(lv * 0.8)
	_foe.def["max"] = 3 + lv / 8
	_foe.max_hp = 50 + lv * 4
	_foe.hp = _foe.max_hp
	_turn(0)
	_foe.target = Game.player
	_foe.attack_cd = 4
	Game.world._wake()
	Game.world.burst(_foe.position + Vector3(0, 1.2, 0), Color("#4a3f5a"), 40)
	Sfx.jingle("new_place")
	Packs.named("hearth").call("hearth").set_model("ha_1")

## It is one of the things that people said, and then another.
func _turn(k: int) -> void:
	_form = k
	var s := shape(k)
	var d := _foe.def
	d["model"] = s[0]; d["scale"] = s[1]; d["style"] = s[2]; d["speed"] = s[3]
	if s[2] != "melee": d["range"] = 6
	else: d.erase("range")
	_foe.tell = {}
	if _foe.awake:
		_foe.refresh()
		var i := 0
		for mat: String in _foe.model.surfaces.keys(): _foe.model.tint(mat, Color(["#6a5c84", "#8a7aa6", "#54486c"][i % 3])); i += 1
	Game.world.burst(_foe.position + Vector3(0, 1.0, 0), Color("#6a5a7c"), 26)
	_foe.say(["I WAS A GOOSE.", "I WAS ALL MOUTH.", "I WAS MADE OF IRON.", "I HAD WINGS."][k], 3.0)

func _brain(n: Npc) -> bool:
	if n != _foe: return false
	var k := clampi(int((1.0 - float(n.hp) / n.max_hp) * 4.0), 0, 3)
	if k != _form and n.tell.is_empty(): _turn(k); n.attack_cd = 3; return true
	_wait += 1
	# Every so often it takes a mouthful of the fire, and everybody near it is colder for it.
	if _wait % 26 == 0 and n.tell.is_empty():
		n.say("AND THEN I ATE IT.", 2.0)
		Hazard.strike(Hazard.around(n.tile, 2), 4, 4 + int(n.def.max) / 2, 6 + int(n.def.max), "#6a4a9a")
		n.attack_cd = 5
		return true
	return false

func stop() -> void:
	Hazard.clear()
	if is_instance_valid(_foe) and Game.world.npcs.has(_foe): Game.world.remove_npc(_foe)
	_foe = null

func started() -> void: _foe = null
func tick() -> void:
	if not out(): return
	var p: Player = Game.player
	if p.dying: return
	if not Rect2i(48, 46, 32, 34).has_point(p.tile):
		stop()
		Game.say("Behind you, the square goes quiet. It has gone to think of something bigger to have been.", Color("#7f0000"))
		Packs.named("hearth").call("dress")

func killed(n: Npc) -> void:
	if n != _foe: return
	Hazard.clear()
	_foe = null
	Quest.to(QUEST, 5)
	Packs.named("hearth").call("dress")
	Game.world.later(3, func() -> void: Game.say("It gets smaller, and smaller, and then it is about the size of a cat, and it will not look at anybody.", Color("#7f0000")))
	for f in Game.world.npcs: if f.awake and f.max_hp <= 0 and f.dist(Game.player.tile) < 9 and randf() < 0.5: f.play("clap", 1.6)

## Nobody dies of a story.
func rescued() -> bool:
	if not out(): return false
	stop()
	Game.player.dying = false
	Game.player.model.shot = ""
	Game.hp = Game.max_hp()
	Game.player.teleport(Vector2i(63, 70))
	Game.say("You wake up by the fountain. Somebody has put a blanket on you. It was only a story, and it is not finished.", Color("#7f0000"))
	Packs.named("hearth").call("dress")
	return true

# ---------------------------------------------------------------- the Hearth
## What else can be done at the Hearth while this is going on.
func at_hearth() -> Array: return ["Look-underneath"] if Quest.at(QUEST, 3) else (["Read-it-out"] if Quest.at(QUEST, 4) and not out() else [])

func act(o: WorldObject, opt: String) -> bool:
	if o.id != "ha_hearth": return false
	match opt:
		"Look-underneath":
			Game.player.start("bend", 4, func() -> bool:
				if not Quest.at(QUEST, 3): return false
				Game.give("torn_page")
				Quest.to(QUEST, 4)
				Game.say("One of the stones is loose. Behind it there are three buttons, a very good spoon, and a page out of a book, scorched along one edge. There is soup on it.", Color("#7f0000"))
				read()
				Packs.named("hearth").call("dress")
				return false)
		"Read-it-out": _aloud()
		_: return false
	return true

func item_options(item: String) -> Array: return ["Read"] if item == "torn_page" else []
func item_act(item: String, _slot: int, opt: String) -> bool:
	if item != "torn_page" or opt != "Read": return false
	read()
	return true
func read() -> void:
	Game.hud.windows.open_book("The scorched page", "I was making SOUP.\n\nIt was the big pot, for the whole street, and I turned round to talk to Agnes, and it boiled over. All of it. It was a very wet soup. Out it went. A fire that had been in for six hundred years.\n\nThey all came running, and they said, Tallow, what HAPPENED? And I said, something ate it. I don't know why. It just came out.\n\nAnd they said, what did it look like?\n\nAnd I said, big.\n\nI told the ashes, too. I said it so often that I very nearly saw it. I'm sorry. I'd light it again, but it won't take. I think that it knows.")

func _aloud() -> void:
	if not Game.has("torn_page"): Game.give("torn_page")
	if not Hours.night(): Game.say("Not in broad daylight. It is only ever there after dark, and it ought to hear this."); return
	Game.hud.choose("You stand in front of the fire, with everybody looking at you, and unfold the page.", ["\"She was making soup.\"", "Not yet."], func(i: int) -> void:
		if i != 0: return
		Game.player.say("She was making soup!", 3.0)
		Game.say("There is a silence. Then something behind the fire says, quite distinctly, \"NO.\"", Color("#7f0000"))
		Game.world.later(4, func() -> void: if Quest.at(QUEST, 4) and not out(): begin(); Packs.named("hearth").call("_flame")))

# ---------------------------------------------------------------- talk
func talk(t: Talk, who: String, _opt: String) -> bool:
	if SEEN.has(who) and Quest.at(QUEST, 1) and not who in told():
		await t.me("Do you know what ate the fire?")
		for l: String in SEEN[who][0]: await t.npc(l)
		Game.flags["wh_told"] = told() + [who]
		Game.say("That makes %d of 4. So far it was a %s." % [told().size(), ", and a ".join(told().map(func(w: String) -> String: return SEEN[w][1][4]))], Color("#000080"))
		if told().size() == 4: Quest.to(QUEST, 2)
		return true
	if who == "wh_fib": await _fib(t); return true
	if who == "ha_wilf" and Hearth.lit(): return await _wilf(t)
	return false

func _wilf(t: Talk) -> bool:
	match Quest.stage(QUEST):
		0:
			if Hearth.step() < 5 or Hearth.owed() > 0 or not Quest.can_start(QUEST): return false
			await t.npc("Have you got a minute? Only, I found these. By the fire, this morning. Footprints. Sooty ones. They go round, and round, and then they stop, and then they start again, BIGGER.")
			await t.me("What do you think it is?")
			await t.npc("I think it's come back. The Thing That Ate the Fire. Eighty years ago. My gran was the Keeper. She SAW it.")
			if await Quest.offer(t, QUEST, "What did it look like?", "I'm sure it's a dog."):
				await t.npc("That's just it. She'd only ever say that it was big. But she wasn't the only one there. The old families would know. Gaffer Bly. Marla. Garrick, at the forge. Father Aldous has it written down somewhere.")
				await t.npc("You ask them. If we know what it is, we'll know what to... hide behind.")
			return true
		1:
			var left: Array = SEEN.keys().filter(func(w: String) -> bool: return not w in told())
			await t.npc("You still want %s. Somebody must have had a good look at it." % ", and ".join(left.map(func(w: String) -> String: return NAMES[w])))
			return true
		2:
			await t.npc("Well? What was it?")
			await t.me("It was a goose, a mouth, an iron man and a disapproving angel.")
			await t.npc("What, all FOUR of them?")
			await t.me("Nobody saw the same thing. Nobody saw it at all. It was always somebody's grandmother.")
			await t.npc("But she wrote it down. Gran wrote everything down. It's all in the Keeper's book, what they had for dinner, who came by... Only, there's a page gone. That night. It's been torn out.")
			await t.npc("She never threw anything away. She'd say, a loose stone's as good as a drawer. ...She'd say that a LOT, now that I think about it. Usually when she was sitting on that.")
			Quest.to(QUEST, 3)
			Packs.named("hearth").call("dress")
			return true
		3: await t.npc("Under there? I've sat on that stone for forty years. It ROCKS. I thought that it was me."); return true
		4:
			await t.me("It was soup, Wilf.")
			await t.npc("...Soup.")
			await t.npc("Eighty years. My gran, and my dad, and me. Keeping a fire that went out because of SOUP.")
			await t.npc("And she told it to the ashes. And it burns on what it's told. Oh, no. So it isn't that something ate it. It's that we SAID so. For eighty years. No wonder it's hungry.")
			await t.npc("Somebody's got to tell it the truth, then. Out loud, after dark, where it can hear. I'd do it myself, but it's... she's my gran.")
			return true
		5:
			await t.npc("I heard all of it. Everybody did. There was a bit of a silence, and then Marla laughed. And then all of them did. I've never heard this square laugh like that.")
			await t.npc("I thought that I'd mind. But somebody came up and said, a six-hundred-year-old fire, and she put it out with SOUP, and shook my hand. I think she's a hero.")
			await t.me("What about the Thing?")
			await t.npc("It's behind the bench. It's about so big. It told me that it was a duke. I gave it a bun.")
			await t.npc("Here. You have the coat. It says KEEPER on it, and I reckon that's you. And that's her ladle. Marla says that there's a dent in it the shape of my dad.")
			if Game.has("torn_page"): Game.remove_item("torn_page")
			Quest.finish(QUEST)
			Hearth.told("SOUP! It was SOUP! I've told everybody. I've told people who already knew.", 40.0)
			return true
	return false

func _fib(t: Talk) -> void:
	await t.npc(["I am a duke.", "I once ate a bridge. It's all right, they'd finished with it.", "I'm taller than this. I'm sitting down.", "I have a boat. It's away.", "I'm not cold. I'm just sitting here because the view's good. ...Budge up a bit?", "I know the King. Which king? All of them.", "I invented soup.", "I've never told a lie in my life. That's one."].pick_random())
	if randf() < 0.3: await t.me("Is that true?"); await t.npc("...It's a bit true.")

func gaffer() -> Array: return [["ate", "SOUP. All my life I've been frightened of that goose. I went and apologised to Duchess, just in case."]]
func test(t: Node) -> void: await load("res://scripts/content/thing/checks.gd").run(t, self)
