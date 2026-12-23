extends RefCounted
## What everybody in the Verge has to say.

static func run(k: Pack, t: Talk, who: String, _opt: String) -> bool:
	match who:
		"dab": await _dab(t)
		"tansley": await _tansley(t)
		"deckhand": await t.npc(["Nine days out, nine days back, and one day here to be bitten.", "The cat won't come ashore. The cat's got sense.", "They say there's people up in the trees. I say there's trees up in the trees.", "It rained upwards on Tuesday."][randi() % 4])
		"blunt": await _blunt(t)
		"pym": await _pym(t)
		"orme": await _orme(t)
		"stew": await _stew(t)
		"explorer": await t.npc(["I've been here for two years. I came for the weekend.", "We had a balloon. We don't talk about the balloon.", "Is it me, or was that tree over there yesterday?", "Dame Honoria says we're nearly there. She said it in spring, too.", "I packed eleven umbrellas and no socks."][randi() % 5] if not Quest.done("verge_king") else ["A flowerpot. I wrote home about it. They think that I have a fever.", "I dug that temple with a teaspoon. It turns out that was about right.", "We've stopped watering it. Everybody keeps looking at the taps."][randi() % 3])
		"perch": await _perch(t)
		"lofty": await _lofty(k, t)
		"twill": await _twill(t)
		"bramble": await _bramble(t)
		"thimble": await _thimble(t)
		"wren_kid": await _pip(t)
		"upstairs_folk": await t.npc(["You're from downstairs! You're very clean for downstairs.", "Mind the edge. Everybody minds the edge once.", "We used to live down there. Then the carrots got too big.", "I lost a chair last night. Just the one. It went over the side with a sort of slurp.", "The people in the hats? We thought that they'd come up when they were ready."][randi() % 5] if not Quest.done("verge_winifred") else ["Four chairs came back this morning. Nobody wants to ask.", "She's a lot better since she had a word with you.", "It's quiet at night. You can hear people not falling off things."][randi() % 3])
		_: return false
	return true

static func _dab(t: Talk) -> void:
	if not Quest.done("low_road"): await t.npc("No papers, no passage. Come back when you have been as far as Tallowgate."); return
	await t.npc("Welcome to the Verge. It was called that when it was a strip of grass by a field. Nobody has liked to change it.")
	match await t.ask(["Take me home.", "What is there to do here?", "Goodbye."]):
		0: t.leave(); Travel.open("ship", "verge")
		1:
			await t.npc("There's a camp up the path. They are looking for the lost people of the Verge. Dame Honoria's in charge. She's nearly there.")
			await t.npc("There is good hunting in the south-east, and drumwood for the axe. Keep out of the mud in the south-west. The logs bite.")

static func _tansley(t: Talk) -> void:
	await t.npc("Dry goods! Well. They were dry when they left.")
	if await t.ask(["Show me anyway.", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("verge_dock")

static func _stew(t: Talk) -> void:
	await t.npc("Hungry? There's stew. It's been going since we got here, so it's got a bit of everything in it. And a bit of Gordon's hat.")
	if await t.ask(["What else is there?", "I've eaten. Honestly."]) == 0: t.leave(); Game.hud.open_shop("verge_camp")

# ---------------------------------------------------------------- the camp
static func _blunt(t: Talk) -> void:
	if Quest.stage("verge_nearly") < 100:
		match Quest.stage("verge_nearly"):
			0:
				await t.npc("Dame Honoria Blunt, Society for Going and Looking. Don't sit on the piano. It's holding up the roof.")
				await t.npc("There was a great people here once. They built that temple, and then they vanished. I have been looking for them for four years.")
				await t.me("How is it going?")
				await t.npc("We are nearly there.")
				if not await Quest.offer(t, "verge_nearly", "I'll help you look."): return
				if not Game.owns("trowel"): Game.give("trowel")
				await t.item("trowel", "She gives you a trowel. It has \"Property of the Society\" on it, twice.")
				await t.npc("Mr. Pym has worked out where their front door is. Talk to him. He is the one looking at the back of a map.")
			1, 2:
				if not Game.owns("trowel") and not Game.has("spade"): Game.give("trowel"); await t.npc("Lost the trowel? Everybody does. Here. That is why it says it twice.")
				await t.npc("Mr. Pym has the map. Follow it to the letter, and you cannot go wrong. We have followed it to the letter for four years.")
			3: await t.npc("A ladder? Coming down? Out of a tree? Well, don't stand there! Go up it, and ask them if they have seen the lost people.")
		return
	match Quest.stage("verge_king"):
		0:
			await t.npc("Upstairs! Two hundred yards away, for four years! They could hear the piano! They thought that we were shy.")
			if not Quest.done("verge_feet"): await t.npc("But who built the temple, and for whom? Dr. Orme has a theory. She would like somebody with boots to test it."); return
			await t.npc("Now that the door is open, I want the king. Dr. Orme has found his name everywhere. King Watterspa Ringley!")
			await t.npc("There is a tiled hall in the north of the Under-temple. Gordon stepped on a tile, and it shot his hat off. A king is behind that.")
			if not await Quest.offer(t, "verge_king", "I'll bring you a king."): return
			await t.npc("There is an old painting by the way in. Gordon said that it was about gardening, but he was upset about the hat.")
		1: await t.npc("The tiled hall, in the north. The painting is just outside it. Bring me a crown, or a hat. A hat would cheer up Gordon.")
		2: await t.npc("You got across? And there's something tall in there? Then go and read it! Read everything!")
		3: await _truth(t)
		4: await t.npc("The dam gate is by the Long Drop, in the north-east. It is stuck. Take three drumwood logs, and turn it off. Quickly. And quietly.")
		5: await t.npc("It's off? Good. Somebody ought to tell the people Upstairs what we did. I think it had better be somebody nice.")
		_:
			if Quest.active("verge_winifred"): await t.npc("She has got Mr. Pym. He is a dreadful map-maker, but he is our dreadful map-maker. Do bring him back."); return
			if Quest.done("verge_winifred"): await t.npc("I have written it all up. \"The Temple That Was a Flowerpot.\" The Society has asked if I would like a long rest."); return
			await t.npc("I came to find a lost city. I found a pot plant, and I watered it. I shall have to be very careful how I put that.")

## The moment that two clever people understand what they have been doing.
static func _truth(t: Talk) -> void:
	if not Game.has("label_rubbing"): await t.npc("You wrote it down? On paper? Where is the paper? Go back and take another rubbing."); return
	await t.me("There is no king. It's a sign. It says \"Winifred. Water sparingly.\"")
	await t.other("orme", "Watterspa Ringley.")
	await t.me("Water sparingly.")
	await t.other("orme", "Oh. Oh, no.")
	await t.me("It's pointed at the bottom. It's a plant label. That building is wider at the top because it's a flowerpot.")
	await t.other("blunt", "Then the jungle...")
	await t.me("Is one plant. She got out.")
	await t.other("blunt", "It was very dusty in there, you see. When we came. So we dug a channel, and turned the river into it. To keep the dust down.")
	await t.me("When?")
	await t.other("blunt", "Four years ago.")
	await t.note("Nobody says anything for a while. Something green comes up through the floor of the tent, looks round, and goes back down.")
	Quest.to("verge_king", 4)
	await t.other("blunt", "The gate is by the Long Drop. The wheel has stuck. You will want three drumwood logs for a lever. Please hurry.")

static func _pym(t: Talk) -> void:
	match Quest.stage("verge_nearly"):
		0: await t.npc("Pym. Maps. North is a matter of opinion, I always say."); return
		1:
			await t.npc("The front door of a lost people! I have it to the inch. It took me two years. It would have been one, but the page blew over.")
			if not Game.owns("pym_map"): Game.give("pym_map")
			Quest.to("verge_nearly", 2)
			await t.item("pym_map", "He gives you the map. It is beautifully drawn.")
			await t.npc("From the great stone face, north of here: fourteen paces north, nine paces west. There is a loose slab. Dig under it.")
			await t.me("Have you tried it?")
			await t.npc("Several times. The door is never there. I think that they keep moving it.")
			return
		2:
			if not Game.owns("pym_map"): Game.give("pym_map"); await t.npc("I made a spare. I always make a spare. Read it carefully.")
			await t.npc("I hold it the way that is comfortable. Do you find that the writing at the top is always very small?")
			return
	if Quest.done("verge_winifred"): await t.npc("I was in there for nine days. It was roomy. I have drawn a map of it. You will want to hold it like this.")
	elif Quest.done("verge_nearly"): await t.npc("Upside down. Four years. I have turned the map round now, and everything is where it is. It has taken all the fun out of it.")
	else: await t.npc("A ladder? South-east of the face? No, no, that can't be right. That is where I have been standing.")

static func _orme(t: Talk) -> void:
	match Quest.stage("verge_feet"):
		0:
			await t.npc("Dr. Orme. I have a chair in dead languages. It was in that tent, until last night.")
			if not Quest.done("verge_nearly"): await t.npc("I am busy with the temple. If you want to be useful, help Dame Honoria. She is looking for the lost people."); return
			await t.npc("I have read every word on that temple but three. They are by the door. I cannot go near them. I believe that they are a curse.")
			if not await Quest.offer(t, "verge_feet", "I'll look at them for you."): return
			await t.npc("They are cut in a slab by the steps, on the east side of the river. Touch nothing. Do not go near the altar. It has a blade on it.")
		1: await t.npc("The slab is by the temple steps. Look at the three signs, and come and tell me. Then stand over there while I faint.")
		2:
			await t.me("A broom, a foot, and one roof inside another.")
			await t.npc("Just as I feared. Broom: to scourge. Foot: the trampled. A roof within a roof: a tomb.")
			await t.npc("\"SCOURGE THE TRAMPLED, TOMB-GOER.\" Horrible. Nobody would write that unless they meant it.")
			await t.me("Or it might mean something else. Those people Upstairs, are they the same people?")
			await t.npc("Well, yes. But I could hardly ask them. It would be cheating.")
			Quest.to("verge_feet", 3)
			await t.note("Upstairs, small signs hang outside the houses. Some of them looked a bit like a broom, a foot and a roof.")
		3: await t.npc("You want to look at signs outside people's houses? As if they were still in use? I suppose that they are still in use.")
		4: await t.npc("You look as if you know something. Go and read it again, then. I shall watch from behind this easel.")
		5: await t.npc("\"Clean feet, inside\"? Then what is the altar for? ...No. No, don't tell me.")
		6:
			await t.me("It says \"Wipe your feet.\"")
			await t.npc("I have published a book about that curse. There is a second edition. People have it on their walls.")
			await t.me("I wiped my feet, and the door opened.")
			await t.npc("Four years. We blew a hole in the west side. We lost a balloon. And all that time it only wanted us to have some manners.")
			Quest.finish("verge_feet")
			await t.npc("Mind how you go in there. And moonfern grows in the damp. Put it in a vial. Bramble will tell you the rest, if you wipe your feet.")
		_:
			if Quest.at("verge_king", 3): await _truth(t)
			elif Quest.done("verge_king"): await t.npc("I have written to my publisher. \"King Watterspa Ringley: A Correction.\" It is one page long. I have never been so clear.")
			else: await t.npc("The king's name is on every wall in there. Watterspa Ringley! Sometimes there is a small picture of a watering can. His symbol, I think.")

# ---------------------------------------------------------------- Upstairs
static func _perch(t: Talk) -> void:
	if Quest.at("verge_nearly", 3):
		await t.npc("There you are. You're the first one to ring. We put the bell in for visitors, you know. You all just walked round and round.")
		await t.me("Are you the lost people of the Verge?")
		await t.npc("Lost? No, dear. We moved upstairs.")
		await t.me("The people in the camp have been looking for you for four years.")
		await t.npc("We know. We wave. We thought that they must like the exercise.")
		Quest.finish("verge_nearly")
		await t.npc("Come and go as you like. Lofty has a course, if you want to see the edges. And mind your chair, if you bring one. They've been going.")
		return
	if Quest.at("verge_king", 5):
		await t.me("The people in the camp have been watering your temple. For four years. It isn't a temple.")
		await t.npc("Temple? No, dear, that's the pot. My gran's gran's gran bought her at a market. \"She'll stay about this big,\" the man said.")
		await t.me("You knew?")
		await t.npc("Everybody knows! It's written on her label! ...Nobody asked us what was in it. They only asked us where we'd gone.")
		await t.me("We've turned the water off.")
		await t.npc("All of it? At once? Oh, dear. She won't like that. She won't like that one bit.")
		Quest.finish("verge_king")
		await t.npc("Well. It was kindly meant. Take the vines, if you're in a hurry. We've got them hung all over. Twill knows which ones hold.")
		return
	match Quest.stage("verge_winifred"):
		0:
			if not Quest.done("verge_nearly"): await t.npc("How did you get up here?")
			elif not Quest.done("verge_king"): await t.npc("Something's upset her downstairs. The ground, I mean. It's been growing at night. We've lost four chairs and a gate.")
			else:
				await t.npc("Eleven chairs, now. And that nice man with the map. She's thirsty, so she's looking for something with water in it. People are mostly water.")
				if not await Quest.offer(t, "verge_winifred", "I'll go and see her."): return
				if not Game.owns("watering_can"): Game.give("watering_can")
				await t.item("watering_can", "She gives you a small watering can. It is three hundred years old, and has a dent in it shaped like a tooth.")
				await t.npc("There's more on the back of her label. I don't remember it. Something about cups. It'll be grown over by now, so take an axe.")
		1: await t.npc("The label, dear. The back of it. Take an axe, and don't let her see it.")
		2:
			if not Game.owns("watering_can") and not Game.owns("four_cups"): Game.give("watering_can"); await t.npc("You've lost the can? I've a spare. She ate the first six.")
			await t.npc("Four cups! That was it. There's a barrel by her label, and two stone cups. A three and a five. Gran always did it in her head.")
			await t.npc("And bones. One good big set. She likes to have something to do with her hands.")
		3: await t.npc("Say good morning. Watch her feet, they go everywhere. And if you hear a tap, turn it off. She'll drink till she's the size of a church.")
		4: await _after(t)
		_:
			if not Game.owns("watering_can") and not Game.owns("four_cups"): Game.give("watering_can"); await t.npc("Another can, dear. Do try to come back with one of them."); return
			await t.npc("She's no trouble now. If you want some of her thorns, give her four cups and say good morning. She'll be cross, but it does her good.")
			if int(Game.flags.get("verge_cutting", 0)) == 1: await t.npc("The little one's on the good windowsill. She had a wasp for breakfast. We're all very proud.")

static func _after(t: Talk) -> void:
	await t.npc("I felt it from here. It all let go at once. The whole village dropped two inches, and somebody's soup went out of the window.")
	await t.me("She isn't wicked. She's been in the same pot for three hundred years.")
	await t.npc("She was only ever meant to be on a windowsill.")
	await t.note("You are still holding the piece of her that came off in the fight. It has one leaf, one tooth and an opinion.")
	var k := await t.ask(["She should have a windowsill. Here, with you.", "I'll take her home with me."])
	Game.flags["verge_cutting"] = 1 if k == 0 else 2
	if k == 0: await t.npc("The good windowsill. In a small pot. And this time somebody is going to write it down where people will look.")
	else:
		if not Game.owns("winifred_cutting"): Game.give("winifred_cutting")
		await t.npc("A little on Sundays, dear. If she asks for more, be firm. If she asks for you by name, move house.")
	Quest.finish("verge_winifred")

static func _lofty(k: Pack, t: Talk) -> void:
	if k.flag("verge_laps") >= 40 and not Game.owns("canopy_boots"):
		Game.give("canopy_boots")
		await t.item("canopy_boots", "Forty times round! Lofty gives you a pair of boots with bark on the soles.")
		await t.npc("I made those for Gordon. He won't be needing them. He's fine! He just won't come up any more.")
		return
	await t.npc("The Long Way Round. Six goes over nothing, and you're back where you started. That's what makes it good. Level 52, or the net gets cross.")
	match await t.ask(["Where do I start?", "Have you ever fallen off?", "Goodbye."]):
		0:
			await t.npc("The tightrope, on the east side. Then follow it round: vine, branch, net, leap, and slide home. All six in order for the big bonus.")
			await t.npc("You'll slip a bit at first. By level 70 you won't. Laps so far: %d. There's something in it for you at forty." % k.flag("verge_laps"))
		1: await t.npc("Once. It was the best four seconds of my life, and then the worst year.")

static func _twill(t: Talk) -> void:
	await t.npc("Rope, string and small sharp things. If it holds something up, I made it. If it didn't hold, I was at lunch.")
	match await t.ask(["Show me.", "Can you teach me anything?", "Goodbye."]):
		0: t.leave(); Game.hud.open_shop("verge_top")
		1:
			if not Quest.done("verge_king"): await t.npc("Drumwood makes a lovely bow, with a knife and some string. The rest is village business. Come back when Perch vouches for you.")
			else:
				await t.npc("Two long thorns and twenty feathers make twenty darts. Three heartvine and twelve thorns make a briar blade. It's rude, but it works.")
				await t.npc("Four barkshells and two heartvine for a shield. And three bits of glider silk for a cape that gives you your breath back.")

static func _bramble(t: Talk) -> void:
	await t.npc("Shh. The moonfern's asleep. It's on nights.")
	match await t.ask(["What have you got?", "What is moonfern for?", "Goodbye."]):
		0: t.leave(); Game.hud.open_shop("verge_herbs")
		1:
			if not Quest.done("verge_feet"): await t.npc("I'll tell you when you've learned to wipe your feet. No, don't look down. I mean in general."); return
			await t.npc("Moonfern in a vial, then a knucklefruit for climbing, or a bark grub for felling trees. The grubs come out of ants. Don't ask how.")
			await t.npc("Put a painted newt and some spore dust in a trapper's draught, and you'll smell of nothing at all. My husband won't let me wear it.")

static func _thimble(t: Talk) -> void:
	if Quest.done("verge_king"): await t.npc("It wasn't me that did it, then? With the water? Thank goodness. I've been watering that corner for sixty years and worrying."); await _shards(t); return
	await t.npc("Those patches are for anybody. Herbs on the left. I water everything on the hour, whether it wants it or not.")
	await t.npc("My mum used to say, \"Not that one, Thimble.\" I never did find out which one.")
	await _shards(t)

## Bits of terracotta gardener, for his flowerpots.
static func _shards(t: Talk) -> void:
	var n := Game.count("terracotta_shard") / 15
	if n < 1:
		if Quest.done("verge_feet"): await t.npc("If you find any bits of old pot, I'll have them. Fifteen bits for a pinch of moonfern spores. I'm making a pot, very slowly.")
		return
	if await t.ask(["Swap %d shards for %d moonfern spores." % [n * 15, n], "Keep the shards."]) != 0: return
	if Game.remove_item("terracotta_shard", n * 15): Game.give("moonfern_seed", n); await t.npc("Ooh. That's a knee, and that's most of an ear.")

static func _pip(t: Talk) -> void:
	if Quest.done("verge_winifred"): await t.npc("You had a fight with Winifred! Did you say good morning? I always say good morning. She lets me have my ball back."); return
	await t.npc(["I've been on the ground TWO times. It's hard, and it doesn't move.", "Do you know the song? \"One for the seed, two for the rain, three for the root, and four for the leaf, five for the flower and round again.\"", "There's a lady under the big pot. She hums. Mum says it's the wind. Wind doesn't know the words."][randi() % 3])
