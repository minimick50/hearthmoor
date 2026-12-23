extends RefCounted
## Gull Rock and Coconut Key: Keeping the Light, Fair Trade, and what the sea leaves behind.
const Caves := preload("caves.gd")
const Bosses := preload("bosses.gd")
const Ash := preload("ash.gd")
const Run := preload("run.gd")

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))

## A quiet conversation with nobody standing there, for windows, letters and the like.
static func aside(fn: Callable) -> void:
	var t := Talk.new()
	Game.hud.begin_talk(t)
	await fn.call(t)
	Game.hud.end_talk(t)

# ---------------------------------------------------------------- the lamp
static var _from := Vector2i.ZERO
static var _left := 0
const WATCH := 40

static func reset() -> void: _left = 0

static func tend() -> void:
	match Quest.stage("light"):
		0: Game.say("The great lamp. Close up, there is a crack in it that you could post a letter through. Brannick should know.")
		1:
			Quest.to("light", 2)
			Game.say("The lens is cracked right through. No wonder it goes out. It needs a new one: sand and kelp ash make glass, in the furnace in Brannick's shed.")
		2:
			if not Game.remove_item("lens"): Game.say("It needs a new lens. A bucket of sand and some kelp ash make molten glass in a furnace. Then blow that into a lens."); return
			Quest.to("light", 3)
			paint()
			Sfx.play("craft")
			Game.world.burst(Game.player.position + Vector3(0, 2.0, 0), Color("#ffe8a0"), 18)
			Game.say("The new lens drops into its ring with a click, and the whole room fills with light. Tend the lamp again to keep watch.", Color("#7f0000"))
		3:
			_from = Game.player.tile
			_left = WATCH
			Game.say("You sit down in the shadow of the lamp, and keep very, very still. Do not take a step.")
		4:
			if not Game.remove_item("wax_candle"): Game.say("The wick is tallow. Admiral likes tallow. A beeswax candle would put him off: beeswax and thread. There is a wild hive on the island."); return
			Quest.to("light", 5)
			paint()
			Sfx.play("fire", 0.5)
			Game.say("You change the wick for beeswax. On the rail outside, somebody sniffs, twice, and says something rude in gull.", Color("#7f0000"))
		_: Game.say("It turns, and it shines, and it smells of July.")

static func watch_tick() -> void:
	if _left <= 0: return
	if Game.player.tile != _from:
		_left = 0
		Game.say("Your boot scrapes. Wings, somewhere above you, and then nothing. You will have to start again.")
		return
	_left -= 1
	match _left:
		30: Game.say("The lamp turns. The sea breathes in and out.")
		20: Game.say("A key turns in the window. It is a very small key.")
		10: Game.say("Wet footsteps cross the floor. Flat ones.")
		0: _caught()

static func _caught() -> void:
	Quest.to("light", 4)
	var spot := Bosses.at("The Gull Rock Light", 10, 9)
	var g := Scene.actor("admiral", spot)
	await aside(func(t: Talk) -> void:
		await t.note("A large gull in no hurry walks up to the lamp, leans in, and eats the wick. The light goes out.")
		await t.me("Oi!")
		await t.other("admiral", "...")
		await t.note("He looks at you for a while, as an officer would. Then he lets himself out, and locks the window behind him.")
		await t.me("It's tallow. He isn't putting the light out. He's having his supper.")
		await t.note("Beeswax, then. No gull alive will eat beeswax."))
	Scene.gone(g)
	paint()

static func paint() -> void:
	var lit := Quest.at("light", 3) or Quest.stage("light") >= 5
	for o in Game.world.objects:
		match o.id:
			"lens_lamp": o.set_model("lens_lamp" if lit else "lens_lamp_dark")
			"undertow": o.set_model("sea_cave" if Quest.done("light") else "sea_boards")

# ---------------------------------------------------------------- gathering
static func sand() -> void:
	var n := Game.count("bucket")
	if n == 0: Game.say("You need an empty bucket, unless you have very deep pockets."); return
	Game.remove_item("bucket", n)
	Game.give("sand", n)
	Game.player.model.play("bend", 0.8)
	Sfx.play("bury", 0.6)
	Game.say("You fill %s with sand. Some of it goes in your boots, for later." % ("a bucket" if n == 1 else "%d buckets" % n))

static func kelp(o: WorldObject) -> void:
	if not Game.can_hold("kelp"): Game.say("Your satchel is full."); return
	Game.player.model.play("bend", 0.7)
	Sfx.play("splash", 0.4)
	for i in 3: if Game.can_hold("kelp"): Game.add_item("kelp")
	Game.note("harvest", "kelp")
	Game.say("You gather an armful of kelp. It gathers you a little, too.")
	o.deplete(20)

static func hive(o: WorldObject) -> void:
	if not Game.can_hold("beeswax"): Game.say("Your satchel is full."); return
	Game.add_item("beeswax")
	Game.add_xp("farming", 9.0)
	Game.note("harvest", "beeswax")
	if randf() < 0.3: Game.player.hurt(mini(1, Game.hp - 1)); Game.say("You lift out a piece of comb. One of them objects.")
	else: Game.say("You lift out a piece of comb. The bees go on with their day.")
	o.depleted = true
	o.respawn = 30

const LEAVINGS := [["coins", 15, 90, 30], ["nails", 5, 20, 12], ["rope", 1, 1, 8], ["normal_plank", 1, 2, 10], ["oak_plank", 1, 1, 6], ["cloth", 1, 1, 6], ["kelp", 1, 3, 10], ["raw_lobster", 1, 1, 6], ["bucket", 1, 1, 5], ["silk", 1, 1, 4], ["uncut_sapphire", 1, 1, 3], ["scrap_easy", 1, 1, 2], ["scrap_medium", 1, 1, 1]]
const HOARD := [["coins", 150, 700, 30], ["merchant_salvage", 1, 3, 14], ["raw_squid", 1, 3, 14], ["uncut_emerald", 1, 1, 8], ["silk", 2, 5, 10], ["law_rune", 4, 12, 8], ["cobalt_bar", 1, 1, 6], ["scrap_medium", 1, 1, 5], ["small_salvage", 2, 5, 12]]

static func rummage(o: WorldObject, list: Array, note_: String, xp: float, back: int) -> void:
	if Game.free_slots() == 0: Game.say("Your satchel is full."); return
	Game.player.model.play("bend", 0.8)
	Sfx.play("pickup", 0.6)
	var l := Ash.roll(list)
	Game.give(l[0], l[1])
	Game.add_xp("sailing", xp)
	Game.note("search", note_)
	Game.say("Under the seaweed: %s%s." % ["%s x " % Ui.commas(l[1]) if l[1] > 1 else "", DB.item_name(l[0]).to_lower()])
	o.deplete(back)

static func rake(o: WorldObject) -> void:
	if not Actions.need("mining", 26, "rake salt without wasting it"): return
	if not Game.has_tool("rake"): Game.say("You need a rake. Nettie sells them, and so does Tansy."); return
	if not Game.can_hold("salt"): Game.say("Your satchel is full."); return
	var p: Player = Game.player
	p.model.hold("rake", "")
	p.face_target = o
	Game.say("You start to rake.")
	p.start("rake", 4, func() -> bool:
		if o.depleted: p.refresh_gear(); return false
		Sfx.play("rake", 0.6)
		var n := 1 + (1 if randf() < Game.lvl("mining") / 120.0 else 0)
		if not Game.can_hold("salt"): p.refresh_gear(); return false
		Game.add_item("salt", n)
		Game.add_xp("mining", 30.0)
		Game.event("mine")
		Game.note("mine", "salt", n)
		if randf() < 0.18:
			o.deplete(14)
			Game.say("That pan is scraped clean. The sea will fill it again.")
			p.refresh_gear()
			return false
		return true)

# ---------------------------------------------------------------- the narrow way in the Undertow
## Every forty ticks the sea comes through. Anybody not standing in one of the holes in the wall goes back to the start, wetter.
static func surge_tick() -> void:
	if Game.ticks % 40 != 0 or not Bosses.inside("The Undertow"): return
	var b := Bosses.box("The Undertow").position
	var r := Rect2i(Caves.THROAT.position + b, Caves.THROAT.size)
	if r.grow(5).has_point(Game.player.tile): Sfx.play("splash"); Game.say("The sea takes a breath.")
	var bad: Array = []
	for z in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): bad.append(Vector2i(x, z))
	Hazard.strike(bad, 5, 4, 8, "#3f9ac8", func(hit: bool) -> void:
		if not hit or Game.player.dying: return
		Game.player.teleport(b + Vector2i(20, 20))
		Game.say("The sea comes through all at once, and you go out with it. There are holes in the walls to stand in."))

# ---------------------------------------------------------------- the boot in the window
static func window(opt: String) -> void:
	if opt == "Look-at": Game.say("A left boot, on a stand. The label says: \"Caught 40 fathoms down. Put up quite a fight. NOT FOR SALE.\""); return
	if not Quest.at("trade", 3): Game.say("\"Not for sale,\" says Old Pike's voice, from inside. \"I just like people to ask.\""); return
	if Game.owns("bess_boot"): Game.say("There is a boot-shaped patch in the dust."); return
	aside(func(t: Talk) -> void:
		await t.me("The boot in your window. I know who it belongs to.")
		await t.other("fisher", "It belongs to me. I caught it. Forty fathoms. It took me two hours.")
		await t.me("It's a boot.")
		if Quest.done("pike"):
			await t.other("fisher", "...You caught the Duke. You found my ring. Go on, then. I've got a better story now.")
		else:
			await t.other("fisher", "It fought like a grinner. I'd want a grinner for it. A raw one. Fair's fair.")
			if not Game.has("raw_shark"): await t.note("You do not have a raw grinner."); return
			if await t.ask(["Here. One grinner.", "I'll think about it."]) != 0 or not Game.remove_item("raw_shark"): return
		Game.give("bess_boot")
		await t.item("bess_boot", "He takes it off the stand with both hands, and does not quite let go for a moment."))

# ---------------------------------------------------------------- smugglers' prices
const FENCE := ["silk", "small_salvage", "merchant_salvage", "frozen_salvage", "royal_salvage", "uncut_sapphire", "uncut_emerald", "uncut_ruby", "uncut_diamond", "sapphire", "emerald", "ruby", "diamond", "mammoth_tusk", "drake_scale"]
static func fence_rate() -> float: return 0.72 if flag("bess_friend") == 1 else 0.65
static func fence() -> int:
	var sum := 0
	for id: String in FENCE:
		var n := Game.count(id)
		if n == 0: continue
		sum += int(DB.worth(id) * fence_rate()) * n
		Game.remove_item(id, n)
		Game.note("sell", id, n)
	if sum > 0: Game.give("coins", sum); Sfx.play("coins")
	return sum

# ---------------------------------------------------------------- the signal lamp
static func shine() -> void:
	if not Game.aboard: Game.say("The big light on Gull Rock winks back. You are already on dry land."); return
	if Game.world.boat.race != "" : Game.say("Not in the middle of a race. It would be noticed."); return
	if Run.chased(): Game.say("With a customs boat behind you? You may as well ring a bell."); return
	var port: String = Game.boat.port
	if Vector2(Sailing.berth(port)).distance_to(Vector2(Game.world.boat.tile)) < 15.0: Game.say("You can still see the dock from here."); return
	Game.hud.fade()
	Sailing.dock(port)
	Game.say("A long way off, the great lamp swings round and finds you. You follow it home.")

# ---------------------------------------------------------------- conversations
static func talk(t: Talk, who: String) -> bool:
	match who:
		"keeper": return await _brannick(t)
		"islander": return await _teva(t)
		"ebb": await _ebb(t)
		"nettie":
			await t.npc("You rake it, the sea fills it, you rake it. I've been doing this thirty years, and I still don't care for chips.")
			if await t.ask(["What do you sell?", "What is salt for?"]) == 0: t.leave(); Game.hud.open_shop("nettie"); return true
			await t.npc("Smoking fish. They do it on Frostholm, when Frostholm's awake. And the smugglers buy it, for reasons.")
		"lookout": await _lookout(t)
		"cove_cook": await _cook(t)
		"mate": await _mate(t)
		"bess": await _bess(t)
		"biscuit": await _goat(t)
		"shipwright":
			if not Quest.done("trade") or flag("merrin_letter") == 1: return false
			Game.flags["merrin_letter"] = 1
			await t.npc("Somebody wrote me a letter. They'd counted my pencils. Two, it said. It's right, too.")
			await t.npc("I've written back. I've told him his bilges want looking at.")
			return true
		_: return false
	return true

static func _brannick(t: Talk) -> bool:
	match Quest.stage("light"):
		0:
			await t.npc("Welcome to Gull Rock. The light's fine. It's the gull.")
			match await t.ask(["What about the light?", "What do you sell?", "Goodbye."]):
				0:
					await t.npc("Goes out every night, about the same time. Boats notice, about the same time.")
					await t.me("Can't you just light it again?")
					await t.npc("A hundred and twelve steps. I'm not made of knees.")
					if await Quest.offer(t, "light", "I'll go up and look."): await t.npc("Door's at the foot of the tower. There's a furnace in my shed, over by the water, if anything wants mending.")
				1: t.leave(); Game.hud.open_shop("chandlery")
			return true
		1: await t.npc("Up the tower, and look at the lamp. Count the steps for me. I like to know they're all there.")
		2:
			await t.npc("Cracked? Well. Glass is only sand that's had a bad day. Sand from the heaps, ash from the kelp, and my furnace.")
			if not Game.has("bucket"): Game.give("bucket"); await t.item("bucket", "He gives you a bucket. There is a hole in it, but it is quite high up.")
		3: await t.npc("Now sit up there with it, and don't move a foot. Whoever it is, they can hear a boot from here to Saltwhistle.")
		4:
			await t.npc("It's Admiral. I told you. It's the gull.")
			await t.me("Can't you shut the window?")
			await t.npc("He's got a key.")
			await t.npc("Beeswax, you say? There's a wild hive on the grass there. Wax and a bit of thread, and there's your candle.")
		5:
			await t.me("It's lit. It's beeswax now. He hates it.")
			await t.npc("He's just been in. He's put his key on my table. I think he's resigned.")
			await t.npc("You'd better have this. Shine it at sea, and the big light will bring you home. It's what it's for.")
			Quest.finish("light")
			paint()
			await t.npc("And I've taken the boards off the cave under the tower. It goes a long way out. Mind the sea. It comes and goes.")
		_:
			if not Game.owns("signal_lamp"): Game.give("signal_lamp"); await t.npc("Lost your lamp? It came back on the tide. They do.")
			if Quest.at("trade", 1) and flag("rope_swap") == 0:
				await t.npc("Teva's goat? Terrible. The lookout wants a rope, does he? I've got rope. I haven't got a coconut.")
				if Game.has("coconut") and await t.ask(["Swap you.", "Not today."]) == 0 and Game.remove_item("coconut"):
					Game.flags["rope_swap"] = 1
					Game.give("rope")
					await t.npc("Pleasure. Forty years on a rock, and I've never once been able to grow one.")
				return true
			await t.npc("The light's fine. It's the quiet. I'd got used to the arguing.")
			if await t.ask(["What do you sell?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("chandlery")
	return true

static func _ebb(t: Talk) -> void:
	await t.npc("Are you a rescue?")
	if await t.ask(["Yes.", "No. There's a cave just there. It goes to Gull Rock."]) == 0: await t.npc("Oh. Could you come back later? I've only just got the tent right.")
	else:
		await t.npc("I know. I tried it. There's a lighthouse keeper at the other end. He talks about knees.")
	if await t.ask(["What have you found lately?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("ebb")

static func _teva(t: Talk) -> bool:
	match Quest.stage("trade"):
		0:
			await t.npc("They took my goat. For customs duty.")
			match await t.ask(["Who took your goat?", "What do you sell?", "Goodbye."]):
				0:
					await t.npc("Smugglers. Over the long bridge, on Far Key. They say they'll swap him for something of equal value.")
					await t.me("And who decides what that is?")
					await t.npc("They do. He's called Biscuit. He's a very good goat, and he's worth at least two of anything.")
					if await Quest.offer(t, "trade", "I'll get Biscuit back."): await t.npc("There's a lookout by the cave. He wants a rope. If you're short, Brannick on Gull Rock has rope, and no coconuts.")
				1: t.leave(); Game.hud.open_shop("key")
			return true
		1: await t.npc("A rope for the lookout. He's on Far Key, over the long bridge in the east. He'll be looking the wrong way.")
		2, 3: await t.npc("Has anybody said how Biscuit is? Is he eating? He'll be eating. Is anybody stopping him?")
		4:
			await t.me("I found Biscuit. He's... been promoted.")
			await t.npc("Promoted.")
			await t.me("Deputy Quartermaster. He's got a hat.")
			await t.npc("...What sort of hat?")
			await t.me("Navy. With a button.")
			await t.npc("His mother would be so proud. He can come home on Sundays. You tell that woman: Sundays.")
			Quest.finish("trade")
		_:
			await t.npc(["Biscuit came on Sunday. He inspected my hut. It passed.", "He writes, you know. Well. He sends paper with bites in it.", "You want coconuts? Mind your head."].pick_random())
			if await t.ask(["What do you sell?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("key")
	return true

static func _lookout(t: Talk) -> void:
	if Quest.at("trade", 1):
		await t.npc("There is no cove.")
		await t.me("There's a sign.")
		await t.npc("The sign says that there's no cove. I painted it. What do you want?")
		await t.me("A goat.")
		await t.npc("Ah. You'll want to talk to people. I'd let you in for a rope. I've been up here since May, and I'd like to get down.")
		if not Game.has("rope"): return
		if await t.ask(["Here's a rope.", "I'll come back."]) != 0 or not Game.remove_item("rope"): return
		Quest.to("trade", 2)
		await t.npc("Lovely. In you go. The cook wants something for his chair, and the mate wants... well. He'll tell you. At length.")
	elif Quest.stage("trade") == 0: await t.npc("There is no cove. Move along. Not that way.")
	else: await t.npc("There's still no cove. Mind the first step. It isn't there either.")

static func _cook(t: Talk) -> void:
	if Quest.at("trade", 2) and flag("cook_fur") == 0:
		await t.npc("You're here about the goat. Everybody has to give a little something. That's fair trade, that is.")
		await t.npc("I want a badger fur. For the chair. It's a cold chair.")
		if not Game.has("badger_fur"): await t.note("You do not have a badger fur. Badgers live south-east of Hearthmoor, over the river. Sigrun sells the furs too."); return
		if await t.ask(["Here's a badger fur.", "Not yet."]) != 0 or not Game.remove_item("badger_fur"): return
		Game.flags["cook_fur"] = 1
		await t.npc("Ooh. That's a warm badger.")
		_both()
	else: await t.npc(["Squid, potato, spice. Captain's curry. If you can feel your tongue, it isn't done.", "The goat's on the ship's papers. I'm not on the ship's papers.", "It's a lovely chair now. I've stopped cooking, mostly."].pick_random())

static func _both() -> void: if flag("cook_fur") == 1 and flag("mate_letter") == 1: Quest.to("trade", 3)

## The letter: three lines, each about her and not about him.
const LETTER := [["How does it start?", ["\"Dear Merrin, I am very lonely.\"", "\"Dear Merrin, here are some roses.\"", "\"Dear Merrin, there are no flowers with this.\""], 2],
	["And in the middle?", ["\"You have two pencils behind your ears. I counted.\"", "\"I am quite tall, in the right boots.\"", "\"Your eyes are like the sea. It is wet.\""], 0],
	["And at the end?", ["\"I would let you win.\"", "\"You would beat me at everything. I should like to watch.\"", "\"Yours, unless you say no.\""], 1]]

static func _mate(t: Talk) -> void:
	if Quest.at("trade", 2) and flag("mate_letter") == 0:
		await t.npc("I need a letter. A love letter. For Merrin, at the docks. She builds boats. I've sunk three, just to see her.")
		match await t.ask(["What is she like?", "Let me write it.", "Good luck."]):
			0:
				await t.npc("She can't stand flowers. She counts everything. And she's never lost at anything, not once. Not even at being left alone.")
				return
			2: return
		var good := true
		for l: Array in LETTER:
			await t.note(l[0])
			if await t.ask(l[1]) != l[2]: good = false
		await t.note("He reads it slowly. His lips move.")
		if not good: await t.npc("It's nice. It's about me, though. She'd want it to be about her. Can we go again?"); return
		Game.flags["mate_letter"] = 1
		await t.npc("...That's her. That's exactly her. I'm going to be sick. In a good way.")
		_both()
		return
	if not Quest.done("trade"): await t.npc("*sigh*" if Quest.stage("trade") >= 3 else "We're not open. We're not anything. Ask the lookout."); return
	await t.npc(["She wrote back. She says that my bilges want looking at.", "The Cove's yours to use. Don't tell anybody about the Cove. What Cove?", "I counted her pencils again. Three. I think that's a sign."].pick_random())
	match await t.ask(["What do you sell?", "I've got some things to sell.", "Any cargo that isn't on a list?", "Goodbye."]):
		0: t.leave(); Game.hud.open_shop("cove")
		1:
			await t.npc("Silk, gems, salvage, tusks. Nothing with a name on it. I'll pay %d for every hundred." % int(fence_rate() * 100.0))
			if await t.ask(["Take the lot.", "No, thanks."]) != 0: return
			var got := fence()
			if got > 0: await t.npc("Done. You never saw me. %s coins that you never saw." % Ui.commas(got))
			else: await t.npc("You've got none of it. I respect that. Very discreet.")
		2: await Run.offer(t)

static func _bess(t: Talk) -> void:
	if Quest.at("trade", 3):
		await t.npc("Don't look at it.")
		await t.me("Which one?")
		await t.npc("The one that isn't there. It went over the side in a gale, with a good sock in it. You bring me that boot, and you can have your goat.")
		if not Game.has("bess_boot"): await t.note("Old Pike has had a boot in his window at Saltwhistle Docks for years."); return
		match await t.ask(["Here's your boot.", "I'll fight you for the goat.", "Not yet."]):
			0:
				if not Game.remove_item("bess_boot"): return
				Game.flags["bess_friend"] = 1
				Quest.to("trade", 4)
				await t.npc("That's... that's him. That's Left. I'd given up. Twelve years, I've walked in circles.")
				await t.npc("The goat's yours, if he'll go. Tell the mate that you get my rates. Nobody gets my rates.")
			1:
				await t.npc("With one boot? That's not a fair fight. For you.")
				t.leave()
				challenge()
		return
	if not Quest.done("trade"): await t.npc("Don't look at it." if Quest.stage("trade") < 4 else "He's by the mast. The goat. Mind how you talk to him. He outranks you."); return
	await t.npc("Both feet dry. You've no idea." if flag("bess_friend") == 1 else "You fight like somebody with two boots.")
	match await t.ask(["Fancy a fight? (a bottle of something)", "Goodbye."]):
		0:
			if not Game.remove_item("bottle_something"): await t.npc("I don't fight dry. The mate sells a bottle of something."); return
			await t.npc("Cheers. Left, middle, right, left. That's how the sea comes over. I'm only telling you because it won't help.")
			t.leave()
			challenge()

static func challenge() -> void:
	if not Bosses.inside("The Smugglers' Cove"): return
	Bosses.rise("bess_boss", "The Smugglers' Cove", 24, 11, "Mind the sea!")
	Game.world.refresh_conditions()
	var p: Player = Game.player
	if not Rect2i(Bosses.at("The Smugglers' Cove", 14, 7), Vector2i(16, 10)).has_point(p.tile): p.teleport(Bosses.at("The Smugglers' Cove", 19, 12))
	Game.say("The whole crew finds something to do on the beach. When the deck turns blue, get off that part of it.", Color("#7f0000"))

static func bess_down() -> void:
	if not Quest.at("trade", 3): return
	Quest.to("trade", 4)
	Game.say("\"All right, all right,\" says Bess, from the floor. \"Take the goat. If he'll go.\"", Color("#7f0000"))

static func _goat(t: Talk) -> void:
	if Quest.at("trade", 4):
		await t.me("Come on, Biscuit. Teva wants you home.")
		await t.note("Biscuit looks at you. He looks at his clipboard. He eats the corner of it, and stays where he is.")
		await t.me("...You don't want to go.")
		await t.note("There is a small brass plate on his hat. It says DEPUTY QUARTERMASTER.")
	else: await t.note(["Biscuit counts the barrels. He gets a different number, and looks at you.", "Biscuit signs for something by standing on it.", "Biscuit has found a form that you should have filled in."].pick_random())
