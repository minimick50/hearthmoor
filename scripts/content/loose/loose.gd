extends Pack
## Three loose ends: Good Bones (the player's house has somebody in it), Rhea's Last Contract, and Will and the Wisp.
const T := MapData.T
const UP := "Miss Finch's upstairs"
func _init() -> void: id = "loose"
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))

static func _look(skin: String, hair: String, shirt: String, legs: String, trim: String, parts: Array, more := {}) -> Dictionary:
	var d := {"skin": skin, "hair": hair, "shirt": shirt, "legs": legs, "trim": trim, "feet": "#2a231c", "show": [], "parts": parts}
	d.merge(more, true)
	return d

const TRACKS := [["track_1", 20, 60, "Three toes, and they point the wrong way. Whatever this is, it scratches backwards."], ["track_2", 104, 44, "The ground is still cold, and so are the prints. It was here before the sun was. The ogres slept through it, with the light on."], ["track_3", 55, 22, "Half a loaf. It has left the bread, and picked every seed off the crust."], ["track_4", 27, 50, "It came back. It always comes back. There is a tall oak here with a good view and, forty feet up, a pair of boots. They are Rhea's size."]]

func tables() -> Dictionary: return {
	"NPCS": {
		"adelaide": {"name": "Miss Adelaide Finch", "examine": "You can see the wallpaper through her. She does not think much of the wallpaper.", "model": "human", "look": "adelaide", "float": true, "options": ["Talk-to"], "if": func() -> bool: return House.tier("bed") > 0},
		"peck": {"name": "Sergeant Peck", "examine": "Three metres of chicken, and every inch of it on duty.", "model": "chicken", "scale": 4.6, "options": ["Talk-to", "Salute"], "called": true, "if": func() -> bool: return Quest.done("rhea") and flag("peck_home") == 1},
		"peck_farm": {"name": "Sergeant Peck", "examine": "Three metres of chicken. The goose has asked for a transfer.", "model": "chicken", "scale": 4.6, "options": ["Talk-to", "Salute"], "called": true, "if": func() -> bool: return Quest.done("rhea") and flag("peck_home") == 2},
		"will": {"name": "Will", "examine": "He is not lost. He is extremely found, and would like that to stop.", "model": "human", "look": "will", "options": ["Talk-to"], "if": func() -> bool: return Quest.stage("wisp") >= 3}},
	"LOOKS": {
		"adelaide": _look("#c8dce8", "#dfeaf0", "#9ab4c8", "#7f98ac", "#dfeaf0", ["hair_bun", "bodice", "sleeves", "skirt", "shoes"], {"build": {"head": [0.95, 0.98, 0.95]}}),
		"will": _look("#b8805a", "#3a2418", "#6a7a3a", "#4a3a2a", "#c8b070", ["hair_curly", "shirt", "vest", "sleeves", "trousers", "boots"], {"build": {"legL": [1, 0.85, 1], "legR": [1, 0.85, 1], "chest": [0.88, 0.95, 0.9]}})},
	"OBJECTS": {
		"crooked_shelf": {"name": "Crooked shelf", "model": "bookshelf", "opt": ["Level", "Look-at"], "ex": "Everything on it has gone to one end, for company.", "h": 1.9},
		"old_cases": {"name": "Old bookcase", "model": "bookshelf", "opt": ["Search", "Go-up"], "ex": "It was here when you bought the place.", "h": 1.9},
		"finch_portrait": {"name": "Portrait of a lady", "model": "painting", "opt": ["Straighten", "Look-at"], "ex": "It is looking at how you have hung it.", "h": 2.2},
		"finch_stairs": {"name": "Stairs down", "model": "stairs_down", "opt": ["Climb-down"], "ex": "Back to the parlour.", "h": 0.5},
		"trophy_wall": {"name": "Trophy wall", "model": "f_trophy_3", "opt": ["Bosses", "Collection"], "ex": "There is room for everybody that you have ever annoyed.", "h": 2.2},
		"beast_track": {"name": "Scratched ground", "model": "beast_track", "opt": ["Inspect"], "ex": "Something large has been unhappy with this bit of ground.", "h": 0.4, "free": true},
		"tall_oak": {"name": "Watching oak", "model": "tree_oak", "opt": ["Climb"], "ex": "There are boots in it.", "h": 3.4},
		"fog_edge": {"name": "Edge of the fog", "model": "lamp_post", "opt": ["Follow-lights"], "ex": "The boards stop here. The fog does not.", "h": 2.2},
		"will_tent": {"name": "Small tent", "model": "tent", "opt": ["Look-in"], "ex": "It smells of biscuits.", "h": 1.6},
		"abbey_lamp": {"name": "Abbey lamp", "model": "lamp_post", "opt": ["Light"], "ex": "Nobody has lit it for three hundred years. Nobody has needed to find the abbey.", "h": 2.6},
		"wisp_glow": {"name": "Wisp", "model": "wisp", "opt": ["Jar"], "ex": "It comes nearer when you are not trying.", "h": 1.2, "free": true}},
	"SPELLS": [{"id": "rootsnare", "name": "Rootsnare", "level": 48, "runes": {"earth_rune": 4, "nature_rune": 2}, "xp": 52.0, "type": "combat", "max": 6, "col": "#5a8a3a", "quest": "wisp", "hold": 5, "text": "Holds a monster still for three seconds."}],
	"QUESTS": {
		"bones": {"giver": "adelaide", "name": "Good Bones", "points": 2, "region": "Hearthmoor", "level": "Medium", "length": "Short", "start": "Build a bed in your own house, and see who turns up to complain about it.", "needs": {"skills": {"construction": 30}}, "icon": "maple_plank",
			"stages": {1: "My house has a ghost. Miss Adelaide Finch built it, and never finished it. First she wants the shelf in the parlour put level. It is four thumbs too low on the left. There are wedges of 1, 2, 5 and 8 thumbs, and one has to go under each side.", 2: "She boarded up a staircase and cannot remember which bookcase it is behind. It will be the one that has never needed dusting.", 3: "There is an upstairs. Her portrait hangs there, and it is crooked. I should put it straight.", 4: "The portrait is straight. I should see what she says."},
			"rewards": {"xp": {"construction": 3500}, "text": ["The upstairs of your house: a trophy wall, a greenhouse with two herb patches, and somewhere for your pets to walk about"]}},
		"rhea": {"giver": "slayer_master", "name": "Rhea's Last Contract", "points": 3, "region": "Hearthmoor", "level": "Hard", "length": "Medium", "start": "Talk to Captain Rhea.", "needs": {"quests": ["magpie"], "skills": {"slayer": 35}, "combat": 55}, "bring": ["wheat"], "icon": "bronze_sword",
			"stages": {1: "Captain Rhea has hunted the Beast of Greyoak for twenty years. Now her knee has gone, and it is my job. The trail goes from the middle of Greyoak to the ogre hills, then the Ashfields, then back to the north of Greyoak. I should look at the scratched ground in each place, in that order.", 2: "It scratches backwards. It is up before the sun. It leaves the bread and eats the seeds. There is a tall oak by the last tracks. I should lay the right bait, at the right time, and wait in it. Wheat grows at Millbrook.", 3: "The Beast of Greyoak is three metres tall. It is a chicken. It saluted. I should tell Captain Rhea."},
			"rewards": {"xp": {"slayer": 7000, "hunter": 3000}, "items": [["rhea_helm", 1]], "text": ["Rhea's helm: 15% more accurate and harder hits against your Lore assignment", "Up to two creatures that she will never send you after again"]}},
		"wisp": {"giver": "tam", "name": "Will and the Wisp", "points": 2, "region": "The Sallowfen", "level": "Medium", "length": "Medium", "start": "Talk to Tam Founder in Stiltwick. Bring the lantern with the light in it.", "needs": {"quests": ["gap", "charcoal"], "skills": {"magic": 42}}, "icon": "wisp_lantern",
			"stages": {1: "A boy called Will has been in the fog for four days. The light in my lantern gets excited when I say his name. I should take it to the edge of the fog, east of Stiltwick, and let it out.", 2: "Two more lights have joined it, and at every fork the three of them disagree. A light that is always wrong is as good as a map.", 3: "I have found Will. He has a tent, a week of biscuits and no intention of being found. I should talk to him.", 4: "It is the light that is lost, not Will. Home is the lamp by the drowned abbey, which has been out for three hundred years. I should light it.", 5: "The lamp is lit, and there is somebody in it. I should tell Will."},
			"rewards": {"xp": {"magic": 7000, "agility": 3000}, "text": ["Rootsnare, a spell that holds a monster still", "Wisps to catch in jars, from level 52 Trapping", "The lantern staff, from level 60 Handcraft"]}}},
	"COLLECTION": {"Loose ends": ["rhea_helm", "wisp_jar", "lantern_staff"]}}

func recipes() -> void:
	DB.recipe("crafting", 60, 260.0, {"wisp_jar": 6, "staff_fire": 1}, "lantern_staff", 1, "", ["chisel"], {"verb": "make", "event": "craft", "quest": "wisp"})

func gifts() -> Array: return ["rhea_helm", "wisp_jar", "wisp_lantern"]

func build(m: MapData) -> void:
	var u := m.cave(UP, 26, 18, "town", "mild")
	preload("res://scripts/content/finale/map.gd")._room(u, 2, 3, 22, 12, T.WOOD, [], [])
	u.rect(16, 4, 7, 10, T.TILES)
	u.rect(8, 7, 6, 4, T.CARPET)
	u.obj("finch_stairs", 3, 13)
	u.obj("finch_portrait", 11, 4)
	u.obj("trophy_wall", 6, 4)
	u.obj("patch", 18, 7, 0, {"pid": "attic_herb_1", "kind": "herb"})
	u.obj("patch", 21, 7, 0, {"pid": "attic_herb_2", "kind": "herb"})
	for a: Array in [["chair", 4.5, 4.6, 0], ["table", 8.6, 13.4, 0], ["bookshelf", 14.5, 3.7, 180], ["bed", 13.4, 12.8, 90]]: u.put(a[0], a[1], a[2], a[3], 1, 0, true)
	for a: Array in [[17.5, 12.5], [20.5, 12.5], [22.4, 10.5], [16.6, 4.6]]: u.put("planter", a[0], a[1], 0, 1, 0, true)
	for x in [5.0, 9.0, 13.5, 18.0, 21.0]: u.put("lit_window", x, 3.1, 0)

func build_late(m: MapData) -> void:
	m.obj("crooked_shelf", 73, 36); m.obj("old_cases", 69, 36, 1)
	m.npc("adelaide", 71, 37, 0)
	var clear := func(x: int, z: int) -> Vector2i: return preload("res://scripts/content/vale/rows.gd").clear(m, x, z)
	for r: Array in TRACKS: m.obj("beast_track", r[1], r[2], 0, {"track": r[0]})
	var oak: Vector2i = clear.call(29, 48)
	m.obj("tall_oak", oak.x, oak.y)
	m.npc("peck", 102, 46, 3); m.npc("peck_farm", 48, 90, 3)
	m.obj("fog_edge", 66, 300); m.obj("will_tent", 88, 357); m.npc("will", 90, 357, 1); m.obj("abbey_lamp", 27, 340)
	for a: Array in [[70, 312], [50, 306], [84, 296]]: m.obj("wisp_glow", a[0], a[1])

static func up() -> Vector2i:
	for z: Dictionary in Game.world.map.zones: if z.name == UP: return z.rect.position
	return Vector2i.ZERO

func arrivals() -> Array[Vector2i]: return [up() + Vector2i(4, 12)]

# ---------------------------------------------------------------- things to click
func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"crooked_shelf": _shelf(opt)
		"old_cases": _cases(opt)
		"finch_portrait": _portrait(opt)
		"finch_stairs": Game.hud.fade(); Game.player.teleport(Vector2i(70, 37))
		"trophy_wall":
			if opt == "Bosses": Packs.named("contracts").call("log_window")
			else: Game.hud.panels.journal = "log"; Game.hud.show_tab("quests"); Game.hud.panels.refresh_quests()
		"beast_track": _track(o)
		"tall_oak": _oak()
		"fog_edge": _fog()
		"will_tent": Game.say("Biscuits, a book about knots, and a great many earplugs.")
		"abbey_lamp": _lamp()
		"wisp_glow": _jar(o)
		"patch":
			if String(o.data.pid).begins_with("attic_") and not Quest.done("bones"): Game.say("There is a card in the soil. It says ASK FIRST. A.F."); return true
			return false
		_: return false
	return true

# ---- Good Bones
const WEDGES := [1, 2, 5, 8]
func _shelf(opt: String) -> void:
	if opt == "Look-at" or not Quest.at("bones", 1): Game.say("It is four thumbs lower on the left. A marble would be frightened of it." if not Quest.started("bones") or Quest.at("bones", 1) else "It is perfectly level. You are quietly proud of that."); return
	Game.hud.choose("Which wedge goes under the left?", WEDGES.map(func(w: int) -> String: return "The %d-thumb wedge." % w), func(a: int) -> void:
		var rest: Array = WEDGES.filter(func(w: int) -> bool: return w != WEDGES[a])
		Game.hud.choose("And under the right?", rest.map(func(w: int) -> String: return "The %d-thumb wedge." % w), func(b: int) -> void: wedge(WEDGES[a], rest[b])))

func wedge(left: int, right: int) -> void:
	if left - right == 4:
		Quest.to("bones", 2)
		Sfx.play("smith", 0.6)
		Game.say("You put down a marble. It stays where it is, and looks surprised.")
	else: Game.say("You put down a marble. It rolls off the %s end. Somewhere behind you, somebody who is not breathing sighs." % ("left" if left - right < 4 else "right"))

func _cases(opt: String) -> void:
	if Quest.stage("bones") >= 3:
		Game.hud.fade()
		Game.player.teleport(up() + Vector2i(4, 12))
		Game.world.region_check(true)
		return
	if opt == "Go-up": Game.say("Up what?"); return
	if not Quest.at("bones", 2): Game.say("Three old bookcases, side by side. You have been meaning to sort them out."); return
	Game.hud.choose("There are three of them, side by side.", ["The left one. The dust on it is as thick as a blanket.", "The middle one. There is no dust on it at all.", "The right one. Somebody has written HELLO in the dust."], func(i: int) -> void: pull(i))

func pull(i: int) -> void:
	if i != 1: Game.say("You pull. You get a face full of dust, and a book called Knots."); return
	Quest.to("bones", 3)
	Sfx.play("door")
	Game.say("No dust. There is a draught behind it that has been blowing for sixty years. You pull, and the whole thing swings out. There are stairs.", Color("#7f0000"))

var _tilt := 7
func _portrait(opt: String) -> void:
	if opt == "Look-at": Game.say("Miss Adelaide Finch, with a hammer. The painter has got the hammer exactly right."); return
	if not Quest.at("bones", 3): Game.say("It is straight. You would hear about it if it were not."); return
	Game.hud.choose("It leans %d degrees to the %s." % [absi(_tilt), "right" if _tilt > 0 else "left"], ["A bit to the left. (3)", "A lot to the left. (5)", "A bit to the right. (3)", "A lot to the right. (5)"], func(i: int) -> void: nudge([-3, -5, 3, 5][i]))

func nudge(d: int) -> void:
	_tilt = clampi(_tilt + d, -20, 20)
	if _tilt != 0: Game.say("It leans %d degrees to the %s now." % [absi(_tilt), "right" if _tilt > 0 else "left"]); return
	Quest.to("bones", 4)
	Sfx.jingle("task_done")
	Game.say("It hangs straight. The portrait has the look of somebody who will let you know if that changes.")

# ---- Rhea's Last Contract
func _track(o: WorldObject) -> void:
	var n := 0
	for i in TRACKS.size(): if TRACKS[i][0] == o.data.track: n = i
	if not Quest.at("rhea", 1): Game.say("Something has been scratching here. Something with opinions about soil." if not Quest.started("rhea") else TRACKS[n][3]); return
	var seen := flag("beast_seen")
	if n > seen: Game.say("There are tracks, but you do not know yet which way they are going. The trail is colder than this somewhere else."); return
	Game.say(TRACKS[n][3], Color("#5a3a1a"))
	if n < seen: return
	Game.flags["beast_seen"] = n + 1
	if n == TRACKS.size() - 1: Quest.to("rhea", 2)
	else: Sfx.jingle("task_done")

func _oak() -> void:
	if not Quest.at("rhea", 2): Game.say("It is a good tree for waiting in. You have nothing to wait for."); return
	Game.hud.choose("What do you leave at the bottom?", ["A joint of beef.", "A handful of wheat.", "A pot of honey.", "Yourself."], func(a: int) -> void:
		Game.hud.choose("And when do you want to be up there?", ["At noon.", "At midnight.", "Just before sunrise."], func(b: int) -> void: wait_up(a, b)))

func wait_up(bait: int, when: int) -> void:
	if bait == 1 and not Game.has("wheat"): Game.say("You have no wheat. Millbrook has fields of it."); return
	if bait != 1 or when != 2:
		Game.say(["You wait. A fox eats it, looks up at you, and says nothing.", "You wait. Nothing comes. Your leg goes to sleep, and does not invite you.", "You wait. Wasps.", "You wait. You are not very good bait. A boar sniffs you and goes home."][bait] if bait != 1 else "You wait. It has been and gone, or it has not been yet. The wheat is still there.")
		return
	Game.remove_item("wheat")
	Quest.to("rhea", 3)
	Game.world.mood = "night"
	Game.world.region_check()
	Game.hud.fade()
	var at := Game.player.tile + Vector2i(2, 1)
	var n := Game.world._add_npc("peck", at, 0)
	n.temp = true
	n.scripted = true
	n.face_target = Game.player
	Game.world._wake()
	Game.say("The dark is just starting to go grey. Something comes through the trees that is as tall as the trees.", Color("#7f0000"))
	Game.world.later(7, func() -> void:
		if is_instance_valid(n): n.say("...Buk.")
		Game.say("It is three metres tall. It is a chicken. There are three faded stripes on its wing. It looks up at you, puts its heels together, and salutes.", Color("#7f0000")))
	Game.world.later(18, func() -> void:
		Game.world.mood = ""
		Game.world.region_check()
		if is_instance_valid(n): Game.world.remove_npc(n))

# ---- Will and the Wisp
## Which way each fork really goes (0 left, 1 right). Blue is always wrong. Green is right, wrong, right, wrong. Gold is right until the last.
const FORKS := [1, 0, 0, 1]
const GREEN := [true, false, true, false]
const GOLD := [true, true, true, false]
const WAYS := ["left", "right"]
var _fork := 0

func _fog() -> void:
	if Quest.at("wisp", 1):
		if not Game.has("wisp_lantern"): Game.say("You need the lantern with the light in it. Nettie Thorn, in Greyoak, may know where it has got to."); return
		Quest.to("wisp", 2)
		Game.say("You open the lantern. The light goes round your head twice. Out in the fog a blue one comes on, and then a gold one. The first one was green all the time. You had never asked.", Color("#7f0000"))
	if not Quest.at("wisp", 2): Game.say("Fog, all the way up." if not Quest.done("wisp") else "The fog has a way through it now, if you know who to ask."); return
	_fork = 0
	_ask()

static func says(colour: String, fork: int) -> String:
	var right: bool = {"blue": false, "green": GREEN[fork], "gold": GOLD[fork]}[colour]
	return WAYS[FORKS[fork] if right else 1 - FORKS[fork]]

func _ask() -> void:
	Game.say("Fork %d. The blue light drifts %s. The green one goes %s. The gold one goes %s." % [_fork + 1, says("blue", _fork), says("green", _fork), says("gold", _fork)], Color("#2a3a6a"))
	Game.hud.choose("Blue goes %s. Green goes %s. Gold goes %s." % [says("blue", _fork), says("green", _fork), says("gold", _fork)], ["Go left.", "Go right.", "Go back."], func(i: int) -> void: if i < 2: step(i))

func step(way: int) -> void:
	if not Quest.at("wisp", 2): return
	if way != FORKS[_fork]:
		_fork = 0
		Game.say("The boards run out. You turn round, and you are where you started. The blue light looks extremely pleased with itself.")
		return
	_fork += 1
	if _fork < FORKS.size(): _ask(); return
	Quest.to("wisp", 3)
	Game.world.refresh_conditions()
	Game.hud.fade()
	Game.player.teleport(Vector2i(91, 357))
	Game.say("The fog thins. There is a small tent, and somebody in front of it with a biscuit half way to his mouth.", Color("#7f0000"))

func _lamp() -> void:
	if not Quest.at("wisp", 4): Game.say("It is cold, and has been for three hundred years." if Quest.stage("wisp") < 4 else "It is lit. If you wave, it goes a little brighter."); return
	Quest.to("wisp", 5)
	Game.remove_item("wisp_lantern")
	Sfx.jingle("new_place")
	Game.world.burst(Game.player.position + Vector3(0, 2.5, 0), Color("#8af0a0"), 40)
	Game.say("You hold up the lantern. The light looks at the lamp for a long moment. Then it goes in, and turns round once, and the whole abbey is green.", Color("#7f0000"))

func _jar(o: WorldObject) -> void:
	if not Quest.done("wisp"): Game.say("It keeps exactly as far away as it was."); return
	if not Actions.need("hunter", 52, "catch a wisp"): return
	if not Game.has("vial"): Game.say("You need an empty vial to put it in."); return
	var p: Player = Game.player
	if p.busy > 0: return
	p.busy = 3
	p.model.play("use", 1.5)
	Game.world.later(3, func() -> void:
		if o.depleted: return
		if randf() > clampf(0.5 + (Game.cur("hunter") - 52) * 0.012 + Knacks.percent("hunter") / 100.0, 0.3, 0.97): Game.say("It goes through the glass, and then back through it, to show you."); return
		if not Game.remove_item("vial"): return
		Game.give("wisp_jar")
		Game.add_xp("hunter", 160.0)
		Game.note("hunt", "wisp")
		Game.say("It climbs in by itself and looks out. You have the feeling that this was its idea.")
		o.depleted = true
		o.visible = false
		o.respawn = 40
		Game.world.watch(o))

# ---------------------------------------------------------------- conversations
func npc_act(n: Npc, opt: String) -> bool:
	if not n.id in ["peck", "peck_farm"] or opt != "Salute": return false
	n.play("attack", 0.8)
	n.say("Buk.")
	Game.player.model.play("cheer", 1.0)
	Game.say("Sergeant Peck returns the salute. It is a better one than yours.")
	return true

func talk(t: Talk, who: String, opt: String) -> bool:
	if opt == "Assignment": return false
	match who:
		"adelaide": await _finch(t); return true
		"will": await _will(t); return true
		"peck", "peck_farm":
			await t.npc("Buk.")
			await t.note("She looks you up and down, finds a loose thread, and eats it.")
			return true
		"tam": return await _tam(t)
		"slayer_master": return await _rhea(t)
	return false

func _finch(t: Talk) -> void:
	match Quest.stage("bones"):
		0:
			await t.npc("Who put that shelf up?")
			await t.me("I did.")
			await t.npc("With what? A grudge?")
			await t.me("You're a ghost.")
			await t.npc("I'm an architect. Miss Adelaide Finch. I built this house, and I died before the snagging. You're living in an unfinished sentence.")
			if await Quest.offer(t, "bones", "What needs doing?"): await t.npc("The shelf. It's four thumbs low on the left. I left you wedges, of one, two, five and eight. One under each side. Do the sum before you do the hammering.")
		1: await t.npc("Four thumbs low on the left. One wedge under each side. I'm not going to do it for you. I can't. I've tried.")
		2: await t.npc("Level. Good. Now, there was a staircase. I boarded it up when the money ran out, and I put a bookcase in front. I never told anybody which. It'll be the one that's never needed dusting. Stairs have a draught.")
		3: await t.npc("You've found it! Go up. And while you're there, my portrait's crooked. I've been looking at it for sixty years. It's seven degrees.")
		4:
			await t.npc("Straight. Do you know, I'd got used to leaning?")
			await t.me("I could help you to move on. If you'd like.")
			await t.npc("Move on? I've only just got the place finished. I don't want moving on. I want a lodger who can hold a hammer.")
			await t.npc("It's yours, upstairs. There's glass over the far end, so put something in the soil. Your animals can have the rug. And there's a wall for showing off on. People like you always need one.")
			Quest.finish("bones")
		_: await t.npc(_advice())

## The cheapest thing in the house that the player could build now.
static func _advice() -> String:
	var best: Array = []
	for pid: String in House.SPOTS:
		if not House.owned(House.SPOTS[pid][4]): continue
		var k: String = House.SPOTS[pid][0]
		var next := House.tier(pid)
		if next >= House.BUILDS[k].size(): continue
		var b: Array = House.BUILDS[k][next]
		if Game.lvl("construction") >= int(b[1]) and (best.is_empty() or int(b[1]) < int(best[1])): best = b
	if best.is_empty(): return "There's nothing here that you're good enough to improve. Come back with better hands."
	return "The %s, next. You need %s. And measure it. I'll be watching." % [String(best[0]).to_lower(), ", ".join(best[2].keys().map(func(i: String) -> String: return "%d %s" % [best[2][i], DB.item_name(i).to_lower()]))]

func _rhea(t: Talk) -> bool:
	match Quest.stage("rhea"):
		0:
			if not Quest.can_start("rhea"): return false
			await t.npc("Shut the door. I've got one job left, and I can't do it. My knee's gone.")
			if await t.ask(["What's the job?", "I'm here about the usual."]) != 0: return false
			await t.npc("The Beast of Greyoak. I've been after it for twenty years. I've seen it four times, and only ever the back of it. It's three metres tall and it walks like it's inspecting something.")
			if await Quest.offer(t, "rhea", "I'll find it."):
				await t.npc("Start in the middle of Greyoak. Then the ogre hills, the Ashfields, and back to the north of the forest. It always goes the same way round. Look at the ground, in that order.")
				if flag("peck_asked") == 1: await t.npc("And you asked me about a medal once. I'll tell you when it's done. I'm not good at that one."); await t.note("She means the medal that Duchess stole. It was awarded to a chicken.")
			return true
		1:
			await t.npc("Greyoak, the ogre hills, the Ashfields, then Greyoak again. %d of the four so far. Look at the ground. It'll tell you more than I can." % flag("beast_seen"))
			return await t.ask(["I'm on my way.", "I'm here about the usual."]) == 0
		2:
			await t.npc("Scratches backwards. Up before the sun. Leaves the bread, eats the seeds. Hm. I had a friend like that.")
			await t.npc("There's an oak by the last tracks. I left my boots in it. Put down what it likes, get up there before the light comes, and wait.")
			return await t.ask(["I'll wait.", "I'm here about the usual."]) == 0
		3:
			await t.npc("Is it dead?")
			await t.me("She outranks me.")
			await t.npc("What does that... Who?")
			await t.me("Three stripes. On the left wing. She saluted.")
			await t.note("Captain Rhea sits down on the floor, all at once, like a dropped coat.")
			await t.npc("...Peck?")
			await t.npc("We were on Cinder Isle. She ate something that glowed. I told her not to. Then there was the storm. I looked for her for a month. Then something enormous started following me about, and I...")
			await t.npc("Twenty years. I've been hunting my best friend for twenty years. She must have thought that it was a very long game.")
			var home := await t.ask(["There's room for her in the ogre hills.", "Bring her to Millbrook. There's a goose who needs a sergeant."])
			Game.flags["peck_home"] = 1 if home == 0 else 2
			await t.npc("She'd like that. Tell her... no. I'll tell her. I'll walk. It's only a knee.")
			Quest.finish("rhea")
			Game.world.refresh_conditions()
			await t.npc("Here. It's my helm. It works better on the thing you're actually looking for. I should know. And if there's anything that you never want to be sent after again, say so. I'll understand.")
			return true
	# Afterwards: she will leave two kinds of creature off the list for good.
	var off: Array = Game.flags.get("slayer_blocks", [])
	if Game.slayer.left <= 0 or off.size() >= 2: return false
	if await t.ask(["I'm here about the usual.", "Never send me after %s again. (30 points)" % String(DB.NPCS[Game.slayer.npc].name).to_lower()]) == 0: return false
	if Game.slayer.points < 30: await t.npc("That's thirty points. I'm sentimental. I'm not a charity."); return true
	Game.slayer.points -= 30
	Game.flags["slayer_blocks"] = off + [Game.slayer.npc]
	Game.slayer.left = 0
	await t.npc("Done. It's off the list. I won't ask.")
	Game.quests_changed.emit()
	return true

func _tam(t: Talk) -> bool:
	match Quest.stage("wisp"):
		0:
			if not Quest.can_start("wisp"): return false
			await t.npc("You haven't seen a boy, have you? Will. My nephew. He went into the fog four days ago, just before bell practice.")
			await t.note("The light in your lantern throws itself against the glass at the sound of the name.")
			if await Quest.offer(t, "wisp", "I'll look for him."): await t.npc("There's a post at the edge of the fog, east of here, where the boards stop. Whatever you've got in that lantern, I'd say that it knows him.")
			return true
		1, 2:
			await t.npc("The post at the edge of the fog, east of here. If the lights all tell you different things... my gran said there's one that has never been right in its life. That's a sort of help.")
			return true
		3, 4:
			await t.me("I've found Will. He's fine. He's... busy.")
			await t.npc("Is he hiding from practice?")
			await t.me("He's very busy.")
			return true
	return false

func _will(t: Talk) -> void:
	match Quest.stage("wisp"):
		3:
			await t.npc("I'm not lost. I'm not at practice, that's all.")
			await t.me("Your uncle's worried.")
			await t.npc("My uncle's the one with the bell. Have you heard it? It's not the noise. It's that he looks round, after every one, to see if we liked it.")
			await t.me("Then what's the matter with the light?")
			await t.npc("Oh, HIM. He's the one who's lost. He's been telling me about it for days.")
			await t.npc("He used to live in the lamp by the drowned abbey. It went out, and he went to see why, and when he came back there wasn't a lamp. That was three hundred years ago.")
			await t.npc("Somebody only needs to light it. I'd go, but it's right next to the bell.")
			Quest.to("wisp", 4)
		4: await t.npc("The lamp by the drowned abbey. He'll know it. He'll go very quiet.")
		5:
			await t.npc("I saw! The whole fog went green. He's home, isn't he?")
			await t.me("He is. Are you coming back?")
			await t.npc("After the biscuits. There's six left. That's Thursday.")
			await t.npc("The others like you, by the way. You can carry one about, if you bring a jar. They only go in if they feel like it.")
			await t.npc("And this is how you ask the roots to hold on to something. The blue one taught me. I just do the opposite.")
			Quest.finish("wisp")
		_: await t.npc("I went to practice. I took the earplugs. We've never sounded better.")

# ---------------------------------------------------------------- pets at home
var _pets: Array = []
func started() -> void: _pets.clear(); _tilt = 7; _fork = 0

func tick() -> void:
	var z := up()
	var there := Quest.done("bones") and Rect2i(z, Vector2i(26, 18)).has_point(Game.player.tile)
	if there == not _pets.is_empty(): return
	if not there:
		for n: Variant in _pets: if is_instance_valid(n): Game.world.remove_npc(n)
		_pets.clear()
		return
	var E: GDScript = preload("res://scripts/content/extras/extras.gd")
	for p: String in E.PETS:
		if not Game.owns(p): continue
		var n := Game.world._add_npc(p, z + Vector2i(randi_range(8, 14), randi_range(7, 11)), 4)
		n.temp = true
		_pets.append(n)
	if _pets.is_empty(): _pets.append(null)
	Game.world._wake()

func gaffer() -> Array: return [["rhea", "I saw a chicken go by the window. The upstairs window. I've decided not to mention it."], ["bones", "Old Miss Finch! She built this bench. She told me that I was sitting on it wrong."], ["wisp", "There's a green light down in the fen, of a night. First time in my life I've known which way was south."]]

func shots(t: Node) -> void:
	Game.house.rooms = ["parlour", "bedroom", "kitchen"]
	Game.house.built = {"bed": 1, "chair": 1}
	House.refresh()
	Game.quests["bones"] = 100; Game.quests["wisp"] = 100; Game.quests["rhea"] = 100; Game.quests["gap"] = 100
	Game.flags["peck_home"] = 1
	for p: String in ["pet_ding", "pet_tuft", "pet_nip", "pet_cinder", "pet_shiny", "pet_hop"]: Game.bank_add(p, 1)
	Game.world.refresh_conditions()
	t.go(71, 38, 0, 50, 9)
	await t.snap("finch", 1.5)
	t.go(up().x + 12, up().y + 9, 0, 50, 15)
	await t.snap("upstairs", 2.0)
	t.go(103, 48, 0, 40, 12)
	await t.snap("peck", 1.5)
	t.go(89, 359, 0, 40, 10)
	await t.snap("will", 1.5)
	t.go(27, 342, 0, 40, 11)
	await t.snap("lamp", 1.5)

func test(t: Node) -> void:
	var p: Player = t.p
	# Good Bones
	t.fresh(40)
	t.check(not t.npc("adelaide").present(), "nobody is there before there is a bed")
	Game.house.rooms = ["parlour", "bedroom"]; Game.house.built["bed"] = 1
	Game.world.refresh_conditions()
	await t.talk("adelaide", {"needs doing": 1})
	t.check(Quest.at("bones", 1), "Good Bones begins")
	for a: int in WEDGES: for b: int in WEDGES: if a != b and Quest.at("bones", 1) and a - b != 4: wedge(a, b)
	t.check(Quest.at("bones", 1), "eleven ways to get it wrong")
	wedge(5, 1)
	t.check(Quest.at("bones", 2), "and one to get it right")
	pull(0); pull(2)
	t.check(Quest.at("bones", 2), "two bookcases with dust on them")
	pull(1)
	act(t.obj("old_cases"), "Go-up")
	t.check(Quest.at("bones", 3) and p.tile == up() + Vector2i(4, 12), "there is an upstairs")
	for d: int in [-5, 3, -5]: nudge(d)
	t.check(Quest.at("bones", 4), "the portrait hangs straight")
	act(t.obj("finch_stairs"), "Climb-down")
	await t.talk("adelaide", {})
	t.check(Quest.done("bones"), "Good Bones is finished")
	await t.talk("adelaide", {})
	Game.bank_add("pet_ding", 1)
	p.teleport(up() + Vector2i(4, 12))
	t.ticks(2)
	t.check(_pets.size() == 1 and is_instance_valid(_pets[0]), "a pet walks about upstairs")
	p.teleport(Vector2i(63, 65))
	t.ticks(2)
	t.check(_pets.is_empty(), "and only there")
	# Rhea's Last Contract
	t.fresh(60)
	Game.quests["magpie"] = 100
	await t.talk("slayer_master", {"the job": 1, "find it": 1})
	t.check(Quest.at("rhea", 1), "Rhea's Last Contract begins")
	var tr := func(i: int) -> WorldObject: return t.w.objects.filter(func(o: WorldObject) -> bool: return o.id == "beast_track" and o.data.track == TRACKS[i][0])[0]
	act(tr.call(2), "Inspect")
	t.check(flag("beast_seen") == 0, "the trail has an order")
	for i in 4: act(tr.call(i), "Inspect")
	t.check(Quest.at("rhea", 2), "four sets of tracks")
	Game.give("wheat")
	wait_up(0, 2); wait_up(1, 0); wait_up(3, 1)
	t.check(Quest.at("rhea", 2), "the wrong bait and the wrong time")
	p.teleport(Vector2i(28, 51))
	wait_up(1, 2)
	t.check(Quest.at("rhea", 3) and Game.world.mood == "night", "the Beast of Greyoak")
	t.ticks(24)
	t.check(Game.world.mood == "", "the sun comes up")
	await t.talk("slayer_master", {"Millbrook": 1})
	t.check(Quest.done("rhea") and Game.has("rhea_helm") and t.npc("peck_farm").present() and not t.npc("peck").present(), "Peck has a home, and Rhea's helm is mine")
	Game.equip["head"] = {"id": "rhea_helm", "qty": 1}
	Game.slayer.npc = "cow"; Game.slayer.left = 5; Game.slayer.points = 40
	t.check(Combat.hunting(t.npc("cow")) > 1.1 and Combat.hunting(t.npc("goblin")) == 1.0, "the helm knows what it is looking for")
	await t.talk("slayer_master", {"Never send me": 1})
	t.check(Game.flags.get("slayer_blocks", []) == ["cow"] and Game.slayer.left == 0, "no more cows")
	Game.equip.clear()
	# Will and the Wisp
	t.fresh(60)
	Game.quests["gap"] = 100; Game.quests["charcoal"] = 100
	Game.give("wisp_lantern")
	await t.talk("tam", {"look for him": 1})
	t.check(Quest.at("wisp", 1), "Will and the Wisp begins")
	for i in 4: t.check(says("blue", i) != WAYS[FORKS[i]], "blue is always wrong")
	Game.hud.auto_choose = 2
	act(t.obj("fog_edge"), "Follow-lights")
	t.check(Quest.at("wisp", 2), "three lights")
	step(1); step(1)
	t.check(Quest.at("wisp", 2) and _fork == 0, "a wrong turn goes back to the start")
	for w: int in FORKS: step(w)
	Game.hud.auto_choose = -1
	t.check(Quest.at("wisp", 3) and t.npc("will").present(), "Will is found")
	await t.talk("will", {})
	act(t.obj("abbey_lamp"), "Light")
	t.check(Quest.at("wisp", 5) and not Game.has("wisp_lantern"), "somebody is home")
	await t.talk("will", {})
	t.check(Quest.done("wisp"), "Will and the Wisp is finished")
	Game.xp.hunter = float(DB.xp_for(DB.TOP))
	var got := false
	for i in 14:
		Game.inv.fill(null); Game.give("vial"); p.busy = 0
		var l: Array = t.w.objects.filter(func(o: WorldObject) -> bool: return o.id == "wisp_glow")
		var g: WorldObject = l[i % l.size()]
		if g.depleted: continue
		act(g, "Jar")
		t.ticks(5)
		got = got or Game.has("wisp_jar")
	t.check(got, "a wisp in a jar")
	Game.xp.magic = float(DB.xp_for(DB.TOP))
	for r: String in DB.spell("rootsnare").runes: Game.give(r, 200)
	var ogre: Npc = t.npc("ogre")
	t.near(ogre)
	var held := false
	for i in 200:
		if held or ogre.dead: break
		Game.hp = 99
		if p.target == null: p.interact(ogre, "Cast", -1, "rootsnare")
		t.ticks(1)
		held = held or ogre.stun > 1
	t.check(held, "Rootsnare holds an ogre still")
