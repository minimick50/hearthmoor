extends RefCounted
## Final Demand: who stands where, and the night the bailiffs come to Hearthmoor.
const Map := preload("map.gd")
const Rent := preload("arrears.gd")

const GATES := ["north", "farm", "docks"]
const PLACE := {
	"north": {"name": "the north road", "need": "strong", "at": Vector2i(62, 42), "from": [Vector2i(62, 32), Vector2i(60, 32)], "crew": [Vector2i(60, 41), Vector2i(65, 41)], "come": "They are on the north road, by the timber yard!"},
	"farm": {"name": "the farm road", "need": "loud", "at": Vector2i(63, 83), "from": [Vector2i(63, 95), Vector2i(65, 95)], "crew": [Vector2i(61, 83), Vector2i(65, 83)], "come": "They have gone round! The farm road, south of the square!"},
	"docks": {"name": "the docks", "need": "fast", "at": Vector2i(70, 101), "from": [Vector2i(70, 113), Vector2i(71, 112)], "crew": [Vector2i(68, 101), Vector2i(72, 101)], "come": "Boats! The docks! They have come in boats, and they have brought him with them!"}}
## Everybody who might come: quest that they come from, person, what they are good at, how much they count for, and what they say about it.
const FRIENDS := [
	["bell", "sedge", "strong", 1, "Granny Sedge. \"What are they going to do, dear? I drowned ninety years ago.\""],
	["king", "slayer_master", "strong", 1, "Captain Rhea. She has fought everything twice, and is looking forward to three."],
	["bell", "tam", "loud", 1, "Tam Founder. He has made a bell. It works."],
	["gap", "corwin", "loud", 1, "Corwin Punt. He has seven years of talking saved up."],
	["ledger", "trader", "loud", 1, "Odile. She will read out what everybody owes her."],
	["low_road", "hale", "fast", 1, "Warden Hale. He has been sitting down since spring, and he is very well rested."],
	["straw", "crispin", "fast", 1, "Crispin Dole. He knows which way a bailiff runs, because he used to."],
	["witch", "hesper", "strong", 2, "Hesper Quag. Anybody who gets past her will do it by hopping."],
	["pike", "fisher", "strong", 2, "Old Pike, with Edna behind him. Forty years of rowing, both of them."],
	["goose", "the_goose", "loud", 2, "The goose. It was not asked. It has taken charge."],
	["rats", "excellency_court", "loud", 2, "His Excellency, with nine pages of objections, and four hundred squeaks to read them."],
	["crumb", "crumb", "loud", 2, "Perpetua Crumb. She has shouted at worse, for less."],
	["night", "jory", "fast", 2, "Jory, and the Evening Staff. You cannot see the Evening Staff. That is the point."],
	["magpie", "pip", "fast", 2, "Pip Marrow and Duchess. If it is shiny and on a belt, it is already gone."],
	["post", "snib", "loud", 2, "Snib and Grubble, who have brought all the undelivered complaints."],
	["ogre", "grumbold", "strong", 2, "Grumbold. He has been told that they are guests, and that he may not eat them."],
	["trade", "bess", "strong", 2, "One-Boot Bess. The other boot is in her hand."],
	["jarl", "jarl", "strong", 2, "Jarl Hroald. He was asleep, and somebody is going to be sorry."],
	["lorn", "lorn", "loud", 2, "Brother Lorn, in full voice."],
	["rhea", "peck", "fast", 2, "Sergeant Peck. Three metres tall, and faster than she looks."],
	["thieves", "colm", "fast", 2, "Colm, who knows every way out of a town, and so every way in."],
	["suitor", "nine", "strong", 2, "Model Nine. It has been oiled for this."],
	["water", "glass_eamon", "fast", 1, "Eamon the Careful. He walks backwards, quicker than you would think."],
	["kettle", "gerda", "strong", 2, "Gerda Brazen, with the big tongs. She has held on to hotter things than a bailiff."],
	["oriel", "glass_oriel", "strong", 2, "Oriel Vane. She will only have to look at them. She has promised to do it one at a time."],
	["wisp", "will", "fast", 2, "Will, and something bright that keeps ahead of him."]]

## The gate being fought over: {i, left, live, crew, on, wait}.
static var _w: Dictionary = {}
static var _day: Array = []

static func _cap(s: String) -> String: return s.left(1).to_upper() + s.substr(1)
static func at_night() -> bool: return Quest.at("demand", 2)

## Everyone who will come: [person, what they are good at, how much they count for, what is said of them]. People from quests added later come as well.
static func friends() -> Array:
	var out: Array = []
	var seen := {}
	for f: Array in FRIENDS:
		if DB.QUESTS.has(f[0]) and Quest.done(f[0]) and DB.NPCS.has(f[1]): out.append([f[1], f[2], f[3], f[4]]); seen[f[0]] = true
	for q: String in DB.QUESTS:
		var who: String = DB.QUESTS[q].get("giver", "")
		if seen.has(q) or who == "" or not Quest.done(q) or not DB.NPCS.has(who) or q in ["straw", "settle", "letter", "cake"] or FRIENDS.any(func(f: Array) -> bool: return f[1] == who) or out.any(func(f: Array) -> bool: return f[0] == who): continue
		var kind: String = ["strong", "loud", "fast"][absi(hash(who)) % 3]
		out.append([who, kind, 1, "%s. %s" % [DB.NPCS[who].name, {"strong": "They have rolled their sleeves up. It took a while.", "loud": "You could hear them coming from the square.", "fast": "They ran all the way here, and they are not out of breath."}[kind]]])
	return out

static func posts() -> Dictionary: return Game.flags.get("posts", {})

static func _friend(id: String) -> Array:
	for f: Array in friends(): if f[0] == id: return f
	return []

## How much a gate's two friends count for. Somebody who is good at the wrong thing counts for nothing.
static func points(gate: String) -> int:
	var n := 0
	for id: String in posts().get(gate, []):
		var f := _friend(id)
		if not f.is_empty() and f[1] == PLACE[gate].need: n += int(f[2])
	return n

static func size(gate: String) -> int: return maxi(2, 6 + GATES.find(gate) - points(gate))

# ---------------------------------------------------------------- the Reeve's door
static func knock() -> void:
	var t := Talk.new()
	t.who = null
	Game.hud.begin_talk(t)
	match Quest.stage("demand"):
		0: await _open_door(t)
		1: await _plan(t)
		2: await t.other("reeve_face", "%s. I can hear it from here. Go on. I'll be behind you. Well behind you." % _cap(PLACE[GATES[mini(2, int(Game.flags.get("gate", 0)))]].name))
		3: await _morning(t)
		_: await t.note("The door is open. There is a doorstop. It is new, and he is rather proud of it.")
	Game.hud.end_talk(t)

static func _open_door(t: Talk) -> void:
	await t.note("The door is open. It has not been open for twenty-one years. A man looks out at you, all of him at once.")
	await t.other("reeve_face", "You brought the cake. That was you. Come in. No, don't. It's a mess. I've been in here since I was nineteen.")
	await t.me("Everybody in town has a ticket pinned on them.")
	await t.other("reeve_face", "Yes. That's my fault. That's all my fault.")
	await t.other("reeve_face", "It was the hungry year. My father had just died, and I was Reeve. A gentleman asked me what I wanted most.")
	await t.other("reeve_face", "One good harvest. That's all. I had nothing to sign with, so I signed with what I had. I signed with Hearthmoor.")
	await t.me("And the cakes?")
	await t.other("reeve_face", "One a year. I count the candles. I thought every one was my last, so I ate it all. By myself. It's due tonight.")
	if not Quest.can_start("demand"):
		await t.other("reeve_face", "You're kind to listen. But not yet. You'd need more behind you than that.")
		await t.note("You still need: %s." % ", ".join(Quest.missing("demand")).to_lower())
		return
	if not await Quest.offer(t, "demand", "Then tonight we shut the gates."): return
	Game.world.refresh_conditions()
	await t.other("reeve_face", "There aren't any gates. There are three roads. And there's only one of you.")
	await t.me("There isn't, though. I know people.")
	await _plan(t)

## A long list, a few at a time.
static func _choose(t: Talk, options: Array, from := 0) -> int:
	var part := options.slice(from, from + 4)
	var more := from + part.size() < options.size() or from > 0
	var i := await t.ask(part + (["Somebody else..."] if more else []))
	if more and i == part.size(): return await _choose(t, options, from + part.size() if from + part.size() < options.size() else 0)
	return from + i

static func _plan(t: Talk) -> void:
	await t.other("reeve_face", "The north road needs somebody strong. It's narrow, and they'll push. The farm road needs somebody loud: bailiffs hate a scene.")
	await t.other("reeve_face", "And the docks need somebody fast. There's a lot of dock. Two for each. Who have you got?")
	while true:
		var left := friends()
		await t.note("%d people have turned up. They are standing in the square, pretending not to be cold." % left.size())
		var got := {}
		for g: String in GATES:
			got[g] = []
			for k in 2:
				await t.note("%s needs somebody %s. The %s of two:" % [_cap(PLACE[g].name), PLACE[g].need, ["first", "second"][k]])
				var i := await _choose(t, left.map(func(f: Array) -> String: return DB.NPCS[f[0]].name))
				var f: Array = left[i]
				await t.note(f[3])
				got[g].append(f[0])
				left.remove_at(i)
		Game.flags["posts"] = got
		var said: Array = GATES.map(func(g: String) -> String: return "%s, %s" % [_cap((PLACE[g].name as String).trim_prefix("the ")), ["nobody suited to it", "one good pair of hands", "well held", "very well held", "you almost feel sorry for them"][mini(4, points(g))]])
		await t.note("%s." % ". ".join(said))
		if await t.ask(["Tell everybody to get into place. (Night falls)", "Let me think again."]) == 0: break
	Game.flags["gate"] = 0
	Quest.to("demand", 2)
	Game.world.refresh_conditions()
	await t.other("reeve_face", "It's getting dark. The north road first, by the timber yard. They always start at the top of the list.")

# ---------------------------------------------------------------- the night
static func reset() -> void:
	for n in Game.world.npcs.duplicate(): if n.id in ["town_bailiff", "town_repo"]: Game.world.remove_npc(n)
	for n: Variant in _w.get("crew", []): if is_instance_valid(n): Game.world.remove_npc(n)
	_w.clear()
	_dark(false)

static func _dark(on: bool) -> void:
	if _day.is_empty(): _day = (World.CLIMATES.mild as Array).duplicate()
	World.CLIMATES["mild"] = ["#0f1430", "#2a2f4c", 16.0, 46.0, "#7a84b8", 0.56, "#a8b4e8", 0.34] if on else _day.duplicate()

static func tick() -> void:
	if not at_night():
		if not _w.is_empty(): reset()
		return
	if _day.is_empty() or World.CLIMATES.mild == _day: _dark(true)
	var p: Player = Game.player
	if p.dying: return
	var i := int(Game.flags.get("gate", 0))
	var g: String = GATES[i]
	var d: Dictionary = PLACE[g]
	var off := maxi(absi(p.tile.x - d.at.x), absi(p.tile.y - d.at.y))
	if p.tile.y >= MapData.SURFACE_H: off = 999
	if _w.is_empty():
		if off > 9: return
		_w = {"i": i, "left": size(g), "live": [], "crew": [], "on": Game.ticks + 6}
		for k in (posts().get(g, []) as Array).size():
			var who: String = posts()[g][k]
			var n := Scene.actor(who, d.crew[k])
			_w.crew.append(n)
			n.say(["Here they come.", "I've been looking forward to this.", "Is that all of them?", "Mind my foot."].pick_random(), 4.0)
		Game.say("%s: %d bailiffs, and a very long list." % [_cap(d.name), int(_w.left)], Color("#7f0000"))
		Sfx.play("bell")
		return
	if off > 30:
		reset()
		Game.say("They stop at the edge of the light, and wait for you to come back. They are very patient.")
		return
	_w.live = (_w.live as Array).filter(func(n: Variant) -> bool: return is_instance_valid(n) and not n.dead)
	# No more than two at a time, and at the docks one of them is large.
	if int(_w.left) > 0 and Game.ticks >= int(_w.on) and _w.live.size() < 2:
		var boss: bool = g == "docks" and int(_w.left) == 1
		var n := Game.world._add_npc("town_repo" if boss else "town_bailiff", d.from[_w.live.size() % 2], 60)
		n.temp = true
		Game.world._wake()
		n.target = p
		if boss: n.say("THIS TOWN IS LOT ONE TO FOUR HUNDRED.", 4.0)
		_w.live.append(n)
		_w.left = int(_w.left) - 1
		_w.on = Game.ticks + 5
	for n: Npc in _w.live: if n.target == null: n.target = p
	if Game.ticks % 4 == 0: _help()
	if int(_w.left) > 0 or not _w.live.is_empty(): return
	reset()
	_dark(true)
	Hazard.clear()
	if i < 2:
		Game.flags["gate"] = i + 1
		Game.say("%s holds. %s" % [_cap(d.name), PLACE[GATES[i + 1]].come], Color("#7f0000"))
		Sfx.play("bell")
		return
	Game.flags["gate"] = 3
	Quest.to("demand", 3)
	_dark(false)
	Game.world.refresh_conditions()
	Game.say("The last of them drops his list in the water, and goes after it. It is getting light. Nobody has a ticket on.", Color("#7f0000"))
	Sfx.jingle("new_place")

## Your friends join in. They cannot be hurt; they are too cross.
static func _help() -> void:
	for n: Variant in _w.crew:
		if not is_instance_valid(n) or _w.live.is_empty(): continue
		var foe: Npc = null
		for b: Npc in _w.live: if b.dist(n.tile) <= 6 and (foe == null or b.dist(n.tile) < foe.dist(n.tile)): foe = b
		if foe == null: continue
		n.face_target = foe
		n.play("slash" if n.def.get("look", "") != "" else "attack", 0.6)
		var hit := mini(randi_range(0, 6), foe.hp - 1)
		foe.hp -= hit
		foe.last_hit_tick = Game.ticks
		Game.world.hitsplat(foe, hit)
		if randf() < 0.05: n.say(["Put that down!", "Not today!", "That's OURS!", "And don't come back!", "I know your mother!"].pick_random())

static func rescued() -> bool:
	if not at_night() or _w.is_empty(): return false
	reset()
	Rent.wake(Vector2i(82, 92))
	Game.say("You wake up on the Reeve's step, with a coat over you. \"They've stopped for tea,\" he says. \"They'll be back. Will you?\"", Color("#7f0000"))
	return true

# ---------------------------------------------------------------- the morning
static func _morning(t: Talk) -> void:
	await t.other("reeve_face", "It's morning.")
	await t.me("It is.")
	await t.other("reeve_face", "I haven't seen one from outside for a while. They're bigger than I remember.")
	await t.other("reeve_face", "I never came out because I couldn't look at them. I got them a year. I sold all the others.")
	await t.me("You got them through the winter.")
	await t.note("He thinks about that for some time. Behind you, the whole town is in the road in its nightshirt, being quiet at him.")
	await t.other("baker", "There's a bun, if you want one. You needn't eat it on your own.")
	await t.note("While you were at the docks, somebody came round by the river. Marla had held the bakery door. She had used a rolling pin.")
	var best: Array = ["baker"]
	for g: String in GATES:
		var top := ""
		for who: String in posts().get(g, []):
			var f := _friend(who)
			if top == "" or (not f.is_empty() and f[1] == PLACE[g].need and _friend(top)[1] != PLACE[g].need): top = who
		if top != "": best.append(top)
	await t.other("reeve_face", "There ought to be a statue. There's always been room for one. Who should it be?")
	var pick := await t.ask(best.map(func(w: String) -> String: return "%s, who held %s." % [DB.NPCS[w].name, "the bakery" if w == "baker" else PLACE[GATES[best.find(w) - 1]].name]) + ["The cake."])
	Game.flags["statue"] = best[pick] if pick < best.size() else "cake"
	Game.flags["statue_for"] = (["the bakery", "the north road", "the farm road", "the docks"][pick]) if pick < best.size() else ""
	Quest.finish("demand")
	Game.world.refresh_conditions()
	await t.other("reeve_face", "Good. I'll pay for it. I've got twenty-one years of wages in here, and I've only ever bought cake.")
	await t.note("Somebody coughs. It is a gentleman in grey, who has been standing beside you for as long as you can remember.")
	await t.other("quill_desk", "I am so sorry. That is the end of the list. I believe that this is his copy of the... no. Oh dear. Please forget that I gave you that.")
	await t.item("page_seven", "It is page seven of something: twelve sums, in very neat ink. When you look up, he has gone.")
	await t.other("reeve_face", "He'll send the rest, won't he? The gentleman. He always collects.")
	await t.me("Then I'd better go and see him first.")
