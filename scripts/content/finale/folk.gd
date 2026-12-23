extends RefCounted
## People: the inn at the line, everybody in Hearthmoor afterwards, and a gentleman on a bench.
const Map := preload("map.gd")
const Rent := preload("arrears.gd")
const Siege := preload("siege.gd")
const Settle := preload("settle.gd")

const GAFFER := [["straw", "Somebody's moved the Last Straw? No, it's the line that moved. It did that to my uncle. He was a farm, by the end."],
	["demand", "I had a ticket on me all day. LOT 9: GAFFER, ONE, SOME WEAR. I've kept it. It's the nicest thing anybody's written about me."],
	["settle", "So he's been paid. Three hundred years I've been putting that off."],
	["letter", "There was a fellow on that bench by the river. Quiet. He asked if he could sit down, and I said it was a free bench. He liked that."]]

const DEED := [40, 38, 41, 44, 40, 37, 42]
const NOW := [40, 31, 41, 36, 40, 37, 33]
const NTH := ["first", "second", "third", "fourth", "fifth", "sixth", "seventh"]

const LETTER := ["\"Dear Edda. I said that I would come back when I had finished. I am sorry that it has taken so long.", "There was always one more sum.", "I have thought about your shop on most days. We are not allowed a window. I asked for the desk nearest to where one would be.",
	"I expect that you have shut by now. I would not blame you. I only wanted you to know that I was on my way.\"", "And then two words more, in the same hand, but as if somebody had opened a door: \"You waited.\""]

## What is pinned to people on the day that the debt falls due.
const TICKETS := {
	"baker": "LOT 4: BAKER, ONE, WITH OVENS. I don't mind the \"one\". It's the \"with\".",
	"guide": "LOT 1: WARDEN, HELPFUL. I've been helpful all morning, and it won't come off.",
	"trader": "LOT 7: SHOP, WITH OPINIONS. I've got an opinion about whoever wrote that.",
	"smith": "LOT 12: SMITH AND ANVIL. The anvil's down for more than I am.",
	"priest": "LOT 3: PRIEST, SECOND-HAND. I have been trying to forgive it since breakfast.",
	"wizard": "LOT 15: WIZARD. \"Do not open.\" That's from my own cupboard. He's copied my cupboard.",
	"slayer_master": "LOT 20: CAPTAIN. KNEE NOT INCLUDED. Find me whoever did this.",
	"gardener": "LOT 22: GARDENER, HARDY. Well, that's true, dear. But it's rude to say so.",
	"villager": "LOT 31: VILLAGER, ASSORTED. Assorted! I'm the same all the way through."}

## What people say, once, about what you have done: person -> [[quest, words], ...], newest last.
const AFTER := {
	"baker": [["demand", "He came in for bread. In the daylight. He said \"Good morning\", and then he had to go and stand outside for a bit."], ["settle", "There's a gentleman on the bench round the back, by the river. I took him a roll, and he asked for a receipt."], ["letter", "There's always a slice of cake on that bench now, and I'm not the one who puts it there. I'd thought it was you."]],
	"guide": [["demand", "I held the square, you know. Nobody came to the square. But I held it."], ["settle", "I've had a letter from the Counting House. It says that I owe nothing. I didn't know I owed anything! I've framed it."]],
	"trader": [["demand", "I read a bailiff his whole account, out loud, in the road. He paid me. He didn't owe me anything. He just wanted it to stop."], ["settle", "My ledger balances. It's never balanced. I've checked it nine times, and I don't care for it."]],
	"smith": [["demand", "One of them asked if I'd come quietly. I was holding the big tongs at the time."]],
	"priest": [["demand", "I prayed for the bailiffs, too. It seemed only fair. They were having a dreadful night."], ["settle", "The King's grave has flowers on it. I did not put them there. I believe that they simply came up."]],
	"slayer_master": [["demand", "Good line. Good footwork. You drop your left. ...It was a good night. I'd forgotten those."], ["settle", "I hear he fights sitting down. I like him for that."]],
	"wizard": [["settle", "Something enormous stopped, somewhere, on the day you came back. I'd thought it was my ears. It was a clock."]],
	"glass_oriel": [["settle", "I did not see that coming. You cannot imagine how pleasant it was."]],
	"gerda": [["settle", "The big furnace went quiet, the day you came back. Then it lit again. Smaller. It sounded like somebody humming."]],
	"sedge": [["settle", "I felt it go, dear. Like a hand off your shoulder. I stayed anyway. I've got things on."]],
	"hale": [["demand", "I ran! Did you see me? I ran the whole length of the dock! I'm going to sit down now. For pleasure, this time."]],
	"crisp": [["settle", "The Counting House has \"looked again\" at everything we owe. I have nine minutes, and I am going to spend one of them smiling."]],
	"thackle": [["settle", "All the drawers opened, on the same night, by themselves. There's nothing in them. I've put up a sign: \"Empty. Authentic.\""], ["letter", "If you ever have a very old letter that you don't know what to do with, I have a case for it. No? No. I'd keep it, too."]]}

## True while Mr. Quill is finishing his letter, so that he is still there to do it.
static var leaving := false
static var _sat := Vector2i.ZERO
static var _carved := ""

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))

static func started() -> void:
	leaving = false
	_sat = Vector2i.ZERO
	_carved = ""
	_bench_music()

static func _bench_music() -> void:
	for a in Game.world.map.areas: if a.name == "The bench by the river": a["track"] = "late" if Quest.done("settle") else ""

static func tick() -> void:
	var p: Player = Game.player
	if _sat != Vector2i.ZERO and (p.tile != _sat or not p.path.is_empty() or p.target != null or p.dying):
		_sat = Vector2i.ZERO
		if p.model and p.model.loop_anim == "sit": p.model.loop_anim = ""
	if Game.ticks % 3 == 0:
		for n in Game.world.npcs:
			if n.awake and n.id in ["waiting_39", "quill_bench", "tallyman_seat", "tally_paper"]:
				n.loop("sit")
				if n.id == "quill_bench": n._facing = PI / 2.0
		_statue()
	if Game.ticks % 20 == 0 and Quest.stage("demand") == 0 and flag("tickets_told") == 0 and Rect2i(44, 44, 40, 48).has_point(p.tile) and Quest.can_start("demand"):
		Game.flags["tickets_told"] = 1
		Game.say("Everybody in Hearthmoor has a ticket pinned to them. Nobody saw who did it. East of the farm, a door that never opens is open.", Color("#7f0000"))
		Sfx.play("bell", 0.5)

# ---------------------------------------------------------------- sitting down, and the statue
static func sit(o: WorldObject) -> void:
	var p: Player = Game.player
	var t := o.tile
	if o.def.free:
		p.stop()
		p.place(t)
		p._facing = o.rotation.y
	else: p.face_target = null
	p.loop("sit")
	_sat = p.tile
	match o.id:
		"quill_seat": Game.say("You sit down and look at the river for a while. It goes past. It does not seem to owe anybody anything." if Quest.done("letter") else "You sit down and look at the river for a while. It is a good bench.")
		"garden_bench": Game.say("You sit in the garden. Over the line, a bailiff is pretending not to look at the flowers.")
		"your_chair": Game.say("You sit in your own chair. Seven people nod at you, one after the other.")

static func plaque() -> void:
	var who: String = Game.flags.get("statue", "")
	if who == "cake": Game.say("\"TO THE CAKE. Twenty-one of them. He says that they helped.\""); return
	Game.say("\"TO %s, WHO HELD %s.\" It is a very good likeness. They walk past it with their eyes shut." % [String(DB.NPCS[who].name).to_upper(), String(Game.flags.get("statue_for", "the town")).to_upper()])

## Puts whoever the town chose on the plinth, all in stone.
static func _statue() -> void:
	var who: String = Game.flags.get("statue", "")
	if who == "" or DisplayServer.get_name() == "headless": return
	for o in Game.world.objects:
		if o.id != "statue_plinth" or not o._awake: continue
		# It hangs from the plinth itself: anything else under an object is taken for ripples.
		o.loosen()
		var base: Node3D = o.mi
		var old := base.get_node_or_null("figure")
		if old != null and _carved == who: return
		if old != null: old.free()
		_carved = who
		var stone := Color("#a3a199")
		if who == "cake":
			var mi := MeshInstance3D.new()
			mi.name = "figure"
			mi.mesh = Models.prop("birthday_slice")
			mi.material_override = Models.tinted(stone)
			mi.scale = Vector3.ONE * 2.6
			mi.position = Vector3(0, 0.84 - 0.47 * 2.6, 0.42 * 2.6)
			base.add_child(mi)
			return
		var d: Dictionary = DB.NPCS[who]
		var m := CharModel.new()
		m.name = "figure"
		base.add_child(m)
		m.setup(d.model)
		m.position.y = 0.84
		m.scale = Vector3.ONE * minf(1.15, float(d.get("scale", 1.0)))
		if d.has("look"):
			var l: Dictionary = DB.LOOKS[d.look].duplicate(true)
			if l.has("variants"): l.merge(l.variants[0], true); l.erase("variants")
			l.erase("weapon"); l.erase("shield")
			for k: String in l: if l[k] is String and String(l[k]).begins_with("#"): l[k] = "#" + stone.lerp(Color(l[k]), 0.10).darkened(0.12 * (1.0 - Color(l[k]).get_luminance())).to_html(false)
			m.apply_look(l)
		else: for k: String in ["body", "wing"]: m.tint(k, stone)
		m.play("cheer" if d.has("look") else "attack", 1.2)
		for i in 9: m._process(0.13)
		m.set_process(false)
		return

# ---------------------------------------------------------------- the stones
static func stone(i: int, opt: String) -> void:
	if opt == "Pace-out":
		var n: int = NOW[i] if i in Map.MOVED else DEED[i]
		if i in Map.MOVED and Rent.stone(i) > 0: n = DEED[i] + (7 if Rent.stone(i) == 2 else 0)
		Game.player.model.play("bend", 0.6)
		Game.say("The %s stone from the north. You walk to the front door of the inn and back, counting: %d paces." % [NTH[i], n])
		return
	if Quest.done("straw"): Game.say("It is where it should be, and it is in the deed. You leave it alone."); return
	if Quest.stage("straw") < 3: Game.say("You could probably move it. So could somebody else, by the look of it."); return
	if not i in Map.MOVED: Game.say("This one has not moved. The moss goes all the way round."); return
	if not Actions.need("strength", 60, "push this"): return
	Game.hud.choose("The %s stone. The deed says %d paces." % [NTH[i], DEED[i]], ["Push it back to %d paces." % DEED[i], "Push it back, and then a little further.", "Leave it."], func(k: int) -> void:
		if k == 2: return
		Game.flags["stone_%d" % i] = k + 1
		Game.player.stop()
		Game.player.model.play("two_smash", 0.9)
		Game.player.busy = 3
		Sfx.play("mine")
		Game.world.refresh_conditions()
		Game.say("You put your shoulder to it. It goes back exactly where it was, and sits down with a sigh." if k == 0 else "You put your shoulder to it, and it goes, and you do not stop. It would be a pity to waste the run-up.")
		if Map.MOVED.all(func(j: int) -> bool: return Rent.stone(j) > 0): Quest.to("straw", 4))

## Three large men, one stone, no shoes.
static func _watch() -> void:
	Scene.begin()
	await Scene.fade_out()
	var p: Player = Game.player
	p.place(Rent.local(16, 38))
	var crew: Array = []
	for k in 3: crew.append(Scene.actor("slipper_bailiff", Rent.local(31 + k, 41 + k % 2)))
	var load := MeshInstance3D.new()
	if DisplayServer.get_name() != "headless":
		load.mesh = Models.prop("boundary_stone")
		load.position.y = 1.75
		load.rotation.z = PI / 2.0
		crew[1].add_child(load)
	Scene.look(Rent.local(23, 41), 25.0, 30.0, 12.0, 0.0)
	Game.world.set_climate("dusk", true)
	await Scene.fade_in()
	Scene.look(Rent.local(20, 41), -10.0, 30.0, 10.0, 6.0)
	Scene.walk(crew[0], Rent.local(20, 40))
	Scene.walk(crew[2], Rent.local(20, 43))
	await Scene.walk(crew[1], Rent.local(20, 41))
	await Scene.say(crew[0], "Shh.")
	await Scene.say(crew[2], "I didn't say anything.")
	await Scene.say(crew[0], "Your slippers did.")
	await Scene.say(crew[1], "This is heavy. Can I say that it's heavy?")
	await Scene.say(crew[0], "Another foot. Then the soup's his.")
	Scene.face(p, crew[0])
	await Scene.say(p, "Evening.")
	for n: Npc in crew: Scene.face(n, p)
	await Scene.say(crew[0], "...")
	await Scene.say(crew[1], "We're sleepwalking.")
	await Scene.say(crew[2], "All three of us. It's a condition.")
	await Scene.fade_out()
	if load.get_parent() == null: load.free()
	for n: Npc in crew: Scene.gone(n)
	Scene.finish()
	await Scene.fade_in()
	Quest.to("straw", 3)
	Game.world.region_check(true)
	Game.say("They leave the stone, one slipper and a strong smell of polish. Three stones need putting back: the second, the fourth and the seventh.", Color("#7f0000"))

# ---------------------------------------------------------------- conversations
static func talk(t: Talk, who: String, opt: String) -> bool:
	match who:
		"bettany": await _bettany(t)
		"crispin": await _crispin(t)
		"straw_guest": await t.npc(["I came for one night. I'm waiting for the bill to stop moving.", "The soup's good. It's got a view of the end of the world.", "I had a room facing east. I asked for another.", "He took my brother's hat. My brother was very attached to it. He took my brother."][randi() % 4])
		"norris":
			if not Quest.done("bell"): await t.npc("Crispin Dole's coach. It goes to the edge of everything, and stops one foot short. You're not ready. I couldn't say how I know."); return true
			await t.npc("The Last Straw. Four hundred coins, and mind the step." if not Quest.done("straw") else "It was a stone. It was heavy. I've said that I'm sorry. Mr. Dole gave me a job, and I've kept the slippers.")
			if not Quest.started("straw"): await t.npc("It's the last inn there is. The landlady's got a problem with her garden. The problem's that it's gone.")
		"dot": await _dot(t)
		"gideon": await _gideon(t)
		"quill_desk": await Settle.quill(t)
		"tallyman_seat": await Settle.meet(t)
		"tally_paper": await Settle.copy_talk(t)
		"quill_bench": await _quill(t)
		"reeve_out": await _reeve(t)
		"reeve_shop": await t.npc(["Twenty-two candles, this year. I shared it. Do you know how much cake that is, when you share it?", "I'm on Tuesdays and Thursdays. I do the buns. I count them, out of habit, and then I give one away, and I count them again.", "Marla says that I knead like somebody saying sorry. She says it makes good bread."][randi() % 3])
		"tally_stall":
			await t.npc(["Good morning. That is a remark, not an offer.", "Somebody haggled with me today. I lost. It was marvellous.", "I gave a child the wrong change, on purpose. Too much. I have been thinking about it ever since."][randi() % 3])
			if await t.ask(["What do you sell?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("tally_stall")
		"gaffer":
			var line := ""
			for l: Array in GAFFER: if Quest.done(l[0]): line = l[1]
			# He is still needed for geese and lures, and he has not forgotten everything else.
			if line == "" or Quest.at("goose", 2) or Quest.at("pike", 1) or (flag("gaffer_said") == GAFFER.size() and randf() < 0.5): return false
			Game.flags["gaffer_said"] = GAFFER.filter(func(l: Array) -> bool: return Quest.done(l[0])).size()
			await t.npc(line)
		_: return await _town(t, who, opt)
	return true

## Somebody with something new to say says it, and then goes on as usual.
static func _town(t: Talk, who: String, opt: String) -> bool:
	if opt == "Assignment": return false
	if TICKETS.has(who) and Quest.stage("demand") < 3 and (Quest.stage("demand") > 0 or flag("tickets_told") == 1):
		var k := "ticket_" + who
		if flag(k) == 0 or who == "villager":
			Game.flags[k] = 1
			await t.npc(TICKETS[who])
			if who == "villager": return true
	if who == "baker" and Quest.at("letter", 1) and not Game.owns("recipe_card"):
		Game.give("recipe_card")
		await t.item("recipe_card", "\"You've lost the card? I've got it by heart. Here: I wrote it out again. It has to be just so. It always has been.\"")
		return true
	if who == "baker" and Quest.at("letter", 1) and flag("edda_asked") == 0:
		Game.flags["edda_asked"] = 1
		await t.me("Did you ever hear of an Edda?")
		await t.npc("It's Edda's oven. It was Edda's shop. She'd be my gran's gran's... I lose count. There's only the oven left. And the card, of course.")
		await t.npc("She used to leave the door on the latch, they say. All night, all her life. It let the cold in terribly. Nobody ever knew why.")
		return true
	if who == "villager" and Quest.done("demand") and randf() < 0.5:
		await t.npc(["I hit a bailiff with a ladle! It's a good ladle. It's got a story now.", "The Reeve said good morning to me. I said it back. We were both very brave.", "I still look for the ticket, some mornings. It's never there. I still look.", "Have you seen the statue? They've got the nose right. They'll never forgive it."][randi() % 4] if not Quest.done("letter") else ["Somebody's left cake on that bench again. I don't take it. You don't, do you?", "It's gone quiet. Not bad quiet. Sunday quiet.", "The Reeve burned my bun, and I ate it, and I told him it was lovely. It's what neighbours are for."][randi() % 3])
		return true
	if not AFTER.has(who): return false
	for i in range(AFTER[who].size() - 1, -1, -1):
		var l: Array = AFTER[who][i]
		if not Quest.done(l[0]): continue
		var k := "after_%s" % who
		if flag(k) > i: return false
		Game.flags[k] = i + 1
		await t.npc(l[1])
		return false
	return false

static func _reeve(t: Talk) -> void:
	if not Quest.done("settle"):
		await t.npc("I walked to the square and back. Twice. Nobody shouted. One lady gave me a turnip.")
		await t.npc("He'll send somebody else, won't he? The gentleman. Unless somebody goes and asks him not to. The Counting House is past the Last Straw.")
		return
	await t.npc("A letter came. It says \"Settled in full\". I've read it so many times that it's going soft, like that recipe card.")
	await t.npc("I've asked Marla if she needs anybody. I can't bake. But I know a great deal about cake.")

# ---------------------------------------------------------------- the inn
static func _bettany(t: Talk) -> void:
	if not (Game.flags.get("pawn", []) as Array).is_empty(): await _back_room(t)
	if Quest.done("straw") and not Game.owns("carpet_bag"): Game.give("carpet_bag"); await t.item("carpet_bag", "\"You left this behind. It came back by itself. I don't ask it how.\"")
	match Quest.stage("straw"):
		0:
			await t.npc("One foot that way and it's his. So mind your feet.")
			await t.me("What happens if I step over?")
			await t.npc("You owe him for the grass.")
			await t.npc("It used to be forty paces to the line. My gran had a garden. I haven't moved. Do I look as if I've moved?")
			if not await Quest.offer(t, "straw", "The line has moved. I'll find out how."): return
			Game.give("old_deed")
			await t.item("old_deed", "She gives you the deed of the inn. Seven stones, seven distances, and a ring from the bottom of a mug.")
			await t.npc("Pace them out, from my front door. Then tell me which ones have gone for a walk.")
		1:
			if not Game.owns("old_deed"): Game.give("old_deed"); await t.npc("You left the deed on the bar. Somebody stood a mug on it. It might have been me.")
			if await t.ask(["I know which stones have moved.", "I'm still counting."]) != 0: await t.npc("North to south: 40, 38, 41, 44, 40, 37 and 42. There's a stone every ten paces or so, all down the line."); return
			var said: Array = []
			var names: Array = NTH.map(func(n: String) -> String: return "The %s." % n)
			for k in 3:
				await t.note(["Which stone has moved?", "And the next?", "And the last?"][k])
				said.append(await Siege._choose(t, names))
			said.sort()
			if said != Map.MOVED: await t.npc("Those three? I'd have sworn... Pace them again. The deed's quite clear. It's got a ring on it, but it's clear."); return
			await t.me("The second, the fourth and the seventh. The fourth one is nearly in your porch.")
			await t.npc("By hand, then, and at night. I've never heard a thing, and I hear a mouse think.")
			Quest.to("straw", 2)
			await t.me("I'll stay up tonight.")
			await t.npc("I'll leave the soup on.")
			t.leave()
			await _watch()
		2:
			await t.npc("Still staying up? The soup's on.")
			if await t.ask(["Wait for the night.", "Not yet."]) == 0: t.leave(); await _watch()
		3: await t.npc("The second, the fourth and the seventh."); await t.npc("Slippers! In my grass! Put them back. And if your foot should slip, dear, and they went a bit further... I'd not look.")
		4:
			await t.npc("I looked out this morning and I could see my own grass. I'd forgotten what colour it was.")
			if Rent.stone(3) == 2: await t.me("My foot slipped."); await t.npc("Did it? How far? ...That's a garden. That's my gran's garden. They'll have to respect it, you know. It's stones. They hate that.")
			elif Rent.by_the_deed(): await t.me("They're exactly where the deed says."); await t.npc("Then nobody can argue, not even him. He's very hot on deeds. He'll charge you less, for that. It'll hurt him to do it.")
			else: await t.me("One or two of them went a bit further."); await t.npc("I didn't see a thing. I was very busy not looking.")
			Quest.finish("straw")
			Game.world.refresh_conditions()
			await t.item("carpet_bag", "She gives you a carpet bag. \"It was here when I came. Whatever you put in it stays yours. He's tried.\"")
			await t.npc("You can go over the line now. The longer you stay and the more you find, the more you owe. Walk back over, and you settle.")
			await t.npc("Up to two notices, you can leave by magic. After that, you walk. And if you fall down in there, he keeps what you found. I keep the rest.")
		_:
			await t.npc(["Mind your feet. You've an account now, so mind them twice.", "He charges for the grass, the air and the view. I only charge for the soup.", "They put a stone in the flowers, on Tuesday. I put it in the soup."][randi() % 3] if not Quest.done("settle") else (["There's grass out there. Real grass. I took my shoes off.", "He's gone, but the bailiffs haven't heard. Nobody ever tells bailiffs anything. The account's still open, so mind your feet."][randi() % 2] if Rent.gone() else "It's quieter. He still sends them, but they say \"please\", and they wipe their feet."))
			if await t.ask(["What have you got?", "How do the arrears work?", "Goodbye."]) == 1:
				await t.npc("They go up while you're over the line, and faster if you pick things up. At 100, 250, 450, 700 and 1,000 you get a notice.")
				await t.npc("Every notice: more from the trees and the rocks, better luck with rare things, and somebody worse coming to find you.")
				await t.npc("Walk out and you pay %d%% of the haul for each one. Three or more, and there's a crate in it for you." % int(Rent.rate() * 100.0))
			else: t.leave(); Game.hud.open_shop("last_straw")

static func _back_room(t: Talk) -> void:
	var n := Rent.pawn_price()
	await t.npc("I've got your things in the back. My lad went in for them. He runs very fast. It's %s coins, for his trouble." % Ui.commas(n))
	if await t.ask(["Pay %s coins." % Ui.commas(n), "Not yet."]) != 0: await t.npc("They'll keep. I've got a bishop's hat in there from before I was born."); return
	var has := Game.count("coins") + (int(Game.bank[Game.bank_index("coins")].qty) if Game.bank_index("coins") >= 0 else 0)
	if has < n: await t.npc("You're short, dear. They'll keep. Nothing leaves that room but the moths."); return
	Rent.pay(n)
	var list: Array = Game.flags.pawn
	Game.flags.erase("pawn")
	for e: Dictionary in list: Game.give(e.id, int(e.qty))
	await t.npc("There. All of it. I've aired the boots.")

static func _crispin(t: Talk) -> void:
	if Quest.at("settle", 1) and not Game.owns("tally_bundle"):
		await Settle.bundle(t)
		return
	await t.npc(["I took a man's shadow once. He was very decent about it.", "I used to knock on doors for a living. I still can't sit with my back to one.", "I stopped on a Wednesday. I was carrying a cot down some stairs, and it was still warm."][randi() % 3])
	while true:
		match await t.ask(["Tell me about the Forfeit.", "Tell me about him.", "Can I buy you a drink? (50 coins)", "Goodbye."]):
			0:
				await t.npc("Everything in there was somebody's. The Stacks, that's what didn't fit indoors. Lot Row, that's a street. They took it in one piece.")
				await t.npc("Good stone on the east hill, black apples in the south, and a pond with gold in it. The big grey house is his. The lit window's him.")
			1:
				await t.npc("Never shouts. Never lies. He asks what you'd like most, and he gives it to you. That's the worst part. He really does give it to you.")
				await t.npc("Thirty years I worked for him, and he never once looked at a sum. \"Mr. Quill does the sums,\" he'd say. I always thought that was funny.")
			2:
				if not Game.remove_item("coins", 50): await t.npc("It's a kind thought. It's fifty coins, though, the thought."); continue
				Game.note("open", "crispin_drink")
				await t.npc("That's good of you. Nobody buys the bailiff a drink. I used to write that down as \"resisting\".")
			_: return

static func _dot(t: Talk) -> void:
	if not Quest.done("settle"):
		await t.npc("They came for the street. I said, \"I'm sitting down.\" They said, \"The chair's ours.\" I said, \"Then you'll have to wait for it.\"")
		await t.npc("That was eleven years ago. They send me a card at midwinter now. It says FINAL, but it's got a robin on it.")
	else: await t.npc("They came and took the ticket off my door. I said, \"Does this mean that I can go?\" They said yes. So I've decided to stay.")
	if await t.ask(["What did they miss?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("dot")

static func _gideon(t: Talk) -> void:
	await t.npc(["Do I hear a hundred? No? Do I hear anything? It's very quiet out here.", "Going once. Going twice. Gone. It's the \"gone\" that people come for.", "Mind the chairs. We had a full house on Monday, and then the house got up and left.", "I sold my own hat this morning. I drove a very hard bargain. I'm still not speaking to me."][randi() % 4])
	if await t.ask(["What's for sale today?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("auction")

# ---------------------------------------------------------------- the bench
static func _quill(t: Talk) -> void:
	if Quest.stage("letter") == 0:
		await t.note("He moves along to make room, although there was room.")
		await t.npc("I asked him for one more hour, to finish a letter. He was in a good mood. It was a Tuesday.")
		await t.me("When was that?")
		await t.npc("It has been a very long hour.")
		await t.note("He shows you his watch. It is running. There is not much left on it.")
		await t.npc("It is to a baker. Edda. She had the shop on the corner, there. I told her that I would come back when I had finished.")
		await t.npc("I have all of it but the last line. I could never end it, you see. I never knew whether she waited.")
		if not await Quest.offer(t, "letter", "I'll find out.", "I'm sorry. I have to go."): return
		await t.npc("There is no need to hurry. No. That is not true any more. But there is no need to hurry on my account.")
		return
	if not Game.has("recipe_card"):
		await t.me("I haven't found anything yet. There's only the bakery.")
		await t.npc("It smells just the same. I did not expect that. I had not prepared anything to say about it.")
		await t.note("Marla's family has always had the shop. She gave you their recipe card, once." if Game.owns("recipe_card") else "Marla's family has always had the shop. She gave you their recipe card, once. She would write it out again.")
		return
	if await t.ask(["Show him Marla's recipe card.", "I'm still looking."]) != 0: await t.npc("I will be here. I have an appointment, afterwards, but I will be here."); return
	await t.item("recipe_card", "It is Marla's, and her gran's, and hers. At the top, in brown ink, somebody has written an E.")
	await t.note("In a cold bowl, beat the butter.\nWhisk in the sugar.\nAdd the eggs, one at a time.\nIntroduce the flour as if it were shy.")
	await t.note("Tin, oven, forty minutes.\nEat none of it.\nDeliver it warm.")
	await t.npc("That is her. She was always very strict about the butter.")
	await t.npc("What does it say?")
	match await t.ask(["\"Eat none of it.\" I think she was cross.", "Read down the side.", "It's only a cake. I'm sorry."]):
		0: await t.npc("Yes. I expect that she was. She would have been quite right."); return
		2: await t.npc("No. Well. Thank you for looking. It is a very good cake."); return
	leaving = true
	_settle_letter()
	await t.npc("...")
	await t.npc("Oh.")
	await t.note("He takes out his pen. It is only two words. It takes him a while.")
	await t.npc("Well. That's the last line, then.")
	t.leave()
	_go()

## Everything the quest pays, without a fanfare. The window comes later, when he has gone.
static func _settle_letter() -> void:
	Game.set_quest("letter", 100)
	var r: Dictionary = DB.QUESTS.letter.rewards
	for s: String in r.xp: Game.add_xp(s, float(r.xp[s]))
	for i: Array in r["items"]: Game.give(i[0], i[1])
	Game.note("quest", "letter")
	Game.flags["slice_at"] = Game.clock + 120.0

static func _go() -> void:
	var p: Player = Game.player
	if DisplayServer.get_name() != "headless":
		Game.hud.fader.color.a = 0.0
		var tw: Tween = Game.hud.fader.create_tween()
		tw.tween_property(Game.hud.fader, "color:a", 1.0, 2.6)
		tw.tween_interval(0.8)
		tw.tween_property(Game.hud.fader, "color:a", 0.0, 2.6)
	p.busy = maxi(p.busy, 6)
	Game.world.later(6, func() -> void:
		leaving = false
		Game.world.refresh_conditions()
		Game.world._wake())
	Game.world.later(16, func() -> void: Game.say("The bench is empty. The letter is in your satchel. Somewhere not very far away a watch has stopped, exactly on time.", Color("#5a3a1a")))
	Game.world.later(26, func() -> void: if Game.hud.main != null and Game.hud.main.playing: Game.hud.show_quest_complete("letter"))
