extends RefCounted
## The Ashfields: Rest in Pieces, Brother Lorn, the ossuary, the worn stones and the King's coffer.
const Map := preload("map.gd")
const Caves := preload("caves.gd")

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
static func _bits(n: int) -> int:
	var c := 0
	while n > 0: c += n & 1; n >>= 1
	return c

# ---------------------------------------------------------------- Rest in Pieces
## grave: item, bit, what the stone says, and what the ground says to three kinds of words.
const GRAVES := {
	"low": ["long_bones", 1, "HAMISH LOW, who never met a door he could fit under."],
	"tanner": ["many_teeth", 2, "NELL TANNER, 94, and all her own teeth."],
	"finch": ["left_hand", 4, "CORPORAL FINCH, left-handed to the last."],
	"dray": ["dented_ribs", 8, "TOM DRAY. It was a good horse."]}
const SAID := {"low": ["\"The ceilings are higher where you are.\"", "\"You hit your head a great deal.\"", "\"Mind the step, Hamish.\""], "tanner": ["\"You had a lovely smile.\"", "\"You bit the doctor.\"", "\"Goodnight, Nell.\""],
	"finch": ["\"You did your bit, with the hand you liked.\"", "\"You saluted wrong for forty years.\"", "\"Dismissed.\""], "dray": ["\"You never blamed the horse.\"", "\"You stood behind the horse.\"", "\"Good horse.\""]}

static func grave(o: WorldObject, opt: String) -> void:
	var g: Array = GRAVES[o.data.grave]
	if flag("graves") & int(g[1]): Game.say("%s Everything is where it should be." % g[2]); return
	if opt == "Read" or not Quest.at("pieces", 1): Game.say(g[2] + ("" if Quest.stage("pieces") > 0 else " There is nobody in it.")); return
	var have: Array = GRAVES.values().filter(func(q: Array) -> bool: return Game.has(q[0])).map(func(q: Array) -> String: return q[0])
	if have.is_empty(): Game.say("You have nobody to put in it. The skeletons in the yard have bits of everybody."); return
	Game.hud.choose(g[2], have.map(func(i: String) -> String: return DB.item_name(i) + ".") + ["Nothing yet."], func(i: int) -> void:
		if i >= have.size(): return
		if have[i] != g[0]:
			Sfx.play("bury")
			Game.say("The ground thinks about it, and hands them back. Politely. That is somebody else.")
			return
		_words(o, g))

static func _words(o: WorldObject, g: Array) -> void:
	Game.hud.choose("You fill it in. Say a few words?", ["Something kind.", "Something true.", "Something brief."], func(i: int) -> void:
		if flag("graves") & int(g[1]) or not Game.remove_item(g[0]): return
		Game.flags["graves"] = flag("graves") | int(g[1])
		Game.player.model.play("bend", 1.0)
		Sfx.play("bury")
		Game.note("search", "grave")
		Game.say("You say: %s It gets a little warmer, just there." % SAID[o.data.grave][i])
		o.set_model("grave_filled")
		if flag("graves") == 15:
			Quest.to("pieces", 2)
			Game.say("Four graves, four people. That leaves one more coffin than it should.", Color("#7f0000")))

static func coffin() -> void:
	match Quest.stage("pieces"):
		0, 1: Game.say("The lid is nailed down. You lift one end. It is much too light.")
		2:
			Game.give("half_tally")
			Quest.to("pieces", 3)
			Game.say("There is nobody in it. There never was. Inside is half a tally stick with a date: twenty-one years ago, Hearthmoor.", Color("#7f0000"))
		_:
			if Quest.active("pieces") and not Game.owns("half_tally"): Game.give("half_tally")
			Game.say("Empty. Somebody paid for a very good coffin and put half a stick in it.")

static func skeleton_down() -> void:
	if not Quest.at("pieces", 1): return
	var left: Array = GRAVES.values().filter(func(g: Array) -> bool: return not (flag("graves") & int(g[1])) and not Game.owns(g[0]))
	if left.is_empty(): return
	Game.flags["dry"] = flag("dry") + 1
	if randf() > 0.4 and flag("dry") < 3: return
	Game.flags["dry"] = 0
	var id: String = left.pick_random()[0]
	Game.give(id)
	Game.say("Among the bones is something that was never this skeleton's: %s." % DB.item_name(id).to_lower(), Color("#7f0000"))

# ---------------------------------------------------------------- things to do in the yard
static func power() -> float: return 3.25 if Goals.claimed("ashfields", "medium") else 3.0

static func lay(id: String) -> void:
	if not Quest.done("pieces"): Game.say("Every shelf has a name on it. You should not move in with strangers. Sexton Mabry would know."); return
	if id == "":
		for b: String in ["drake_bones", "big_bones", "bones"]: if Game.has(b): id = b; break
	if id == "": Game.say("You have no bones to lay here."); return
	Game.say("You find a shelf with room on it.")
	Game.player.start("pray", 3, func() -> bool:
		if not Game.remove_item(id): return false
		Game.add_xp("prayer", float(DB.BONES[id]) * power())
		Game.event("bury")
		Game.note("bury", id)
		if id != "bones": Game.note("open", "ossuary_big")
		Sfx.play("prayer", 0.5)
		return Game.has(id), 1)

const EPITAPHS := ["\"PRU HATCH. She said that it was only a cough.\"", "\"OLD MR. BELL. At last, a lie-in.\"", "\"ANNA WREN, who was right about the bridge.\"", "\"NOBODY YOU KNEW. But thank you for asking.\"", "\"THE TWINS. We have checked. Both of them.\"", "\"BARTLE PEG, inventor. See also the next eleven stones.\"", "\"SMITH.\"", "\"HERE LIES THE LAST SEXTON. He inherited the filing.\""]

static func brush(o: WorldObject) -> void:
	var bit := 1 << int(o.data.stone)
	if flag("stones") & bit: Game.say(EPITAPHS[o.data.stone]); return
	Game.say("You brush away the moss, a letter at a time.")
	Game.player.face_target = o
	Game.player.start("craft", 5, func() -> bool:
		if flag("stones") & bit: return false
		Game.flags["stones"] = flag("stones") | bit
		Game.add_xp("prayer", 80.0)
		Game.note("search", "grave_name")
		Sfx.play("craft")
		Game.say("%s  (%d of %d)" % [EPITAPHS[o.data.stone], _bits(flag("stones")), EPITAPHS.size()], Color("#7f0000"))
		return false)

static func votive() -> void:
	if not Game.remove_item("candle"): Game.say("You need a candle. Tallowgate is full of them."); return
	Game.player.model.play("pray", 1.0)
	Game.add_xp("prayer", 5.0)
	Game.add_xp("firemaking", 5.0)
	Game.note("light", "votive")
	Sfx.play("fire", 0.4)
	Game.say(["You light it for somebody in particular.", "You light it for nobody in particular. It burns just as well.", "The flame leans towards you, as if to hear better."].pick_random())

static func tea() -> void:
	if not Game.remove_item("bucket_water"): Game.say("It is empty. Bring a bucket of water and Mabry's kettle does the rest."); return
	Game.give("bucket")
	Game.give("mug_tea")
	Game.note("open", "mabry_kettle")
	Sfx.play("splash", 0.5)
	Game.say("It boils in a moment, as if it had been waiting for you. The tea is the colour of a door.")

static func drink_tea(slot: int) -> void:
	var p: Player = Game.player
	if p.eat_cd > 0 or p.stunned > 0: return
	p.eat_cd = 3
	Game.remove_at(slot)
	Game.heal(6)
	Game.energy = minf(100.0, Game.energy + 25.0)
	Game.note("drink", "tea")
	Sfx.play("drink")
	Game.say("You drink the tea. You could walk to the sea and tell it what you think.")

# ---------------------------------------------------------------- Brother Lorn
static func acolyte_down() -> void:
	if not Quest.done("king") or Quest.started("lorn") or Game.owns("plea_note") or randf() > 0.4: return
	Game.give("plea_note")
	Game.say("A crumpled note falls out of a sleeve. It does not seem to be this one's writing.", Color("#7f0000"))

static func note() -> void:
	Game.say("\"HELP. ALSO DO YOU HAVE ANY SOCKS. -- Bro. L. (far south-east room, behind the chest)\"", Color("#5a3a1a"))
	if Quest.started("lorn"): return
	if not Quest.can_start("lorn"): Game.say("Before you can help, you need: %s." % ", ".join(Quest.missing("lorn")).to_lower()); return
	Game.hud.choose("Somebody down there wants to leave.", ["I'll help Brother L. (Start quest)", "Not right now."], func(i: int) -> void:
		if i != 0: return
		Quest.begin("lorn")
		Game.world.refresh_conditions())

static func robed() -> bool: return Game.equip.has("body") and Game.equip.body.id == "borrowed_robe"

static func stairs(o: WorldObject) -> void:
	if not Quest.done("lorn"):
		if Quest.stage("lorn") < 2: Game.say("Two voices from the dark: \"Service is for members.\" Brother Lorn might know how to look like one." if Quest.started("lorn") else "Two voices from the dark: \"Service is for members.\""); return
		if Quest.stage("lorn") < 4 and not robed(): Game.say("You should wear the borrowed robe first. They may be hollow, but they are not blind."); return
	Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "You go down. The singing gets nearer. It is the one song.")

## What the Precentor sings. The answer is always his last two words, the other way round.
const SONG := [["\"The king sleeps deep.\"", ["\"Deep sleeps.\"", "\"Sleeps deep.\"", "\"King deep.\"", "\"Deep king.\""]], ["\"No foot shall fall.\"", ["\"Shall fall.\"", "\"Foot fall.\"", "\"Fall shall.\"", "\"No fall.\""]], ["\"The candles burn low.\"", ["\"Low candles.\"", "\"Low burn.\"", "\"Burn low.\"", "\"Candles low.\""]], ["\"And nobody counts the stairs.\"", ["\"The stairs.\"", "\"Counts stairs.\"", "\"Nobody counts.\"", "\"Stairs the.\""]]]
const ANSWER := [0, 2, 1, 3]

static func _precentor(t: Talk) -> void:
	if not Quest.at("lorn", 2): await t.npc("Shh."); return
	while true:
		match await t.ask(["Listen to the service.", "Take my place in it.", "Slip away."]):
			0:
				await t.npc("\"The doors are shut.\"")
				await t.other("singer", "\"Shut are.\"")
				await t.npc("\"The dust lies thick.\"")
				await t.other("singer", "\"Thick lies.\"")
				await t.npc("\"We ask for nothing.\"")
				await t.other("singer", "\"Nothing for.\"")
			1:
				for i in SONG.size():
					await t.npc(SONG[i][0])
					if await t.ask(SONG[i][1]) != ANSWER[i]:
						await t.npc("...No.")
						await t.note("Every hood turns round. You are helped up the stairs, quite firmly, by several people.")
						Game.hud.end_talk(t)
						Actions.travel_fade(MapData.deep(101, 170), "You are outside again. You might listen a little longer next time.")
						return
				Quest.to("lorn", 3)
				await t.npc("Perfect. I have waited ninety years for somebody to come in on time.")
				await t.note("They turn to the ring of candles and shut their eyes. Now would be the moment to swap the last two.")
				Game.world.refresh_conditions()
				return
			_: return

static var _choir: Array[Npc] = []

static func reset() -> void: _choir.clear(); _wind_at = -9999.0

static func candles() -> void:
	if not Quest.at("lorn", 3): Game.say("Eight candles, burning blue. Nobody has blown them out in ninety years."); return
	if not _choir.is_empty(): Game.say("A little busy for that."); return
	Sfx.play("fire")
	Game.say("You swap the last two. The song stops in the middle of a word, for the first time in ninety years. Everybody opens their eyes.", Color("#7f0000"))
	for c: Array in [["choir_acolyte", 5, 18], ["choir_acolyte", 18, 23], ["choir_guard", 18, 16]]:
		var a := Caves.at(Game.world.map, "The King's Road", c[1], c[2])
		var n := Game.world._add_npc(c[0], Vector2i(a[0], a[1]), 8)
		n.temp = true
		n.target = Game.player
		_choir.append(n)
	Game.world._wake()

static func _drop_choir() -> void:
	for n in _choir: if is_instance_valid(n): Game.world.remove_npc(n)
	_choir.clear()

static func choir_tick() -> void:
	if robed():
		# In the robe you are one of them, until you hit one.
		for n in Game.world.npcs: if n.id == "acolyte" and n.target == Game.player and Game.player.target != n and n.hp == n.max_hp: n.target = null
	if _choir.is_empty(): return
	var b: Array = Game.world.map.plots["The King's Road"]
	if not Rect2i(b[0], b[1], b[2], b[3]).has_point(Game.player.tile) or Game.player.dying:
		_drop_choir()
		Game.say("The singing starts again behind you, rather crossly.")

static func choir_down(n: Npc) -> void:
	if not n in _choir: return
	_choir.erase(n)
	if not _choir.is_empty() or not Quest.at("lorn", 3): return
	Quest.to("lorn", 4)
	Game.say("The choir has gone home, or wherever it is that they go. The gate at the end of the room looks lighter.", Color("#7f0000"))

static func _lorn(t: Talk) -> void:
	match Quest.stage("lorn"):
		1:
			await t.npc("You got the note! Did you bring any... no. No, of course. It's all right.")
			if Game.has("woolly_socks"):
				await t.me("I brought socks.")
				if Game.remove_item("woolly_socks"):
					if not Game.owns("borrowed_robe"): Game.give("borrowed_robe")
					Quest.to("lorn", 2)
				await t.npc("Oh. Oh, that's lovely. It's a stone floor, you see. Ninety years. Nobody mentions the floor.")
				await t.item("borrowed_robe", "He gives you a spare robe. It is not spare. It is his.")
				await t.npc("They won't let anybody resign. But if the service goes wrong, it stops, and I can just walk out.")
				await t.npc("Wear that, go down, and take my place. Get every answer right. Then swap the last two candles, and stand well back.")
				return
			await t.me("Why did you join?")
			await t.npc("I joined for the singing.")
			await t.me("And now?")
			await t.npc("It's the one song. If you know anybody who knits: two balls of wool and a needle. My feet are blue. Not a figure of speech.")
		2:
			if not Game.owns("borrowed_robe") and not robed(): Game.give("borrowed_robe"); await t.npc("You lost the robe? Here. I'm down to my shirt now."); return
			await t.npc("Listen first. It's only the end of what he says, really. Everybody gets it the wrong way round. That's the trick of it.")
		3: await t.npc("You got through the service? I never once got through the service. Now the candles. The last two.")
		4:
			await t.npc("It's stopped. I can hear my own ears.")
			await t.me("The king can sleep now. Nobody will be trying to wake him.")
			await t.npc("Wake him? We weren't waking him. It's a lullaby. We kept him asleep. Ninety years, and never a night off.")
			await t.me("So somebody else woke him?")
			await t.npc("Somebody did. In soft shoes. We heard him go past. We thought that it was the Precentor.")
			await t.me("...Right.")
			Quest.finish("lorn")
			Game.world.refresh_conditions()
			await t.npc("The gate's open: the King's Road goes on for ever down there. I'm off to ask that sexton if he needs a hand. With shoes on.")

static func tablet(o: WorldObject) -> void: Game.say("\"%s\"" % Caves.KING[o.data.n], Color("#5a3a1a"))

# ---------------------------------------------------------------- the King's coffer
const TOLL := 8
const COFFER := [["coins", 900, 2600, 30], ["prayer_potion_3", 1, 2, 14], ["death_rune", 20, 50, 14], ["big_bones", 3, 6, 14], ["verdite_bar", 1, 2, 10], ["uncut_ruby", 1, 2, 10], ["steel_platelegs", 1, 1, 6], ["verdite_helm", 1, 1, 4], ["uncut_diamond", 1, 1, 5]]

static func roll(list: Array) -> Array:
	var tot := 0
	for l: Array in list: tot += int(l[3])
	var r := randi_range(1, tot)
	for l: Array in list:
		r -= int(l[3])
		if r <= 0: return [l[0], randi_range(l[1], l[2])]
	return [list[0][0], int(list[0][1])]

static func coffer() -> void:
	var n := flag("road")
	if n < TOLL: Game.say("The skull on the lock looks at you. \"The road is not quiet,\" it says. \"%d more.\"" % (TOLL - n)); return
	Game.flags["road"] = 0
	Sfx.jingle("treasure")
	for i in 2:
		var l := roll(COFFER)
		Game.give(l[0], l[1])
		Game.say("The coffer gives you %s%s." % ["%s x " % Ui.commas(l[1]) if l[1] > 1 else "", DB.item_name(l[0]).to_lower()])
	if randf() < 1.0 / 40.0:
		Game.give("procession_cloak")
		Game.note("rare", "procession_cloak")
		Game.say("Folded at the bottom is a cloak that nobody has worn in ninety years.", Color("#7f0000"))
	Game.note("open", "kings_road_end")
	Game.say("\"He paid,\" says the skull, and the lid shuts itself.")

static func road_down(n: Npc) -> void:
	if not n.id in ["hollow_guard", "bone_hound", "ghoul"]: return
	var b: Array = Game.world.map.plots["The King's Road"]
	if not Rect2i(b[0], b[1], b[2], b[3]).has_point(n.tile): return
	Game.flags["road"] = flag("road") + 1
	if flag("road") == TOLL: Game.say("The road goes quiet. Far off, a lock clicks open.", Color("#7f0000"))

# ---------------------------------------------------------------- area tasks: what they give
const DEAD := {"skeleton": 4, "ghoul": 4, "bone_hound": 4, "hollow_guard": 5}
static func peace() -> void:
	for d: String in DEAD:
		if Goals.claimed("ashfields", "hard"): DB.NPCS[d].erase("aggro")
		else: DB.NPCS[d]["aggro"] = DEAD[d]

## Bones go into the bag of whoever has done the easy tasks.
static func fetch_bones(n: Npc) -> void:
	if not Goals.claimed("ashfields", "easy"): return
	var t := n.center_tile()
	Game.world.later(1, func() -> void:
		for g in Game.world.ground_items.duplicate():
			if g.tile == t and DB.BONES.has(g.id) and Game.can_hold(g.id, g.qty): Game.add_item(g.id, g.qty); Game.world.remove_ground(g))

static var _wind_at := -9999.0
## Vow of the Second Wind: a quarter of your Hitpoints back when you are nearly out of them, once in ten minutes.
static func wind_tick() -> void:
	if not Game.active_prayers.has("second_wind") or Game.player.dying or Game.hp <= 0 or Game.hp * 10 >= Game.max_hp() or Game.clock - _wind_at < 600.0: return
	_wind_at = Game.clock
	Game.heal(maxi(1, Game.max_hp() / 4))
	Sfx.play("prayer")
	Game.world.burst(Game.player.position + Vector3(0, 1.2, 0), Color("#ffe8a0"), 16)
	Game.say("Your second wind arrives, slightly out of breath.", Color("#7f0000"))

static func paint() -> void:
	for o in Game.world.objects: if o.id == "open_grave": o.set_model("grave_filled" if flag("graves") & int(GRAVES[o.data.grave][1]) else "open_grave")

# ---------------------------------------------------------------- conversations
static func talk(t: Talk, who: String) -> bool:
	match who:
		"mabry": await _mabry(t)
		"lorn": await _lorn(t)
		"lorn_home": await t.npc(["Mabry's given me the hedge. Nobody sings at a hedge.", "I hum, sometimes, without meaning to. Then I have to sit down.", "Osmund was the name. The king. We weren't supposed to know. It was on the tea towels."].pick_random())
		"precentor": await _precentor(t)
		"singer": await t.npc("Shh." if Quest.stage("lorn") != 2 else "It's always the end bit. Then back to front. Don't tell him I told you.")
		_: return false
	return true

static func _mabry(t: Talk) -> void:
	match Quest.stage("pieces"):
		0:
			await t.npc("They stay down if you're polite. Most of them.")
			await t.me("There are skeletons walking about out there.")
			await t.npc("They're not angry, you know. They've been misfiled.")
			await t.me("By whom?")
			await t.npc("I inherited the filing.")
			if not await Quest.offer(t, "pieces", "I'll help you sort them out."): await t.npc("Kettle's there if you want it. It wants a bucket of water."); return
			await t.npc("Four empty graves at the south end of the yard. Hamish, Nell, the Corporal and Tom. They're about. They're just about in other people.")
			await t.npc("Knock a few skeletons down, and look for the bit that doesn't match. The stones will tell you whose it is.")
		1: await t.npc("%d of the four so far. Read the stones. Folk only put the important thing on a stone." % _bits(flag("graves")))
		2: await t.npc("All four? Listen to that. Nobody's muttering. Now, there's a fifth coffin by the fence, and I never dug it a grave.")
		3:
			await t.me("There was nobody in the fifth coffin. Only this.")
			await t.npc("Half a tally. Twenty-one years. That was the year the Reeve bought six coffins and we only had five funerals.")
			await t.me("What happened to the sixth person?")
			await t.npc("Well, that's the thing about a tally. Somebody's got the other half. Keep it. I don't like the way it looks at me.")
			Quest.finish("pieces")
			await t.npc("The chapel of bones is north-west, past the ghouls. Lay bones there and it counts three times. They like the company.")
		_:
			var more := Quest.done("king") and not Quest.started("lorn")
			await t.npc(["Evening. Or morning. It's hard to say, up here.", "Hamish says thank you. Well. He's stopped hitting his head.", "Nod to the stones as you go by. It costs nothing."].pick_random() if not more else "Those acolytes in the Depths. One of them's been leaving notes in people's pockets. Wants socks, I heard.")
			if Quest.done("king"): await t.npc("You put the king down? Osmund, he was. He paid for the bridges. I never could make the rest of it add up.")
