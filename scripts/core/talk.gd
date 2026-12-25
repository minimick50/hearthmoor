class_name Talk
extends RefCounted
## Conversations and quests. Each talk is a simple script: `await c.npc("...")`, `await c.me("...")`, `await c.ask([...])`.

signal next(choice: int)
var who: Npc

static func start(n: Npc, opt: String) -> void:
	var c := Talk.new()
	c.who = n
	Game.hud.begin_talk(c)
	c.run(n.id, opt)

func npc(text: String) -> void:
	Game.hud.show_talk(who.def.name, text)
	await next

func me(text: String) -> void:
	Game.hud.show_talk(Game.player_name, text, true)
	await next

## Somebody else in the conversation, by their row in DB.NPCS.
func other(id: String, text: String) -> void:
	Game.hud.show_talk(DB.NPCS[id].name, text, false, "", id)
	await next

## A line that nobody says.
func note(text: String) -> void:
	Game.hud.show_talk("", text)
	await next

## The same with a picture of an item, for giving and finding things.
func item(id: String, text: String) -> void:
	Game.hud.show_talk("", text, false, id)
	await next

## Hands over items. Returns false, and says what is missing, if the player does not have them: [[id, amount], ...].
func take(list: Array) -> bool:
	for i: Array in list: if not Game.has(i[0], i[1]): return false
	for i: Array in list: Game.remove_item(i[0], i[1])
	return true

## Leaves the conversation open for a window that is about to appear, such as a shop. Call it, open the window, then return true.
func leave() -> void: Game.hud.end_talk(self)

func ask(options: Array) -> int:
	# Six answers fit in the box. A longer list comes in parts.
	if options.size() <= 6:
		Game.hud.show_choices("You say:", options)
		return await next
	var from := 0
	while true:
		var part := options.slice(from, from + 5)
		var rest: bool = from + part.size() < options.size()
		Game.hud.show_choices("You say:", part + ["Something else..." if rest else "Go back to the first ones."])
		var i: int = await next
		if i < part.size(): return from + i
		from = from + part.size() if rest else 0
	return 0

func run(id: String, opt: String) -> void:
	if opt == "Ask-a-favour":
		await Favours.ask(self)
		Game.hud.end_talk(self)
		return
	if await Packs.talk(self, id, opt):
		Game.hud.end_talk(self)
		return
	match id:
		"guide": await guide()
		"trader": await trader()
		"priest": await priest()
		"wizard": await wizard()
		"slayer_master": await slayer(opt == "Assignment")
		"tanner": await tanner()
		"smith":
			await npc("Melt it in the furnace, hit it on the anvil, mind your thumb. That's the trade. That's all of it.")
			await npc("You'll want copper and tin to start with. They make bronze. They're both at the Ironback Mine, north-east, over the river.")
			while true:
				match await ask(["What have you got?", "Why is it all so big?", "What's the difference between the metals?", "Could I use a better one than I'm ready for?", "Thanks."]):
					0: Game.hud.open_shop("smithy"); return
					1:
						await npc("I've never made a sword in my life. Nor did my dad. We make things for kitchens. Paring knives, carvers, cleavers, a lid for the pot.")
						await npc("Then somebody came in and said, have you got one of those, but for a wolf? So I made it bigger. I've not made a small one since.")
						await npc("Pick one you like, and stick with it. It'll be awkward for a week. Then it starts to fit your hand, and you'd never swap. It doesn't mind if you change the metal.")
					2:
						await npc("A better metal's better. That's most of it. But wear the hat, the hearthplate and the stovepipes in the same one, and you get something extra. All day, every day.")
						await npc("It says what on each piece. Nobody knows why it works. I think they like to match.")
					3:
						await npc("Put on what you like. Nobody'll stop you. But if it's made for a bigger arm than yours, you'll only get a bit out of it. One your own size does more, until you've grown.")
						await npc("And when you've outgrown one, don't sell it. Bring it to the anvil, with a bar or two of the next metal up, and beat it over. It comes a lot cheaper than starting again.")
					_: break
		"gardener":
			await npc("Hello, dear! Help yourself to the patches. They're anybody's.")
			await npc("Rake the weeds out, and there's room for three. Put them in with a dibber, and come back when they've grown. Vegetables want digging up with a spade.")
			await npc("Mind who you put next to who. Potatoes and cabbages get on, and you'll get more of both. Potatoes and onions haven't spoken in years. Hold a seed over the bed, and you'll soon see.")
			await npc("They'll come on quicker with compost under them. That bin over there makes it, if you feed it weeds.")
			if await ask(["What have you got?", "Thanks."]) == 0: Game.hud.open_shop("farming"); return
		"herbalist":
			if Game.lvl("herblore") < 3 and not Game.flags.get("yarrow", false):
				Game.flags["yarrow"] = true
				await npc("Never mixed anything? Hold this. Smell it. No, don't drink it. Good, that's most of what they teach at the academy.")
				Game.add_xp("herblore", 180.0)
				Game.give("mossleaf"); Game.give("vial_water"); Game.give("spider_fang")
				await npc("Mossleaf, spider fang, vial of water. Put them all on the fire, and wait. That's a swordplay draught, and that's you a herbalist.")
			await npc("Draughts, is it? Clean a herb. Find some water, and something odd. Then boil the lot over a fire. Any fire. I've used a dragon.")
			await npc("Mossleaf and a spider fang make a swordplay draught. The spiders are in Greyoak Forest. They'd rather keep the fangs.")
			if await ask(["What have you got?", "Thanks."]) == 0: Game.hud.open_shop("herbs"); return
		"sawyer":
			await sawyer()
			if talk_done: return
		"trapper":
			await trapper()
			if talk_done: return
		"shipwright":
			await shipwright()
			if talk_done: return
		"keeper":
			await npc("Welcome to Gull Rock! It's mostly gulls and rock. There's palm wagtails, too, if you've got a bird table and the patience.")
			await npc("Buoys start just off the harbour mouth. Sail the Gull Rock Run fast enough and there's prize money in it.")
			if await ask(["What do you sell?", "Goodbye."]) == 0: Game.hud.open_shop("chandlery"); return
		"islander":
			await npc("You made it through the Strait! Help yourself to coconuts. Just don't stand under them.")
			await npc("Grey sneezers live in the long grass. Hat boxes work best. The smugglers on the far beach are less friendly.")
			if await ask(["What do you sell?", "Goodbye."]) == 0: Game.hud.open_shop("key"); return
		"furrier":
			await npc("Close the door, you're letting the cold in! Oh, there's no door. That explains a lot.")
			await npc("There's snow lynx west of here. Get a stove going, and they'll lie down in front of it like anybody else. What comes off on the brush makes the finest cloak there is. Mind the wolves to the east.")
			if await ask(["What do you sell?", "Goodbye."]) == 0: Game.hud.open_shop("furs"); return
		"hermit":
			await npc("I moved to a volcano to get away from visitors. And yet, here you are.")
			await npc("Newts to the west, red sneezers to the east, and rocks nobody else is mad enough to mine. Take what you like. Quietly.")
		"villager": await npc(["Lovely weather. I don't trust it.", "Have you seen the Pegboard? You can get nearly anything. I got a rake. I've already got a rake.", "Something was howling in the Ashfields last night. It's still going, if you listen.", "My cousin went down that crypt. He says it was shut. He says it a lot.", "Mind your purse. Not because of me. Just generally."].pick_random())
		"adventurer": await adventurer(who as Adventurer, opt)
		"farmer": await npc(["They won't grow by themselves. Well, they do. But I like to stand here.", "The snibs had my good hat. I've seen one of them in it. It suits him.", "You can grind wheat at the mill, just up there. Bring a pot."].pick_random())
	Game.hud.end_talk(self)

var talk_done := false

## A chat with one of the simulated adventurers.
func adventurer(a: Adventurer, opt: String) -> void:
	a.polite = 6
	if opt == "Trade with": await _swap(a); return
	if opt == "Team up": await _team(a); return
	await npc(Crowd.text(a, "greet_friend" if a.me.friend or int(a.me.kin) >= 3 else "greet"))
	while is_instance_valid(a):
		var racing: bool = Crowd.course()[0].dist(Game.player.tile) <= 16 and Crowd.race.is_empty() and int(a.me.coins) >= Crowd.STAKE and Game.has("coins", Crowd.STAKE)
		match await ask(["What are you up to?", "Want to trade?", "Where should I train?", "Race you round the course!" if racing else "Come with me.", "Goodbye."]):
			0: await npc(Crowd.text(a, "status" if Crowd.SITES.get(a.job, {}).has("low") and randf() < 0.7 else "status_rest"))
			1: await _swap(a)
			2:
				var l: Array = data_skills()
				var names: Array = []
				for s: String in l: names.append(DB.skill_name(s))
				var i := await ask(names)
				await npc(Crowd.tip(l[i]))
			3:
				if not racing: await _team(a); return
				await npc(Crowd.text(a, "race_yes"))
				Crowd.challenge(a)
				Game.say("Race %s for %d coins. Meet by the long table at the start of the course." % [a.me.name, Crowd.STAKE], Color("#7f0000"))
				return
			_: return

## The player's five lowest skills that somebody could give advice about.
func data_skills() -> Array:
	var l: Array = Crowd.data.tips.keys()
	l.shuffle()
	l.sort_custom(func(x: String, y: String) -> bool: return Game.lvl(x) < Game.lvl(y))
	return l.slice(0, 5)

func _swap(a: Adventurer) -> void:
	var o := Crowd.offer(a)
	if o.is_empty(): await npc(Crowd.text(a, "no_trade")); return
	await npc(Crowd.text(a, "buy" if o.buy else "sell", {"item": Count.thing(o.id), "price": o.price, "n": o.n}))
	var few := maxi(1, int(o.n) / 4)
	match await ask(["%s %d for %s coins." % ["Sell" if o.buy else "Buy", o.n, Ui.commas(int(o.n) * int(o.price))], "%s %d for %s coins." % ["Sell" if o.buy else "Buy", few, Ui.commas(few * int(o.price))], "No, thanks."]):
		0: await npc(Crowd.text(a, "deal" if Crowd.deal(a, o, int(o.n)) else "no_deal"))
		1: await npc(Crowd.text(a, "deal" if Crowd.deal(a, o, few) else "no_deal"))
		_: await npc(Crowd.text(a, "no_deal"))

func _team(a: Adventurer) -> void:
	if not Crowd.can_team(a): await npc(Crowd.text(a, "join_no")); return
	await npc(Crowd.text(a, "join"))
	a.join_team()
	Game.say("%s joins you. They fight what you fight, and every kill and drop is yours." % a.me.name, Color("#7f0000"))

func sawyer() -> void:
	await npc("Bram's the name, planks are the game. Bring me logs and a few coins, and the sawmill does the rest.")
	while true:
		var own := House.owned("parlour")
		match await ask(["How do I build things?", "Tell me about the house." if not own else "What should I build next?", "What do you sell?", "Goodbye."]):
			0:
				await npc("You need a hammer, a saw and planks. Most jobs take nails too, and you can smith those from any bar.")
				await npc("There's a board with plans on it by your front door. Pick something, make it, and put it wherever you like. Better wood gives a lot more experience.")
			1:
				if not own:
					await npc("See that big house just east of here? It's empty, and it's yours for 1,000 coins. Click the boarded front door.")
					await npc("It starts with a parlour and a garden. The other rooms are behind boards. You'll have to knock through to them, and prop the ceiling up after.")
				else:
					var next := ""
					for r: String in House.ROOMS: if next == "" and not House.owned(r): next = r
					if next != "": await npc("The %s's next. You'll want %s to hold it up. It's about right for level %d Building." % [next, House.wants(House.ROOMS[next][1]), House.ROOMS[next][0]])
					else: await npc("Every room is open! Work on that altar. Everybody you lay to rest goes in a book, and it does you good to read it out at home.")
			2: talk_done = true; Game.hud.open_shop("timber"); return
			_: return

func trapper() -> void:
	await npc("Shh. You walk like a cow in boots. You'll never meet anybody like that. Do you want to know how it's done?")
	while true:
		match await ask(["Yes, teach me.", "Where are the animals?", "What do you sell?", "Where do you get your poles?", "Goodbye."]):
			0:
				await npc("Start with a bird table. Set it out on open ground near the red finches, just south of here. Then go and sit down, and look at something else. That's the hard part.")
				await npc("If somebody comes, say hello, and see what they've left you. If they've knocked it over, set it out again. And if you know what they like, put some of it out. Finches like wheat. Badgers would sell you the moor for a strawberry.")
				if not Game.tasks.has("trap") and not Game.owns("bird_snare") and Hunter.active_traps().is_empty():
					Game.give("bird_snare")
					await npc("Here, have one of mine. I made it for a wren. She's moved.")
			1:
				await npc("Birds are here, and round Willow Pond. Stoats are in the west of Greyoak Forest. Badgers are south-east, over the river. Ferrets are north of town, by the Timber Yard, in anything with a lid.")
				await npc("Marsh newts like the pond's south bank. There's an old bath there. Fill it from a bucket, and wait. Stoats and badgers come in from the cold: there's a stove at every place worth sitting, and all it wants is a log and a tinderbox.")
				await npc("The best company's over the sea. Sneezers, snow lynx, ember newts. You'll want a boat.")
			2: talk_done = true; Game.hud.open_shop("hunting"); return
			3:
				await npc("Hazels, on the grass west of the docks. You don't fell a hazel. You give it a haircut. Cut every pole off it, and there are new ones before you've turned round. You'll want about level 18 Woodcraft, or some patience.")
				await npc("Two poles and a bowstring make a rod that does for worms and for flies, and it bends where the others snap. Five make a hurdle. I've got a hurdle for every badger I've ever met. They like something to lean on.")
			_: return

func shipwright() -> void:
	if not Sailing.owned():
		await npc("You there! You look like someone who needs a boat. Everybody does. Most of them just don't know it.")
		if await ask(["I'd love a boat.", "I get seasick."]) != 0: return
		Sailing.give_raft()
		Game.say("You now own a raft! Click the mooring at the end of the dock to board it.", Color("#7f0000"))
		await npc("Then take this raft. I built it for a bet. She floats, mostly, and she's tied up at the end of the dock.")
		await npc("Click the water to steer. When a gust blows, trim your sails for a burst of speed. Gull Rock is due east.")
		await npc("The task board by the Left Luggage trunk pays you to carry cargo. When you've earned it, I'll build you something better.")
		return
	await npc("How's she handling?")
	match await ask(["Show me the shipyard.", "How do I learn to sail?", "Goodbye."]):
		0: talk_done = true; Game.hud.open_shipyard()
		1:
			await npc("Errands by sea pay best to begin with. Take cargo from one board and hand it in at the next.")
			await npc("Glowing spots on the water are uncharted. Sail up and chart them. From level 15, a grapnel will pull treasure out of wrecks.")
			await npc("The Palm Strait needs level 15, the Frozen Reach 35 and the Cinder Sea 55. I won't have you wrecking my boats sooner than that.")

func guide() -> void:
	await npc("Welcome to Hearthmoor, %s! I'm Tobin. I help new folk find their feet." % Game.player_name)
	while true:
		match await ask(["What should I do first?", "Where is everything?", "How do I fight?", "Any quests about?", "How do I get better at things?", "Goodbye."]):
			0:
				if Game.tasks.size() >= 6:
					await npc("You? You've found your feet already. Let me have a think about what would suit you.")
					leave()
					Game.hud.windows.open_next()
					return
				if not Quest.started("keeping"): await npc("See the cold hearth in the middle of the square? The town is named after it. Wilf Tallow wants it lit again, and he can't do it on his own. You've an axe and a tinderbox. I'd start there.")
				await npc("Supper is mudlings, if you net some at the docks and cook them on a fire. After that, follow your nose. The Journal has a page of first things to do, and each of them pays 100 coins.")
			1:
				await npc("Left Luggage is west of the square, the forge is south-west, and the general store is south-east. The chapel is north.")
				await npc("Farms are south, and the docks are past them. The forest is west. The mine is over the river to the north-east.")
				await npc("The Timber Yard is just north of the chapel, next to a house you could buy. Sable's Camp is west of the forge. Merrin builds boats at the docks.")
				await npc("There's a map beside the compass if you get lost.")
			2:
				await npc("Click on something to fight it. What you hold, and how you hold it, decides what you get better at. The hens and the rats are a good start. Mind the jumpers.")
				await npc("Bigger things draw back for a heavy blow, and a ring closes round them. Brace against blades. Step aside from arrows and spells. Or strike first, and hope.")
				await npc("The later you leave it, the better it works. I left one far too late once. I don't recommend it.")
				await npc("Eat something when your Health runs low. If you do fall over, you'll wake up here with everything you had on. Your satchel stays where you dropped it, so go and fetch it. If you don't, somebody will hand it in at Left Luggage. People are nice, mostly.")
			3:
				var q := Quest.suggested()
				if not Quest.done("cake") and not Quest.done("ledger"): await npc("Marla the baker needs a hand, and Odile has lost something. After that, speak to Father Aldous. He's been worried lately.")
				elif q != "":
					await npc("There's one that would suit somebody like you. \"%s\", they're calling it." % DB.QUESTS[q].name)
					await npc(DB.QUESTS[q].get("start", "Ask around. Somebody will know."))
				else: await npc("Nothing you're ready for. Your journal says what each one still needs. Come back when you've grown a bit.")
			4:
				await npc("Go down the steps on the west side of the square. That's the Trades Cellar. Martha has orders for sixteen trades, and she pays for all of them.")
				await npc("If you're stuck on one skill, click it in your skills tab and press Where to train. For fighting, Orla, by Patch and Thread, knows a dungeon for everybody.")
			_: return

func trader() -> void:
	match int(Game.quests.ledger):
		0:
			await npc("Snibs! They ran off with my ledger. I can't tell who owes me what!")
			match await ask(["I'll get it back. (Start quest)", "What are you selling?", "Bad luck."]):
				0:
					Quest.begin("ledger")
					await npc("Would you? Their camp is north-west of town. One of them must have it. Bring something sharp!")
					await npc("Stick to the small ones by the road, mind. The big brutes at the back have flattened better folk than you.")
				1: Game.hud.open_shop("general")
		1, 2:
			if Game.has("stolen_ledger"):
				await me("Is this your ledger?")
				if Quest.active("ledger") and Game.remove_item("stolen_ledger"):
					Quest.finish("ledger")
					await npc("It is! A bit chewed, but I can read it. Here, you've earned this.")
			else:
				await npc("Any sign of my ledger? The snib camp is north-west of town.")
				if await ask(["I'm still looking.", "What are you selling?"]) == 1: Game.hud.open_shop("general")
		_:
			await npc("My favourite customer! What can I get you?")
			if await ask(["Let me see.", "Nothing today."]) == 0: Game.hud.open_shop("general")

func priest() -> void:
	match int(Game.quests.king):
		0:
			if Game.quests.cake < 100 or Game.quests.ledger < 100:
				await npc("Good morning. If you find any bones about the place, do put them back in the ground. It's only manners. And sit by the candles whenever you're worn out. Nobody will talk to you. I'll see to that.")
				await npc("There's something on my mind, as it happens. But I'd want somebody Marla and Odile would vouch for. Give them a hand first, and then come and see me.")
				return
			await npc("Marla speaks well of you. So does Odile, and she doesn't speak well of anybody. Could I tell you something?")
			await npc("There's a king buried up in the Ashfields. He made some sort of bargain so that he'd never die, and he hasn't. He's been lying there, being hungry. I think he's woken up.")
			if await ask(["I'll deal with him. (Start quest)", "That sounds dangerous."]) == 0:
				Quest.begin("king")
				await npc("Would you? Oh, good. I'd only got as far as writing it on a list. The crypt's sealed, so see Maelis, the wizard, south of the square. She'll know how to open it. She'll say she doesn't.")
		1: await npc("Maelis. South of the square. It's the house with the cupboard.")
		2: await npc("Has Maelis made you the key yet? Don't let her start on the subject of doors.")
		3: await npc("Take something to eat, and your best weapon, and a ward, if you know one. He'll come at you with a sword, and then with something worse.")
		4:
			await me("It's done. Here's his crown.")
			if Quest.at("king", 4):
				Game.remove_item("hollow_crown")
				Quest.finish("king")
				await npc("So he can lie down at last. ...It's cold, isn't it? I'll find it a shelf. And this is for you. It's been in the vestry since before my time, waiting for somebody to do something.")
				await npc("He may get up again, you know. They do, once they've had the practice. That old sword of his would be worth the walk.")
		_:
			await npc("There you are. Everybody's sleeping better. I've had to shorten the sermon.")
			if not Game.owns("champion_cape"):
				Game.give("champion_cape")
				await npc("You've lost the cape? The moths would have had it anyway. I kept a spare.")

func wizard() -> void:
	if Game.quests.king == 1:
		await me("Father Aldous says you can open the Hollow Crypt.")
		await npc("Can I? Probably. Should I? Certainly not. Give me a minute.")
		Quest.to("king", 2)
		await npc("A key for the dead has to be made out of the dead. It's not a nice recipe. Bring me five pinches of grave dust. The skeletons in the Ashfields leave it everywhere.")
		return
	if Game.quests.king == 2:
		if Game.has("grave_dust", 5):
			await me("I've got the grave dust.")
			if Quest.at("king", 2) and Game.remove_item("grave_dust", 5):
				Game.give("crypt_key")
				Quest.to("king", 3)
				await npc("There. One key. The crypt's at the far east end of the dungeon, under the graveyard. Do try not to die. I've only got the one mould.")
		else: await npc("Five pinches of grave dust. You've got %d." % Game.count("grave_dust"))
		return
	if Game.quests.king == 3 and not Game.has("crypt_key"): await npc("The crypt knows you now. It'll open for you.")
	await npc("Motes are only bits of weather that have been told to hold still. Dig some motestone at the Ironback Mine, and carry it to a mote well. Start with the breeze well. Anybody can work that one.")
	await npc("It's in the south-west, near the coast. Then try the thought well, in the trees north-west of town. It's usually thinking. The rest want somebody with a bit more practice.")
	await npc("And look at the sky before you go. Breeze when it's blowing, rill when it's raining. They run high in what they're made of, and you'll get half as many again.")
	if await ask(["What have you got?", "Thanks."]) == 0: Game.hud.open_shop("magic")

func tanner() -> void:
	await npc("Hides, is it? One coin for shaggy hide, fifteen for wolf, sixty for drake. The smell's free.")
	match await ask(["Tan my hides.", "What have you got?", "Goodbye."]):
		0: Actions.tan_hides()
		1: Game.hud.open_shop("crafts")

func slayer(quick: bool) -> void:
	if not quick: await npc("Captain Rhea. I send people to find things out, and I write it down. Most people learn something. Mostly it's when to duck.")
	if Field.on():
		var n := Field.answered()
		var who := Count.plural(Count.beast(Field.npc()))
		var ready := n >= Field.ENOUGH
		if not ready: await npc("%s. You've found out %s so far. It isn't enough to write down." % [who.left(1).to_upper() + who.substr(1), "nothing" if n == 0 else "one thing"])
		match await ask([("Here's your page about %s." if ready else "What did you want to know about %s?") % who, "I'd rather do a different one.", "What can I have for my points?", "I'm on my way."]):
			0:
				if not ready: leave(); Field.open(); return
				for l: String in Field.verdict(): await npc(l)
				Field.hand_in()
				await npc("That goes in the book. With your name on, small.")
			1:
				Field.put_back()
				await npc("Then it goes back on the pile. The pile's the same as it was.")
				await _choose()
			2: await rewards()
	else:
		match await ask(["What do you want to know?", "What can I have for my points?", "Goodbye."]):
			0: await _choose()
			1: await rewards()

func _choose() -> void:
	var l := Field.offer()
	await npc("There's %s I don't know enough about. Pick one. Anybody can hit a thing. I want it looked at." % ("three" if l.size() == 3 else ("two" if l.size() == 2 else "one")))
	var i := await ask(l.map(func(id: String) -> String:
		var t := Count.plural(Count.beast(id))
		return "%s (level %d)" % [t.left(1).to_upper() + t.substr(1), DB.NPCS[id].level]) + ["None of them, today."])
	if i >= l.size(): return
	Field.take(l[i])
	await npc("Good. Try %s. Look at it properly, see what it does when it means it, and turn its pockets out. Two things will do. Four's better." % Field.where(l[i]))

func rewards() -> void:
	await npc("You've got %d points. Spend them or don't. I'm not your mother." % Game.slayer.points)
	var list := [["Three pages of advice (25 points)", 25], ["Five drake scales (40 points)", 40], ["An owlfeather hat (60 points)", 60]]
	var names: Array = []
	for l in list: names.append(l[0])
	names.append("Nothing.")
	var i := await ask(names)
	if i >= list.size(): return
	if Game.slayer.points < list[i][1]: await npc("Come back when you've earned it."); return
	Game.slayer.points -= list[i][1]
	match i:
		0: Game.give("advice_1", 3)
		1: Game.give("drake_scale", 5)
		2: Game.give("mystic_hat")
	await npc("Well earned.")
