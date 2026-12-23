extends RefCounted
## Water, Water: the glare, the wells, the man who sells the water and the man who walks backwards.
const Map := preload("map.gd")
const Panels := preload("panels.gd")
const Digs := preload("digs.gd")

## The camp for one night: the lamps are out, all but a few.
const NIGHT := ["#0a1030", "#222c58", 22.0, 54.0, "#6472b0", 0.56, "#8c9ce0", 0.34]

static var _warned := false

# ---------------------------------------------------------------- the glare
static func sips() -> int: return int(Game.flags.get("glass_sips", 0))
static func full() -> int: return 6 if Goals.claimed("glass", "easy") else 4
## Ticks that one sip lasts.
static func lasts() -> int: return 200 if Quest.done("water") else 100

static func in_glare(t: Vector2i) -> bool:
	var q := t - Map.AT
	if t.y >= MapData.SURFACE_H or q.x < 0 or q.y < 0 or q.x >= 128 or q.y >= 112: return false
	for r: Rect2i in Map.SHADE: if r.has_point(q): return false
	return true

static func glare() -> void:
	var p: Player = Game.player
	if not in_glare(p.tile) or p.dying or Scene.playing or Goals.claimed("glass", "hard") or Game.clock < float(Game.flags.get("glass_drops", 0.0)): return
	var left := int(Game.flags.get("glass_sip", 0))
	if left > 0: Game.flags["glass_sip"] = left - 1; return
	if Game.has("water_flask") and sips() > 0:
		Game.flags["glass_sips"] = sips() - 1
		Game.flags["glass_sip"] = lasts()
		Game.say("You take a sip from your flask. %s" % ("That was the last of it." if sips() == 0 else "%d left." % sips()))
		_warned = false
		return
	if Game.ticks % 17 != 0: return
	if not _warned:
		_warned = true
		Game.say("The glare comes up off the ground at you. You need water in a flask out here.", Color("#7f0000"))
	if Game.hp > 1: p.hurt(mini(2, Game.hp - 1))

static func fill() -> bool:
	if not Game.has("water_flask"): return false
	if sips() >= full(): return false
	Game.flags["glass_sips"] = full()
	Game.say("You fill your flask. %d sips." % full())
	return true

static func well(o: WorldObject, opt: String) -> void:
	var dry := o.id == "glass_well_dry"
	if opt == "Climb-into":
		if Quest.stage("water") < 3: Game.say("Idris clears his throat, loudly. \"Those are private holes.\""); return
		Actions.travel(o, "Climb-down")
		return
	if dry and not Quest.done("water"): Game.say("You let the bucket down. It comes back with a buzzing noise in it." if Quest.stage("water") < 4 else "Dry again. It was full yesterday. You saw it."); return
	if not Quest.done("water"):
		if Game.count("coins") < 40: Game.say("The cup is on a chain, and the chain is on a price: forty coins."); return
		if sips() >= full() or not Game.has("water_flask"): Game.say("Forty coins a cup. You would need an empty flask to make it worth the money."); return
		Game.remove_item("coins", 40)
		Sfx.play("coins", 0.5)
	var bit := 1 if not dry else (2 if o.tile.x - Map.AT.x < 36 else 4)
	var seen := int(Game.flags.get("glass_wells", 0))
	if Quest.done("water") and seen & bit == 0: Game.flags["glass_wells"] = seen | bit; Game.note("open", "glass_well")
	Sfx.play("splash", 0.6)
	if not fill(): Game.say("You have a drink. It tastes of stone and very good ideas.")
	if Quest.done("water") and (Game.has("bucket") or Game.has("vial")): Actions.fill_all()

# ---------------------------------------------------------------- things in the camp
static func scoop() -> void:
	if not Game.has("bucket"): Game.say("You need an empty bucket. Your hands would do, but not for long."); return
	Game.say("You start to fill your buckets with sand.")
	Game.player.start("bend", 2, func() -> bool:
		if not Game.remove_item("bucket"): return false
		Game.give("sand")
		Sfx.play("rake", 0.4)
		return Game.has("bucket"))

static func awnings() -> void:
	if not Game.has("cloth", 4) or not Game.has("oak_plank", 2) or not Game.has_tool("hammer") or not Game.has("nails", 10): Game.say("To mend all four awnings you need 4 cloth, 2 oak planks, 10 nails and a hammer. The Dry Cup sells most of that."); return
	if not Actions.need("construction", 45, "mend these and be thanked for it"): return
	for i: Array in [["cloth", 4], ["oak_plank", 2], ["nails", 10]]: Game.remove_item(i[0], i[1])
	Game.flags["glass_awnings"] = 1
	Game.player.model.play("smith", 1.0)
	Game.add_xp("construction", 3500.0)
	Game.note("build", "glass_awnings")
	Game.world.refresh_conditions()
	Sfx.play("craft")
	Game.say("You mend all four. Somebody claps. Then everybody goes and stands under them, and complains about the dark.", Color("#7f0000"))

static func nest(o: WorldObject) -> void:
	if not Quest.at("water", 3): Game.say("It hums at you."); return
	var n := int(Game.flags.get("glass_nest", 0))
	if n < 4: Game.say("The beetles will not let you near it. Break a few more first: %d of 4." % n); return
	if Game.best_tool("pickaxe", "mining") < 0: Game.say("It has set like brick. You need a pickaxe."); return
	var left := [5]
	Game.player.face_target = o
	Game.player.start("mine", 3, func() -> bool:
		left[0] -= 1
		Sfx.play("mine", 0.7)
		if left[0] > 0: return true
		Quest.to("water", 4)
		Game.add_xp("mining", 800.0)
		Sfx.play("splash")
		Game.say("The nest comes away in one piece, and then the spring comes up through where it was. Both wells are filling.", Color("#7f0000"))
		return Actions._end_gather())

## The night that Idris thinks nobody is watching.
static func rest() -> void:
	if Quest.at("water", 5): await _night(); return
	if Quest.at("water", 6): Game.say("You have seen enough. Idris is up already, selling water."); return
	Game.hp = maxi(Game.hp, Game.max_hp())
	Game.energy = 100.0
	Game.hud.fade()
	Game.say("You lie down for a bit. It is still evening when you get up. It is always still evening.")
	Game.stats_changed.emit()

static func _night() -> void:
	var evening: Array = World.CLIMATES["glass_camp"]
	var idris: Npc = null
	for n in Game.world.npcs: if n.id == "glass_idris": idris = n
	await Scene.begin()
	await Scene.fade_out()
	Game.player.teleport(Map.AT + Vector2i(47, 46))
	idris.scripted = true
	World.CLIMATES["glass_camp"] = NIGHT
	idris.place(Map.AT + Vector2i(43, 44))
	await Scene.look(Map.AT + Vector2i(42, 42), -20.0, 44.0, 11.0, 0.0)
	await Scene.fade_in(1.2)
	await Scene.say(idris, "One for you...", 2.2)
	await Scene.look(Map.AT + Vector2i(38, 42), -10.0, 46.0, 11.0, 2.0)
	await Scene.walk(idris, Map.AT + Vector2i(38, 43))
	Sfx.play("splash", 0.6)
	await Scene.say(idris, "...and one for the sand.", 2.4)
	await Scene.walk(idris, Map.AT + Vector2i(31, 42))
	await Scene.look(Map.AT + Vector2i(31, 42), 15.0, 42.0, 10.0, 1.4)
	await Scene.say(idris, "They'll need me again tomorrow.", 3.0)
	await Scene.fade_out()
	idris.scripted = false
	World.CLIMATES["glass_camp"] = evening
	idris.place(idris.spawn)
	Quest.to("water", 6)
	await Scene.look(Game.player.tile, 0.0, 45.0, 13.0, 0.0)
	Scene.finish()
	await Scene.fade_in()
	Game.say("Bucket after bucket, all night. By morning both wells are dry, and Idris is yawning.", Color("#7f0000"))

# ---------------------------------------------------------------- conversations
static func talk(t: Talk, who: String) -> bool:
	match who:
		"glass_eamon_gate": await _gate(t)
		"glass_eamon": await _eamon(t)
		"glass_idris": await _idris(t)
		"glass_nettie": await _nettie(t)
		"glass_moth": await _moth(t)
		"glass_stroud": await _stroud(t)
		"glass_folk": await t.npc(["My aunt looked north for too long. She's a very nice birdbath now.", "It's always about seven in the evening here. You get used to supper.", "Don't lean on the sheep. He's four hundred and he chips.", "We light the lamps so that people can find us. Then they find us, and want lamps."][randi() % 4])
		"glass_digger": await t.npc(["I found a bead. She let me hold it for a whole minute.", "Is this a bone or a root? Don't tell her I asked.", "I came for the summer. That was three summers.", "She says it's either a temple or a car... a cart. A cart shed. I need to lie down."][randi() % 4])
		_: return false
	return true

static func _offer(t: Talk) -> bool:
	if not await Quest.offer(t, "water", "I'll look into it."): return false
	Game.world.refresh_conditions()
	await t.npc("Blow yourself a flask first. Sand, the kiln by the glassworks, and a pipe from Nettie Crake. Then see Idris.")
	return true

static func _gate(t: Talk) -> void:
	await t.npc("Stop there. Look at your feet. Good feet. Keep looking at them.")
	await t.me("Why are you standing backwards?")
	await t.npc("That's the Glassmoor behind me. Somebody looked at it too hard, and it set. I don't take chances.")
	match await t.ask(["Can I go across?", "What's over there?", "Goodbye."]):
		0:
			await t.npc("Not without water. And you can't afford the water. Three wells at Lantern Wells, and two of them went dry.")
			await t.npc("Idris Fell has the third. Forty coins a cup. If somebody was to find out what's wrong with the others...")
			if await _offer(t): await t.npc("I'll take the barrier down. And I'll go ahead of you, facing this way.")
		1: await t.npc("Lantern Wells. A professor in a hole. A tower that goes the wrong way. Sheep you can see through. It's nice.")

static func _eamon(t: Talk) -> void:
	await t.npc("Don't look at that. Or that. That one's all right, that's a bucket.")
	var opts := ["What should I do out here?", "How far down does the tower go?", "Goodbye."]
	if Quest.done("water"): opts.insert(0, "Take me somewhere.")
	var i := await t.ask(opts)
	if Quest.done("water"):
		if i == 0: t.leave(); Travel.open("glass_walk", ""); return
		i -= 1
	match i:
		0: await t.npc("I keep a list. It's in your journal, under area tasks. It pays. I don't know who pays it. I've never turned round to look.")
		1: await t.npc("Nine floors. The top one's at the bottom. I asked the lady why, and she said that she'd wanted a view.")

static func _idris(t: Talk) -> void:
	match Quest.stage("water"):
		0:
			await t.npc("Water! Wet, and only forty coins a cup.")
			await t.me("Forty?")
			await t.npc("Prices reflect demand. You look demanding.")
			await t.me("What happened to the other two wells?")
			await t.npc("Dried up. Tragic. If you fancy yourself as a plumber, be my guest.")
			await _offer(t)
		1:
			if not Game.has("water_flask"): await t.npc("No flask? You'd have to drink it out of my hands. That's extra."); await t.note("You need to blow a water flask: a bucket of sand, the kiln, and a blowpipe. Nettie Crake sells pipes."); return
			await t.me("I've got a flask. I'd like to look down the dry wells.")
			await t.npc("Would you. And you know about water, do you? Everybody knows about water, until I ask them for six cups.")
			await t.npc("Here. One jug holds eight, and one holds five. Neither has a line on it. Give me six.")
			Quest.to("water", 2)
			t.leave()
			_jugs()
		2:
			await t.npc("Six cups. Eight in the big one, five in the small one. I've got all evening. It's always all evening.")
			t.leave()
			_jugs()
		3: await t.npc("Mind how you go down. If you find a boot, it's mine. If you find a leg in it, it isn't.")
		4:
			await t.me("They're full. Both of them. It was a beetles' nest.")
			await t.npc("Full. Both. Well. I'm thrilled. Look at me. This is what it looks like.")
			await t.npc("Get some rest, why don't you. I'll keep an eye on them. All night, if I have to.")
			Quest.to("water", 5)
			await t.note("In the morning the wells are dry again. There is a spare bedroll in the south-east of the camp, with a very good view.")
		5: await t.npc("Dry again! Who'd have thought it. Forty coins.")
		6: await _caught(t)
		_:
			await t.npc("It's free, now. Ask me how that feels. No, don't." if int(Game.flags.get("glass_idris", 0)) == 1 else "Careful, there's a bit of moor there. I do the walks on Eamon's days off. I'm very good. It turns out that I'm very good.")
			var opts := ["What are you selling?", "Goodbye."]
			if int(Game.flags.get("glass_idris", 0)) == 2: opts.insert(0, "Walk me somewhere.")
			var i := await t.ask(opts)
			if opts.size() == 3:
				if i == 0: t.leave(); Travel.open("glass_walk", ""); return
				i -= 1
			if i == 0: t.leave(); Game.hud.open_shop("glass_water")

static func _jugs() -> void:
	Panels.new().jugs(func() -> void:
		Quest.to("water", 3)
		Game.say("Six cups. Idris drinks one, to be sure. \"...Go on, then. Mind the ladder.\"", Color("#7f0000")))

static func _caught(t: Talk) -> void:
	await t.npc("Prices reflect demand.")
	await t.me("You're pouring it back.")
	await t.npc("And that reflects me. Not very well, I grant you.")
	await t.npc("Nineteen years I've been the man with the water. If the wells are full, I'm a man with a cup.")
	var i := await t.ask(["Everybody ought to know about this.", "You know the moor in the dark. They could use a second guide."])
	Game.flags["glass_idris"] = i + 1
	if i == 0:
		await t.note("You tell the camp. There is a long quiet. Then Mother Moth takes his cup away, and gives him a mop.")
		await t.other("glass_moth", "He can earn it back. This is the money he took off us. We'd rather you had it than him.")
		Game.give("coins", 12000)
	else:
		await t.npc("A guide. Me. Pointing at things.")
		await t.npc("...That's a rock. Mind that rock. There, was that... was that good?")
		await t.me("That was very good.")
		await t.npc("Take this, before I put it in a sock. It's nineteen years of lens money. I never knew what to spend it on.")
		Game.give("mirror_shard", 1)
	fill()
	Quest.finish("water")
	Game.world.refresh_conditions()

static func _nettie(t: Talk) -> void:
	if Quest.at("water", 1) and not Game.has("glass_pipe") and not Game.has("water_flask"):
		await t.npc("A flask? Easy. Sand in the kiln, wait till it glows, blow down the pipe. Don't breathe in. Nobody listens to that part.")
		Game.give("glass_pipe")
		await t.item("glass_pipe", "She gives you a blowpipe. It is still warm at the wrong end.")
		await t.npc("There's fine sand north of the causeway road, and round the camp. Bring a bucket. I sell buckets, funnily enough.")
		return
	await t.npc("Glass is only sand that's had a talking-to. What can I do for you?")
	match await t.ask(["What can I make?", "Can anything be made out of all this glass?", "What do you sell?", "Goodbye."]):
		0: await t.npc("Melt sand in the kiln at level 40 Handcraft. Then use the pipe on it: vials, flasks at 45, jars at 50, lenses at 60 and orbs at 72."); await t.npc("A lens, two orbs and a pocketful of star dust makes a star orb. Wizards like them. They hold them out in front, like cake.")
		1: await t.npc("Beetle plate, at 78. Sew it like leather and swear at it. Catch the small ones in a crate trap, or break the big ones."); await t.npc("And mirror shards make arrow tips. Or a hammer. It was a joke. It's not a joke now.")
		2: t.leave(); Game.hud.open_shop("glass_works")

static func _moth(t: Talk) -> void:
	await t.npc("Sit where you like. Eat what you like. Look at what I tell you.")
	var opts := ["Is there a bed?", "What do you sell?", "Goodbye."]
	if Quest.stage("oriel") == 0 and Quest.done("water"): opts.insert(0, "There's a light at the bottom of the tower.")
	var i := await t.ask(opts)
	if opts.size() == 4:
		if i == 0:
			await t.npc("There is. It's been lit since my gran's time. Last week it started to flash. My sister reads flashes. It said: TWO SUGARS?")
			if await Quest.offer(t, "oriel", "I'll go and see who it is."): await t.npc("The stairs are on the south side of the pit. There's a telescope there, too. Wave. It's only polite.")
			return
		i -= 1
	match i:
		0: await t.npc("Upstairs, or the bedroll in the south-east corner. You'll sleep well. You'll have to guess when to stop.")
		1: t.leave(); Game.hud.open_shop("glass_inn")

static func _stroud(t: Talk) -> void:
	if not Quest.done("water"):
		await t.npc("Don't step there. That's either a royal tomb or my sandwich.")
		await t.npc("I can't let you dig. We're down to one cup a day between nine of us. Get the wells going, and I'll find you a square.")
		return
	await t.npc("This is either a sacred comb or my lunch. Hold it. Does it feel holy?")
	match await t.ask(["How does digging work?", "I've brought you some relics.", "How many sets are there?", "Goodbye."]):
		0: await t.npc("Delving 60 and a pickaxe. Any square with string round it. Go gently. It's waited six hundred years; it can wait for you to aim."); await t.npc("Relics come in sets of three. Put them on the table in my hut, and I'll see you right. Spares, I'll buy.")
		1: t.leave(); Digs.hand_in()
		2: await t.npc("Six. You've done %d. I know what they're all called and what none of them are for." % Digs.sets_done())
