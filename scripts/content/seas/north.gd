extends RefCounted
## Frostholm and Cinder Isle: Peace and Quiet, Old Cole's Noisy Neighbour, the smokehouse and the lava tubes.
const Caves := preload("caves.gd")
const Bosses := preload("bosses.gd")

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))

static var _creaks := 0
static var _last := Vector2i.ZERO
static var _sunk: Dictionary = {}

static func reset() -> void: _creaks = 0; _sunk.clear()

# ---------------------------------------------------------------- the Quiet Hall
static func into_hall(o: WorldObject) -> void:
	var chimney := o.id == "hall_chimney"
	if not Quest.started("jarl"): Game.say("A chimney, and a slope of snow up to it. Somebody ought to know who lives here." if chimney else "A great door, with nine feet of snow leaning on it. Sigrun might know whose it is."); return
	if not Quest.done("jarl") and flag("hall_way") & (2 if chimney else 1) == 0:
		if chimney:
			if not Actions.need("agility", 45, "get down there in one piece"): return
			Game.say("You climb the snow, sit on the chimney, and let go.")
		else:
			if not Actions.need("mining", 50, "dig through snow that has been here for 140 years"): return
			if Game.best_tool("pickaxe", "mining") < 0: Game.say("You need a pickaxe. It is less like snow, and more like opinion."); return
			Game.say("You dig. Under the first foot of snow is a second, older foot of snow.")
		Game.flags["hall_way"] = flag("hall_way") | (2 if chimney else 1)
	_creaks = 0
	Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "It is very quiet in here.")
	_last = Game.player.tile
	if Quest.at("jarl", 1):
		Quest.to("jarl", 2)
		Game.say("A long hall, and a throne at the far end. There is frost on some of the boards, as if nobody ever steps there. You should walk, not run.", Color("#7f0000"))

static func hall_tick() -> void:
	if not Quest.at("jarl", 2) or not Bosses.inside("The Quiet Hall"): return
	var p: Player = Game.player
	if p.tile == _last: return
	_last = p.tile
	if p.tile.y - Bosses.box("The Quiet Hall").position.y <= 6:
		p.stop()
		Quest.to("jarl", 3)
		Game.say("Not a sound. You stand in front of the throne. One of the eyes opens anyway.", Color("#7f0000"))
		return
	if not Bosses.frosted(p.tile) and not p._ran: return
	_creaks += 1
	Sfx.play("door", 0.6)
	if _creaks < 3:
		Game.say("Creeeak. %s" % ("You were running." if p._ran else ["The yawn moves, by about an inch.", "Somebody by the door says \"Shh.\""][_creaks - 1]))
		return
	_creaks = 0
	p.teleport(Bosses.at("The Quiet Hall", 12, 18))
	_last = p.tile
	Game.say("The whole hall sighs. A wind that was not there before picks you up, turns you round, and puts you back by the door.")

## Three bits of "Knots and Snares". The dullest one does it.
const BOOK := [["You open it at random.", ["\"Chapter four. A short history of string.\"", "\"Chapter nine. The night of the wolves.\"", "\"Chapter two. How I lost the thumb.\""], 0],
	["He is listening. That will not do.", ["\"And then it looked straight at me.\"", "\"There was blood on the butter.\"", "\"A snare has five parts. I shall describe each part.\""], 2],
	["His beard is going up and down.", ["\"I never told anybody this, but...\"", "\"For other widths of twig, see table eleven.\"", "\"RUN, said the note.\""], 1]]

static func _jarl(t: Talk) -> void:
	match Quest.stage("jarl"):
		0, 1, 2: await t.note("He has stopped half way through a yawn. There is an icicle on his tongue.")
		3:
			await t.npc("I asked for a bit of peace and quiet.")
			await t.me("How is it?")
			await t.npc("Loud. You can hear everything.")
			while true:
				match await t.ask(["Read to him. (\"Knots and Snares\", and a warm milk)", "Make him be quiet. (Fight)", "Tiptoe away."]):
					0:
						if not Game.has("knots_book") or not Game.has("warm_milk"): await t.note("You need the book and a warm milk. Sable at the Trapper's Camp wrote the book. A bucket of milk warms up on any fire."); return
						await t.note("You give him the milk. He looks at it as if it were a letter from home.")
						for b: Array in BOOK:
							await t.note(b[0])
							if await t.ask(b[1]) != b[2]:
								await t.npc("What happened next?")
								await t.note("He is wide awake. You had better start again, with something duller.")
								return
						Game.remove_item("warm_milk")
						Game.flags["jarl_read"] = 1
						Quest.to("jarl", 4)
						await t.npc("...Table eleven... I never wanted it silent. I only wanted those two to stop.")
						await t.note("He is asleep. Properly, this time, with snoring. By the door, very slowly, one of the statues says a word.")
						return
					1:
						await t.npc("Then do it QUIETLY.")
						t.leave()
						fight()
						return
					_: return
		4: await t.npc("Zzz. ...Are they still at it?")
		_: await t.npc(["Zzz.", "Zzz... table eleven...", "Keep it down. ...No. Actually, that's nice. That's just people."].pick_random())

static func fight() -> void:
	if Quest.stage("jarl") < 3: return
	Bosses.rise("jarl", "The Quiet Hall", 11, 7, "WHO. IS. MAKING. THAT. NOISE.")
	Game.world.refresh_conditions()
	Game.say("Spells, flourishes and eating make noise. When he has had enough, stand on a frosted board: it keeps the sound out.", Color("#7f0000"))

static func gong() -> void:
	if not Quest.done("jarl"): Game.say("Oh, you would like to. Not today."); return
	if Bosses.busy(): Game.say("He heard it the first time."); return
	Sfx.play("bell")
	fight()

static func jarl_down() -> void:
	if Quest.at("jarl", 3):
		Quest.to("jarl", 4)
		Game.say("He sits down again, with a bump, and shuts his eyes. \"I never wanted it silent,\" he says. \"I only wanted those two to stop.\"", Color("#7f0000"))

static func statue(o: WorldObject) -> void:
	var girl := o.id == "frost_child"
	if Quest.stage("jarl") < 4: Game.say("You listen. After a very long time, the statue says: \"%s\"" % ("It's" if girl else "Was")); return
	if not Quest.at("jarl", 4): Game.say(["\"I can see Coconut Key from here.\"", "\"I'm not looking out of it. I just like having it.\"", "\"He started it.\" ...\"I know.\""].pick_random()); return
	Game.hud.choose("\"It's my turn by the window,\" says the girl. \"You had it yesterday,\" says the boy. Yesterday was 140 years ago.", ["You should take turns.", "There are two windows.", "Your father says stop it."], func(i: int) -> void:
		if i != 1: Game.say(["\"We ARE taking turns,\" they say. \"It's MY turn.\"", "", "\"He always says that,\" they say. It is the first thing that they have agreed on."][i]); return
		Quest.to("jarl", 5)
		Sfx.jingle("new_tune")
		Game.say("Two stone heads turn, very slowly, to the left and to the right. There is a long silence. \"Oh,\" they both say. Outside, it stops snowing.", Color("#7f0000")))

static func _sigrun(t: Talk) -> bool:
	match Quest.stage("jarl"):
		0:
			await t.npc("Laugh quietly.")
			await t.me("I wasn't going to laugh.")
			await t.npc("Good. It snows harder when anybody does. We had a wedding once. You can still see the top of the chimney.")
			match await t.ask(["There's a village here?", "What do you sell?", "Goodbye."]):
				0:
					await t.npc("Under the snow. Five roofs and the Jarl's hall. Old Hroald asked for a bit of peace and quiet, 140 years ago.")
					await t.me("Who did he ask?")
					await t.npc("Somebody in soft shoes. He got it, too. All of it, at once.")
					if await Quest.offer(t, "jarl", "I'll go and wake him up."): await t.npc("Don't WAKE him. Oh, you'll see. His hall's in the south-east. The door's drifted shut, but there's a chimney.")
				1: t.leave(); Game.hud.open_shop("furs")
			return true
		1: await t.npc("The hall's just south-east of here. Dig, if you can dig. Climb, if you can't.")
		2: await t.npc("Walk, in there. My gran ran, once. She said that the floor told on her.")
		3:
			await t.npc("He's awake? How is he?")
			await t.me("Tired.")
			await t.npc("There's a trapper over on the big island, Sable. Wrote a book. Nobody has ever got to the end of it with their eyes open.")
		4: await t.npc("Children? He did have two. They're by the door. I always thought that they were coat stands.")
		5:
			await t.npc("It's stopped. Listen. That's a door. That's a DOOR. There's somebody coming out of a DOOR.")
			await t.me("He only wanted his children to stop arguing.")
			await t.npc("What were they arguing about?")
			await t.me("The window.")
			await t.npc("...There are two windows.")
			Quest.finish("jarl")
			Game.world.refresh_conditions()
			await t.npc("Asta will want her smokehouse going, and there'll be sturgeon in the pool that haven't been bothered since my gran. Laugh all you like.")
		_:
			await t.npc(["Somebody sneezed this morning. Nobody even looked round. It was wonderful.", "It snowed a bit. Only the ordinary sort.", "They've asked me to be Jarl while he's asleep. I've said that I'll think about it. Loudly."].pick_random())
			if await t.ask(["What do you sell?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("furs")
	return true

static func _sable(t: Talk) -> bool:
	if not Quest.active("jarl") or Quest.stage("jarl") > 3 or Game.owns("knots_book"): return false
	await t.me("Could I borrow your book?")
	await t.npc("\"Knots and Snares\"? You've heard of it?")
	await t.me("I've got somebody who needs to get to sleep.")
	await t.npc("That's what they all say. Four hundred pages. There's a table for every width of twig.")
	Game.give("knots_book")
	await t.item("knots_book", "It is heavier than it looks. You read the first line, and wake up a moment later.")
	return true

# ---------------------------------------------------------------- smoking fish
static func smoke(o: WorldObject) -> void:
	if not Quest.done("jarl"): Game.say("The racks are frozen to the wall, and there is nobody here to light them."); return
	var list: Array[Dictionary] = []
	for r in DB.recipes_for_station("smokehouse"): if Actions.can_make(r): list.append(r)
	if list.is_empty(): Game.say("Bring raw copperside, barrelfish, needlenose, sturgeon or grinner, and a pinch of salt for each."); return
	Game.hud.open_make(list, o)

# ---------------------------------------------------------------- the lava tubes
const GAPS := [1, 3, 2]
static func block_here(n: int) -> bool: return not n in GAPS.slice(0, flag("tubes")) and not _sunk.has(n)

static func push(n: int) -> void:
	if not Quest.started("cole"): return
	var done := flag("tubes")
	if done >= 3: return
	var p: Player = Game.player
	p.stop()
	p.model.play("bend", 1.0)
	Sfx.play("mine", 0.7)
	if n == GAPS[done]:
		Game.flags["tubes"] = done + 1
		Game.say(["The short block tips over the edge and fits, exactly.", "The long block slides all the way, over the first gap, and fits the second as if it had been cut for it.", "The last block drops in. Three gaps, three blocks. You can walk across."][done], Color("#7f0000"))
	else:
		_sunk[n] = Game.ticks + 33
		Game.say("It is too short. It sinks, slowly, with a sort of sigh. Something underneath will push it back up in a while." if n < GAPS[done] else "It is too long. It jams across the edge, cracks, and slides back out of sight. Give it a while.")
	Game.world.refresh_conditions()

static func into_tubes(o: WorldObject) -> void:
	if not Quest.started("cole"): Game.say("Hot air comes out of it, and a tune. It is the same eleven notes, again and again. Old Cole would know about it."); return
	Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "It is like climbing into a kettle.")
	if not mild() and not Bosses.cooled(): Game.say("The heat is hurting you. A cooling draught would help.")
	if Quest.at("cole", 1): Quest.to("cole", 2)

## The heat lets you off once the Matriarch has her egg back.
static func mild() -> bool: return flag("egg_home") == 1

static func heat_tick() -> void:
	if not _sunk.is_empty():
		for n: int in _sunk.keys():
			if Game.ticks >= int(_sunk[n]): _sunk.erase(n); Game.world.refresh_conditions()
	if Game.ticks % 10 != 0 or mild() or Bosses.cooled() or not Bosses.inside("The Lava Tubes") or Game.player.dying or Game.hp <= 2: return
	Game.player.hurt(2)
	if Game.ticks % 60 == 0: Game.say("You are cooking, slowly. A cooling draught would help.")

static func paint() -> void:
	for o in Game.world.objects: if o.id == "ember_nest": o.set_model("nest_egg" if flag("egg_home") == 1 else "nest")

static func _matriarch(t: Talk) -> void:
	match Quest.stage("cole"):
		2:
			await t.note("She is curled round an empty nest, as large as a barn, and she is humming. Eleven notes, and then again.")
			await t.me("Um. Excuse me. It's about the tune.")
			await t.npc("(She stops. She looks at the nest. She looks at you.)")
			await t.note("It is a lullaby. She is singing to an egg, and the egg is not there.")
			await t.me("What did it look like?")
			await t.note("She draws it in the ash with one claw. Round. Speckled. About as high as... a stool.")
			Quest.to("cole", 3)
			await t.me("...Oh, no.")
		3: await t.npc("(She hums it again, more quietly. She has got the drawing the right way up for you.)")
		4:
			if not Game.has("ember_egg"): await t.note("You should bring the egg. She can smell it on you."); return
			if await t.ask(["Put the egg back in the nest.", "Hold on to it."]) != 0 or not Game.remove_item("ember_egg"): return
			Game.flags["egg_home"] = 1
			Game.flags["egg_sold"] = 0
			Quest.to("cole", 5)
			paint()
			await t.note("You put it down in the ash. It rocks once. The whole mountain lets out a breath, and the air goes cool.")
			await t.npc("(It is a different tune. It has a second part. It is much, much louder.)")
		_: await t.npc("(She is singing to the egg. You are allowed to listen.)" if mild() else "(She looks at the empty nest, and then at your pockets.)")

static func challenge() -> void:
	if not Quest.done("cole"): Game.say("She is singing to something that is not there. This is not the moment."); return
	if not Actions.need("slayer", 70, "challenge her"): return
	DB.NPCS.matriarch["max"] = 18 if flag("egg_sold") == 1 else 16
	Bosses.rise("matriarch", "The Lava Tubes", 9, 10, "(The humming stops.)")
	Game.world.refresh_conditions()
	Game.say("She breathes in a line, and the ground bursts where you stand. A cooling draught takes most of the heat out of it.", Color("#7f0000"))

static func _cole(t: Talk) -> bool:
	match Quest.stage("cole"):
		0:
			await t.npc("I moved to a volcano to get away from visitors. And then the volcano started.")
			await t.me("Started what?")
			await t.npc("Humming. All night. It only knows the one tune.")
			if await Quest.offer(t, "cole", "I'll ask it to stop.", "I'll leave you in peace."):
				await t.npc("Ask it to stop, or teach it another one. I'm not fussy. There's a hole at the bottom of the cone. It's warm in there.")
				await t.npc("You'll want a cooling draught. Silverthyme and rime dust, in a vial. Or there's no cove on Far Key that sells them.")
		1: await t.npc("Down the hole, under the cone. It's humming now. Listen. ...No, that's me. It's catching.")
		2: await t.npc("Blocks, is it? I heard the thumping. One, then three, then two, those gaps. I paced them out, back when I had eyebrows.")
		3:
			await t.me("Cole. What are you sitting on?")
			await t.npc("A rock.")
			await t.me("It's warm.")
			await t.npc("It's a volcano.")
			await t.me("It's got speckles.")
			await t.npc("...It was just there, on the beach. It fitted. I've had it for six years. I put a cushion on it.")
			await t.note("The rock kicks him. He stands up.")
			Game.give("ember_egg")
			Quest.to("cole", 4)
			Game.world.refresh_conditions()
			await t.item("ember_egg", "You have the ember egg. It is as warm as a loaf.")
			await _egg(t)
		4:
			if not Game.owns("ember_egg"): Game.give("ember_egg"); await t.npc("It rolled back here. I think that it likes me. Take it. Take it.")
			await _egg(t)
		5:
			if flag("egg_home") == 1:
				await t.npc("It's stopped! It... no. It's got a chorus now.")
				await t.me("She's got her egg back. She's happy.")
				await t.npc("She's happy in four parts. I moved to a volcano for the quiet.")
			else:
				await t.npc("The museum sent a boat. They've put a label on it. \"Rock (?)\", it says.")
				await t.npc("She's still humming. It's the same tune. It's just that now I know the words.")
			Quest.finish("cole")
			await t.npc("Help yourself to the tubes. There's sunsteel in there. And hounds. The hounds don't hum, I'll say that for them.")
		_: await t.npc(["I've got a chair now. It's very cold.", "You get used to it. I've started doing the low part.", "Newts to the west, hoppers to the east. The good rocks are under the hum."].pick_random() if flag("egg_home") == 1 else "It only knows the one tune. I don't ask it to stop any more.")
	return true

static func _egg(t: Talk) -> void:
	await t.npc("There's a man at the museum in Tallowgate who'd pay 50,000 for that. He writes to me every month about rocks.")
	if await t.ask(["I'm taking it back to her.", "Sell it to the museum. (50,000 coins, and she will never forgive you)"]) == 0: await t.npc("Right. Yes. Of course. ...Could you leave the cushion?"); return
	if await t.ask(["No. I'll take it home.", "Yes. Sell it."]) == 0 or not Game.remove_item("ember_egg"): return
	Game.flags["egg_sold"] = 1
	Game.flags["egg_home"] = 0
	Game.give("coins", 50000)
	Quest.to("cole", 5)
	await t.note("You wrap it in the cushion, and put it on the next boat. Under your feet, the humming goes on.")

static func talk(t: Talk, who: String) -> bool:
	match who:
		"furrier": return await _sigrun(t)
		"trapper": return await _sable(t)
		"hermit": return await _cole(t)
		"jarl_asleep": await _jarl(t)
		"matriarch_song": await _matriarch(t)
		"tove":
			await t.npc("Shh. I'm counting. One, two, three... there's always one behind you.")
			match await t.ask(["What is that in the ice?", "What do I do with a hide?", "What do you sell?", "Goodbye."]):
				0: await t.npc("That's the first one. My gran's gran named it. It's called Gerald. It isn't dead. It's just waiting for somebody to apologise.")
				1: await t.npc("Three hides, a needle and a lot of thread make a cloak that you could sleep under in a gale. A tusk and an elder plank make a spear.")
				2: t.leave(); Game.hud.open_shop("tove")
		"asta":
			await t.npc("Raw fish, a pinch of salt, and an hour. It'll last you till you eat it. Mine lasted 140 years. I had one this morning.")
			if await t.ask(["What do you sell?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("asta")
		"frost_folk": await t.npc(["What year is it? ...No, I don't think that I'll say how old I am.", "I'd left a pie out. It's still good. That's the frightening part.", "I was half way through a joke when it happened. Do you want the end?", "My neighbour owes me a goose. He says that it was too long ago."].pick_random())
		_: return false
	return true
