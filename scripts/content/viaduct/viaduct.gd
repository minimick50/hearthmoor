extends Pack
## The Viaduct: a bridge that was given up thirty-one years ago, with the sea in the middle of it. The player builds it, one arch at a time, and
## then it is really there, and leads from the Kettle Hills to the Laurels. After that the weather gets at it, for ever.
const X0 := 262
const Z0 := 206
const ARCHES := 8
const DECK := 1.1
## What one arch takes, and what one repair takes.
const NEEDS := {"vd_block": 20, "vd_lime": 8, "vd_beam": 6}
const PATCH := {"vd_block": 6, "vd_lime": 3, "vd_beam": 2}
const WORDS := {"vd_block": "block", "vd_lime": "bag of mortar", "vd_beam": "beam"}
const CRACK_EVERY := 900.0
const SAYS := ["Left a bit!", "That's never level.", "It was level yesterday.", "Mind your feet, they're mine.", "Is it tea?", "My grandad worked on this. He said it'd be done by spring.", "Hold that. No, THAT."]

func _init() -> void: id = "viaduct"

func tables() -> Dictionary:
	var things := {
		"vd_face": {"name": "Quarry face", "model": "limestone_block", "opt": ["Cut", "Look-at"], "ex": "Good stone. It comes out square, if you ask it properly.", "h": 1.8},
		"vd_kiln": {"name": "Lime kiln", "model": "kiln_lit", "opt": ["Burn", "Look-at"], "ex": "Stone goes in the top, mortar comes out of the bottom, and nobody asks what happens in the middle.", "h": 2.4},
		"vd_trestle": {"name": "Carpenter's trestle", "model": "workbench", "opt": ["Shape", "Look-at"], "ex": "It has been sawn nearly through in four places.", "h": 1.2},
		"vd_mark": {"name": "Mason's bench", "model": "tr_bench", "opt": ["Carve", "Look-at"], "ex": "For keystones. The rune goes underneath, where only the bridge can read it.", "h": 1.4},
		"vd_sign": {"name": "Works notice", "model": "notice_board", "opt": ["Read"], "ex": "OPENING IN THE SPRING, it says. The year has been changed thirty-one times.", "h": 1.8},
		"vd_arch": {"name": "Unbuilt arch", "model": "vd_stub", "opt": ["Build", "Look-at"], "ex": "There is a good deal of sea in it.", "size": [3, 2], "h": 1.0}}
	return {
		"NPCS": {
			"vd_isolde": {"name": "Isolde Marl", "examine": "She has a pencil behind each ear, and a third one that she cannot find.", "model": "human", "look": "vd_isolde", "options": ["Talk-to"]},
			"vd_edmund": {"name": "Edmund Marl", "examine": "He has been looking at the other side for a very long time.", "model": "human", "look": "vd_edmund", "options": ["Talk-to"]},
			"vd_hand": {"name": "Bridge hand", "examine": "Paid by the arch. Has not been paid.", "model": "human", "look": "vd_hand", "options": ["Talk-to"]}},
		"LOOKS": {
			"vd_isolde": {"skin": "#b07850", "hair": "#b8b4ac", "shirt": "#5a6a7a", "legs": "#4a4038", "feet": "#2a2018", "trim": "#e0c070", "show": [], "parts": ["hair_bun", "jerkin", "sleeves", "trousers", "boots"]},
			"vd_edmund": {"skin": "#e0b898", "hair": "#d8d4cc", "shirt": "#7a5a6a", "legs": "#4a4038", "feet": "#2a2018", "trim": "#e0c070", "show": [], "parts": ["hair_side", "beard_long", "jerkin", "sleeves", "trousers", "boots"]},
			"vd_hand": {"skin": "#8a5a3a", "hair": "#2a1f18", "shirt": "#a87a3a", "legs": "#4a4438", "feet": "#2a231c", "trim": "#d8d0b8", "show": [], "parts": ["hair_crop", "tunic", "sleeves", "gauntlets", "trousers", "boots"], "variants": [{"shirt": "#6a7a4a"}, {"shirt": "#a87a3a", "skin": "#d8a880", "hair": "#6a4a2a"}, {"shirt": "#7a4a4a"}]}},
		"OBJECTS": things,
		"QUESTS": {"arches": {"giver": "vd_isolde", "name": "Half a Bridge", "points": 3, "region": "The Kettle Hills", "level": "Hard", "length": "Long", "start": "Talk to Isolde Marl, on the east coast of the Kettle Hills.", "icon": "vd_key",
			"needs": {"skills": {"construction": 60, "mining": 60, "firemaking": 60, "agility": 50, "runecraft": 50, "prayer": 50}},
			"stages": {1: "Isolde Marl needs eight arches built across the sea. Each one takes 20 cut blocks, 8 bags of mortar, 6 beams and a keystone, and then somebody has to say a few words over it. The quarry face, the kiln, the trestle and the mason's bench are all on the shore. Her people will do some of it.", 2: "The bridge is finished. Somebody is standing at the other end of it. I should walk across, and find out who.", 3: "It is Isolde's husband, Edmund. They started from both ends, thirty-one years ago, and fell out over where the middle was. I should tell Isolde that he says that it is where she said."},
			"rewards": {"xp": {"construction": 18000, "mining": 8000, "firemaking": 8000, "prayer": 6000}, "items": [["vd_level", 1]], "text": ["A bridge from the Kettle Hills to the Laurels, which you built"]}}},
		"COLLECTION": {"The Viaduct": ["vd_level"]},
		"DIARIES": {"viaduct": {"name": "The Viaduct", "giver": "vd_isolde", "tiers": {
			"easy": {"tasks": [["vd_e1", "Read the works notice", {"do": ["read", "vd_sign"]}]], "rewards": {"items": [["advice_2", 1], ["coins", 3000]]}},
			"medium": {"tasks": [["vd_m1", "Finish an arch", {"do": ["arch", ""]}], ["vd_m2", "Cut 50 blocks", {"do": ["vdblock", ""], "n": 50}]], "rewards": {"items": [["advice_2", 2], ["coins", 20000]]}},
			"hard": {"tasks": [["vd_h1", "Finish Half a Bridge", {"do": ["quest", "arches"]}], ["vd_h2", "Mend the bridge 10 times", {"do": ["vdmend", ""], "n": 10}]], "rewards": {"items": [["advice_2", 8], ["coins", 120000]]}},
			"elite": {"tasks": [["vd_x1", "Mend the bridge 60 times", {"do": ["vdmend", ""], "n": 60}]], "rewards": {"items": [["advice_2", 20], ["coins", 500000]]}}}}}}

func gifts() -> Array: return ["vd_block", "vd_lime", "vd_beam", "vd_key", "vd_level"]

func build_late(m: MapData) -> void:
	# Two tiles of ramp, the arches, and two more of ramp.
	var last := X0 + ARCHES * 3 + 3
	for z in [Z0, Z0 + 1]:
		for x in range(X0, last + 1):
			m.ground[m.idx(x, z)] = MapData.T.DOCK
			m.decks[m.idx(x, z)] = [DECK, DECK]
		m.decks[m.idx(X0, z)] = [0.1, 0.6]
		m.decks[m.idx(X0 + 1, z)] = [0.6, DECK]
		m.decks[m.idx(last - 1, z)] = [DECK, 0.6]
		m.decks[m.idx(last, z)] = [0.6, 0.1]
	m.put("vd_ramp", X0 + 1.0, Z0 + 1.0, 0, 1, 0)
	m.put("vd_ramp", last, Z0 + 1.0, 180, 1, 0)
	for k in ARCHES: m.obj("vd_arch", X0 + 2 + k * 3, Z0, 0, {"k": k})
	var clear: Callable = preload("res://scripts/content/vale/rows.gd").clear
	for a: Array in [["vd_face", 255, 200], ["vd_kiln", 258, 200], ["vd_trestle", 254, 209], ["vd_mark", 257, 211], ["vd_sign", 259, 204]]:
		var at: Vector2i = clear.call(m, a[1], a[2])
		m.obj(a[0], at.x, at.y)
	var i: Vector2i = clear.call(m, 260, 209)
	m.npc("vd_isolde", i.x, i.y, 1)
	for a: Array in [[256, 204], [257, 208], [253, 205]]: var h: Vector2i = clear.call(m, a[0], a[1]); m.npc("vd_hand", h.x, h.y, 3)
	var e: Vector2i = clear.call(m, 291, 207)
	m.npc("vd_edmund", e.x, e.y, 0)
	m.labels.append(["The Viaduct", 275, 207])
	m.icons.append(["quest", i.x, i.y, "arches"])

# ---------------------------------------------------------------- what has been built
func all() -> Dictionary:
	if not Game.flags.has("vd"): Game.flags["vd"] = {"k": 0, "n": {}, "crack": {}, "at": Game.clock}
	return Game.flags.vd
func built() -> int: return int(all().k)
func cracked(k: int) -> bool: return all().crack.has(str(k))
func wants(k: int) -> Dictionary:
	if k < built(): return PATCH if cracked(k) else {}
	return NEEDS if k == built() else {}
func have(k: int) -> Dictionary: return all().crack[str(k)] if cracked(k) else all().n
func short(k: int, item: String) -> int: return maxi(0, int(wants(k).get(item, 0)) - int(have(k).get(item, 0)))
func ready_for_key(k: int) -> bool: return k == built() and WORDS.keys().all(func(i: String) -> bool: return short(k, i) == 0)

func started() -> void:
	for o in Game.world.objects: if o.id == "vd_arch": _look(o)

func _look(o: WorldObject) -> void:
	var k := int(o.data.k)
	var up := k < built()
	var bad := cracked(k)
	for j in 2: for i in 3: Game.world.set_open(o.tile + Vector2i(i, j), up)
	o.set_model(("vd_crack" if bad else "vd_done") if up else ("vd_frame" if k == built() and not all().n.is_empty() else "vd_stub"))
	o.def.name = ("Cracked arch" if bad else "Arch") if up else "Unbuilt arch"
	o.def.examine = ("Something large sat on it, or the sea did." if bad else "You built that. It is holding up a good deal of nothing.") if up else "There is a good deal of sea in it."
	o.def.options = (["Mend", "Look-at"] if bad else []) if up else ["Build", "Look-at"]
	if not up and ready_for_key(k): o.def.options = ["Say-a-few-words" if int(all().n.get("vd_key", 0)) > 0 else "Set-keystone", "Look-at"]
func _arch(k: int) -> WorldObject:
	for o in Game.world.objects: if o.id == "vd_arch" and int(o.data.k) == k: return o
	return null

func _near() -> bool:
	var t: Vector2i = Game.player.tile
	return t.x > X0 - 18 and t.x < X0 + 40 and absi(t.y - Z0) < 20

func tick() -> void:
	if Game.ticks % 50 != 0: return
	var a := all()
	# The weather gets at a finished bridge.
	if built() >= ARCHES and Game.clock - float(a.at) > CRACK_EVERY:
		a.at = Game.clock
		if a.crack.size() < 3:
			var l := range(ARCHES).filter(func(k: int) -> bool: return not cracked(k))
			var k: int = l.pick_random()
			a.crack[str(k)] = {}
			_look(_arch(k))
			if _near(): Game.say("There is a noise like a very large plate. One of the arches has cracked.", Color("#7f0000"))
	# The others do a bit, while there is somebody to see them do it.
	if not Quest.at("arches", 1) or not _near() or built() >= ARCHES: return
	var l := WORDS.keys().filter(func(i: String) -> bool: return short(built(), i) > 0)
	if l.is_empty(): return
	_add(built(), l.pick_random(), 1)
	for n in Game.world.npcs: if n.id == "vd_hand" and n.awake and randf() < 0.3: n.say(SAYS.pick_random(), 3.0); break

func _add(k: int, item: String, n: int) -> void:
	var h := have(k)
	h[item] = int(h.get(item, 0)) + n
	_look(_arch(k))

func _tell(k: int) -> String:
	var l: Array = []
	for i: String in WORDS: if short(k, i) > 0: l.append("%d %s%s" % [short(k, i), WORDS[i].replace("bag of mortar", "bags of mortar") if short(k, i) != 1 else WORDS[i], "s" if short(k, i) != 1 and i != "vd_lime" else ""])
	return ", ".join(l)

# ---------------------------------------------------------------- the work
func act(o: WorldObject, opt: String) -> bool:
	if not o.id.begins_with("vd_"): return false
	if opt == "Look-at" and o.id != "vd_arch": Game.say(o.def.examine); return true
	if o.id != "vd_sign" and o.id != "vd_arch" and not Quest.started("arches"): Game.say("Isolde Marl is watching you. You had better ask first."); return true
	var p: Player = Game.player
	p.face_target = o
	match o.id:
		"vd_sign":
			Game.note("read", "vd_sign")
			Game.say("THE VIADUCT. Arches finished: %d of %d. %s" % [built(), ARCHES, "OPENING IN THE SPRING." if built() < ARCHES else ("Arches wanting a mason: %d." % all().crack.size() if not all().crack.is_empty() else "OPEN. (Somebody has underlined it.)")])
		"vd_face": _cut()
		"vd_kiln": _burn()
		"vd_trestle": _shape()
		"vd_mark": _carve()
		"vd_arch": _build(o, opt)
	return true

func _cut() -> void:
	var pick := Game.best_tool("pickaxe", "mining")
	if pick < 0: Game.say("You need a pickaxe."); return
	if not Actions.need("mining", 60, "cut stone for a bridge"): return
	if Game.free_slots() == 0: Game.say("You cannot carry any more."); return
	Game.player.model.hold(DB.TOOLS[pick] + "_pickaxe", "")
	Game.player.start("mine", 3, func() -> bool:
		if Game.free_slots() == 0: Game.say("You cannot carry any more."); return Actions._end_gather()
		Sfx.play("mine", 0.6)
		if randf() < clampf((Game.cur("mining") + pick * 8 + 25) / 250.0, 0.1, 0.9):
			Game.add_item("vd_block")
			Game.add_xp("mining", 60.0 + Game.lvl("mining") * 0.7)
			Game.note("vdblock")
		return true)

func _burn() -> void:
	if not Actions.need("firemaking", 60, "work a lime kiln"): return
	Game.player.start("bend", 4, func() -> bool:
		var log := ""
		for l: String in DB.LOGS: if Game.has(l) and Game.lvl("firemaking") >= int(DB.LOGS[l][0]) and (log == "" or float(DB.LOGS[l][1]) > float(DB.LOGS[log][1])): log = l
		if log == "": Game.say("You need logs for it. Any logs. It is not proud."); return false
		Game.remove_item(log)
		Game.add_item("vd_lime")
		Game.add_xp("firemaking", 20.0 + float(DB.LOGS[log][1]) * 1.1)
		Game.note("light", log)
		Sfx.play("fire", 0.5)
		return true)

func _shape() -> void:
	if not Actions.need("construction", 60, "shape a beam"): return
	if not Game.has_tool("saw"): Game.say("You need a saw."); return
	Game.player.start("saw", 4, func() -> bool:
		var plank := ""
		for w: String in ["normal", "oak", "willow", "maple", "yew", "elder", "larch"]: if Game.has(w + "_plank") and plank == "": plank = w + "_plank"
		if plank == "": Game.say("You need planks. Any planks. It is all going to be under a road."); return false
		Game.remove_item(plank)
		Game.add_item("vd_beam")
		Game.add_xp("construction", 20.0 + Game.lvl("construction") * 0.4)
		Sfx.play("saw", 0.6)
		return true)

func _carve() -> void:
	if not Actions.need("runecraft", 50, "carve a keystone"): return
	if Game.has("vd_key"): Game.say("One is enough. There is only ever one middle."); return
	if not Game.has("vd_block") or Game.count("earth_rune") < 20: Game.say("A keystone takes one cut block and 20 earth runes."); return
	Game.player.start("craft", 5, func() -> bool:
		if not Game.has("vd_block") or not Game.remove_item("earth_rune", 20): return false
		Game.remove_item("vd_block")
		Game.add_item("vd_key")
		Game.add_xp("runecraft", 700.0 + Game.lvl("runecraft") * 16.0)
		Game.say("The rune goes in upside down, and glows once, and goes to sleep.")
		Sfx.play("magic", 0.5)
		return false)

func _build(o: WorldObject, opt: String) -> void:
	var k := int(o.data.k)
	if opt == "Look-at":
		Game.say(o.def.examine + ("" if wants(k).is_empty() else (" It still needs %s." % _tell(k) if _tell(k) != "" else (" It is waiting for its keystone." if int(have(k).get("vd_key", 0)) == 0 else " It is waiting for somebody to say something."))))
		return
	if not Quest.started("arches"): Game.say("You had better ask Isolde Marl first."); return
	if k > built(): Game.say("One at a time. The arch before it has nothing to lean on yet."); return
	match opt:
		"Set-keystone":
			if not Game.has("vd_key"): Game.say("You need a keystone. The mason's bench is on the shore."); return
			Game.player.start("smith", 4, func() -> bool:
				if not Game.remove_item("vd_key"): return false
				_add(k, "vd_key", 1)
				Game.add_xp("construction", 400.0 + Game.lvl("construction") * 8.0)
				Sfx.play("smith")
				Game.say("It drops in with a sound like a door closing in another house. The whole arch leans on it, and stops worrying.")
				return false)
		"Say-a-few-words":
			if not Actions.need("prayer", 50, "bless a bridge"): return
			Game.player.start("pray", 5, func() -> bool:
				if k != built(): return false
				Game.add_xp("prayer", 900.0 + Game.lvl("prayer") * 22.0)
				Game.player.say(["Stay up.", "You are a bridge now.", "Mind how you go.", "Hold on to the one behind."][k % 4], 4.0)
				_finish(k)
				return false)
		_: _place(k)

## Puts in whatever the player is carrying that is still wanted. It is done from the scaffolding, which moves.
func _place(k: int) -> void:
	if not WORDS.keys().any(func(i: String) -> bool: return short(k, i) > 0 and Game.has(i)): Game.say("It still needs %s." % _tell(k)); return
	Game.player.start("smith", 2, func() -> bool:
		for i: String in WORDS:
			if short(k, i) <= 0 or not Game.has(i): continue
			var steady := Game.has("vd_level")
			if not steady and randf() > clampf(0.72 + Game.lvl("agility") * 0.0035, 0.0, 0.99):
				Game.say("The scaffolding moves. You do not, quite.")
				Game.player.hurt(randi_range(1, 4))
				return true
			if steady and randf() < 0.15: Game.say("Dead level, first time. There was enough left over for another.")
			else: Game.remove_item(i)
			_add(k, i, 1)
			Game.add_xp("construction", 55.0 + Game.lvl("construction") * 0.9)
			Game.add_xp("agility", 30.0 + Game.lvl("agility") * 0.5)
			Sfx.play("smith", 0.5)
			if cracked(k) and _tell(k) == "": _mended(k); return false
			return true
		if _tell(k) == "": Game.say("That is all the stone. It is ready for its keystone.")
		return false)

func _finish(k: int) -> void:
	var a := all()
	a.k = k + 1
	a.n = {}
	a.at = Game.clock
	_look(_arch(k))
	if k + 1 < ARCHES: _look(_arch(k + 1))
	Game.note("arch")
	Sfx.jingle("task_done")
	Game.world.burst(_arch(k).position + Vector3(0, 1.0, 0), Color("#ffe8b0"), 30)
	Game.say("Arch %d of %d is finished. You can walk on it." % [k + 1, ARCHES], Color("#7f0000"))
	if k + 1 == ARCHES: Quest.to("arches", 2); Game.world.refresh_conditions()

func _mended(k: int) -> void:
	all().crack.erase(str(k))
	_look(_arch(k))
	Game.add_xp("construction", 1200.0 + Game.lvl("construction") * 26.0)
	Game.give("coins", 1200)
	Game.note("vdmend")
	Sfx.jingle("task_done")
	Game.say("The arch is sound again. Isolde has left you 1,200 coins on the parapet, under a stone.", Color("#7f0000"))

# ---------------------------------------------------------------- talk
func talk(t: Talk, who: String, _opt: String) -> bool:
	match who:
		"vd_isolde": await _isolde(t)
		"vd_edmund": await _edmund(t)
		"vd_hand": await t.npc(SAYS.pick_random())
		_: return false
	return true

func _isolde(t: Talk) -> void:
	match Quest.stage("arches"):
		0:
			await t.npc("It's a bridge. I'll thank you not to say anything else about it.")
			await t.me("There's a lot of sea in it.")
			await t.npc("There's a lot of sea in it AT THE MOMENT. It was going to be the wonder of the coast. Two crews, one from each side, meeting in the middle.")
			await t.npc("Then there was a disagreement, and the other crew went home, and that was thirty-one years ago. I've got three men, a kiln and a very good pencil. What I haven't got is anybody who can do the work.")
			if await Quest.offer(t, "arches", "I'll build your bridge.", "It looks finished to me."):
				await t.npc("Eight arches. Stone from the face, mortar from the kiln, beams from the trestle. Bring logs and planks, and a saw. When it's all in, carve a keystone at the bench. That wants twenty earth runes.")
				await t.npc("And then you say something to it. Doesn't matter what. A bridge that's never been spoken to doesn't know what it's for.")
		1: await t.npc("%d of eight. This one wants %s. My lot will do some of it, if you stand where they can see you." % [built(), _tell(built()) if _tell(built()) != "" else "its keystone, or a kind word"])
		2: await t.npc("It's up. It's... there's somebody at the other end. I can't see who from here. I don't want to know who. Go and see who.")
		3:
			await t.me("It's Edmund. He says that the middle was where you said it was.")
			await t.npc("...He said that? In those words?")
			await t.me("He said \"tell her it's where she said\". And then he asked if you still had the blue teapot.")
			await t.npc("I've got the LID.")
			await t.npc("Thirty-one years. He can carry his own bag across. Here, this was going to be for the opening. It's his spirit level. I took it when I left.")
			await t.npc("It's been a bit to one side ever since. Keep it on you up there. You'll not slip, and you'll waste less.")
			Quest.finish("arches")
		_: await t.npc("He's over there again, measuring it. It's four inches out. We're neither of us going to mention it." if all().crack.is_empty() else "There's a crack in it. There's always a crack in it. %d wants doing. I'll pay, mind." % all().crack.size())

func _edmund(t: Talk) -> void:
	match Quest.stage("arches"):
		2:
			await t.npc("You're late. The spring, it said on the notice.")
			await t.me("Who are you?")
			await t.npc("Edmund Marl. I had the other crew. We were to meet in the middle, and she said that the middle was THERE, and I said that it was THERE.")
			await t.npc("There were eleven feet in it. And we'd been married for nine years.")
			await t.npc("I came back every spring to see if she'd got to it. I measured it, from here. I've had time. ...Tell her it's where she said. It was always where she said.")
			Quest.to("arches", 3)
		3: await t.npc("Well? Go on, before I think of something to add.")
		100: await t.npc("She's kept the lid. All this time. I've got the pot, you see.")
		_: await t.npc("There's a very good bridge going to be here. In the spring.")

func gaffer() -> Array: return [["arches", "I walked across that bridge of yours. I was going to go to the Laurels, but when I got to the middle it was so nice that I had my sandwich and came home."]]
func shots(t: Node) -> void: await load("res://scripts/content/viaduct/checks.gd").shots(t, self)
func test(t: Node) -> void: await load("res://scripts/content/viaduct/checks.gd").run(t, self)
