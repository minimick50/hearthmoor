extends RefCounted
## What people in the Kettle Hills say.

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
static func _pack() -> Pack:
	for p in Packs.all: if p.id == "kettle": return p
	return null

static func talk(t: Talk, who: String) -> bool:
	match who:
		"wilf_road": await _wilf(t)
		"wilf_town":
			if flag("wilf_paid") == 0:
				Game.flags["wilf_paid"] = 1
				await t.npc("I've delivered them! All four hundred! She signed for them and everything. She smudged. I'm keeping the slip.")
				Game.give("coins", 1000)
				await t.item("coins", "Wilf gives you 1,000 coins. He says that it is most of what he was paid, and that he doesn't mind.")
				await t.npc("I run the cart to Tallowgate now. It's by the west gate. Anybody's welcome. I'll introduce you to the horse.")
			else: await t.npc(["Cart's by the gate. Twenty-five coins, and you don't have to talk to me. People do say that.", "Bernard's in the bath-house now. Third towel from the left. He's doing very well.", "I miss them, in a way. It was a month. You get to know a towel."][randi() % 3])
		"gerda": await _gerda(t)
		"umber": await _umber(t)
		"nib": await _nib(t)
		"nine_loose": await _nine(t)
		"nine", "nine_home":
			await t.npc(["GOOD MORNING. YOU ARE ALSO A GOOD TEMPERATURE. DO NOT READ ANYTHING INTO IT.", "I AM IN TWO PLACES. IT IS A MATTER OF GEARING.", "I HAVE STOPPED COPYING. I NOW ONLY QUOTE."][randi() % 3])
			if await t.ask(["I've got a job for you.", "Carry on."]) == 0: t.leave(); _pack().hire()
		"stig": await _stig(t)
		"edda": await _edda(t)
		"posy":
			await t.npc("You're at the Second Whistle. The first whistle is when you stop work. I called it after what people do next." if not Quest.done("kettle") else "They say that you talked the fire down. Nobody's ever talked my stove down. Have a stout.")
			if await t.ask(["What have you got?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("whistle")
		"foundry_hand": await t.npc(["Loud's fine. That's what Gerda says. I say: what?", "Two bars, two boots. It's not the metal, it's where you put the toes.", "It used to roar. Now it hums. I sleep better, but I miss the roar." if Quest.done("kettle") else "Some nights it gets louder by itself. We just talk louder."][randi() % 3])
		"bather":
			if Quest.done("pressure"): await t.npc("I'm going in. I'm definitely going in. I'm just letting it settle.")
			else: await t.npc("I got in this morning. I got out this morning. It was the same moment.")
		"kettle_folk": await t.npc(["You can tell the time by the clock, if you like whistling.", "Everything here is warm. The chairs are warm. You stop asking.", "My gran says that the Kettle was smaller when she was a girl. We told her that she was taller." if not Quest.done("kettle") else "My gran was right about the Kettle. She has had it printed.", "Don't go in the Old Works. There's nobody down there, and they're very busy."][randi() % 4])
		"kettle_child": await t.npc(["If you put a potato in the hot spring it's lunch.", "I'm going to be a geyser when I grow up.", "I posted a sandwich in the boiler. It didn't write back."][randi() % 3])
		"inspector": await t.npc(["Name? Never mind. I've put \"tall\".", "Is that a boiler? No? I'll put \"no\".", "Nothing is wrong. I'll have to come back when something is.", "I had a pen. Did you see anybody with a pen?"][randi() % 4])
		"ember_small": await _ember(t)
		_: return false
	return true

# ---------------------------------------------------------------- Under Pressure
static func _wilf(t: Talk) -> void:
	match Quest.stage("pressure"):
		0:
			await t.npc("Careful. That's steam. I put my hat in it on the first day. It's a very clean hat, now, and it's much smaller.")
			await t.npc("I've got four hundred towels for the bath-house in Kettlebeck. I've been here for a month. I've named some of them.")
			await t.me("Can't anybody turn it off?")
			await t.npc("There's a pipe that wants mending and five taps that want turning. I'm only the towels.")
			if await Quest.offer(t, "pressure", "I'll open the road."):
				await t.npc("Would you? Start with the split. Two boiler plates: that's a steel bar each, on any anvil. Then rivet them on.")
				await t.npc("I'd help, but I can't leave Bernard. He's the blue one.")
		1: await t.npc("Two boiler plates, on the split. One steel bar makes one, at an anvil. Mind your eyebrows. I didn't.")
		2:
			await t.npc("It's stopped shouting! Now it's the taps. The needle has to sit on the mark at sixty. Turn all five, once each.")
			await t.npc("Every tap has a plate that says what it does. I tried them from left to right. That was the second hat.")
			await t.note("It starts at 20. Red adds 15, green takes 10, brass doubles it, black adds 25, blue takes 35. Never over 90 or under 0.")
		_: await t.npc("It's gone! I can see the hill! I'll just get the towels in order. You go on. Tell them that it was you. They'll be so pleased.")

static func _umber(t: Talk) -> void:
	if Quest.at("pressure", 3):
		await t.npc("Who turned off my baths?")
		await t.me("I opened the road.")
		await t.npc("Nobody comes here for the ROAD.")
		await t.npc("The old main fed the baths. All of it. For a month it's been lovely in here. This morning I had an alderman in, and he screamed.")
		while await t.ask(["I'm sorry about your baths.", "But the road is open."]) == 1: await t.npc("So I hear. Everybody's told me. They walked all the way here on it to tell me that the baths are cold.")
		await t.npc("...Well. Thank you. Nobody ever says that. They say \"is this the deep end\".")
		await t.npc("Funny thing, though. I came in to shout, and it's warm again. I haven't touched it. Look at that gauge. It's going up.")
		await t.me("The road gauge did that, too.")
		await t.npc("Then there was nothing wrong with the main. Something underneath is getting hotter. I should tell Gerda. After I've enjoyed it for a bit.")
		Quest.finish("pressure")
		Game.world.refresh_conditions()
		await t.npc("The baths are free to you, and so are the springs outside. For ever. Towels are extra. So is dignity.")
		return
	if not Quest.done("pressure"): await t.npc("We're closed. We're cold. I'm sure that somebody had a very good reason."); return
	if flag("brenna") == 1: await t.npc("She does the water, and I do the towels. She asked if it was too hot. Three hundred years, and she asks. I nearly cried.")
	elif Quest.done("kettle"): await t.npc("It's stopped creeping up. Forty degrees, on the dot. I know, because I've stopped having to run.")
	else: await t.npc("Get in whenever you like. If you bring bath salts, put them in the water and not on your chips. It's happened.")
	if await t.ask(["What do you sell?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("baths")

# ---------------------------------------------------------------- The Clockwork Suitor
static func _nib(t: Talk) -> void:
	match Quest.stage("suitor"):
		0:
			await t.npc("Don't touch that. Or that. That one's fine. Actually, don't touch that one either.")
			await t.npc("This is Model Nine. One to Eight were learning experiences. Nine walks, carries and tidies. And now it writes. I never taught it to.")
			await t.npc("Four hundred letters. All of them love letters. It's posted every one of them into a boiler. It isn't broken. It's expressing itself.")
			if not Quest.done("pressure"): await t.npc("I'd ask for help, but nobody's in the mood until the baths are warm. Talk to Umber."); return
			if await Quest.offer(t, "suitor", "I'll find out who they are for."): await t.npc("The boiler's just outside my door. It's the one that I put a letterbox on. That may have been where it started, now that I say it.")
		1: await t.npc("The boiler outside the door. Look in the hatch. Stand to one side.")
		2:
			await t.me("They are all to somebody called Gerda.")
			await t.npc("Gerda? What, Gerda at the foundry? Gerda with the arms? I mean, she has arms. Everybody has arms. Ha.")
			await t.npc("It must be the cards. Six punched cards tell it what to do. I put them back in a hurry. Open the hatch and see. My notes are on the backs.")
		3: await _advice(t)
		4: await t.npc("Has she said anything? Did she look at the letters? Which face did she do? She's got two. No, don't tell me. Go and see. Then tell me.")
		_:
			await t.npc({1: "She wrote back. ONE page. It says, \"Come and hold this.\" I'm going to frame it. After I've held it.", 2: "She's read two hundred and twelve. She sends them back with the spelling done. I've never been so happy.", 3: "I said it! Out loud! I said, \"You're a good temperature.\" She laughed for a minute and a half. We're having soup on Thursday."}.get(flag("suitor_end"), "Model Ten will be different. It will have a hat."))
			await t.npc("Nine works for you, now. Here, or down at your house in Hearthmoor. And if you find eight sprockets, make yourself spring gloves.")

static func _nine(t: Talk) -> void:
	match Quest.stage("suitor"):
		2:
			await t.npc("DEAR GERDA. YOU ARE A GOOD TEMPERATURE.")
			await t.other("nib", "It isn't broken. It's... expressing itself.")
			if await t.ask(["Open the hatch and look at the cards.", "Leave it to express itself."]) == 0: t.leave(); _pack().open_hatch()
		3: await t.npc("I SAID IT TO THE MIRROR. NO. HE SAID IT TO THE MIRROR. I WAS HOLDING THE MIRROR.")
		_: await t.npc(["DEAR GERDA.", "I HAVE WALKED TO THE BOILER. I WILL NOW WALK TO THE BOILER.", "GOOD MORNING. IT IS NOT MORNING. I WILL WAIT."][randi() % 3])

## Straight after the cards are right.
static func wakes() -> void:
	var t := Talk.new()
	Game.hud.begin_talk(t)
	await t.other("nine_loose", "I AM AWAKE. I HAVE CLEAN HANDS. DEAR GERDA. I PRACTISED THIS IN THE MIRROR AND IT SOUNDED BETTER THERE.")
	await t.me("Who practised it in the mirror?")
	await t.other("nine_loose", "I ONLY COPY WHAT I HEAR. EVERY NIGHT, WHEN THE LAMPS ARE OUT, SOMEBODY IN HERE SAYS IT. HE SAYS IT VERY QUIETLY. I SAY IT LOUDER.")
	await t.note("Behind you, Nib Copperthwaite drops a spanner on his own foot.")
	Game.hud.end_talk(t)

static func _advice(t: Talk) -> void:
	await t.npc("It isn't broken. It's... expressing itself.")
	await t.me("Is it?")
	await t.npc("...It's expressing me.")
	await t.npc("I say it at night, so that nobody hears. I forgot that I had built something to listen. So. What do I do with four hundred letters?")
	var i := await t.ask(["Give me one. I'll take it to her.", "She should have all four hundred.", "Burn them, and tell her yourself."])
	Game.flags["suitor_end"] = i + 1
	Quest.to("suitor", 4)
	await t.npc(["One. The good one. Not the one about elbows. Oh, no. They're all about elbows.", "All of them? At once? She'll need a barrow. She's got a barrow. She's got lovely... it's a very good barrow.", "Myself? With my mouth? I'll go tomorrow. No. I'll go now, before I hear myself. You go in first and see what sort of day it is."][i])

static func _suitor_ends(t: Talk) -> void:
	match flag("suitor_end"):
		1:
			await t.me("I have a letter for you. It is from somebody who is not very good at it.")
			await t.npc("\"You are a good temperature.\"")
			await t.note("She reads it again. She puts it in the pocket where she keeps her good chisel.")
			await t.npc("Tell him that I'm busy until six. Tell him that six is quite soon.")
		2:
			await t.note("You put four hundred letters on the anvil. It takes two trips. Gerda reads the first, then the second, then sits down.")
			await t.npc("He's spelled \"furnace\" eleven different ways. Nobody's ever gone to this much trouble. They usually just say \"mind out\".")
			await t.npc("Leave them there. I'll do them in order. Tell him to stop at four hundred.")
		_:
			await t.note("Nib is already here. He is holding his hat, and it is on fire. Neither of them has noticed.")
			await t.npc("He says that I'm a good temperature. I've been a smith for twenty-two years. That's the first time that anybody checked.")
			await t.npc("Somebody put his hat out. Not you. I'll do it.")
	await t.take([["love_letters", 1]])
	Quest.finish("suitor")
	Game.world.refresh_conditions()
	await t.npc("That machine of his wants a proper job, before it takes up poetry. You have it. It'll fetch, saw and cook. Pay it. It's saving for a hat.")

# ---------------------------------------------------------------- A Watched Kettle
static func _gerda(t: Talk) -> void:
	if Quest.at("suitor", 4): await _suitor_ends(t); return
	match Quest.stage("kettle"):
		0:
			await t.npc("Loud is fine. It's when it goes quiet you run.")
			if not Quest.done("pressure"): await t.npc("You're the one who did the road. See Umber first. I can hear Umber from here."); return
			match await t.ask(["Is something wrong with the Kettle?", "How do I use the pouring floor?", "What do you sell?", "Goodbye."]):
				0:
					await t.npc("It's burned for three hundred years, and it has never gone out. That's on the plate. This isn't: it has never stopped growing.")
					await t.npc("I measured it. Then I did the sum, and then I did it again. By next winter it'll want the hills.")
					if await Quest.offer(t, "kettle", "I'll find out why."):
						await t.npc("Start with whoever lit it. Upstairs in the Record Office, over the road. Edda files things by temperature, so good luck.")
						await t.npc("Find out who asked for it. And find out what kept it cool to begin with. Something must have. We're still here.")
				1: await _pouring(t)
				2: t.leave(); Game.hud.open_shop("foundry")
		1: await t.npc("Upstairs in the Record Office. Who lit it, and what used to keep it cool. It's two questions, so it'll be two books.")
		2:
			await t.me("Brenna Clinker asked a gentleman for a fire that never goes out. She signed for it.")
			await t.npc("And he didn't mention that it never stops. No. They don't. It'll have been in the small print, very neat.")
			await t.me("There was a cold spring. It was capped in the ninth year, because it kept putting people off.")
			await t.npc("It kept putting HER off. They shut the one thing that was holding it back, because it was draughty. That's a committee for you.")
			Quest.to("kettle", 3)
			await t.npc("So we let it in. The cap's in the Coldwood, north-west. Open that first. Then the pipe board, in the Old Works. The stairs are over there.")
			await t.npc("The board is a puzzle. It was meant to keep fools out. We've not had one get through yet.")
		3: await t.npc("The capped spring in the Coldwood, and then the pipe board under here. In that order. A dry board won't tell you anything.")
		4: await t.npc("It's gone quiet. You remember what I said about quiet. Take food. Take buckets. There's a cold tap by the firebox, and I'd stand near it.")
		5: await t.npc("It's stopped. I can hear myself. I don't care for it. Is there anything left down there? Go and see. Be polite.")
		_:
			await t.npc("Stig feeds it coal, now. It goes out on Sundays. Everybody comes to watch. I do verdite now, and sunsteel if you've the wrists.")
			match await t.ask(["How do I use the pouring floor?", "What do you sell?", "Tell me about clinker armour.", "Goodbye."]):
				0: await _pouring(t)
				1: t.leave(); Game.hud.open_shop("foundry")
				2:
					await t.npc("There's a heart in what she left. A core. Two to five sunsteel bars, and one core, at any anvil. You'll want level 90. And a drink.")
					await t.npc("If you've no core, there's 20 coal's worth of her still in the walls. She gets up, you fight, she feels better. It's quite healthy.")

static func _pouring(t: Talk) -> void:
	await t.npc("Ten bars and five coal, on the floor in front of the Kettle. Keep the heat between the marks until the moulds are full.")
	await t.npc("Coal puts it up. Water pulls it down. Both take a moment, so don't panic twice. You get two breastplates, sooner than you could hammer one.")
	await t.npc("Hardly ever out of the marks, and a bar comes back. Out of them too long, and it cracks, and we all look at our boots.")

static func _ember(t: Talk) -> void:
	await t.npc("Please don't.")
	await t.me("You're Brenna.")
	await t.npc("I was. I'm mostly the fire. I asked for one that never goes out.")
	await t.me("What went wrong?")
	await t.npc("Nothing. That's the trouble. It never goes out. He was ever so polite. He asked if I was sure, and I said, \"Never, I said, didn't I?\"")
	await t.npc("This is the first time in three hundred years that I've been small. I'd like to stay small. I can do small things. I can do toast.")
	var i := await t.ask(["Umber's bath-house needs somebody to mind the hot water.", "Come home with me. You can mind my cooking."])
	Game.flags["brenna"] = i + 1
	if i == 0: await t.npc("People? Warm ones? And I'd stop at warm? I'd like that. I'd like that very much. I'll do the prayers, too. I've had time to learn them all.")
	else: await t.npc("A house. With a kettle? A SMALL one? I'll sit by your door in Hearthmoor. Nothing will ever burn. I'll be watching. I'll have opinions.")
	Quest.finish("kettle")
	Game.world.refresh_conditions()
	await t.note("She climbs on to the end of a shovel, and does not look back. Behind you, for the first time in three hundred years, the firebox goes dark.")
	await t.npc("There's a bit of me left in the walls. If you ever want her up again, give her 20 coal. She'd like the company. I think I would, too.")

static func brenna(baths: bool) -> void:
	var t := Talk.new()
	Game.hud.begin_talk(t)
	var said := ["Forty degrees. I could do forty-one. I don't. That's called growth.", "An alderman got in this morning. He said \"ahh\". Nobody ever said \"ahh\" before. They said \"RUN\".", "If you've anything raw, put it on me. I don't burn things. Not any more."] if baths else ["Is that how you're holding it? No, no. It's your fish.", "I've been out here since six. The goose looked at me. I looked at the goose.", "Three hundred years at the biggest hearth in the world, and it turns out I like eggs."]
	await t.other("ember_small", said[randi() % said.size()])
	Game.hud.end_talk(t)

# ---------------------------------------------------------------- others
static func _stig(t: Talk) -> void:
	await t.npc("That's a rock.")
	await t.note("He points at another one.")
	await t.npc("That's a better rock.")
	match await t.ask(["What are these rocks good for?", "What do you sell?", "Goodbye."]):
		0:
			await t.npc("Limestone. Put a chisel to it and it's a brick. Leave it alone for long enough and it's a hill. I prefer the hill, but nobody pays for that.")
			await t.npc("There's better on the Tor. Coal, cobalt, verdite. There's giants, too. They were here first. They're very like rocks. I get on with them.")
		1: t.leave(); Game.hud.open_shop("quarry")

static func _edda(t: Talk) -> void:
	if Quest.at("kettle", 1):
		await t.npc("The founder? Upstairs. I file by temperature. Births are warm, complaints are hot, debts are cold, and weather depends.")
		await t.npc("Somebody asks for the debts every hundred years or so. A gentleman. He only wants to know if they're still there.")
	elif Quest.active("kettle"): await t.npc("You put them back in the right places. I've had alderman who couldn't do that.")
	elif Quest.done("kettle"): await t.npc("I've closed her file. \"Fire: went out, by agreement.\" I didn't know where to put it. I've put it with the births.")
	else: await t.npc("Everything that ever happened in Kettlebeck is upstairs. Most of it's about steam. You may look. You may not lick your thumb.")
