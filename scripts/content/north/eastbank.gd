extends RefCounted
## The Canary Club and Ironback Deep, Ma Pickett, and what Fenn gives for laps.
## Game.flags: tea (1 real tea, 2 sacked and running a stall), lap_run (laps in a row), lap_at.
const North := preload("north.gd")
const Map := preload("map.gd")
const L1 := "Ironback Deep, level 1"
## item, ribbons, words
const RIBBONS := [["fenn_cap", 30], ["fenn_gloves", 30], ["fenn_shoes", 40], ["fenn_shorts", 50], ["fenn_vest", 60], ["fenn_cape", 80]]

static func flag(k: String) -> int: return North.flag(k)
static func underground() -> bool: return Game.world.region_name().begins_with("Ironback") or Game.world.is_in("Ironback Mine")

static func act(o: Entity, opt: String) -> void:
	match o.id:
		"pithead_lift":
			if opt == "Look-at": Game.say("A very tall wooden tower with a wheel on top. The wheel is for show. The rope isn't."); return
			_ride(0)
		"deep_lift": _ride(int((o as WorldObject).data.level))
		"tunnel_mouth": _sniff(o as WorldObject, opt)
		"card_table": Game.say("Rule one: biscuits are money. Rule two: Alf keeps the minutes. Rule three: no one is to mention tea." if not Quest.done("canary") else "Rule three has been crossed out.")
		"canary_post":
			Sfx.play("squeak", 0.4)
			Game.say("The second canary looks at you, sings four notes, and looks away. So there were two." if not Quest.done("canary") else "She sings. Further off, the other one answers. They have a lot to say.")
		"tea_urn": _tea()
		"pie_cart": Game.hud.open_shop("pickett")

# ---------------------------------------------------------------- the lift
static func _landing(level: int) -> Vector2i:
	if level == 0: return Map.LIFT + Vector2i(1, 3)
	return Map.cave_at("Ironback Deep, level %d" % level).position + Vector2i(5, 24 if level == 2 else 23)

static func _why_not(level: int) -> String:
	if level == 2 and not Quest.done("canary"): return "nobody has checked the air"
	if level == 3 and (not Quest.done("canary") or Game.lvl("mining") < 60): return "level 60 Delving"
	return ""

static func _ride(here: int) -> void:
	if Quest.stage("canary") < 2: Game.say("Half the floor of the lift is missing. Tilda Crake, in the office, might want to know. She might already know."); return
	var to := range(4).filter(func(l: int) -> bool: return l != here)
	Game.hud.choose("Which level?", to.map(func(l: int) -> String:
		var why := _why_not(l)
		return ["The pithead", "Level 1: the old faces", "Level 2: dusksteel, gems and fine motestone", "Level 3: nightsteel and amber"][l] + (" (%s)" % why if why != "" else "")) + ["Stay here."], func(i: int) -> void: if i < 3: ride(to[i]))

static func ride(level: int) -> bool:
	var why := _why_not(level)
	if why != "": Game.say("The lift won't go there. It needs %s." % why if level == 3 else "Best not. So far, %s down there." % why); return false
	Sfx.play("mine", 0.6)
	Game.note("open", "lift")
	Actions.travel_fade(_landing(level), ["The lift goes up, complaining. Daylight.", "The lift drops, stops, thinks about it, and drops again.", "Down past level 1. It's warmer here, and something is chewing.", "All the way down. The walls are green, where they're not black."][level])
	if level == 1 and Quest.at("canary", 2): Game.say("The first fork is just ahead. Hold the canary up at the mouth of each tunnel.")
	return true

# ---------------------------------------------------------------- bad air
## True if the air in this tunnel is bad. n is the fork, side is n, s or e.
static func bad(fork: int, side: String) -> bool: return side == ["n", "s", "e"][fork]

static func _sniff(o: WorldObject, opt: String) -> void:
	if Quest.done("canary"): Game.say("There's a good draught now. The miners have opened all the doors."); return
	var wrong := bad(int(o.data.fork), o.data.side)
	if opt == "Hold-up-canary":
		if not Game.has("canary_cage"): Game.say("You have no canary. Tilda keeps a spare in the office."); return
		if wrong and int(o.data.fork) != 2: Game.say("The canary goes quiet, and gives you a look."); Sfx.play("block", 0.4)
		else: Game.say("The canary sings." if int(o.data.fork) != 2 else "The canary sings. Then, just for a moment, it sounds as if there are two of them."); Sfx.play("squeak", 0.5)
		return
	if not Game.has("candle") or not Game.has("tinderbox"): Game.say("You need a candle and a tinderbox for that."); return
	Sfx.play("fire", 0.4)
	Game.say("The candle burns low and blue. That's bad air." if wrong else "The candle burns tall and yellow. The air is good.")

static func _gas() -> void:
	if not (Quest.at("canary", 2) or Quest.at("canary", 3) or Quest.at("canary", 4)): _choke = 0; return
	var b := Map.cave_at(L1)
	var p: Player = Game.player
	var at := p.tile - b.position
	if not Map.BAD.any(func(r: Rect2i) -> bool: return r.has_point(at)): _choke = 0; return
	_choke += 1
	if _choke == 1: Game.say("The canary has stopped singing. So, nearly, have you. This is bad air. Go back!", Color("#7f0000"))
	if _choke % 2 != 0: return
	if Game.hp <= 4:
		_choke = 0
		p.teleport(_landing(1))
		Game.say("Your legs go. You wake up by the lift, with the canary standing on your chest.")
		return
	p.hurt(1)
static var _choke := 0

static func tick() -> void:
	if Game.world.in_depths: _gas()

# ---------------------------------------------------------------- tea
static func _tea() -> void:
	if not Quest.done("canary"): Game.say("The label says TEA. Somebody has added \"IF YOU SAY SO\". It's hot water, brown."); return
	if int(Game.flags.get("tea_at", 0)) > Game.ticks and int(Game.flags.get("tea_at", 0)) < Game.ticks + 200: Game.say("You're still full of tea. Give it a minute."); return
	if flag("tea") == 2 and not Game.remove_item("coins", 3): Game.say("\"Three coins,\" says a voice from under the counter. \"We're a business now.\""); return
	Game.flags["tea_at"] = Game.ticks + 150
	Game.energy = minf(100.0, Game.energy + 50.0)
	Game.boost("mining", 2)
	Game.player.model.play("eat", 0.6)
	Sfx.play("drink")
	Game.say("Real tea. You feel as if you could lift something." if flag("tea") == 1 else "Three coins, and worth it. It's much better than Tilda's.")

# ---------------------------------------------------------------- people
static func talk(t: Talk, who: String) -> void:
	match who:
		"tilda": await _tilda(t)
		"pickett": await _pickett(t)
		"coach": await _fenn(t)
		"miner_top": await t.npc((["Down's easy. It's the up that pays.", "Level two bites. Not the level. The things on it.", "If your candle goes blue, so will you."] if Quest.done("canary") else ["Three of ours went down the new shaft. I'd go and look, but the lift's bust, and I'm scared.", "Have you tried the tea? Don't."]).pick_random())
		_: await _club(t, who)

static func _tilda(t: Talk) -> void:
	match Quest.stage("canary"):
		0:
			await t.npc("Nobody has died this week. Don't spoil it.")
			match await t.ask(["You look worried.", "What have you got?", "Goodbye."]):
				0:
					await t.npc("I sent three miners down the new shaft on Monday. The canary came back up. On her own. She won't discuss it.")
					await t.npc("And the lift's broken. It was the floor. There used to be more of it.")
					if await Quest.offer(t, "canary", "I'll mend it, and go and look."): await t.npc("Two planks, ten nails, and a hammer to hit them with. Bram at the Timber Yard has the lot. Ordinary wood will do. It's not a palace.")
				1: t.leave(); Game.hud.open_shop("pithead")
		1:
			if not Game.has_tool("hammer") or not Game.has("normal_plank", 2) or not Game.has("nails", 10): await t.npc("Two planks, ten nails, one hammer. Bram, at the Timber Yard, north of the chapel. I'd go myself, but I'm management."); return
			await t.take([["normal_plank", 2], ["nails", 10]])
			Quest.to("canary", 2)
			Sfx.play("smith")
			await t.note("You mend the floor of the lift. It holds your weight. You decide not to jump.")
			Game.give("canary_cage")
			await t.item("canary_cage", "Tilda gives you the canary. It looks at the lift, and then at you.")
			await t.npc("Three forks on level one. Hold her up at the mouth of a tunnel. If she sings, the air's good. If she goes quiet, so will you.")
			await t.npc("Take a candle too. Old Harkin swore by a candle. Then again, he swore at most things.")
		2:
			if not Game.owns("canary_cage"): Game.give("canary_cage"); await t.npc("She came back without you. Again. Here. Hold on to her this time.")
			else: await t.npc("Down the lift, three forks. If she sings, walk. If the canary and your own nose don't agree, try a candle.")
		3:
			await t.me("I found them. They're on strike. It's about the tea.")
			await t.npc("The tea is fine. It's hot, and it's brown. What more do they want?")
			await t.me("Tea.")
			match await t.ask(["Couldn't you just buy some tea?", "What should I tell them?"]):
				0: await t.npc("With what? Have you seen the price of planks? If you want them to have tea, find some yourself. Ma Pickett hoards it, down at Fenn's.")
				1:
					await t.npc("Tell them this. I've written it down. I was very fair. I said \"regards\".")
					Quest.to("canary", 4)
					Game.give("tilda_letter")
					await t.item("tilda_letter", "Tilda gives you a letter. It isn't a long one.")
		4:
			if not Game.has("tilda_letter") and not Game.has("tea_tin"):
				Game.give("tilda_letter")
				await t.npc("Lost it? I've got a copy. I've got nine copies.")
			else: await t.npc("Well? Take it down to them. I'm not going. They'll want to talk about it.")
		_:
			await t.npc("They're back at work. They say the tea's lovely. I don't see the difference." if flag("tea") == 1 else "They've opened a tea stall in my own tea hut. It's making more than the mine. I've had a cup. Don't tell them.")
			match await t.ask(["What's down there?", "What have you got?", "Goodbye."]):
				0: await t.npc("Level one has the old faces. Two has dusksteel, gems and the fine motestone. Three has nightsteel, but you'd want level 60 Delving, and a hat.")
				1: t.leave(); Game.hud.open_shop("pithead")

static func _club(t: Talk, who: String) -> void:
	match Quest.stage("canary"):
		2:
			Quest.to("canary", 3)
			await t.other("miner_1", "Hold on. It's Vi's turn, and she cheats if you talk.")
			await t.me("Everybody thinks you're dead.")
			await t.other("miner_2", "We're not dead. We're a club. We've got rules, minutes and a treasurer. I'm the treasurer.")
			await t.me("What do you want?")
			await t.other("miner_1", "Tea.")
			await t.other("miner_3", "Real tea. She changed it. It's hot water, brown. It's in the minutes.")
			await t.other("miner_1", "We've got a second canary, for company. We've got biscuits. We can keep this up until the biscuits run out.")
			await t.other("miner_2", "Thursday.")
		3: await t.npc("Real tea, or we stay. Ma Pickett has some, down at Fenn's Course. Or go and see what Tilda says. We could do with a laugh.")
		4: await _settle(t)
		_: await t.npc({"miner_1": "Meetings are on Mondays. And the rest of the week. You can join. It's one biscuit.", "miner_2": "Funds stand at four biscuits and a button. Up a button.", "miner_3": "I've put you in the minutes. I can't read it back, but you're in there."}[who])

static func _settle(t: Talk) -> void:
	if Game.has("tea_tin"):
		await t.me("I've brought you some tea.")
		Game.remove_item("tea_tin")
		Game.flags["tea"] = 1
		await t.item("tea_tin", "Nobody speaks. Bert opens the tin, looks inside, and passes it round. Alf has to sit down.")
		await t.other("miner_1", "That's leaves, that is.")
		await t.other("miner_2", "I move that the strike is over.")
		await t.other("miner_3", "Seconded. I'll write it down. How do you spell \"over\"?")
	elif Game.has("tilda_letter"):
		await t.me("Tilda has written you a letter.")
		Game.remove_item("tilda_letter")
		Game.flags["tea"] = 2
		await t.item("tilda_letter", "Bert reads it out. He does the voice. It's a very good voice.")
		await t.other("miner_1", "Sacked. All three of us.")
		await t.other("miner_2", "Then we can do what we like. I've got four biscuits. That's capital, that is.")
		await t.other("miner_1", "A tea stall. Right next to her office. Three coins a cup. She'll have to smell it.")
	else: await t.npc("You said you had something for us. Was it tea? Say it was tea."); return
	Game.remove_item("canary_cage")
	Quest.finish("canary")
	Game.world.refresh_conditions()
	await t.other("miner_3", "We'll open the doors on the way up. That lets the bad air out. We only shut them because of the draught.")

static func _pickett(t: Talk) -> void:
	if Quest.at("canary", 3) or (Quest.at("canary", 4) and not Game.has("tea_tin") and not Game.has("tilda_letter")):
		await t.me("Do you have any real tea?")
		await t.npc("Who's asking? Is it the miners? Has that Tilda been at the urn again?")
		await t.npc("Hot water, brown. My mother would have wept. Take a tin. No, take it. There's some things you don't charge for.")
		if Game.has("canary_cage"): await t.note("The canary looks at a pie. Ma Pickett moves the pie.")
		Quest.to("canary", 4)
		Game.give("tea_tin")
		await t.item("tea_tin", "Ma Pickett gives you a tin of real tea.")
		return
	await t.npc(["Meat pie. Don't ask which.", "Hot pies! Yesterday's are cheaper. They're also hot.", "You look like you've been running. Or you need to be."].pick_random())
	match await t.ask(["What's in them?", "Let me see the pies.", "Can you teach me to make one?", "Goodbye."]):
		0: await t.npc(["Pie.", "It had a good life. Several of them did.", "If I told you, I'd have to tell the authorities."].pick_random())
		1: t.leave(); Game.hud.open_shop("pickett")
		2:
			await t.npc("Not mine. But two raw boar, an onion and some bread dough make a boar pie, on a range. A miner's pasty is beef, onion and dough.")
			await t.npc("Pasties are good for mining. Boar pie's good for being hit. The boar would tell you, if you asked it.")

# ---------------------------------------------------------------- Fenn's ribbons
static func lap() -> void:
	var lv := Game.lvl("agility")
	var n := 1 + (1 if lv >= 30 else 0) + (1 if lv >= 60 else 0)
	Game.flags["lap_run"] = flag("lap_run") + 1 if Game.ticks - flag("lap_at") < 160 and Game.ticks >= flag("lap_at") else 1
	Game.flags["lap_at"] = Game.ticks
	if flag("lap_run") % 5 == 0: n += 5; Game.say("Five laps without stopping. Fenn throws you five more ribbons.")
	Game.give("ribbon", n)

static func _fenn(t: Talk) -> void:
	await t.npc("Six obstacles, and you can take them in any order you like. When you've done all six, that's a lap. I'll be timing you. I tell everybody the same thing: there's only one person here to beat, and it's you.")
	while true:
		match await t.ask(["What are the ribbons for?", "Spend ribbons. (You have %d)" % Game.count("ribbon"), "Any tips?", "Goodbye."]):
			0:
				await t.npc("One a lap. Two if you're at level 30, three at level 60. Five more for every five laps without a rest. I throw them.")
				await t.npc("Trade them for my old kit. There are six pieces, and each one makes running a little cheaper. All six and you'll hardly notice your legs.")
			1:
				if await _spend(t): return
			2: await t.npc("The better your footwork, the sooner you get your breath back. A flapjack helps, too. There's a short cut over the river to the south, at level 15.")
			_: return

static func _spend(t: Talk) -> bool:
	var left: Array = RIBBONS.filter(func(r: Array) -> bool: return not Game.owns(r[0]))
	var names: Array = left.map(func(r: Array) -> String: return "%s (%d ribbons)" % [DB.item_name(r[0]), r[1]]) + ["Two flapjacks (4 ribbons)", "Nothing."]
	var i := await North.choose(t, names)
	if i == names.size() - 1: return false
	var what: Array = left[i] if i < left.size() else ["flapjack", 4]
	if not Game.remove_item("ribbon", what[1]): await t.npc("You haven't got enough yet. Off you go. Knees up."); return false
	Game.give(what[0], 1 if i < left.size() else 2)
	await t.item(what[0], "Fenn hands it over, still warm. You decide not to think about that.")
	if RIBBONS.all(func(r: Array) -> bool: return Game.owns(r[0])) and i < left.size():
		Game.note("buy", "runner_set")
		await t.npc("That's the whole outfit! I won in that. Well. I ran in that. Well. I wore it.")
	return false
