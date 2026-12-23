extends RefCounted
## What everybody in the Long Dry has to say.
const Race := preload("race.gd")
const Light := preload("light.gd")
const Temper := preload("temper.gd")

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
static func say_one(t: Talk, lines: Array) -> void: await t.npc(lines.pick_random())

static func talk(k: Pack, t: Talk, who: String) -> bool:
	match who:
		"marl": await _marl(t)
		"harbourmaster": await _harbour(t)
		"dosh": await _dosh(t)
		"sands_nine": await _nine(t)
		"regent": await _regent(t)
		"sool": await _sool(t)
		"regret": await _regret(t)
		"sprake": await _sprake(t)
		"quarter": await _quarter(t)
		"noon": await _noon(t)
		"umber": await _umber(t)
		"kesh": await _kesh(t)
		"clerk_names", "clerk_hours", "clerk_reasons": await _clerk(t, who)
		"old_king": await _king(k, t)
		"king_ghost": await say_one(t, ["Sit down, sit down. No, not there, that's the napkin's side.", "I asked for salt. They have been bringing me salt for four hundred years. It turns out that I was sitting under it.", "The Regent does it very well. I shall let her carry on. For the time being.", "What time is it? No, don't tell me. I'm trying to give it up."])
		"brine": await _brine(t)
		"halfpenny": await _bath(t)
		"gate_guard": await _warden(t)
		"digger": await say_one(t, ["We found a wall. Then we found the other side of it. Dr. Sprake cried.", "You pass the bucket to the left. That's the whole job. I've been doing it wrong for a month.", "It's mostly teaspoons. Nobody likes to say so.", "Don't touch the big hand. It isn't cursed. It's just very hard to stop talking about."])
		"sands_folk": await _folk(t)
		"sands_merchant": await say_one(t, ["For you, a special price. It's the same price, but I'll whisper it.", "Everything on this table is one of a kind. I have eleven more in the back.", "You're looking at my purse. Everybody does. It's a very nice purse.", "Buy now and I'll throw in the other one."])
		"sands_noble": await say_one(t, ["I am the Holder of the King's Towel. I have never been needed. I am always ready.", "One does not ask when the King will be back. One asks how his errand is going.", "My family have been about to be promoted for four hundred years.", "I am only here to be seen. You may look."] if not Quest.done("latecomer") else ["He came in, he asked for the towel, and I DROPPED it. Four hundred years of practice!", "The King is back. Nobody knows what to do with their hands."])
		"bassa": await _shop(t, "sands_inn", ["This is the Second Camel. The first camel ate the sign.", "You want soup? Everybody wants soup. Don't ask it any questions."])
		"zaffer": await _shop(t, "sands_spice", ["Smell this. No, further away. FURTHER. There, now you'll be fine by Tuesday.", "Cardamom! It goes in the coffee, in the fish and in the ears of people who doubt me."])
		"fig": await _shop(t, "sands_dates", ["I'm eleven. I own the stall, the table and half of my uncle.", "Dates. They're good. If you say they aren't, I'll cry, and I'm really good at it."])
		"oum": await _shop(t, "sands_silk", ["Those socks are from Hearthmoor. I'm so sorry.", "Three sheets of silk and one duskwing, on my loom, and you'll have cloth the colour of late."])
		"hamm": await _shop(t, "sands_arms", ["Please be careful. I sell these, and then I lie awake.", "The curved one's a sabre. It's for people who are nearly sure."])
		"dray": await _shop(t, "sands_gems", ["Dray and Nobody. It was Dray and Nephew. We don't talk about Nephew.", "Turquoise comes out of the Dry Throat. So do people, usually, in a hurry."])
		"tibb": await _shop(t, "sands_pots", ["Clay's easy. You let it think that it's going round, and then you ask it for a jar.", "Throw it on the wheel, fire it in the kiln. If it says GOOD MORNING, put it back in."])
		"wadi": await _shop(t, "sands_general", ["We have everything but water. The water's outside. It's quite large.", "Fish spears are for the sand carp. I know. I KNOW. Just try it."])
		_: return false
	return true

static func _shop(t: Talk, id: String, lines: Array) -> void:
	await say_one(t, lines)
	if await t.ask(["Show me what you have.", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop(id)

# ---------------------------------------------------------------- the ship
const TALES := [
	["We once sailed for nine days towards a light.", "It was the moon. We'd have caught it, too, but we ran out of biscuits."],
	["My first mate was a very good sailor and a very bad cook.", "Then it turned out to be two people. We'd been paying the wrong one."],
	["I met a man on an island who'd been waiting thirty years for a ship.", "So I stopped. He said, \"Not that one.\" I still think about him."],
	["There's a whale who follows the Eventually. I thought that it was love.", "It's the paint. It thinks we're its mother's purse."],
	["I was born on this ship. So was my mother. So was the cat.", "The cat's the only one of us who's ever been on time."],
	["People ask why I called her the Eventually.", "I say, \"You'll see.\" Then two days go past, and they do."],
	["We carried a cargo of clocks once. Four hundred of them, all ticking.", "By the third night they'd agreed on something. We never found out what."],
	["You see that sundial from a day out. It's the best chart mark in the world.", "It only works in the day. At night I aim for the smell of coffee."]]

static func _marl(t: Talk) -> void:
	if not Quest.done("low_road"):
		await t.npc("The Eventually only takes travellers, and you haven't travelled. Walk the Low Road first. Then we'll see.")
		return
	if flag("marl_met") == 0:
		Game.flags["marl_met"] = 1
		await t.npc("Obedience Marl. Captain. That's the Eventually. She goes between Saltwhistle, Tallowgate and Tamarisk.")
		await t.me("Where's Tamarisk?")
		await t.npc("East. You go until there's no more sea, and then somebody sells you a rug.")
	elif Quest.done("latecomer") and flag("marl_king") == 0:
		Game.flags["marl_king"] = 1
		await t.npc("They say the King's back. Four hundred years late! I shook his hand.")
		await t.npc("I said, \"Sir, it's an honour. I've been doing it all my life, and I've never got past a fortnight.\"")
	while true:
		match await t.ask(["I'd like to sail.", "Tell me a story.", "What's Tamarisk like?", "Goodbye."]):
			0: t.leave(); Travel.open("ship", _stop(t.who)); return
			1:
				var n := flag("marl_tale") % TALES.size()
				Game.flags["marl_tale"] = n + 1
				for line: String in TALES[n]: await t.npc(line)
			2:
				await t.npc("Hot, loud and never late. They've had no king for four hundred years, and they still iron his napkin.")
				await t.npc("Go to the palace and ask for the Steward. He's got a problem with his supper. Everybody here has a problem with supper.")
			_: return

static func _stop(n: Npc) -> String:
	var best := "tamarisk"
	for s: String in DB.TRAVEL.ship.stops: if n.dist(Vector2i(DB.TRAVEL.ship.stops[s].at[0], DB.TRAVEL.ship.stops[s].at[1])) < 9: best = s
	return best

static func _harbour(t: Talk) -> void:
	await t.npc("One ship in. One ship out. I write it down. If there were ever two, I'd need a second pencil.")
	match await t.ask(["What's that enormous thing?", "Where should I go first?", "Goodbye."]):
		0:
			await t.npc("The Gnomon. It's a sundial. King Belshar built it so that nobody could ever say they didn't know.")
			await t.npc("He was a very prompt man. They called him that. Belshar the Prompt. Then he went out for water.")
		1: await t.npc("In at the west gate, and straight on for the bazaar. The palace is on your left. It's the one with the palace on it.")

# ---------------------------------------------------------------- Supper for Nobody
static func _dosh(t: Talk) -> void:
	match Quest.stage("supper"):
		0:
			await t.npc("Shh. The King's supper is upstairs. He'll be back any moment.")
			await t.me("Where did he go?")
			await t.npc("Out for water. He said that he wouldn't be long. That was four hundred years ago.")
			await t.npc("We've laid his supper every night since. And every night for a week, somebody has EATEN it.")
			if not await Quest.offer(t, "supper", "I'll find out who."): return
			await t.npc("It's upstairs. Look at the table, but don't sit in the chair. I've dusted that chair for thirty years.")
		1: await t.npc("Upstairs, on the long table. There's something under the plate, and I haven't dared to look.")
		2: await t.npc("Notes? In capitals? How rude. How... correct, actually. Lay it that way, with any cooked fish, and hide in the kitchen.")
		3: await t.npc("A small clay man? Out of my well? It's in the kitchen, behind the hall. I'm not going down there. I have knees.")
		4:
			await t.me("It's a clay man called Nine. He takes the supper to somebody behind a door. The plate comes back clean.")
			await t.npc("To whom?")
			await t.me("He only says HIM. He says that HE is nearly at the front.")
			await t.note("The Steward sits down on the floor, very carefully, with the napkin still over his arm.")
			await t.npc("Two spoons of salt. He always wanted two spoons of salt. I'll tell the kitchen.")
			Quest.finish("supper")
			await t.npc("There's a shelf for you in the pantry, and his own recipe. The Regent will want to hear about this. Bring something for her to hold.")
		_:
			if Quest.done("latecomer"): await say_one(t, ["He said that it was cold. He said that it was PERFECT. I've had it embroidered.", "He eats with his elbows on the table. Four hundred years, and nobody wrote that down."])
			else: await say_one(t, ["Fish, onion, salt and cardamom, in a tagine. It's in his own handwriting. He underlined SALT.", "We send it down at midnight now, with a proper lid on. It comes back with a thank-you note."])

static func _nine(t: Talk) -> void:
	match Quest.stage("supper"):
		3:
			await t.npc("ONE PLATE. ONE CUP. ONE VISITOR. THAT IS NEW.")
			await t.me("Who are you?")
			await t.npc("NINE. THERE WERE EIGHT BEFORE ME. THEY ARE IN THE QUEUE.")
			await t.me("Who's the supper for?")
			await t.npc("HIM. I PUSH IT THROUGH THE SLOT. HE ASKED IF THERE WAS ANYTHING TO EAT. NOBODY HAD ASKED HIM BEFORE.")
			Quest.to("supper", 4)
			await t.npc("HE HAS BEEN WAITING. BUT IT IS ALL RIGHT. HE IS NEARLY AT THE FRONT.")
		4: await t.npc("TELL THE ONE WITH THE NAPKIN: MORE SALT.")
		_:
			if Quest.done("latecomer"): await say_one(t, ["HE WENT UP THE STEPS. HE SAID THANK YOU, NINE. I HAVE A NAME AND EVERYTHING.", "I DO NOT HAVE TO CARRY PLATES ANY MORE. I DO IT ANYWAY. THE CORRIDOR LIKES IT."])
			elif Quest.stage("sunset") >= 5: await t.npc("THE DOOR IS OPEN. IT HAS NEVER BEEN OPEN. I HAVE BEEN LOOKING AT IT ALL DAY.")
			else: await say_one(t, ["THE DOOR OPENS IN THE MORNING. IT IS NOT MORNING. I CHECK EVERY HOUR.", "I WAS MADE FOR HIS TOMB. HE ORDERED US EARLY. HE DID EVERYTHING EARLY."])

# ---------------------------------------------------------------- the Regent
static func _regent(t: Talk) -> void:
	if Quest.at("camel", 5):
		await t.me("Dr. Sprake read the ticket. It says PLEASE WAIT. It has the King's own seal on it.")
		await t.npc("So he's alive.")
		await t.me("He's in a queue.")
		await t.npc("...Whose queue?")
		await t.me("I think that it might be his.")
		await t.note("Regent Tull looks at the throne for a while. She has never sat in it. There is a cushion next to it, with a dent.")
		await t.npc("Thirty-one years I've been doing this for the time being. I'd like to know what time it is being. Keep digging.")
		Quest.finish("camel")
		await t.npc("Ride with the caravans whenever you like. Every post in the desert will take you. Tell them that I'm good for it.")
		return
	if Quest.stage("camel") in [1, 2, 3, 4]:
		if not Game.owns("clay_ticket"): Game.give("clay_ticket"); await t.npc("You've lost the ticket? Nine had another. He has four hundred years of them.")
		await t.npc("Dagmar Sool is at the Long Halt, on the road east. She'll get you over the dunes. She'll be rude about it, but she'll do it.")
		return
	if not Quest.done("supper"):
		await t.npc("I'm the Regent. For the time being. If it's about supper, talk to Steward Dosh. He's the one with the napkin.")
		return
	if not Quest.started("camel"):
		await t.npc("You're the one who found the clay man. Sit. Not there! That's the King's. Sit on something of mine.")
		await t.npc("Nine gave us this. It's a ticket of some kind, in the old writing. Only one person can read it, and she's digging a hole.")
		await t.me("Where?")
		await t.npc("On the far side of the Walking Dunes. The dunes walk. The signposts walk with them. We've lost four postmen.")
		if not await Quest.offer(t, "camel", "I'll take it to her."): return
		Game.give("clay_ticket")
		await t.item("clay_ticket", "It is warm, like something that has been held for a long time.")
		await t.npc("Find Dagmar Sool at the Long Halt, east of the city. She has a camel that has never been wrong. It's insufferable.")
		return
	if not Quest.done("sunset"): await t.npc("Dr. Sprake writes that she wants to know what happened that night. So do I. I've got a chair in there that's waiting for an answer."); return
	match Quest.stage("latecomer"):
		0:
			await t.npc("One minute. He was ONE minute late, and we read him his own sign.")
			await t.npc("And he turned round, and went, and sat down outside. Because he'd written it. Because it said NO EXCEPTIONS.")
			await t.me("Then the storm came.")
			await t.npc("And buried him, and his clay men dug him a hall, and he's been waiting for morning. Nobody told him. It doesn't come, down there.")
			await t.npc("Go and fetch him. Please. I've been keeping that chair warm for thirty-one years, and I'd like to go home.")
			if not await Quest.offer(t, "latecomer", "I'll bring him back."): return
			if not Game.owns("clay_ticket"): Game.give("clay_ticket")
			await t.npc("Take your ticket. There'll be a queue. There's always a queue. And take some water. He did go out for water.")
		1:
			if not Game.owns("clay_ticket") and not Game.owns("stamped_ticket"): Game.give("clay_ticket"); await t.npc("Here. Another ticket. Try not to put it down.")
			await t.npc("The tomb's by the dig. The clerks will want stamps. There'll be a rule about it. There's a rule about everything, and he wrote them all.")
		2, 3: await t.npc("You've SEEN him? What's he like? No. Don't tell me. Tell him that supper's nearly ready.")
		4: await t.npc("He won't come in because of the SIGN? Then change the sign! It's at the west gate. The last word's half gone already.")
		5: await t.npc("You carved WHAT? No, it's fine. It's fine. Go and tell him, quickly, before he reads it.")
		_: await say_one(t, ["He asked me to carry on. For the time being. I said yes before he'd finished.", "I went home for a day. It was very quiet. I came back. Don't tell anybody.", "He's offered me the chair. I tried it. It's terrible. No wonder he went out."])

# ---------------------------------------------------------------- the caravan
static func _sool(t: Talk) -> void:
	match Quest.stage("camel"):
		0: await t.npc("Dagmar Sool. Caravans. We go to the city and back. We don't go over the dunes, because nobody comes back to complain." if Quest.stage("camel") == 0 else "")
		1:
			await t.npc("Over the dunes? Nobody goes over the dunes. The map's wrong by lunchtime.")
			await t.me("The Regent says that you have a camel.")
			await t.npc("I have forty. But you mean Regret. She crossed it once, on her own, to get away from a song.")
			Quest.to("camel", 2)
			await t.npc("She hates water. Remember that. And bring me three full waterskins. That's one each, and one for the argument.")
		2:
			if not await t.take([["waterskin_full", 3]]):
				await t.npc("Three waterskins, full. Leather and thread, or buy them from Oum. Fill them at the well, there. It's the thing with water in it.")
				return
			Quest.to("camel", 3)
			await t.npc("Right. Listen. The dig's got a well, and she can smell it from here, and she HATES water.")
			await t.npc("So at every cairn you look at Regret. She'll look at anything except the way to the water. You go where she won't look.")
			await t.me("And she's never wrong?")
			await t.npc("Never. But if she spits, she's lying. Then you go where she does look. First cairn's north-east of here. Off you go. She's already bored.")
		3: await t.npc("Go where she won't look. If she spits, go where she does. Get it wrong and you'll be back at the first cairn, and she'll tell the others.")
		4: await t.npc("You got across? With raiders? She'll want paying for that. Go and see Dr. Sprake. Regret can find her own way home.")
		_:
			await say_one(t, ["The posts are all yours. City, Halt, Throat, Salt and Dig. Don't tip the camels. It goes to their heads.", "Regret says hello. She didn't, but that's how she looks when she would have.", "You want to race one? Umber Pock, south of the city wall. Tell him that I said he came third."])

static func _regret(t: Talk) -> void:
	await t.note(["Regret looks at you as if you were a long book with no camels in it.", "Regret has heard about you. She was hoping for somebody taller.", "Regret chews, stops, considers you, and goes on chewing. It is a no."].pick_random())
	if Quest.at("camel", 2): await t.note("She looks at the waterskins on your belt. She takes one step back.")

# ---------------------------------------------------------------- the dig
static func _sprake(t: Talk) -> void:
	match Quest.stage("camel"):
		0, 1, 2, 3: await t.npc("Mind the string! ...How did you get here?"); return
		4:
			if not Game.has("clay_ticket"): await t.npc("A ticket? Where? You've left it somewhere? Go and look for it! Ask the Regent if there's another!"); return
			await t.npc("Mind the string! Is that... Give me that. Wipe your hands. Wipe MY hands.")
			await t.npc("It's a number. It says, \"One person. PLEASE WAIT. You will be seen SHORTLY.\" And that's the King's own seal.")
			await t.me("What does it mean?")
			await t.npc("It means that he made his clay men the way he made everything. Early, and with rules. And now they're keeping them.")
			Quest.to("camel", 5)
			await t.npc("He isn't lost. He's in a QUEUE. Oh, tell the Regent. Tell her to sit down first.")
			return
		5: await t.npc("Go and tell the Regent! I'd come, but there's a teaspoon here, and it may not be alone."); return
	match Quest.stage("sunset"):
		0:
			if not Quest.done("camel"): return
			await t.npc("Come and see. It's a door. I've been knocking on it for a week. It says WE OPEN IN THE MORNING.")
			await t.me("It's the middle of the day.")
			await t.npc("I TOLD it that. Listen, before we go in I want to know why he never came home. He was the most punctual man who ever lived.")
			if not await Quest.offer(t, "sunset", "Where do we look?"): return
			await t.npc("The night watch wrote everything down. Sister Quarter keeps the books, in the House of Hours. There's one for every night.")
			await t.npc("You'll need the year, the month and the hour. Ask the oldest stones: the Gnomon, the bazaar well and the west gate.")
		1:
			var need: Array = []
			for q: Array in [[1, "the year, from the foot of the Gnomon"], [2, "the month, from the old well in the south-west of the bazaar"], [4, "the hour, from the rule at the west gate"]]: if flag("sunset_know") & int(q[0]) == 0: need.append(q[1])
			await t.npc("You've got all three? Then it's upstairs in the House of Hours, in the north of the city." if need.is_empty() else "We still need %s." % " and ".join(need.slice(0, 2)))
		2:
			await t.me("He did come back. The same night. He'd found water.")
			await t.npc("Then what happened?")
			await t.me("He was one minute late, and the gate was shut. The warden read him the rule. NO EXCEPTIONS.")
			await t.npc("But he WROTE the... oh. Oh, no.")
			await t.me("He said that he quite understood, and he'd wait for the morning.")
			await t.note("Dr. Sprake takes off her hat. A good deal of sand falls out of it. Neither of you says anything.")
			await t.npc("There was a storm that night. It buried all of this. He's down there. And it's never been morning, has it? Not down there.")
			Quest.to("sunset", 3)
			await t.npc("Those mirrors! They're not ornaments. They're for bringing the sun in! They've gone black. Three silver bars would put a face on them.")
		3:
			if not await t.take([["silver_bar", 3]]): await t.npc("Three silver bars, for the mirrors. Lapis Dray sells silver, if you don't mind being looked at."); return
			Game.flags["sands_mirrors"] = 51
			Quest.to("sunset", 4)
			Light.show()
			await t.npc("Look at that! There's somebody in this one! ...It's me. I need a new hat.")
			await t.npc("The sunstone sends the light east. Turn the mirrors, one by one, until it gets to the door. Every mirror turns it a corner.")
		4: await t.npc("Follow the light from the sunstone. Where it stops, turn the last mirror that it touched. The pillar's in the way of the short road.")
		5:
			await t.npc("It said GOOD MORNING. I heard it. It sounded so relieved.")
			await t.me("Are you going in?")
			await t.npc("I've wanted to go in for eleven years. And now I keep thinking about him sitting there, waiting to be told.")
			await t.npc("Somebody ought to go who isn't holding a notebook.")
			Quest.finish("sunset")
			await t.npc("Tell the Regent. She's family, in a way. She's been keeping his chair.")
		_: await _finds(t)

const SPOONS := [[5, "", 0, "FIVE! It's a set! It's nearly a set. I'll need a drawer."], [15, "dig_hat", 1, "Fifteen! You're one of us now. This is the hat. There isn't a ceremony. I just did it."], [40, "camel_treat", 40, "FORTY. Who needed forty? Who was stirring? I'll be up all night. Here, for the camels."], [80, "cut_turquoise", 5, "Eighty teaspoons. I think that this was a teashop. I've spent eleven years digging up a teashop. It's the happiest day of my life."]]
static func _finds(t: Talk) -> void:
	if Game.has("teaspoon"):
		var n := Game.count("teaspoon")
		Game.remove_item("teaspoon", n)
		var had := flag("teaspoons")
		Game.flags["teaspoons"] = had + n
		Game.add_xp("mining", 60.0 * n)
		Game.give("coins", 40 * n)
		await t.npc("A teaspoon! Look at the little crown on it!" if n == 1 else "%d teaspoons! Wait. Let me sit down. Now show me again." % n)
		for s: Array in SPOONS:
			if had >= int(s[0]) or had + n < int(s[0]): continue
			if s[1] != "": Game.give(s[1], s[2])
			await t.npc(s[3])
	var sets := mini(Game.count("sherd_a"), mini(Game.count("sherd_b"), Game.count("sherd_c")))
	if sets > 0:
		for s: String in ["sherd_a", "sherd_b", "sherd_c"]: Game.remove_item(s, sets)
		Game.add_xp("crafting", sets * Game.lvl("crafting") * 3.0)
		Game.give("coins", 130 * sets)
		Game.note("search", "sherds", sets)
		await t.note("You fit the blue, the red and the green together, with glue and some bad language. It is a jar. She looks at it as if it were a baby.")
		await t.npc("%s. The museum in Tallowgate pays me by the jar, so I pay you by the jar." % ("One whole jar" if sets == 1 else "%d whole jars" % sets))
		return
	await say_one(t, ["Dig wherever there's a red flag. Blue, red and green sherds make a jar. And bring me any teaspoons. ANY teaspoons.", "People ask what's the best thing that I've found. It's a teaspoon. It's always a teaspoon.", "The colossus is the King. He's looking at his wrist. We don't know why. There's nothing on it."])

static func _quarter(t: Talk) -> void:
	match Quest.stage("sunset"):
		1: await t.npc("The night books are upstairs. A year, a month and an hour, please. We don't browse.")
		2: await t.npc("You read it. So you know. We've always known. It isn't the sort of thing that you say to a Regent.")
		_:
			if Quest.done("latecomer"): await t.npc("Last night's entry says: \"Sunset. Gate shut. A man, dry. Let him in.\" I wrote it myself. The ink ran a bit.")
			else: await say_one(t, ["This is the House of Hours. You've been here for nineteen seconds. I'm not complaining. I'm counting.", "My sister is Sister Half. My brother is Brother Noon. My mother had a system."])

static func _noon(t: Talk) -> void:
	await say_one(t, ["Is it noon? No? Then I'm resting. The altar works at any time. It isn't as strict as me.", "At noon there are no shadows. It's the one time of day when nobody's hiding anything.", "Tamarisk wood, a turquoise and a bit of gold, and you can carry noon about with you. It weighs nothing. It just hums."])

static func _umber(t: Talk) -> void:
	await t.npc(["The Dust Ring! Two laps, four camels, one winner and a great many opinions.", "I came second here once. SECOND. There were only two of us, but still."][0 if flag("camel_races") == 0 else randi() % 2])
	while true:
		match await t.ask(["I want to race.", "How do I win?", "What are the rosettes for?", "Goodbye."]):
			0: t.leave(); Race.menu(); return
			1:
				await t.npc("Urge her on the straights. Let her breathe in the corners, or she'll go wide and look at the view.")
				await t.npc("Watch her temper. If it boils over, she sits down, and then it's her race and not yours. A treat calms her. Once.")
			2: t.leave(); Race.shop(); return
			_: return

static func _kesh(t: Talk) -> void:
	await say_one(t, ["Kesh the Honest. It says so on the hat. The hat's a copy.", "Everything here is four hundred years old, or will be."])
	match await t.ask(["Do you buy old jars?", "Is any of this real?", "Goodbye."]):
		0:
			var n := Game.count("clay_jar")
			if n == 0: await t.npc("I buy clay jars. A hundred and ten each. How old they are is between me and the jar."); return
			if await t.ask(["Sell him %d jar%s." % [n, "" if n == 1 else "s"], "No, thank you."]) != 0: return
			if not Game.remove_item("clay_jar", n): return
			Game.give("coins", 110 * n)
			await t.note("He drops each one on the floor, once, from about knee height, and nods.")
			await t.npc("There. Antiques.")
		1: await t.npc("The big stone coffin's real. I sleep in it. It's very good for the back.")

# ---------------------------------------------------------------- the queue
const CLERKS := {"clerk_names": ["Names", 1, "clerk_hours", "HOURS"], "clerk_hours": ["Hours", 2, "clerk_reasons", "REASONS"], "clerk_reasons": ["Reasons", 4, "clerk_names", "NAMES"]}
static func _clerk(t: Talk, who: String) -> void:
	var c: Array = CLERKS[who]
	if not Quest.at("latecomer", 1):
		await say_one(t, ["NEXT.", "PLEASE WAIT.", "YOU WILL BE SEEN SHORTLY."] if Quest.stage("latecomer") < 1 else ["HE WENT HOME. WE STAYED OPEN. SOMEBODY MIGHT COME.", "NEXT. ...IT IS NICE TO SAY IT AND HAVE SOMEBODY MOVE."])
		return
	if not Game.has("clay_ticket") and flag("sands_stamps") == 0: await t.npc("NO TICKET. NO STAMP. TICKETS ARE GIVEN OUT AT THE PALACE. DO NOT ASK WHY."); return
	if flag("sands_stamps") & int(c[1]) != 0: await t.npc("I HAVE STAMPED YOU. IT WAS THE BEST PART OF MY CENTURY."); return
	var before: int = CLERKS[c[2]][1]
	if flag("sands_stamps") & before == 0:
		await t.npc("I CANNOT STAMP THIS. FIRST YOU NEED THE STAMP OF %s." % c[3])
		var opts := ["But that desk says the same thing.", "I'll come back."]
		if flag("queue_rules") == 1: opts.insert(1, "Rule three. You're the first in the queue.")
		var i := await t.ask(opts)
		if i == 0: await t.npc("YES. IT IS A VERY GOOD SYSTEM. NOBODY HAS EVER GOT THROUGH IT."); return
		if i != 1 or opts.size() < 3: return
		if who != "clerk_hours": await t.npc("LOOK BEHIND ME. THAT IS A WALL. THE QUEUE DOES NOT START AT A WALL."); return
		await t.npc("THE DESK THAT FACES THE KING'S DOOR. THAT IS... THAT IS MY DESK.")
		await t.npc("I AM FIRST. I HAVE BEEN FIRST THE WHOLE TIME. NOBODY SAID.")
	if who == "clerk_names":
		await t.npc("NAME?")
		await t.me("%s." % Game.player_name)
		await t.npc("THAT IS THE WRONG SHAPE FOR THE BOX. I WILL MAKE THE BOX BIGGER. DO NOT TELL ANYBODY.")
	elif who == "clerk_reasons":
		await t.npc("HE MAY ONLY BE SEEN FOR A REASON. REASON?")
		if await t.ask(["It's urgent.", "I've come a long way.", "It is morning."]) != 2:
			await t.npc("THAT IS NOT A REASON. THAT IS A MOOD. HE IS WAITING FOR ONE THING ONLY.")
			return
		await t.npc("IT IS... SAY THAT AGAIN. SLOWLY. I WANT TO WRITE IT DOWN.")
	Game.flags["sands_stamps"] = flag("sands_stamps") | int(c[1])
	Sfx.play("craft")
	if flag("sands_stamps") != 7: await t.npc("STAMPED. NEXT."); return
	Game.remove_item("clay_ticket")
	Game.give("stamped_ticket")
	Quest.to("latecomer", 2)
	Game.world.refresh_conditions()
	await t.item("stamped_ticket", "Three stamps. All over the hall, very quietly, clay hands begin to clap.")
	await t.npc("THE ROPE IS DOWN. HE WILL SEE YOU NOW. STAND UP STRAIGHT.")

static func _king(k: Pack, t: Talk) -> void:
	match Quest.stage("latecomer"):
		2:
			await t.npc("Is it morning?")
			await t.me("Yes. It's been morning about a hundred and forty-six thousand times.")
			await t.npc("Ah. I did think that it was a long night.")
			await t.npc("I found the water, you know. I sat down here, and it came up under me. I expect that it's wet the floor.")
			await t.me("That's the oasis. The whole city drinks it.")
			await t.npc("Then it wasn't a wasted trip. I'm not angry, you understand. I've never once lost my temper.")
			await t.note("He says this very quietly. Behind the chair, something creaks.")
			await t.me("What's that?")
			Quest.to("latecomer", 3)
			await t.npc("That's my temper. I didn't lose it. I kept it. One minute, they said. ONE MINUTE.")
			Temper.rise()
		3:
			if Temper.here(): await t.npc("I should move, if I were you. It doesn't listen to me, either."); return
			await t.npc("It's sat down again. It will want to finish what it was saying. Are you ready?")
			if await t.ask(["Ready.", "Give me a minute."]) == 0: Temper.rise()
			else: await t.npc("A minute. Yes. Take one. Everybody else did.")
		4:
			if flag("king_asked") == 0:
				await t.npc("Oh, that's better. That's MUCH better. I feel as if I'd put down a piano.")
				await t.npc("Tell me the truth. How late am I?")
				Game.flags["king_told"] = 1 + await t.ask(["You're right on time.", "Four hundred years."])
				Game.flags["king_asked"] = 1
				await t.npc("You're kind, and you're a terrible liar. Thank you." if flag("king_told") == 1 else "And they've laid the table EVERY night? ...I shall have to say something nice about the napkins.")
			await t.npc("I'd like to go home. But it'll be after sunset when we get there, and there's a rule. It names me. I wanted to set an example.")
			await t.me("NOT EVEN M...")
			await t.npc("NOT EVEN ME. I was very pleased with it at the time. If only it said something else.")
		5:
			await t.me("I've been to the west gate. It doesn't say that any more.")
			await t.npc("What does it say?")
			await t.me("NOT EVEN %s." % k.CARVED[clampi(flag("sands_rule"), 1, 3)])
			await t.note("The King laughs. It has been a while, and it comes out mostly as sand.")
			await t.npc("Then I believe I'm free this evening. Would you walk with me? I expect that it's all moved a little to the left.")
			t.leave()
			Game.hud.close_over()
			await k.homecoming()

# ---------------------------------------------------------------- everybody else
static func _brine(t: Talk) -> void:
	await say_one(t, ["This was the sea. Lovely it was, they say. I've got my towel and everything.", "The heaps of salt that don't move are salt. The other ones are why I sit over here.", "Mind the big ship. It's waiting for the tide. I haven't had the heart."])
	if Quest.done("supper") and await t.ask(["Did you know that the King liked salt?", "Goodbye."]) == 0: await t.npc("Two spoons. We've sent it every week since. My father did, and his. \"By return,\" it says on the order. There's been no return.")

static func _bath(t: Talk) -> void:
	await t.npc("Welcome to the baths. Take off your boots, your hat and your worries. There's a shelf for each.")
	if await t.ask(["I'll have a bath. (20 coins)", "Another time."]) != 0: return
	if not Game.remove_item("coins", 20): await t.npc("It's twenty coins. You can look at it for nothing."); return
	Game.energy = 100.0
	Game.heal(10)
	Game.stats_changed.emit()
	Sfx.play("splash")
	await t.note("You lie in warm water and look at the ceiling. There is a small painting of a camel up there, looking back. You feel ready to run.")

static func _warden(t: Talk) -> void:
	if Quest.done("latecomer"): await say_one(t, ["He walked straight past me and said \"Good evening\". I said \"Sir\". I'd practised something longer.", "The gate still shuts at sunset. We just look the other way a bit."])
	elif Quest.stage("sunset") >= 2: await t.npc("You read the book. It was my great-great... it was one of us. He never got over it. None of us have.")
	else: await say_one(t, ["The gate shuts at sunset. It doesn't shut on YOU. It only shuts. Please don't take it personally.", "No exceptions. I once kept out my own mother. She brought soup. She threw it."])

static func _folk(t: Talk) -> void:
	var lines := ["You're looking for the bazaar? You're in it. You're looking for the way out? Good luck.", "Never buy a rug before lunch. You'll say yes to anything.", "The oasis has never gone dry. Nobody knows where the water comes from. It's rude to ask it.", "Don't be late. It isn't a crime. It just goes very quiet.", "They say that a camel won the Noon Cup once with nobody on it.", "If you see a heap of salt breathing, that's private."]
	if Quest.done("latecomer"): lines = ["Did you see him? He waved! He waved at ME! I was early!", "They've changed the sign. My aunt says that it's the end of civilisation. My aunt is having a lovely time.", "The King was in the bazaar this morning. He bought a rug. Of COURSE he bought a rug.", "He's asked for a clock with no hands on it. Nobody dares to ask."]
	await say_one(t, lines)
