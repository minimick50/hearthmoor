extends Pack
## Four quests that go with the Trades Cellar and the Unders: a form with too many signatures, a brother with a ball of string,
## stairs that move, and what to do with the first fire once somebody has put it out.
const D := preload("res://scripts/content/delves/rows.gd")
const HEARTHS := [["Hearthmoor", 76, 61, "The baker's boy cheers. The kettle was on."], ["Tallowgate", 86, 204, "Four hundred candles in the street lean towards it."], ["Kettlebeck", 204, 199, "Something in the Great Kettle turns over, and purrs."], ["Tamarisk", 368, 82, "It is forty degrees in the shade. They are glad of it all the same."], ["Eaveswick", 420, 390, "The snow on the roof sits up and listens."]]
const NOTES := {15: "\"DAY 1. Tied string to rope. The candle says that I am going the wrong way. I am not taking directions from a candle. P.T.\"", 20: "\"DAY 6. Followed string. String had been moved. Goblins say they did not move it. Goblins say that the FLOOR moved. P.T.\"", 25: "\"DAY 11. Bees very kind. Heard shouting through the wall, east. It is three people having one argument. Going to sort it out. I am good with people. P.T.\""}
const CRACKS := {35: 9, 45: 12, 55: 15}

func _init() -> void: id = "tales"
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))

func tables() -> Dictionary: return {
	"NPCS": {
		"tl_perkin": {"name": "Perkin Tench", "examine": "He has string in his hair, and a map of somewhere that has moved.", "model": "human", "look": "tl_perkin", "options": ["Talk-to"], "if": func() -> bool: return Quest.done("tench")},
		"tl_perkin_down": {"name": "Perkin Tench", "examine": "He is sitting very still, in the hope that they will forget about him.", "model": "human", "look": "tl_perkin", "options": ["Talk-to"], "if": func() -> bool: return Quest.stage("tench") in [2, 3]}},
	"LOOKS": {"tl_perkin": {"skin": "#b87a50", "hair": "#8a2f1a", "shirt": "#4a6a7a", "legs": "#5a5040", "feet": "#2a231c", "trim": "#e8dcc0", "show": [], "parts": ["hair_curly", "goatee", "shirt", "vest", "sleeves", "trousers", "boots"]}},
	"OBJECTS": {
		"tl_note": {"name": "Note on a nail", "model": "sign_broom", "opt": ["Read"], "ex": "It is held up with a nail, and tied on with string, to be sure.", "h": 1.6, "if": func() -> bool: return Quest.started("tench")},
		"tl_crack": {"name": "Crack in the floor", "model": "glass_pit", "opt": ["Measure"], "ex": "It was not there last year. Perkin has written NOT HERE LAST YEAR next to it.", "h": 0.4, "scale": 0.5, "if": func() -> bool: return Quest.started("stairs")},
		"tl_hearth": {"name": "Cold hearth", "model": "tl_hearth", "opt": ["Light", "Look-at"], "ex": "It ought to be lit. Everybody is standing round it, waiting.", "h": 1.2}},
	"QUESTS": {
		"ropes": {"giver": "tr_bettany", "name": "One Signature Too Many", "points": 1, "region": "Hearthmoor", "level": "Easy", "length": "Short", "start": "Talk to Bettany Tull in the Trades Cellar, down the steps on the west side of Hearthmoor's square.", "icon": "tr_guild_hat",
			"stages": {1: "To join the guild I need a form signed by everybody in the Trades Cellar. I have to finish an order from the board, touch 10 lit posts on the Rungs, hit 10 things for Serjeant Pell, and mend one thing for Hob. Then I take the form to Bettany.", 2: "My form has five signatures on it. There were only four to get. Bettany wants to know who has been signing guild forms. I should ask Hob and the Serjeant, look at the charm bench, and then tell her."},
			"rewards": {"xp": {"construction": 400, "agility": 400, "crafting": 400}, "items": [["tr_guild_hat", 1], ["tr_acorn", 2]], "text": ["Membership of the guild, and 20 chits"]}},
		"tench": {"giver": "dl_orla", "name": "Down and Out", "points": 2, "region": "The Unders", "level": "Medium", "length": "Medium", "start": "Talk to Orla Tench, by the silk stall in Hearthmoor.", "needs": {"combat": 15}, "bring": ["trout"], "icon": "dl_lamp",
			"stages": {1: "Orla's brother Perkin went into the Unders three weeks ago with a sandwich and a ball of string. He always leaves notes. I should look near the ropes in the Wax Cellar, the Snib Drains and the Honey Vaults.", 2: "Perkin has gone to settle an argument between three people, east of the bees. That will be the Brothers' Barrow, in the ogre hills. I should find him there.", 3: "He is stuck behind the brothers, and they will not stop until somebody makes them. I should beat all three, and then tell Perkin that it is over.", 4: "Perkin is on his way home. I should go and tell Orla."},
			"rewards": {"xp": {"hitpoints": 2500, "slayer": 1500}, "items": [["dl_lamp", 1]], "text": ["Perkin Tench, back in Hearthmoor, with ideas"]}},
		"stairs": {"giver": "tl_perkin", "name": "Somebody Is Moving the Stairs", "points": 2, "region": "The Unders", "level": "Hard", "length": "Medium", "start": "Talk to Perkin Tench in Hearthmoor, once he is back.", "needs": {"quests": ["tench"], "combat": 45}, "bring": ["rope", "yew_plank"], "icon": "rope",
			"stages": {1: "Perkin says that every dungeon is a little further along than it was last year. He has given me a plumb line. I should measure the cracks near the ropes in the Counterfeit Mint, the Runaway and the Lens House.", 2: "I have three measurements: 9, 12 and 15. Perkin will know what they mean.", 3: "They all lean towards the same place, and it is the middle of Hearthmoor. I should hang the plumb line in the fountain, and listen.", 4: "Something under the town is pulling everything towards it, because it is cold and wants company. Perkin says that nobody can stop it, but that somebody could at least join up the ropes. He needs 6 ropes and 4 yew planks."},
			"rewards": {"xp": {"construction": 6000, "agility": 6000, "sailing": 2000}, "text": ["Orla's ropes: right-click her to be lowered straight into any dungeon that you have beaten"]}},
		"embers": {"giver": "tl_perkin", "name": "Home Fires", "points": 4, "region": "Everywhere", "level": "Expert", "length": "Medium", "start": "Beat the First Fire in the Under-Hearth, and then talk to Perkin Tench.", "needs": {"quests": ["stairs"], "skills": {"firemaking": 75}, "combat": 90}, "icon": "tl_ember",
			"stages": {1: "Every fire in the world was lit from the one that I put out, and they are all going cold. There is one ember left. I should take it to the hearths in Hearthmoor, Tallowgate, Kettlebeck, Tamarisk and Eaveswick, and light them from it.", 2: "All five are burning, and the ember is nearly gone. It belongs at the bottom of the Under-Hearth, where it came from. What happens to it there is up to me."},
			"rewards": {"xp": {"firemaking": 30000, "hitpoints": 20000, "prayer": 15000}, "items": [["tl_lantern", 1]]}}},
	"COLLECTION": {"Tales": ["tl_lantern"]}}

func gifts() -> Array: return ["tl_plumb", "tl_ember", "tl_lantern"]

func build_late(m: MapData) -> void:
	for lv: int in NOTES: _hang(m, lv, "tl_note", {"lv": lv})
	for lv: int in CRACKS: _hang(m, lv, "tl_crack", {"lv": lv})
	var barrow := D.spec(30)
	var o: Array = m.plots[barrow.name]
	var t := D.pt(30, 1, 8)
	m.npc("tl_perkin_down", o[0] + t.x, o[1] + t.y, 0)
	var clear: Callable = preload("res://scripts/content/vale/rows.gd").clear
	var at: Vector2i = clear.call(m, 61, 73)
	m.npc("tl_perkin", at.x, at.y, 1)
	for i in HEARTHS.size():
		at = clear.call(m, HEARTHS[i][1], HEARTHS[i][2])
		m.obj("tl_hearth", at.x, at.y, 0, {"k": i})

## Something on the wall of the first room of a dungeon, where nobody has to walk.
func _hang(m: MapData, lv: int, what: String, data: Dictionary) -> void:
	var o: Array = m.plots[D.spec(lv).name]
	var b := D.box(lv, D.plan(lv)["in"])
	for z in range(b.position.y + 1, b.end.y - 1): for x in range(b.position.x + 1, b.end.x - 1):
		var i := m.idx(o[0] + x, o[1] + z)
		if m.blocked[i] or m.taken[i] or m.ground[i] == MapData.T.VOID or absi(x - b.get_center().x) + absi(z - b.get_center().y) < 3: continue
		m.obj(what, o[0] + x, o[1] + z, 0, data)
		return
	push_error("no wall for %s in %d" % [what, lv])

func started() -> void: for o in Game.world.objects: if o.id == "tl_hearth": _glow(o)

func _glow(o: WorldObject) -> void:
	var cold := Quest.at("embers", 1) and flag("tl_hearths") & (1 << int(o.data.k)) == 0
	o.set_model("tl_hearth" if cold else "tl_hearth_lit")
	o.def.name = "Cold hearth" if cold else "Town hearth"
	o.def.options = ["Light", "Look-at"] if cold else ["Warm-hands", "Look-at"]

# ---------------------------------------------------------------- what is clicked
func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"tl_note":
			var lv := int(o.data.lv)
			Game.say(NOTES[lv], Color("#000080"))
			Game.flags["tl_notes"] = flag("tl_notes") | {15: 1, 20: 2, 25: 4}[lv]
			if flag("tl_notes") == 7 and Quest.at("tench", 1): Quest.to("tench", 2); Game.world.refresh_conditions()
		"tl_crack": _measure(int(o.data.lv))
		"tl_hearth":
			if opt == "Look-at": Game.say(o.def.examine if o.def.options[0] == "Light" else "There is always somebody sitting by it.")
			elif opt == "Light": _kindle(o)
			else: Game.energy = minf(100.0, Game.energy + 10.0); Game.stats_changed.emit(); Game.say("That is better.")
		"tr_bench":
			if not Quest.at("ropes", 2) or flag("tl_clues") & 4 != 0: return false
			_clue(4)
			Game.say("There are three candle stubs on the charm bench, and one slipper under it. It has a T sewn into the heel.", Color("#7f0000"))
		"fountain":
			if opt != "Fill" or not Quest.at("stairs", 3) or not Game.has("tl_plumb"): return false
			_listen()
		_: return false
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if item == "tl_plumb":
		if e.id == "tl_crack": _measure(int((e as WorldObject).data.lv)); return true
		if e.id == "fountain":
			if Quest.at("stairs", 3): _listen()
			else: Game.say("It hangs straight down, and then, very slightly, it does not.")
			return true
	if item == "tl_ember" and e.id == "tl_hearth": _kindle(e as WorldObject); return true
	return false

func _measure(lv: int) -> void:
	if not Quest.at("stairs", 1): Game.say("It is %d fingers wide, and it is not going to get any narrower." % CRACKS[lv]); return
	if not Game.has("tl_plumb"): Game.say("You need Perkin's plumb line."); return
	Game.player.play("bend", 0.8)
	Game.say("The line leans, all by itself. %d fingers, towards the town." % CRACKS[lv], Color("#000080"))
	Game.flags["tl_cracks"] = flag("tl_cracks") | {35: 1, 45: 2, 55: 4}[lv]
	if flag("tl_cracks") == 7: Quest.to("stairs", 2)

func _listen() -> void:
	Game.player.play("bend", 1.0)
	Sfx.play("bell", 0.3)
	Game.say("You let the line down into the fountain. It goes much further than a fountain ought to.")
	Game.say("Something takes hold of the other end, quite gently. \"COLD,\" it says, up the string. \"COLD. COME CLOSER.\"", Color("#7f0000"))
	Quest.to("stairs", 4)

func _kindle(o: WorldObject) -> void:
	if not Quest.at("embers", 1): return
	if not Game.has("tl_ember"): Game.say("You need the last ember. Perkin is looking after it."); return
	var k := int(o.data.k)
	Game.player.play("bend", 0.9)
	Sfx.play("fire")
	Game.flags["tl_hearths"] = flag("tl_hearths") | (1 << k)
	Game.world.burst(o.center() + Vector3(0, 1.0, 0), Color("#ff9030"), 20)
	Game.say(HEARTHS[k][3], Color("#7f0000"))
	_glow(o)
	if flag("tl_hearths") == (1 << HEARTHS.size()) - 1: Quest.to("embers", 2)

# ---------------------------------------------------------------- things that count
func noted(kind: String, _what: String, n: int) -> void:
	if not Quest.at("ropes", 1) or not kind in ["order", "post", "drill", "mend"]: return
	var k := "tl_sign_" + kind
	var want := 1 if kind in ["order", "mend"] else 10
	if flag(k) >= want: return
	Game.flags[k] = flag(k) + n
	if flag(k) >= want: Game.say("%s signs your form." % {"order": "Bettany", "post": "Somebody at the Rungs", "drill": "Serjeant Pell, very loudly,", "mend": "Hob"}[kind], Color("#7f0000"))

func killed(n: Npc) -> void:
	if n.id == "dl_b30" or n.id == "dl_b30b" or n.id == "dl_b30c":
		if Quest.at("tench", 3) and not Game.world.npcs.any(func(o: Npc) -> bool: return o.id.begins_with("dl_b30") and o != n and not o.dead): Game.flags["tl_peace"] = 1; Game.say("It is suddenly very quiet. From the next room somebody says: \"...Is it over?\"")

func _signed() -> bool: return flag("tl_sign_order") >= 1 and flag("tl_sign_mend") >= 1 and flag("tl_sign_post") >= 10 and flag("tl_sign_drill") >= 10

# ---------------------------------------------------------------- talk
func talk(t: Talk, who: String, _opt: String) -> bool:
	match who:
		"tr_bettany": return await _bettany(t)
		"tr_hob":
			if not Quest.at("ropes", 2): return false
			await t.npc("Five? I only signed the once. I know, because I put the pen down afterwards, and I haven't seen it since.")
			await t.npc("That's guild pencil, that is. Soft. There's only one guild pencil, and it lives behind somebody's ear.")
			_clue(1)
			return true
		"tr_serjeant":
			if not Quest.at("ropes", 2): return false
			await t.npc("MIDNIGHT! I WAS OILING THE SACK! SOMEBODY WALKED PAST! ARMS OUT! EYES SHUT! CARRYING A CANDLE!")
			await t.me("Who was it?")
			await t.npc("DIDN'T LIKE TO SAY ANYTHING! YOU'RE NOT SUPPOSED TO WAKE THEM!")
			_clue(2)
			return true
		"dl_orla": return await _orla(t)
		"tl_perkin": await _perkin(t)
		"tl_perkin_down":
			if Quest.at("tench", 2):
				await t.npc("Shh! They're on the inheritance again. Is it Tuesday?")
				await t.me("Are you Perkin? Orla sent me.")
				await t.npc("I came in to help. I said, \"Gentlemen, what would your mother say?\" It turns out that that's what it's ABOUT. I've been behind this coffin for nine days.")
				await t.npc("There's a door between me and them, and I'd like there to go on being one. Could you make them stop? All three, or the other two just start again.")
				Quest.to("tench", 3)
			elif flag("tl_peace") == 0: await t.npc("I can still hear them. All three, mind. It's no good only winning two thirds of an argument.")
			else:
				await t.npc("Oh, listen to that. Nothing. It's BEAUTIFUL.")
				await t.npc("I'll follow my string home. If it hasn't moved. Tell Orla to put the kettle on.")
				Quest.to("tench", 4)
				Game.world._wake()
		_: return false
	return true

func _clue(bit: int) -> void: Game.flags["tl_clues"] = flag("tl_clues") | bit

func _bettany(t: Talk) -> bool:
	match Quest.stage("ropes"):
		0:
			if not Game.flags.has("tr_met"): return false
			if await t.ask(["Can I join the guild?", "I had a different question."]) != 0: return false
			await t.npc("You can fill in the form. Four signatures. One from me, for finishing an order.")
			await t.npc("One from the Rungs, for ten posts. One from the Serjeant, for hitting ten things that she tells you to. And one from Hob, for mending something.")
			await Quest.offer(t, "ropes", "I'll get them signed.", "I don't like forms.")
			return true
		1:
			if not _signed():
				await t.npc("Let me see. Order: %s. Rungs: %s. Serjeant: %s. Hob: %s." % ["signed" if flag("tl_sign_order") >= 1 else "not yet", "signed" if flag("tl_sign_post") >= 10 else "%d of 10" % flag("tl_sign_post"), "signed" if flag("tl_sign_drill") >= 10 else "%d of 10" % flag("tl_sign_drill"), "signed" if flag("tl_sign_mend") >= 1 else "not yet"])
				return false
			await t.npc("One, two, three, four... five.")
			await t.npc("There are five signatures on this. There are only four people. That's... I can't stamp that. Somebody has been signing guild forms, and I'd like to know who.")
			await t.npc("Ask Hob. Ask the Serjeant. Have a look round the charm bench. Then come and tell me, and I'll have it out with them.")
			Quest.to("ropes", 2)
			return true
		2:
			if await t.ask(["I know who signed it.", "I'm still looking."]) != 0: return false
			match await t.ask(["Hob.", "The Serjeant.", "You did. In your sleep.", "A mouse."]):
				2:
					if flag("tl_clues") != 7: await t.npc("That's a serious thing to say to a clerk. Have you asked everybody? Have you looked at the bench?"); return true
					await t.me("It's in guild pencil. The Serjeant saw you, at midnight, with your eyes shut. And there's one slipper under the charm bench.")
					await t.npc("...I wondered where that had got to.")
					await t.npc("I've been doing paperwork in my sleep. I've been doing it BETTER. Look at that loop on the T.")
					await t.npc("Well. It's a genuine signature of the guild clerk. Two of them. You're in twice. Welcome to the guild.")
					preload("res://scripts/content/trades/orders.gd").pay(20)
					Quest.finish("ropes")
				3: await t.npc("The mice have their own forms.")
				_: await t.npc("I'd know their writing anywhere. It isn't.")
			return true
	return false

func _orla(t: Talk) -> bool:
	match Quest.stage("tench"):
		0:
			if not Game.flags.has("dl_met") or Quest.missing("tench").size() > 0: return false
			if await t.ask(["You look worried.", "I had a question about dungeons."]) != 0: return false
			await t.npc("It's my brother. Perkin. He draws the maps. He went down three weeks ago with a sandwich and a ball of string, and I've had the string back.")
			await Quest.offer(t, "tench", "I'll look for him.", "I'm sure he's fine.")
			return true
		1, 2, 3:
			if await t.ask(["About your brother...", "I had a question about dungeons."]) != 0: return false
			await t.npc({1: "He always leaves a note, near the rope. Wax Cellar, Snib Drains, Honey Vaults. That's the way he'd have gone.", 2: "The Brothers' Barrow? Oh, Perkin. He once tried to talk two dogs out of a fight. They made up, and bit him.", 3: "All three at once? Take food. And don't let him help."}[Quest.stage("tench")])
			return true
		4:
			await t.npc("He came up the hatch an hour ago, asked what day it was, and ate a whole pie. I could have hit him. I did, a bit.")
			await t.npc("Here. It was going to be his birthday present. He can have string.")
			Quest.finish("tench")
			Game.world._wake()
			return true
	return false

func _perkin(t: Talk) -> void:
	match Quest.stage("stairs"):
		0:
			await t.npc("They've moved. All of them. I drew that map in the spring, and it was RIGHT.")
			await Quest.offer(t, "stairs", "What has moved?", "Have a lie down.")
			if Quest.at("stairs", 1):
				await t.npc("The Unders! Every one's a bit further along than it was. There are cracks where the floor's stretched.")
				await t.npc("Take this. Hang it over the crack, and see how far it leans. The Mint, the Runaway and the Lens House. Near the rope.")
				Game.give("tl_plumb")
		1:
			if not Game.has("tl_plumb"): Game.give("tl_plumb"); await t.npc("I've another line. I've a lot of string.")
			await t.npc("The Mint, the Runaway and the Lens House. There's a crack near the rope in each. I've written on the wall.")
		2:
			await t.me("Nine, twelve and fifteen fingers. All leaning the same way.")
			await t.npc("Nine from the south. Twelve from the north-east. Fifteen from the far south. So if I draw the lines...")
			if await t.ask(["They cross in the middle of Hearthmoor.", "They cross in the sea.", "They cross in Tallowgate."]) == 0:
				await t.npc("...Under the fountain. We're standing on it.")
				await t.npc("Put the line down the fountain. All of it. And if anything pulls, let go.")
				Quest.to("stairs", 3)
			else: await t.npc("No, no, that's not... Tallowgate's in the south. It'd lean AWAY from... Look at the lines again.")
		3: await t.npc("The fountain. Plumb line. I'd do it, but I'm not allowed near water with string.")
		4:
			await t.npc("It's COLD? There's something under the town that's cold, and it's pulling eighteen dungeons in round itself like a blanket?")
			await t.npc("Well, I can't stop that. But if they're all coming here anyway, I can join up the ROPES. Six ropes and four yew planks, for the winch.")
			if await t.take([["rope", 6], ["yew_plank", 4]]):
				Game.remove_item("tl_plumb")
				await t.note("There is a good deal of hammering. Orla comes to look, and stays to do it properly.")
				await t.npc("There! Ask Orla for the ropes. Anywhere that you've come out of, she can drop you back into.")
				Quest.finish("stairs")
		_: await _embers(t)

func _embers(t: Talk) -> void:
	match Quest.stage("embers"):
		0:
			if flag("dl_100") == 0: await t.npc("It's still pulling. A finger a month. There's a door behind the houses with eighteen lamps on it, and I think that's where it all goes. I'd want to be about level 100."); return
			await t.npc("You put it OUT? The thing under the town? ...That was the First Fire. Every hearth there is was lit from it. My gran used to tell us that.")
			await t.npc("Only, have you noticed? The bread's not rising. The forge won't draw. It's going cold up here, too.")
			await Quest.offer(t, "embers", "There must be something left of it.", "I'll put on a jumper.")
			if Quest.at("embers", 1): _give_ember(); await t.npc("This was in your boot. One ember. Take it round the big hearths, and light them again. Here, Tallowgate, Kettlebeck, Tamarisk, and the one up on the Roof."); started()
		1:
			if not Game.has("tl_ember"): _give_ember(); await t.npc("You left it on the step. It's a good job that it's stubborn.")
			await t.npc("%d of the five are lit. It goes a bit dimmer each time, but it seems pleased about it." % range(5).filter(func(i: int) -> bool: return flag("tl_hearths") & (1 << i) != 0).size())
		2: 
			if not Game.has("tl_ember"): _give_ember()
			await t.npc("There's hardly any of it left. I think that it wants to go home. You know the way.")
			match await t.ask(["I'll take it down and light the First Fire again.", "I'll take it down and let it sleep.", "Not yet."]):
				0: await _home(t, true)
				1: await _home(t, false)
		_: await t.npc("Not a finger, all month. They've stopped. I went down with a ruler. It said, \"HELLO.\"" if flag("tl_lit") == 1 else "Not a finger, all month. They've stopped. It's very quiet down there. It's a nice sort of quiet.")

func _give_ember() -> void: Game.give("tl_ember")

func _home(t: Talk, lit: bool) -> void:
	Game.remove_item("tl_ember")
	Game.flags["tl_lit"] = 1 if lit else 0
	if lit:
		await t.note("You climb down past seventeen lamps, and put the ember on the cold stone. For a long time nothing happens.")
		await t.note("\"OH,\" it says. \"IT'S YOU.\" And then, after a while: \"THEY ARE ALL LIT. I CAN FEEL THEM. IS THAT WHAT IT IS LIKE, NOT BEING COLD?\"")
	else:
		await t.note("You climb down past seventeen lamps, and hold the ember in your hands until it is only warm, and then only grey.")
		await t.note("Nobody says anything. But all the way up again, the stone under your hand is as warm as a loaf.")
	await t.npc("The bread's risen. All of it. At once. Marla's had to open the windows.")
	await t.npc("She made you this. Orla did. There's a bit of every hearth in it.")
	Quest.finish("embers")
	started()

func gaffer() -> Array: return [["embers", "My fire went out, and then it came back on and said good morning. I said good morning. You have to."], ["stairs", "I've been saying for years that the stairs move. Nobody listened. They said that it was me."], ["tench", "Perkin Tench? He measured me once. I'd shrunk."], ["ropes", "You're in the guild twice, I hear. So you can vote against yourself."]]

func test(t: Node) -> void: await load("res://scripts/content/tales/checks.gd").run(t, self)

func shots(t: Node) -> void:
	Game.quests.tench = 100
	Game.world._wake()
	for n in Game.world.npcs: if n.id == "tl_perkin": t.go(n.tile.x, n.tile.y + 1, 0, 38, 8)
	await t.snap("perkin", 1.5)
	Game.quests.embers = 1
	Game.flags["tl_hearths"] = 1
	started()
	var l := Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == "tl_hearth")
	for i in 3: t.go(l[i].tile.x, l[i].tile.y + 2, 0, 40, 9); await t.snap("hearth%d" % i, 1.5)
