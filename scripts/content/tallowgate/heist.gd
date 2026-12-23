extends RefCounted
## One Careful Owner: a museum at night, two guards who walk the same way round for ever, and a candle that is older than it should be.
## Also what comes after it: wall safes, and cases in the museum that fill with what the player has found.

## The guards' rounds on the top floor of the museum, corner to corner, in tiles from its north-west corner.
const ROUNDS := [[[2, 3], [11, 3], [11, 5], [2, 5]], [[11, 9], [4, 9], [4, 7], [11, 7]]]
const SIGHT := 5
const CURTAINS := [[1, 5], [12, 6], [7, 10]]
static var _guards: Array = []
static var _hidden := false
static var _was := Vector2i.ZERO

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
static func reset() -> void: _guards.clear(); _hidden = false; if Game.world != null: Game.world.mood = ""

static func tables(t: Dictionary) -> void:
	var look := func(skin: String, hair: String, shirt: String, legs: String, trim: String, parts: Array, extra: Dictionary) -> Dictionary:
		var d := {"skin": skin, "hair": hair, "shirt": shirt, "legs": legs, "trim": trim, "feet": "#2a231c", "show": [], "parts": parts}
		d.merge(extra, true)
		return d
	t.NPCS.merge({
		"harriet": {"name": "Silk Harriet", "examine": "You are fairly sure that she was over there a moment ago.", "model": "human", "look": "harriet", "options": ["Talk-to", "Trade"], "shop": "night_market", "if": func() -> bool: return Quest.done("night")},
		"bartram": {"name": "Bartram", "examine": "He counts his steps out loud.", "model": "human", "look": "watchman", "options": ["Talk-to"]},
		"osgood": {"name": "Osgood", "examine": "He counts his steps too, but not as well.", "model": "human", "look": "watchman", "options": ["Talk-to"]}})
	t.LOOKS["harriet"] = look.call("#b8805a", "#0f0f14", "#2a1f2e", "#1f1f28", "#8a3a7a", ["hair_tail", "jerkin", "sleeves", "trousers", "shoes", "cape"], {"cape": "#4a1f4a", "build": {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}})
	t.SHOPS["night_market"] = {"name": "The Night Market", "stock": [["silk", 20], ["rope", 10], ["chisel", 5], ["uncut_sapphire", 3], ["uncut_emerald", 1], ["law_rune", 50], ["bank_scroll", 10]]}
	t.OBJECTS.merge({
		"candle_case": {"name": "Glass case", "model": "counter", "opt": ["Open", "Look-at"], "ex": "THE FIRST CANDLE. NEVER LIT. DO NOT BREATHE NEAR IT.", "size": [2, 1], "h": 1.2},
		"curtain": {"name": "Heavy curtain", "model": "banner", "opt": ["Hide-behind"], "ex": "It has feet-shaped dust under it.", "h": 2.2},
		"museum_case": {"name": "Display case", "model": "bookshelf", "opt": ["Look-at", "Donations"], "ex": "Every card in it has your name on.", "h": 1.9},
		"wall_safe": {"name": "Wall safe", "model": "painting", "opt": ["Crack"], "ex": "A painting of a safe. No. A safe.", "h": 1.8}})
	t.QUESTS["heist"] = {"giver": "harriet", "name": "One Careful Owner", "points": 2, "region": "Tallowgate", "level": "Medium", "length": "Medium", "start": "Talk to Silk Harriet in the Snuff, the dark house by the Pit in Tallowgate. She only comes out for people who have met the Evening Staff.", "needs": {"quests": ["night"], "skills": {"thieving": 38, "agility": 25, "crafting": 20}}, "icon": "wax_candle",
		"stages": {1: "The Evening Staff want the First Candle: three hundred years old, never lit, on the top floor of the museum. First I should ask the two guards about their rounds. They stand outside the museum by day.", 2: "Bartram takes twelve steps and turns. Osgood says eight. I need a candle to leave in its place: honey, for the wax, and thread. Honey comes from the hives at Millbrook, or a greengrocer. Then I should tell Harriet that I am ready.", 3: "It is night in the museum. The case is at the far end of the top floor. Guards see five paces in front of them, and nothing behind. I can hide behind a curtain. If I am seen I will be shown to the door, politely.", 4: "I have the First Candle. I should take it to Harriet.", 5: "It is a fake. So is everything else in the museum. I should have a word with Mr. Thackle."},
		"rewards": {"xp": {"thieving": 5000, "agility": 2500}, "text": ["The night market", "Wall safes in eight houses, from level 50 Sleight", "The museum shows what you have found, and pays you for it"]}}
	t.DIARIES.tallowgate.tiers.medium.tasks.append(["tg_m7", "Finish One Careful Owner", {"do": ["quest", "heist"]}])
	t.DIARIES.tallowgate.tiers.hard.tasks.append_array([["tg_h6", "Crack 50 wall safes", {"do": ["steal", "wall_safe"], "n": 50}], ["tg_h7", "Reach wave 15 in the Pit", {"do": ["kill", "pit_wave_15"]}]])

static func build(p: Plot, top: Plot, m: MapData) -> void:
	p.npc("harriet", 88, 53, 1)
	p.npc("bartram", 75, 22, 0)
	p.npc("osgood", 75, 27, 0)
	for c: Array in CURTAINS: top.obj("curtain", c[0], c[1])
	top.obj("candle_case", 1, 9)
	top.obj("museum_case", 9, 1)
	for a: Array in [[5, 4, "f_globe_1"], [9, 4, "standing_stone"], [6, 8, "coffin"], [9, 8, "millstone"]]: top.put(a[2], a[0] + 0.5, a[1] + 0.5, 0, 0.8, 0, true)
	for h: Array in [[35, 74], [44, 74], [19, 74], [57, 56], [58, 65], [58, 75], [77, 38], [48, 20]]: p.obj("wall_safe", h[0], h[1])

## The top floor of the museum, or an empty box.
static func floor_box() -> Rect2i:
	for z in Game.world.map.zones: if z.kind == "up" and z.base.position == Vector2i(118, 174): return z.rect
	return Rect2i()

static func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"candle_case": _case(opt)
		"curtain":
			if not Quest.at("heist", 3): Game.say("You look behind the curtain. There is a wall."); return true
			_hidden = true
			_was = Game.player.tile
			Game.say("You stand behind the curtain and think thin thoughts. Nobody can see you until you move.")
		"museum_case":
			if not Quest.done("heist"): Game.say("Eleven identical pots. The card says that they are all different.")
			elif opt == "Donations": _donate()
			else: Game.say("The museum shows %d of the %d things that you could find. Your journal keeps the list." % [Game.found.size(), _all()])
		"wall_safe": _crack(o)
		_: return false
	return true

static func _all() -> int:
	var n := 0
	for s: String in DB.collection(): n += DB.COLLECTION[s].size()
	return n

const THANKS := [[15, 2000, "advice_1", 1], [35, 6000, "advice_1", 3], [60, 15000, "advice_2", 1], [100, 40000, "advice_2", 3], [150, 100000, "advice_2", 6], [220, 250000, "advice_2", 12]]
static func _donate() -> void:
	var paid := flag("museum_paid")
	if paid >= THANKS.size(): Game.say("Mr. Thackle has run out of money, and very nearly out of thanks."); return
	var r: Array = THANKS[paid]
	if Game.found.size() < int(r[0]): Game.say("There is a jar marked FOR THE FINDER. It opens when you have found %d different things. You have found %d." % [r[0], Game.found.size()]); return
	Game.flags["museum_paid"] = paid + 1
	Game.give("coins", r[1])
	Game.give(r[2], r[3])
	Game.note("open", "museum")
	Sfx.jingle("treasure")
	Game.say("The jar opens. %s coins, some good advice, and a card that says THANK YOU in shaky writing." % Ui.commas(r[1]), Color("#7f0000"))

static func _case(opt: String) -> void:
	if opt == "Look-at" or not Quest.at("heist", 3): Game.say("The First Candle. It looks like any other candle, which is how you can tell."); return
	if not Game.remove_item("wax_candle"): Game.say("You need something to leave in its place."); return
	Game.give("first_candle")
	Quest.to("heist", 4)
	Sfx.jingle("task_done")
	Game.say("You lift the glass, swap the candles, and lower the glass. It takes nine seconds and about a year.", Color("#7f0000"))
	_clear()
	Actions.travel_fade(Vector2i(114, 181), "You walk out of the front door, because nobody ever looks there.")

# ---------------------------------------------------------------- the guards at night
static func tick() -> void:
	if not Quest.at("heist", 3):
		if not _guards.is_empty(): _clear()
		return
	var box := floor_box()
	var p: Player = Game.player
	if not box.has_point(p.tile):
		if not _guards.is_empty(): _clear()
		return
	if _guards.is_empty(): _post(box)
	if _hidden and p.tile != _was: _hidden = false
	for g: Dictionary in _guards:
		var n: Npc = g.who
		if not is_instance_valid(n): _guards.clear(); return
		var goal: Vector2i = box.position + Vector2i(g.way[g.next][0], g.way[g.next][1])
		if n.tile == goal: g.next = (g.next + 1) % g.way.size(); goal = box.position + Vector2i(g.way[g.next][0], g.way[g.next][1])
		g.face = Vector2i(signi(goal.x - n.tile.x), signi(goal.y - n.tile.y))
		# One step every other tick: slow enough to follow behind.
		if Game.ticks % 2 == 0: n.travel([n.tile + g.face])
		if not _hidden and sees(n.tile, g.face, p.tile): _caught(n); return

## Straight ahead for five tiles, and one tile to each side after the first.
static func sees(from: Vector2i, face: Vector2i, at: Vector2i) -> bool:
	var side := Vector2i(face.y, face.x)
	for i in range(1, SIGHT + 1):
		var c := from + face * i
		if Game.world.is_blocked(c): return false
		if at == c or (i > 1 and (at == c + side or at == c - side)): return true
	return false

static func _post(box: Rect2i) -> void:
	for i in 2:
		var at: Vector2i = box.position + Vector2i(ROUNDS[i][0][0], ROUNDS[i][0][1])
		var n := Game.world._add_npc(["bartram", "osgood"][i], at, 0)
		n.temp = true
		n.scripted = true
		_guards.append({"who": n, "way": ROUNDS[i], "next": 1, "face": Vector2i(1, 0)})
	Game.world._wake()
	Game.world.mood = "night"
	Game.say("It is very quiet. Two pairs of boots go round, and round.")

static func _clear() -> void:
	for g: Dictionary in _guards: if is_instance_valid(g.who): Game.world.remove_npc(g.who)
	_guards.clear()
	_hidden = false
	Game.world.mood = ""

static func _caught(n: Npc) -> void:
	n.say("We're closed.")
	_clear()
	Actions.travel_fade(Vector2i(114, 181), "\"We're closed,\" says the guard, and shows you to the door. He does not even ask what you were doing. It is almost insulting.")

# ---------------------------------------------------------------- safes
static func _crack(o: WorldObject) -> void:
	if not Quest.done("heist"): Game.say("It is a painting. You are almost sure that it is a painting."); return
	if not Actions.need("thieving", 50, "crack this safe"): return
	var p: Player = Game.player
	if p.busy > 0: return
	p.busy = 4
	p.model.play("use", 2.0)
	Game.world.later(4, func() -> void:
		if randf() > clampf(0.45 + (Game.cur("thieving") - 50) * 0.011, 0.45, 0.95):
			p.hurt(mini(randi_range(2, 5), Game.hp - 1))
			Game.say("Something inside goes snap, and takes a bit of your finger with it.")
			return
		Game.add_xp("thieving", 78.0)
		var l: Array = [["coins", 60, 240], ["coins", 60, 240], ["uncut_sapphire", 1, 1], ["uncut_emerald", 1, 1], ["silk", 1, 3], ["law_rune", 1, 3], ["gold_bar", 1, 1], ["uncut_ruby", 1, 1]].pick_random()
		if not Game.can_hold(l[0]): Game.say("It opens, but your satchel is full. You close it again. It feels rude."); return
		Game.give(l[0], randi_range(l[1], l[2]))
		Game.note("steal", "wall_safe")
		Sfx.play("coins")
		Game.say("Left, right, left, click. You take the %s." % DB.item_name(l[0]).to_lower())
		o.depleted = true
		o.respawn = 45)

# ---------------------------------------------------------------- conversations
static func talk(t: Talk, who: String) -> bool:
	match who:
		"harriet": await _harriet(t)
		"bartram":
			await t.npc("Twelve steps, turn. Twelve steps, turn. You could set a clock by me, if they'd let me hold one.")
			_ask(0)
		"osgood":
			await t.npc("Eight steps, me. Easily. Quick as a cat.")
			if Quest.at("heist", 1): await t.note("You watch him do it. It is sixteen, and he stops for a biscuit.")
			_ask(1)
		"thackle":
			if not Quest.at("heist", 5): return false
			await t.me("The First Candle has a price on the bottom. It says fourpence.")
			await t.npc("Ah.")
			await t.npc("The roof leaked. It was the roof or the collection. I sold one pot. Then one more pot. You know how it is with pots.")
			await t.me("Is any of it real?")
			await t.npc("The dust.")
			var kept := await t.ask(["I won't tell anyone.", "The Provost ought to know."])
			Game.flags["thackle_kept"] = 1 if kept == 0 else 0
			Quest.finish("heist")
			await t.npc("Then help me fill it. Properly. Whatever you find out there, tell me about it, and I'll put it in a case with your name on the card." if kept == 0 else "Yes. She'll be very quiet about it, and that's worse. But help me fill it. Whatever you find out there, I'll put it in a case with your name on.")
			await t.npc("Harriet won't mind. She says that it's the best joke anybody has ever played on her.")
		_: return false
	return true

static func _ask(bit: int) -> void:
	if not Quest.at("heist", 1): return
	Game.flags["heist_asked"] = flag("heist_asked") | (1 << bit)
	if flag("heist_asked") == 3: Quest.to("heist", 2)

static func _harriet(t: Talk) -> void:
	match Quest.stage("heist"):
		0:
			await t.npc("We don't break in. We arrive.")
			await t.npc("You were kind about the lamps, so I'll be plain. There's a candle in the museum. The First Candle. I've wanted it since I was nine.")
			if await Quest.offer(t, "heist", "How would we arrive?"): await t.npc("Talk to the guards by day. Bartram and Osgood, by the front door. They'll tell you everything. They're lonely.")
		1: await t.npc("Both of them, by the museum door. Ask how many steps. One of them can't count.")
		2:
			if not Game.has("wax_candle"): await t.npc("You'll need a candle to leave behind. Beeswax: honey and thread, and a steady hand."); return
			await t.npc("That's good work. It's better than the real one.")
			if await t.ask(["I'm ready. Let's go tonight.", "Not yet."]) != 0: return
			Quest.to("heist", 3)
			await t.npc("Front door, up the stairs, far end. Stay behind them. They never look back. Nobody does.")
		3: await t.npc("Still here? They see five paces in front, and nothing behind. There are curtains, if you lose your nerve.")
		4:
			await t.take([["first_candle", 1]])
			Quest.to("heist", 5)
			await t.item("first_candle", "Harriet scratches it with a thumbnail, and turns it over. She looks at the bottom for some time.")
			await t.npc("Fourpence.")
			await t.note("She laughs until she has to sit down. It is the only noise that anybody has ever heard her make.")
			await t.npc("Go and ask him. Go on. I want to know if any of it's real.")
		5: await t.npc("Ask Thackle. I'd do it myself, but I'd laugh.")
		_:
			await t.npc("The market's open. It's always open. You just have to be somewhere you shouldn't.")
			if await t.ask(["Show me.", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("night_market")
