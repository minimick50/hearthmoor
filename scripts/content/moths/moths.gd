extends Pack
## What goes on after dark. Moths come out all over the world at lamplight, and there is a market on the moor that nobody has ever seen by day.
## At first light there is dew to gather. Where the Moths Go is the quest that leads there.

const Riddles := preload("res://scripts/content/moths/riddles.gd")
## Where the market stands: north of the forest road.
const X0 := 32
const Z0 := 27
const START := Vector2i(71, 71)
const DOOR := Vector2i(39, 37)
## What Mother Dimity wants for things, in moth dust.
const WARES := [["star_bun", 2], ["moon_slippers", 45], ["moon_hood", 60], ["hand_lantern", 70], ["moon_skirt", 95], ["moon_shirt", 120], ["moth_cloak", 160], ["pet_moth", 600]]
const STALLS := [["mo_stall_silk", 1, 2], ["mo_stall_light", 5, 1], ["mo_stall_bun", 9, 2]]

const PREY_IDS := ["moth_pale", "moth_lamp", "moth_moon", "moth_velvet"]

func _init() -> void: id = "moths"
static func open_now() -> bool: return Hours.night() and (Quest.stage("moths") >= 3)
static func moths_about() -> bool: return Hours.night()

func tables() -> Dictionary:
	var about := func() -> bool: return moths_about()
	var market := func() -> bool: return open_now()
	var npcs := {
		"mo_jory": {"name": "Silas Sconce", "examine": "He lights the lamps at dusk. By morning they're all out, and he takes it personally.", "model": "human", "look": "mo_jory", "options": ["Talk-to"]},
		"mo_dimity": {"name": "Mother Dimity", "examine": "She may be wearing a fur collar. It may be looking at you.", "model": "human", "look": "mo_dimity", "options": ["Talk-to", "Trade"], "if": market},
		"mo_sibbe": {"name": "Sibbe", "examine": "She can see into the future, but only about twenty minutes of it, and mostly the weather.", "model": "human", "look": "mo_sibbe", "options": ["Talk-to"], "if": market},
		"mo_cuthbert": {"name": "Cuthbert Maybe", "examine": "He's sitting on a barrel, and he knows something you don't.", "model": "human", "look": "mo_cuthbert", "options": ["Talk-to"], "if": market},
		"mo_baker": {"name": "Night baker", "examine": "He bakes for whoever is still up. He hasn't seen a breakfast in years.", "model": "human", "look": "mo_baker", "options": ["Talk-to"], "if": market},
		"mo_buyer": {"name": "Somebody in a hood", "examine": "They'd rather you didn't.", "model": "human", "look": "mo_buyer", "options": ["Talk-to"], "if": market},
		"mo_guide": {"name": "A very bright moth", "examine": "It has Silas's lamplight in it. It would like to be somewhere else.", "model": "butterfly", "tint": {"body": "#ffcf5a", "wing": "#ffe9a0"}, "scale": 1.5, "float": true, "options": []}}
	for m: Array in [["moth_pale", "Pale moth", "It's the exact colour of not being noticed.", "#d8d0e8", "#f4efff", 1.0], ["moth_lamp", "Lantern moth", "It's been in somebody's window, and has brought some of it away.", "#c98a3a", "#ffd27a", 1.15], ["moth_moon", "Moon moth", "As big as a dinner plate, and nearly as shiny.", "#6a8ac8", "#c8e4ff", 1.35], ["moth_velvet", "Old velvet", "Nobody knows how old it is. It has moths.", "#5a2f6a", "#b48ae0", 1.6]]:
		npcs[m[0]] = {"name": m[1], "examine": m[2], "model": "butterfly", "tint": {"body": m[3], "wing": m[4]}, "scale": m[5], "respawn": 25, "float": true, "options": ["Catch"], "if": about}
	return {
		"NPCS": npcs,
		"LOOKS": {
			"mo_jory": _look("#d8a078", "#8a4a2a", "#4a5a7a", "#3a3440", "#f6bd55", ["hair_crop", "moust", "vest", "sleeves", "trousers", "boots"]),
			"mo_dimity": _look("#c98a60", "#d8d4cc", "#574271", "#2f2a58", "#e8d8ff", ["hair_bun", "bodice", "sleeves_wide", "skirt", "cape", "necklace", "shoes"], "#8a7ac0"),
			"mo_sibbe": _look("#8a5a3a", "#2a1f18", "#8a3a6a", "#4a2a5a", "#ffcf5a", ["hood", "robe", "sleeves_wide", "skirt", "necklace", "shoes"], "#4a2a5a"),
			"mo_cuthbert": _look("#e0b898", "#c9a23a", "#5f7a4a", "#4a4438", "#e0c070", ["wizhat", "goatee", "jerkin", "sleeves", "trousers", "boots"], "#3b3568"),
			"mo_baker": _look("#b07850", "#2a1f18", "#d8d0c0", "#4a4438", "#f1e7d8", ["cook_hat", "beard", "shirt", "sleeves", "apron", "trousers", "shoes"]),
			"mo_buyer": _look("#8a5a3a", "#2a1f18", "#3a3440", "#2a2430", "#6a5488", ["hood", "robe", "sleeves_wide", "skirt", "cape", "boots"], "#2f2a58")},
		"PREY": {"moth_pale": {"trap": "", "level": 5, "xp": 22.0, "loot": [["moth_dust", 1, 2]], "shake": true}, "moth_lamp": {"trap": "", "level": 28, "xp": 52.0, "loot": [["moth_dust", 2, 4]], "shake": true},
			"moth_moon": {"trap": "", "level": 48, "xp": 84.0, "loot": [["moth_dust", 4, 6]], "shake": true}, "moth_velvet": {"trap": "", "level": 68, "xp": 128.0, "loot": [["moth_dust", 7, 10]], "shake": true}},
		"OBJECTS": {
			"mo_sign": {"name": "Sign", "model": "mo_sign", "opt": ["Read"], "ex": "Somebody has gone to some trouble over it.", "h": 1.6},
			"mo_stall_silk": {"name": "Moonsilk stall", "model": "mo_stall_silk", "opt": ["Look-at"], "ex": "Everything on it is the colour of ten past two in the morning.", "size": [2, 1], "h": 2.3, "gate": true, "if": market},
			"mo_stall_light": {"name": "Stall of lights", "model": "mo_stall_light", "opt": ["Look-at"], "ex": "Forty jars of other people's evenings.", "size": [2, 1], "h": 2.3, "gate": true, "if": market},
			"mo_stall_bun": {"name": "Bun stall", "model": "mo_stall_bun", "opt": ["Look-at"], "ex": "They're always hot. Don't ask what time he started.", "size": [2, 1], "h": 2.3, "gate": true, "if": market},
			"mo_tent": {"name": "Fortune tent", "model": "mo_tent", "opt": ["Look-at"], "ex": "It's bigger on the outside.", "size": [2, 2], "h": 2.6, "gate": true, "if": market},
			"mo_barrel": {"name": "Barrel", "model": "mo_barrel", "opt": ["Look-at"], "ex": "It is Cuthbert's. He has a card that says so.", "h": 1.1, "gate": true, "if": market},
			"mo_strings": {"name": "Lights", "model": "mo_strings", "opt": [], "ex": "", "h": 0.1, "free": true, "if": market},
			"mo_dew": {"name": "Dewy grass", "model": "mo_dew", "opt": ["Gather"], "ex": "It'll be gone by breakfast.", "h": 0.5, "free": true, "if": func() -> bool: return Hours.dawn()}},
		"QUESTS": {"moths": {"giver": "mo_jory", "name": "Where the Moths Go", "points": 1, "region": "Hearthmoor", "level": "Easy", "length": "Short", "start": "Talk to Silas Sconce, at the south-east corner of the square in Hearthmoor.",
			"needs": {"skills": {"hunter": 5}},
			"stages": {1: "Somebody is stealing the lamplight in Hearthmoor. It's dark enough to catch them at it between lamplight and the hour before dawn. I need a flower on a stick, and a moth. Any moth.", 2: "Silas is going to let the brightest moth go, and I'm going to follow it and see where it takes the light. It has to be night, and I mustn't lose sight of it.",
				3: "There's a market on the moor, north of the forest road, that's only there at night. I should talk to Mother Dimity, who seems to be in charge.", 4: "Mother Dimity says that Silas can have his lamplight back, if somebody answers one of Cuthbert's riddles.", 5: "I have Silas's lamplight in a jar. I should take it back to him."},
			"rewards": {"xp": {"hunter": 900, "firemaking": 400}, "items": [["moth_dust", 40]], "text": ["The Moth Market, every night, on the moor north of the forest road"]}}},
		"TRACKS": {"moths": ["Ten Past Two in the Morning", "The Moth Market."]},
		"COLLECTION": {"After Dark": ["moon_hood", "moon_shirt", "moon_skirt", "moon_slippers", "moth_cloak", "hand_lantern", "morning_dew"]}}

static func _look(skin: String, hair: String, shirt: String, legs: String, trim: String, parts: Array, head := "#f1e7d8") -> Dictionary:
	return {"head": head, "cape": head, "skin": skin, "hair": hair, "shirt": shirt, "legs": legs, "feet": "#2a2018", "trim": trim, "show": [], "parts": parts}

func gifts() -> Array: return ["moth_jar", "morning_dew", "moth_dust"] + WARES.map(func(q: Array) -> String: return q[0])

func build_late(m: MapData) -> void:
	# A bare place in the trees, with nothing in it at all.
	var here := Rect2i(X0, Z0, 13, 11)
	m.objects = m.objects.filter(func(o: Dictionary) -> bool: return not here.has_point(Vector2i(o.x, o.z)) or not o.id in World.TREE_SHADE)
	for k: String in m.decor: m.decor[k] = m.decor[k].filter(func(d: Array) -> bool: return not here.has_point(Vector2i(int(d[0]), int(d[1]))))
	for z in range(here.position.y, here.end.y): for x in range(here.position.x, here.end.x):
		m.blocked[m.idx(x, z)] = 0
		m.taken[m.idx(x, z)] = 1
		m.flat[m.idx(x, z)] = 1
	m.blob(X0 + 6.5, Z0 + 5.5, 5.6, 4.4, MapData.T.DARKGRASS)
	for o: Dictionary in m.objects: if here.has_point(Vector2i(o.x, o.z)): push_error("the Moth Market stands on %s" % o)
	for s: Array in STALLS: m.obj(s[0], X0 + s[1], Z0 + s[2])
	m.obj("mo_tent", X0 + 10, Z0 + 6)
	m.obj("mo_barrel", X0 + 2, Z0 + 7)
	m.obj("mo_strings", X0 + 6, Z0 + 5)
	m.obj("mo_sign", X0 + 5, Z0 + 10)
	m.npc("mo_dimity", X0 + 2, Z0 + 1, 0)
	m.npc("mo_baker", X0 + 9, Z0 + 1, 0)
	m.npc("mo_sibbe", X0 + 9, Z0 + 7, 0)
	m.npc("mo_cuthbert", X0 + 3, Z0 + 7, 0)
	m.npc("mo_buyer", X0 + 7, Z0 + 3, 1)
	m.npc("mo_buyer", X0 + 5, Z0 + 6, 2)
	m.npc("mo_jory", START.x, START.y, 1)
	var clear: Callable = preload("res://scripts/content/vale/rows.gd").clear
	var put := func(what: String, l: Array, wander: int) -> void:
		for a: Array in l: var at: Vector2i = clear.call(m, a[0], a[1]); m.npc(what, at.x, at.y, wander)
	put.call("moth_pale", [[84, 64], [88, 72], [58, 86], [42, 88], [40, 62], [36, 50], [70, 92], [90, 44], [36, 40]], 6)
	put.call("moth_lamp", [[36, 26], [46, 30], [28, 40], [26, 28], [22, 52], [40, 24]], 6)
	put.call("moth_moon", [[26, 44], [18, 40], [16, 60], [12, 50]], 6)
	put.call("moth_velvet", [[10, 34], [14, 26], [20, 22]], 6)
	for a: Array in [[84, 70], [88, 62], [86, 78], [46, 92], [40, 86], [34, 82], [56, 88], [76, 88], [44, 64], [38, 56]]:
		var at: Vector2i = clear.call(m, a[0], a[1])
		m.obj("mo_dew", at.x, at.y)
	m.icons.append(["quest", START.x, START.y, "moths"])
	m.labels.append(["The Moth Market", X0 + 6, Z0 + 5])

# ---------------------------------------------------------------- the hours
var _was := -1
var _bright: Dictionary = {}
func started() -> void: _was = -1; _end_chase()
func tick() -> void:
	var k := (2 if Hours.night() else (1 if Hours.dawn() else 0)) + (10 if open_now() else 0)
	if k != _was:
		var first := _was < 0
		_was = k
		Game.world.refresh_conditions()
		_light(open_now())
		if not first and Game.hud.main.playing and not Game.world.in_depths:
			if k == 12: Game.say("It's dark enough for the Moth Market. It'll be there until just before dawn.", Color("#2050a0"))
			elif k % 10 == 1: Game.say("The grass is wet. There's dew to be had, for an hour or so.", Color("#2050a0"))
	if Game.ticks % 3 == 0:
		for n in Game.world.npcs: if n.awake and n.model != null and (n.id.begins_with("moth_") or n.id == "mo_guide") and not _bright.has(n.model.get_instance_id()): _glow(n)
	Game.world.strike_up("moths", open_now() and not Game.world.in_depths and Game.player.dist(Vector2i(X0 + 6, Z0 + 5)) < 13)
	_hand_light()
	if _moth != null: _chase()

## Their wings shine by themselves.
func _glow(n: Npc) -> void:
	_bright[n.model.get_instance_id()] = true
	if _bright.size() > 60: _bright.clear()
	for mat: String in n.def.tint: for s: Array in n.model.surfaces.get(mat, []): s[0].set_surface_override_material(s[1], Models.tinted(Color(n.def.tint[mat]), true))

func _light(on: bool) -> void:
	var at := Game.world.map.world_pos(X0 + 6.5, Z0 + 5.5)
	Game.world.set_fire("market", at + Vector3(0, 3.2, 0), [0, 10.0, 1.5, "#ffd08a"] if on else [])
	Game.world.set_fire("market_w", at + Vector3(-4.5, 2.2, -2.5), [0, 6.5, 1.2, "#c9a8ff"] if on else [])
	Game.world.set_fire("market_e", at + Vector3(4.5, 2.2, 1.0), [0, 6.5, 1.2, "#ffb060"] if on else [])

## The hand lantern is a real light, and goes where the player goes.
var _hand: OmniLight3D
func _hand_light() -> void:
	var on: bool = Game.equip.has("shield") and Game.equip.shield.id == "hand_lantern" and (Game.world.dark > 0.25 or Game.world.in_depths)
	if not is_instance_valid(_hand):
		if not on or DisplayServer.get_name() == "headless": return
		_hand = OmniLight3D.new()
		_hand.light_color = Color("#ffcf8a"); _hand.light_specular = 0.0; _hand.omni_range = 7.5; _hand.omni_attenuation = 1.1
		_hand.position = Vector3(0.3, 1.5, 0.4)
		Game.player.add_child(_hand)
	_hand.visible = on
	_hand.light_energy = 1.5 * (1.0 if Game.world.in_depths else Game.world.dark)

# ---------------------------------------------------------------- following the light
var _moth: Npc = null
var _way: Array[Vector2i] = []
func _end_chase() -> void:
	if is_instance_valid(_moth) and Game.world != null and Game.world.npcs.has(_moth): Game.world.remove_npc(_moth)
	_moth = null

func _let_go() -> void:
	_end_chase()
	_way = Game.world.find_path(START, DOOR)
	if _way.is_empty(): return
	_moth = Game.world._add_npc("mo_guide", _way[0], 0)
	_moth.temp = true
	_moth.scripted = true
	_moth.wake(Game.world.surface)

func _chase() -> void:
	if not is_instance_valid(_moth): _moth = null; return
	var d: int = _moth.dist(Game.player.tile)
	if d > 26 or Game.world.in_depths or not Hours.night():
		Game.say("You've lost it. Silas will have another one by now.", Color("#7f0000"))
		_end_chase(); return
	if d > 7: return
	if _way.is_empty():
		_end_chase()
		Quest.to("moths", 3)
		_was = -1
		tick()
		Game.world.burst(Game.world.map.world_pos(X0 + 6.5, Z0 + 5.5) + Vector3(0, 2.5, 0), Color("#ffe39a"), 40)
		Game.say("The moth goes between two trees. Then there are lights, and there's a market.", Color("#7f0000"))
		return
	_moth.travel([_way.pop_front()] as Array[Vector2i])

# ---------------------------------------------------------------- things to use
func act(o: WorldObject, opt: String) -> bool:
	if not o.id.begins_with("mo_"): return false
	Game.player.face_target = o
	match opt:
		"Read": Game.say("THERE IS NOTHING HERE. (Signed) The Management." if not open_now() else "OPEN. (Signed) The Management.")
		"Gather":
			if not Game.has("vial"): Game.say("You need an empty vial to put it in."); return true
			Game.player.start("bend", 3, func() -> bool:
				if o.depleted or not o.visible or not Game.remove_item("vial"): return false
				Game.give("morning_dew")
				Game.add_xp("herblore", 8.0 + Game.lvl("herblore") * 0.9)
				Game.add_xp("farming", 4.0 + Game.lvl("farming") * 0.5)
				Game.note("dew")
				Sfx.play("drink", 0.4)
				o.deplete(150)
				o.visible = false
				Game.world.watch(o)
				Game.say("You shake the grass into the vial. It takes some time, and your knees are wet.")
				return false)
		_: Game.say(o.def.examine)
	return true

func npc_act(n: Npc, opt: String) -> bool:
	if n.id == "mo_dimity" and opt == "Trade": _shop(); return true
	return false

func item_options(item: String) -> Array: return ["Drink"] if item == "morning_dew" else []
func item_act(item: String, slot: int, opt: String) -> bool:
	if item != "morning_dew" or opt != "Drink": return false
	Game.inv[slot] = {"id": "vial", "qty": 1}
	Game.inv_changed.emit()
	Game.energy = 100.0
	Game.restore_prayer(8.0 + Game.lvl("prayer") * 0.2)
	Game.player.model.play("drink", 1.0)
	Sfx.play("drink")
	Game.say("It tastes of first thing in the morning. You could run for miles.")
	Game.stats_changed.emit()
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if item != "morning_dew" or not e is WorldObject or e.id != "patch": return false
	var rows: Array = Farming.bed(e.data.pid).rows.filter(func(r: Dictionary) -> bool: return not r.is_empty() and not Farming.ripe(r))
	if rows.is_empty(): Game.say("It would be wasted on that."); return true
	if rows.all(func(r: Dictionary) -> bool: return r.get("dewed", false)): Game.say("It's had some already. It's glowing slightly."); return true
	Game.remove_item("morning_dew")
	Game.give("vial")
	for r: Dictionary in rows: if not r.get("dewed", false): r.at = float(r.at) - Farming.takes(r) / 3.0; r["dewed"] = true
	Game.player.model.play("plant", 1.0)
	Sfx.play("drink", 0.5)
	(e as WorldObject).refresh_patch()
	Game.say("They look up. Then they're taller.")
	return true

func _shop() -> void:
	Game.hud.pick("You have %d pinches of moth dust." % Game.count("moth_dust"), WARES.map(func(q: Array) -> String: return "%s: %d" % [DB.item_name(q[0]), q[1]]), func(i: int) -> void: buy(i))
static func buy(i: int) -> bool:
	var q: Array = WARES[i]
	if Game.count("moth_dust") < int(q[1]): Game.say("That's %d. You have %d. Dust is dust." % [q[1], Game.count("moth_dust")]); return false
	if not Game.can_hold(q[0]) : Game.no_room(); return false
	Game.remove_item("moth_dust", int(q[1]))
	Game.give(q[0])
	Game.say("Mother Dimity counts the dust twice, breathes in some of it, and hands over %s." % Ui.an(Count.thing(q[0])))
	Sfx.play("coins", 0.6)
	return true

# ---------------------------------------------------------------- talk
func talk(t: Talk, who: String, _opt: String) -> bool:
	match who:
		"mo_jory": await _jory(t)
		"mo_dimity": await _dimity(t)
		"mo_sibbe": await _sibbe(t)
		"mo_cuthbert": await _cuthbert(t)
		"mo_baker": await t.npc(["Star bun? They're two pinches. Dimity takes the money, I just do the stars.", "I start when everybody else stops. It's peaceful. It's me and the owls and whatever that is.", "Never seen a breakfast. I hear good things."].pick_random())
		"mo_buyer": await t.npc(["You haven't seen me.", "I'm somebody's aunt. Leave it at that.", "Is that a REAL moon moth? Don't answer. How much?", "By day I'm a magistrate."].pick_random())
		_: return false
	return true

func _jory(t: Talk) -> void:
	match Quest.stage("moths"):
		0:
			await t.npc("Forty lamps. I light every one of them, every night. And every morning they're out, and there's still OIL in them.")
			await t.me("Perhaps it's the wind.")
			await t.npc("It's not the wind. I've met the wind. Something's taking the light, and leaving the lamp. That's not weather. That's a CRIME.")
			if Game.lvl("hunter") < 5: await t.npc("I'd want somebody with a bit of Coaxing. Level 5, say. Somebody a moth would sit on."); return
			if await Quest.offer(t, "moths", "I'll look into it.", "Have you tried bigger lamps?"):
				await t.npc("Wait until it's properly dark. There's moths all over the moor. Catch one, any one, and let's see what it's got on it. You'll want a flower on a stick. Sable sells them, at Sable's Camp.")
				if Hearth.has("clock"): await t.npc("If you can't wait for dark, there's always the clock tower. It makes the time go. I've never understood how.")
		1:
			if not Game.has("moth_dust"): await t.npc("Any luck? They come out at lamplight. You catch them, and you have a look at what comes off."); return
			await t.me("I caught one. It had this all over it.")
			await t.npc("That's not dust. Hold it up. ...That's MINE. That's off the post by Left Luggage. I'd know it anywhere, it's got a bit of a flicker.")
			await t.npc("The MOTHS. They're carrying it off, a pinch at a time. But where TO? Nobody steals forty lamps of light to keep it at home.")
			await t.npc("I've got one here in my hat. A big one. It's stuffed itself. I'll let it go, and you go after it. Stay close, or it'll wander off, or you will.")
			Quest.to("moths", 2)
			await _start_chase(t)
		2: await _start_chase(t)
		3: await t.npc("A MARKET? With STALLS? Who's in charge of it? You go back there and find out who's in charge.")
		4: await t.npc("Riddles, is it? I don't like riddles. I like things that say what they are. LAMP. POST.")
		5:
			if not Game.has("moth_jar"): Game.give("moth_jar")
			await t.me("Here's your lamplight. She says she never stole it. She bought it off the moths.")
			await t.npc("She... from the... Well, who's going to arrest a moth? That's the trouble with this town. No proper procedure.")
			await t.npc("Look at it, though. Forty nights in a jar, and still warm. I'll put it in the one outside the chapel. That one's never been right.")
			Game.remove_item("moth_jar")
			Quest.finish("moths")
			await t.npc("She gave you some of that dust, did she? Go on, spend it. I shan't look. I'll be up a ladder.")
		_: await t.npc(["They still take some. I leave the end one on for them now. It's only manners.", "Forty lamps. Thirty-nine and a tip.", "You look tired. You've been to that market again."].pick_random())

func _start_chase(t: Talk) -> void:
	if not Hours.night(): await t.npc("It won't go anywhere in daylight. It thinks it's asleep. Come back when it's dark."); return
	await t.npc("Ready? It'll wait for you, a bit. Off you go, you big fluffy thief.")
	_let_go()

func _dimity(t: Talk) -> void:
	match Quest.stage("moths"):
		3:
			await t.npc("Well now. You're not a moth.")
			await t.me("You're stealing the lamplight from Hearthmoor!")
			await t.npc("I've never stolen anything in my life. I BUY it. From the moths. A fair price, too: I let them sit near it. Where they get it is between you and them.")
			await t.me("It's Silas's. He lights forty lamps a night.")
			await t.npc("Forty! I'd wondered why it all had the same flicker. ...He does them all himself, does he? With a ladder?" if not Quest.done("keeping") else "Forty! I'd wondered. You know, we once had a whole town's fire in here, in one jar. Kept it for eighty years. It went home by itself, a little while ago, and I can't think why.")
			await t.npc("I'll tell you what. He can have a jar of it back, on the house. But this is a market, and there's a way of doing things. Go and answer one of Cuthbert's riddles. Nobody leaves here without being made to feel a bit foolish.")
			Quest.to("moths", 4)
		4: await t.npc("Cuthbert's on the barrel. He's harmless. It's the riddles you want to watch.")
		5: await t.npc("Go on, take it to him. Don't shake it.")
		_:
			if await t.ask(["What have you got?", "Just looking."]) == 0: _shop()
			else: await t.npc("Look all you like. It's all look, this stuff. That's what it's made of.")

func _cuthbert(t: Talk) -> void:
	var on_quest := Quest.at("moths", 4)
	if not on_quest and Hearth.used("riddles"): await t.npc("Three a night. After that they start answering back."); return
	var n := int(Game.flags.get("mo_riddle", 0))
	var right := 0
	var ask_n := 1 if on_quest else 3
	if on_quest: await t.npc("A customer! It's one riddle. Take your time. I've got until dawn, and so has everybody else.")
	else: await t.npc("Three riddles, and there's dust in it. Eight pinches for every one you get. I got it off a moth who couldn't do the one about the candle.")
	while ask_n > 0:
		var q: Array = Riddles.ALL[n % Riddles.ALL.size()]
		n += 1
		var l: Array = [q[1], q[2], q[3]]
		l.shuffle()
		await t.npc(q[0])
		var pick := await t.ask(l)
		if l[clampi(pick, 0, 2)] == q[1]:
			right += 1
			ask_n -= 1
			await t.npc(["...Yes. Yes, it is.", "You've heard that one.", "Hmph. Correct.", "Oh, WELL done. No, really. I'm not sulking."].pick_random())
		else:
			await t.npc("No! It's %s! Ha! %s" % [String(q[1]).left(1).to_lower() + String(q[1]).substr(1), "Have another. I've got hundreds." if on_quest else "Think about it. No, think about it."])
			if not on_quest: ask_n -= 1
	Game.flags["mo_riddle"] = n
	if on_quest:
		await t.npc("There. You look foolish enough. Here's your jar. Mind, it's lively.")
		Game.give("moth_jar")
		Quest.to("moths", 5)
		return
	Hearth.use("riddles")
	if right > 0: Game.give("moth_dust", right * 8)
	Game.note("riddle", "", right)
	await t.npc(["None! NONE! Oh, that's cheered me up.", "One. That's the usual.", "Two. You're somebody's clever cousin.", "All three. I'm going to need a bigger barrel."][right])

func _sibbe(t: Talk) -> void:
	await t.npc("Sit. Give me your hand. No, the other one. That one's got fish on it.")
	var l: Array = Weather.ahead(4)
	if l.is_empty(): await t.npc("I see... nothing. There's no sky where you're thinking of."); return
	await t.npc("I see the next twenty minutes. First it's going to be %s. Then %s. After that, %s, and then %s." % l.map(func(k: String) -> String: return Weather.KINDS[k][0].to_lower() if k != "fair" else "perfectly nice"))
	await t.npc(["And you'll meet somebody tall, or you'll stand near somebody short.", "You're going to put your hand in your satchel and find something you'd forgotten.", "Something large is going to fall over, and it'll be your fault.", "You'll have a decision to make, about a door.", "Beware of the goose. That's not the future, that's just good advice."].pick_random())

func gaffer() -> Array: return [["moths", "I went out for a walk last night, and there was a market. I bought a bun. This morning there was no market, but I've still got half the bun."]]
func shots(t: Node) -> void: await load("res://scripts/content/moths/checks.gd").shots(t, self)
func test(t: Node) -> void: await load("res://scripts/content/moths/checks.gd").run(t, self)
