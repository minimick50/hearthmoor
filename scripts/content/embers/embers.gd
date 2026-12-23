extends Pack
## Carrying Coals: a pot of embers from the Hearth, to be got to another town before it goes out. How the fires grow is in scripts/core/embers.gd.

const SAYS := {
	"tallow": ["We've candles all the way up that thing, and not one of them ever warmed anybody. This does.", "I sold my cart and I came and sat down. Best thing I ever did.", "It smells of somewhere else. I like it."],
	"kettle": ["Steam's all very well. You can't LOOK at steam.", "I came out to complain about it, and that was a week ago.", "My knees have never been so happy."],
	"sands": ["People say, why would you want a fire in a desert? They've never been here at night.", "In the day I'd have you arrested. Now, budge up.", "My grandmother says that this is how it used to be. She says that about everything."],
	"roof": ["I can feel my ears! Both of them!", "The snowman doesn't come this side any more. We wave.", "It's a proper fire, this. The other one's a monk's."],
	"verge": ["The damp's gone out of my left sock. The left one!", "Something out there is watching us. I think it's cold.", "This is it. This is where the camp should have been all along."]}
const Tales := preload("res://scripts/content/tales/tales.gd")
const FOLK := [["hair_bun", "bodice", "sleeves", "skirt", "shoes"], ["hair_side", "beard", "vest", "sleeves", "trousers", "boots"], ["hair_crop", "tunic", "sleeves_short", "forearms", "trousers", "shoes"]]
const CLOTHES := {"tallow": ["#6a4a7a", "#8a7a5a", "#4a5a7a"], "kettle": ["#9a5a3a", "#5a6a6a", "#b08a4a"], "sands": ["#d8b04a", "#2f8f94", "#c8603a"], "roof": ["#7a8ab0", "#a8433a", "#5a4a6a"], "verge": ["#5f7a4a", "#a8804a", "#7a5a3a"]}
const SKINS := ["#e0b898", "#8a5a3a", "#c98a60"]
const HAIR := ["#8a4a2a", "#2a1f18", "#d8d4cc"]

func _init() -> void: id = "embers"

func tables() -> Dictionary:
	var npcs := {}
	var looks := {}
	var things := {}
	for t: String in Embers.TOWNS:
		var q: Dictionary = Embers.TOWNS[t]
		things["em_stone_" + t] = {"name": "Cold hearthstone", "model": "em_cold", "opt": ["Look-at"], "ex": "Every town had one, once.", "size": [2, 2], "h": 1.0}
		things["em_lights_" + t] = {"name": "Lanterns", "model": q.strings, "opt": [], "ex": "", "size": [2, 2], "h": 0.1, "free": true, "if": func() -> bool: return Embers.step(t) >= 2}
		things["em_soup_" + t] = {"name": "Pot of soup", "model": "em_soup", "opt": ["Eat", "Look-at"], "ex": "Everybody puts something in, and nobody asks what.", "size": [2, 1], "h": 1.2, "station": "", "free": true, "if": func() -> bool: return Embers.step(t) >= 2}
		things[q.thing[0]] = {"name": q.thing[2], "model": q.thing[0], "opt": [q.thing[3], "Look-at"], "ex": "They built it themselves. They would like you to notice.", "size": [2, 2], "h": 2.4, "free": true, "if": func() -> bool: return Embers.proud(t)}
		for i in 3:
			var k := "em_folk_%s_%d" % [t, i]
			npcs[k] = {"name": "Somebody from %s" % q.name, "examine": "They only came out to see what the light was.", "model": "human", "look": k, "options": ["Talk-to"], "if": func() -> bool: return Embers.step(t) >= 2 and Hours.real() >= 0.52 and Hours.real() < 0.96}
			looks[k] = {"skin": SKINS[(i + t.length()) % 3], "hair": HAIR[i], "shirt": CLOTHES[t][i], "legs": Color(CLOTHES[t][(i + 1) % 3]).darkened(0.35).to_html(false).insert(0, "#"), "feet": "#2a2018", "trim": "#e0c070", "show": [], "parts": FOLK[i]}
	return {"NPCS": npcs, "LOOKS": looks, "OBJECTS": things,
		"QUESTS": {"coals": {"giver": "ha_wilf", "name": "Carrying Coals", "points": 2, "region": "Hearthmoor", "level": "Medium", "length": "Medium", "start": "Talk to Wilf Tallow, by the Hearth, once it has grown to a good fire.",
			"needs": {"quests": ["keeping"]},
			"stages": {1: "Wilf wants the other towns to have fires too. I can take a pot of embers from the Hearth and carry it to the cold hearthstone in Tallowgate, Kettlebeck, Tamarisk, Eaveswick or Camp Nearly. It lasts a quarter of an hour, less in the rain, and it will not survive a teleport."},
			"rewards": {"xp": {"firemaking": 2500, "agility": 1500}, "items": [["coins", 2500]], "text": ["Fires in other towns, which grow on what you do in their lands"]}}},
		"COLLECTION": {}}

func gifts() -> Array: return ["ember_pot"]

func build_late(m: MapData) -> void:
	for t: String in Embers.TOWNS:
		var q: Dictionary = Embers.TOWNS[t]
		var a: Vector2i = q.at
		m.obj("em_stone_" + t, a.x, a.y, 0, {"town": t})
		m.obj("em_lights_" + t, a.x, a.y, 0, {"town": t})
		m.obj("em_soup_" + t, q.soup.x, q.soup.y, 0, {"town": t})
		m.obj(q.thing[0], q.thing[1].x, q.thing[1].y, 0, {"town": t})
		var spots := [a + Vector2i(0, -1), a + Vector2i(-1, 1), a + Vector2i(2, 0)]
		for i in 3: m.npc("em_folk_%s_%d" % [t, i], spots[i].x, spots[i].y, 0)

# ---------------------------------------------------------------- what stands where
func _thing(oid: String) -> WorldObject:
	for o in Game.world.objects: if o.id == oid: return o
	return null
func stone(t: String) -> WorldObject: return _thing("em_stone_" + t)

func started() -> void: dress()

func dress() -> void:
	var w: World = Game.world
	if w == null: return
	w.refresh_conditions()
	for t: String in Embers.TOWNS:
		var o := stone(t)
		if o == null: continue
		# The lanterns lie on the same tiles, and are only there to be looked at.
		for j in 2: for i in 2: w.object_tiles[o.tile + Vector2i(i, j)] = o
		var gone := Tales.cold(t)
		var s := 0 if not Embers.lit(t) or gone else (3 if Embers.proud(t) else Embers.step(t))
		o.set_model("em_cold" if s == 0 else "em_%d" % s)
		o.pick_height = 0.9 if s == 0 else 1.6
		o.def.name = "Cold hearthstone" if s == 0 else "%s's fire" % Embers.TOWNS[t].name
		o.def.examine = "Every town had one, once." if s == 0 else "It came from Hearthmoor in a pot. It has settled in."
		o.def.options = (["Light", "Look-at"] if Game.has("ember_pot") or gone else ["Look-at"]) if s == 0 else ["Sit-by", "Look-at"] + (["Follow-the-smoke"] if s == 3 else [])
		w.set_fire("em_" + t, o.position + Vector3(0, 1.2, 0), [0, 5.0 + s * 1.8, 1.3 + s * 0.35, "#ff9a4a"] if s > 0 else [])
		w.set_fire("em_l_" + t, o.position + Vector3(0, 2.9, 0), [0, 8.0, 0.9, "#ffc878"] if s >= 2 else [])
		for q: Array in [["em_soup_" + t, Embers.step(t) >= 2], [Embers.TOWNS[t].thing[0], Embers.proud(t)]]:
			var u := _thing(q[0])
			if u == null: continue
			for j in u.size.y: for i in u.size.x:
				var at := u.tile + Vector2i(i, j)
				w.object_tiles[at] = u
				if w.is_blocked(at) != q[1]:
					w.set_open(at, not q[1])
					if q[1] and Game.player.tile == at: Game.player.teleport(o.tile + Vector2i(0, 2))
	# The Hearth itself has one more thing to offer when there is somewhere for the smoke to go.
	var home := Packs.named("hearth")
	if home != null: home.call("_flame")

var _told := 0
func tick() -> void:
	if not Game.flags.has("ember"): return
	if not Game.has("ember_pot"): Game.flags.erase("ember"); dress(); return
	var wet: bool = Weather.now() in ["rain", "storm"] and not Weather.roofed()
	var was := Embers.left()
	Game.flags["ember"] = was - DB.TICK * (2.5 if wet else 1.0)
	var now := Embers.left()
	if wet and Game.ticks % 60 == 0: Game.say("The rain hisses in the pot. It will not last long at this.", Color("#2050a0"))
	for m: int in [600, 300, 120, 60]: if was > m and now <= m: Game.say("The ember has about %s left in it." % ("a minute" if m == 60 else "%d minutes" % (m / 60)), Color("#2050a0"))
	if now <= 0.0: Embers.out("There is a small sigh from the pot."); dress()

func noted(kind: String, _what: String, _n: int) -> void:
	if kind == "teleport" and Game.has("ember_pot"): Embers.out("Everything goes sideways, and a cold wind blows through the pot."); dress()

# ---------------------------------------------------------------- using things
func act(o: WorldObject, opt: String) -> bool:
	if not o.id.begins_with("em_"): return false
	var t: String = o.data.town
	var p: Player = Game.player
	p.face_target = o
	match opt:
		"Light": _light(t)
		"Sit-by":
			p.start("sit", 3, func() -> bool:
				Game.energy = minf(100.0, Game.energy + 20.0)
				Game.heal(1)
				return Game.energy < 100.0 or Game.hp < Game.max_hp())
			HearthView.open_far()
		"Follow-the-smoke": smoke(t)
		"Eat":
			if Hearth.used("soup"): Game.say("You have had some today. There are other people, you know."); return true
			Hearth.use("soup")
			p.model.play("eat", 1.4); Sfx.play("eat")
			Game.heal(maxi(20, Game.max_hp() / 2))
			Game.energy = 100.0
			Game.say("It is mostly turnip, and it is wonderful.")
			Game.stats_changed.emit()
		"Look-at":
			Game.say(o.def.examine)
			if o.id.begins_with("em_stone") and Embers.count() > 0: HearthView.open_far()
		_:
			var th: Array = Embers.TOWNS[t].thing
			if opt != th[3]: return false
			if Hearth.used("proud_" + t): Game.say("Once a day is enough. Let somebody else have a go."); return true
			Hearth.use("proud_" + t)
			p.model.play("climb" if opt == "Climb-up" else "use", 1.6)
			Game.say(th[5])
			Game.add_xp(th[4], 60.0 + Game.lvl(th[4]) * 40.0)
			Sfx.play("prayer", 0.5)
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if item != "ember_pot" or not e is WorldObject or not e.id.begins_with("em_stone_"): return false
	_light(e.data.town)
	return true

func _light(t: String) -> void:
	if Tales.cold(t): Packs.named("tales").call("kindle", t); return
	if Embers.lit(t): Game.say("It is lit. It is doing very well."); return
	if not Game.has("ember_pot"): Game.say("You need embers from the Hearth in Hearthmoor. Ask Wilf Tallow."); return
	Game.player.start("light", 3, func() -> bool:
		if not Game.remove_item("ember_pot"): return false
		Game.flags.erase("ember")
		Embers.all()[t] = 0.0
		Game.world.burst(stone(t).position + Vector3(0, 0.8, 0), Color("#ffb050"), 36)
		Sfx.play("fire")
		Sfx.jingle("task_done")
		Game.note("ember", t)
		Hearth.told("They've got a fire in %s now, I hear. OUR fire. You carried it all that way in a POT?" % Embers.TOWNS[t].name, 20.0)
		Game.say("It catches. %s has a fire again. It will grow on whatever you do in this land." % Embers.TOWNS[t].name, Color("#7f0000"))
		if Quest.at("coals", 1): Quest.finish("coals")
		else:
			Game.add_xp("firemaking", 800.0 + Game.lvl("firemaking") * 40.0)
			Game.give("coins", 2500)
		if Embers.count() == Embers.TOWNS.size(): Game.say("That is all of them. From high enough up, you could see one from the next.", Color("#7f0000"))
		dress()
		return false)

## From one proud fire to another, or home.
func smoke(from: String) -> void:
	if Game.player.under_attack_by != null: Game.say("You cannot settle to it, with that going on."); return
	var l: Array = Embers.TOWNS.keys().filter(func(t: String) -> bool: return t != from and Embers.proud(t))
	if from != "": l.push_front("")
	if l.is_empty(): return
	Game.hud.choose("The smoke goes up, and leans. Which way will you follow it?", l.map(func(t: String) -> String: return "Home to Hearthmoor" if t == "" else Embers.TOWNS[t].name) + ["Stay here"], func(i: int) -> void:
		if i >= l.size(): return
		if Game.has("ember_pot"): Embers.out("You step into the smoke, and the pot sneezes.")
		await Scene.fade_out(0.5)
		Game.player.teleport(Vector2i(63, 64) if l[i] == "" else (Embers.TOWNS[l[i]].at as Vector2i) + Vector2i(0, 2))
		Sfx.play("teleport", 0.5)
		await Scene.fade_in(0.7)
		Game.say("You come out of the smoke somewhere else, smelling of both."))

# ---------------------------------------------------------------- talk
func talk(t: Talk, who: String, _opt: String) -> bool:
	if who.begins_with("em_folk_"): await t.npc(SAYS[who.get_slice("_", 2)].pick_random()); return true
	if who == "ha_wilf" and Hearth.lit(): return await _wilf(t)
	return false

## Wilf has more to say once the Hearth is doing well. Returns false to leave the rest to the Hearth.
func _wilf(t: Talk) -> bool:
	if Hearth.owed() > 0 or Hearth.step() < 4: return false
	match Quest.stage("coals"):
		0:
			await t.npc("I've been thinking. That's new, for me. I'd a lot of time to do it in before, and nothing to do it with.")
			await t.npc("There used to be one of these in every town. A stone, in the middle, with a fire on it. Tallowgate, Kettlebeck, all the way out to the desert. They all went out. They've still got the stones. They keep bins on them.")
			await t.me("And you want them lit again.")
			await t.npc("I want one of them lit from THIS one. It'd be... it'd be like having relations.")
			if await Quest.offer(t, "coals", "I'll carry it.", "It sounds hot."):
				await t.npc("Good. It's an ember, in a pot, in ash. It'll last you a quarter of an hour, if you're quick and it's dry. Don't you go teleporting with it. My gran tried that. It blew clean out, and so did she.")
				_give()
			return true
		1:
			if Game.has("ember_pot"): await t.npc("What are you doing HERE? It's going out! GO!")
			else:
				await t.npc("Went out, did it? They do that. Here. There's plenty.")
				_give()
			return true
	if Embers.count() < Embers.TOWNS.size() and not Game.has("ember_pot"):
		var i := await t.ask(["I'll take another ember.", "Something else."])
		if i == 0:
			await t.npc("Mind your fingers. Which one's it for? No, don't tell me. I'll look for the smoke.")
			_give()
			return true
	return false

func _give() -> void:
	if Game.free_slots() == 0: Game.say("You need a free hand for the pot."); return
	Game.give("ember_pot")
	Game.flags["ember"] = Embers.LASTS
	Game.say("A pot of embers. It has a quarter of an hour in it. Tallowgate is the nearest.", Color("#7f0000"))
	dress()

func gaffer() -> Array: return [["coals", "My sister in Tallowgate writes that they've a fire now, and that it leans towards us. I said, it's the wind. She said, it's homesick."]]
## For pictures: every fire as far along as this.
func show_all(warm: float) -> void:
	for t: String in Embers.TOWNS: Embers.all()[t] = warm
	dress()
func shots(_t: Node) -> void: pass
func test(t: Node) -> void: await load("res://scripts/content/embers/checks.gd").run(t, self)
