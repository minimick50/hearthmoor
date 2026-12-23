extends Pack
## Hearthmoor's own hearth, in the middle of the square, with nothing in it when the game begins. The player lights it, and everything they do
## from then on feeds it. How the fire works is in scripts/core/hearth.gd. Here is what stands where, who sits round it, and what it is all for.

const Words := preload("res://scripts/content/hearth/words.gd")
const View := preload("res://scripts/ui/hearth_view.gd")
const Tales := preload("res://scripts/content/tales/tales.gd")
const AT := Vector2i(61, 60)
const HOUR_NAMES := [["First light", 0.03], ["Midday", 0.26], ["Late afternoon", 0.48], ["Dusk", 0.60], ["Night", 0.84]]

## Where each making stands: its corner, its size, the model, what can be done with it, what it is like to look at, how high it is, whether people walk
## through it, and any other tiles that it closes.
const PLACES := {
	"table": [Vector2i(57, 71), [5, 1], "ha_table", ["Eat", "Look-at"], "Everybody has a place. Nobody has ever agreed on which.", 1.0, false, []],
	"lamps": [Vector2i(62, 64), [1, 1], "ha_lamps", [], "Somebody has to go up and light them all. It is always the same somebody.", 0.1, true, []],
	"beds": [Vector2i(65, 70), [5, 1], "ha_beds", ["Pick", "Look-at"], "The bees are doing the difficult part.", 0.8, false, []],
	"oven": [Vector2i(71, 59), [2, 2], "ha_oven", ["Cook", "Look-at"], "It is always lit, and nothing ever burns in it. It smells of Sunday.", 2.2, false, []],
	"swap": [Vector2i(54, 67), [2, 1], "ha_swap", ["Swap", "Look-at"], "LEAVE ONE, TAKE ONE. Under that, in another hand: NOT YOU, KEITH.", 2.1, false, []],
	"ring": [Vector2i(68, 46), [5, 5], "ha_ring", [], "Sand, a rope, and a great deal of straw.", 1.0, true, []],
	"band": [Vector2i(57, 57), [3, 3], "ha_band", ["Listen", "Look-at"], "Built for a brass band. They got two fiddles and a drum.", 2.6, false, []],
	"tree": [Vector2i(54, 65), [1, 1], "ha_tree", ["Tie-a-ribbon", "Look-at"], "Nobody planted it. It was there in the morning, with the ribbons on.", 2.8, false, []],
	"bench": [Vector2i(71, 66), [2, 1], "ha_bench", ["Look-at"], "Between them, the people who sit here have done everything at least once.", 1.0, false, []],
	"arch": [Vector2i(53, 62), [1, 1], "ha_arch", [], "Two fires and a lantern, so that nobody can say they did not see it.", 0.1, true, [Vector2i(53, 60), Vector2i(53, 64)]],
	"clock": [Vector2i(55, 51), [2, 2], "ha_clock", ["Wait", "Look-at"], "It says twenty to four. Give it time.", 7.5, false, []]}
const FOLK := {
	"ha_folk_1": ["Dilys Fennimore", "She has brought a cushion, and has not offered to share it.", Vector2i(60, 62), ["hair_bun", "bodice", "sleeves", "skirt", "shoes"], ["#e0b898", "#b8b4ac", "#6a4a7a", "#4a3a5a"]],
	"ha_folk_2": ["Corin Latch", "He has a story. It is about a bucket.", Vector2i(64, 61), ["hair_side", "beard", "vest", "sleeves", "trousers", "boots"], ["#8a5a3a", "#2a1f18", "#8a5a2a", "#4a4438"]],
	"ha_folk_3": ["Young Wenna", "She should be in bed. Nobody is going to be the one to say it.", Vector2i(61, 63), ["hair_tail", "tunic", "sleeves_short", "forearms", "trousers", "shoes"], ["#d8a078", "#8a4a2a", "#5f7a4a", "#5a4638"]],
	"ha_folk_4": ["Mr Prosser", "He came for five minutes, a week ago.", Vector2i(63, 63), ["hair_bald", "moust", "jerkin", "sleeves", "trousers", "boots"], ["#c98a60", "#d8d4cc", "#3f6f8c", "#3a3440"]],
	"ha_folk_5": ["Nan Thripp", "She has toasted something. It is not clear what it was.", Vector2i(60, 60), ["hair_long", "bodice", "sleeves", "apron", "skirt", "shoes"], ["#b07850", "#6f6f74", "#a8433a", "#4a2a2a"]]}
const PLAYERS := {
	"ha_fiddle": ["Fiddler", "One of the two fiddles. The other one is only ever nearly here.", Vector2i(57, 58), ["hair_curly", "vest", "sleeves", "trousers", "shoes"], ["#8a5a3a", "#2a1f18", "#574271", "#2f2138"]],
	"ha_drum": ["Drummer", "He knows one tune. He can do it at any speed.", Vector2i(59, 58), ["hair_crop", "goatee", "vest", "sleeves", "trousers", "shoes"], ["#e0b898", "#8a4a2a", "#574271", "#2f2138"]],
	"ha_pipe": ["Piper", "Do not make her laugh.", Vector2i(58, 59), ["hair_tail", "vest", "sleeves", "skirt", "shoes"], ["#c98a60", "#c9a23a", "#574271", "#2f2138"]]}

func _init() -> void: id = "hearth"

static func evening() -> bool: return Hours.real() >= 0.56 and Hours.real() < 0.94

func tables() -> Dictionary:
	var npcs := {
		"ha_wilf": {"name": "Wilf Tallow", "examine": "Keeper of the Fire, it says on his coat. The coat has never been near one.", "model": "human", "look": "ha_wilf", "options": ["Talk-to"]},
		"ha_old": {"name": "Hepzibah Crane", "examine": "She has been the best in the world at four things, and is tired of all of them.", "model": "human", "look": "ha_old", "options": ["Talk-to"], "if": func() -> bool: return Hearth.has("bench")},
		"ha_pedlar": {"name": "Pedlar", "examine": "It is a different one every day. They all have the same hat.", "model": "human", "look": "ha_pedlar", "options": ["Talk-to", "Trade"], "shop": "ha_pedlar", "if": func() -> bool: return Hearth.has("arch")},
		"ha_ned": {"name": "Straw Ned", "examine": "Forty years a scarecrow. He says that this is more sociable.", "model": "human", "look": "ha_ned", "options": ["Attack"], "level": 5, "hp": 9999, "atk": 1, "def": 1, "max": 2, "speed": 4, "aggressive": false, "style": "melee", "respawn": 5, "spar": true, "always": [], "drops": [], "if": func() -> bool: return Hearth.has("ring")}}
	var looks := {
		"ha_wilf": {"skin": "#e0b898", "hair": "#c9b8a0", "shirt": "#7a3a2a", "legs": "#3a3440", "feet": "#2a2018", "trim": "#e0c070", "show": [], "parts": ["hair_side", "moustache", "jerkin", "sleeves", "trousers", "boots"]},
		"ha_old": {"skin": "#8a5a3a", "hair": "#e8e4dc", "shirt": "#3f6f8c", "legs": "#2f4a5a", "feet": "#2a2018", "trim": "#e0c070", "show": [], "parts": ["hair_bun", "bodice", "sleeves", "skirt", "shoes", "necklace"]},
		"ha_pedlar": {"skin": "#c98a60", "hair": "#2a1f18", "shirt": "#b9522f", "legs": "#4a4438", "feet": "#2a231c", "trim": "#f6bd55", "show": [], "parts": ["strawhat", "beard", "robe", "sleeves_wide", "skirt", "cape", "boots"], "head": "#c0a25c", "cape": "#574271"},
		"ha_ned": {"skin": "#d8bd72", "hair": "#c0a25c", "shirt": "#9a7f52", "legs": "#6a5a3a", "feet": "#5a4638", "trim": "#8a4a38", "show": [], "parts": ["strawhat", "tunic", "sleeves", "trousers", "boots"]}}
	for d: Dictionary in [FOLK, PLAYERS]:
		for k: String in d:
			var here := d == FOLK
			npcs[k] = {"name": d[k][0], "examine": d[k][1], "model": "human", "look": k, "options": ["Talk-to"], "if": (func() -> bool: return Hearth.step() >= 1 and evening()) if here else (func() -> bool: return Hearth.has("band") and evening())}
			looks[k] = {"skin": d[k][4][0], "hair": d[k][4][1], "shirt": d[k][4][2], "legs": d[k][4][3], "feet": "#2a2018", "trim": "#e0c070", "show": [], "parts": d[k][3]}
	var things := {"ha_hearth": {"name": "The Hearth", "model": "ha_cold", "opt": ["Look-at"], "ex": "The town is named after it. There is a bird's nest in it.", "size": [3, 3], "h": 1.4},
		"ha_hive": {"name": "Beehive", "model": "ha_hive", "opt": ["Look-at"], "ex": "They are very busy, and they would like you to know it.", "h": 1.2, "gate": true, "if": func() -> bool: return Hearth.has("beds")}}
	for m: String in PLACES:
		var q: Array = PLACES[m]
		things["ha_" + m] = {"name": Hearth.MAKE[m].name, "model": q[2], "opt": q[3], "ex": q[4], "size": q[1], "h": q[5], "free": q[6] or not q[7].is_empty(), "station": "range" if m == "oven" else "", "if": func() -> bool: return Hearth.has(m) or Hearth.site() == m}
	return {"NPCS": npcs, "LOOKS": looks, "OBJECTS": things,
		"SHOPS": {"ha_pedlar": {"name": "The pedlar's tray", "stock": [["rope", 5], ["silk", 5]]}},
		"QUESTS": {"keeping": {"giver": "ha_wilf", "name": "Keeping the Fire", "points": 1, "region": "Hearthmoor", "level": "Easy", "length": "Short", "start": "Talk to Wilf Tallow, by the cold Hearth in the middle of Hearthmoor.",
			"stages": {1: "The Hearth burns on what people have been doing. I need to have done a bit of three different things (ten turns at each is plenty), and then tell Wilf Tallow.", 2: "Now it wants lighting. I need a log, any log, and a tinderbox, and then I can light the Hearth."},
			"rewards": {"xp": {"firemaking": 400}, "text": ["A fire in the middle of Hearthmoor", "From now on, everything you do feeds it"]}}},
		"TRACKS": {"fiddles": ["The Damp Fiddles", "The bandstand in Hearthmoor, of an evening."]},
		"COLLECTION": {}}

func build(m: MapData) -> void:
	m.obj("ha_hearth", AT.x, AT.y)
	for k: String in PLACES: m.obj("ha_" + k, PLACES[k][0].x, PLACES[k][0].y, 0, {"make": k})
	m.obj("ha_hive", 70, 71)
	m.npc("ha_wilf", 65, 62, 1)
	for d: Dictionary in [FOLK, PLAYERS]: for k: String in d: m.npc(k, d[k][2].x, d[k][2].y, 0)
	m.npc("ha_old", 72, 65, 0)
	m.npc("ha_pedlar", 55, 62, 1)
	m.npc("ha_ned", 70, 48, 0)
	m.icons.append(["quest", 65, 62, "keeping"])

# ---------------------------------------------------------------- what stands where
func hearth() -> WorldObject:
	for o in Game.world.objects: if o.id == "ha_hearth": return o
	return null
func _thing(m: String) -> WorldObject:
	for o in Game.world.objects: if o.id == "ha_" + m: return o
	return null

## The tiles that a making closes to people once it is there.
static func shut(m: String) -> Array:
	var q: Array = PLACES[m]
	var l: Array = q[7].duplicate()
	if m == "ring":
		for j in 5: for i in 5: if (i in [0, 4] or j in [0, 4]) and not (i == 2 and j == 4): l.append(q[0] + Vector2i(i, j))
	elif not q[6]: for j in q[1][1]: for i in q[1][0]: l.append(q[0] + Vector2i(i, j))
	return l

func started() -> void: dress()

## Puts everything where the state of the game says that it is.
func dress() -> void:
	var w: World = Game.world
	if w == null: return
	w.refresh_conditions()
	for m: String in PLACES:
		var o := _thing(m)
		if o == null: continue
		var site := Hearth.site() == m
		var there := site or Hearth.has(m)
		o.set_model("ha_site" if site else PLACES[m][2])
		o.def.options = ["Give", "Look-at"] if site else PLACES[m][3]
		o.def.name = ("Building: " if site else "") + Hearth.MAKE[m].name
		o.pick_height = 1.8 if site else PLACES[m][5]
		for t: Vector2i in shut(m):
			if w.is_blocked(t) == there: continue
			w.set_open(t, not there)
			if there: _move_on(t)
	for n in w.npcs:
		if PLAYERS.has(n.id) and n.tile != PLAYERS[n.id][2]: n.spawn = PLAYERS[n.id][2]; n.place(n.spawn)
		elif FOLK.has(n.id) and n.tile != FOLK[n.id][2]: n.spawn = FOLK[n.id][2]; n.place(n.spawn)
	_flame()

## Nobody is built into a wall.
func _move_on(t: Vector2i) -> void:
	var out := func(from: Vector2i) -> Vector2i:
		for r in range(1, 5): for j in range(-r, r + 1): for i in range(-r, r + 1):
			var q := from + Vector2i(i, j)
			if not Game.world.is_blocked(q) and not Game.world.find_path(q, Vector2i(63, 65)).is_empty(): return q
		return Vector2i(63, 65)
	if Game.player.tile == t: Game.player.teleport(out.call(t))
	for n in Game.world.npcs:
		if n.spawn == t and not PLAYERS.has(n.id): n.spawn = out.call(t)
		if n.tile == t and not PLAYERS.has(n.id): n.place(n.spawn if n.spawn != t and not Game.world.is_blocked(n.spawn) else out.call(t))

## The fire itself: which model, and how much light it gives.
func _flame() -> void:
	var o := hearth()
	if o == null: return
	var burning := Hearth.lit() and not Tales.cold("home")
	var s := Hearth.step() if burning else 0
	var big := 0 if not burning else (1 if s < 3 else (2 if s < 6 else 3))
	if big > 0 and Hearth.has("hood"): big = 4 if _hood_shows else 3
	o.set_model("ha_cold" if big == 0 else "ha_%d" % big)
	o.pick_height = [0.9, 1.4, 1.9, 2.0, 5.0][big]
	o.def.options = ["Sit-by", "Look-at"] + (["Follow-the-smoke"] if Embers.TOWNS.keys().any(Embers.proud) else []) if burning else (["Light", "Look-at"] if Quest.at("keeping", 2) or Tales.cold("home") else ["Look-at"])
	if burning and Packs.named("thing") != null: o.def.options = Packs.named("thing").call("at_hearth") + o.def.options
	o.def.examine = "Everything that anybody has done lately is in there somewhere." if burning else "It has gone out. People are standing round it, not saying so." if Hearth.lit() else "The town is named after it. There is a bird's nest in it."
	Game.world.set_fire("hearth", o.position + Vector3(0, 1.3, 0), [0.0, 7.0 + s * 0.7, 1.6 + s * 0.12, "#ff9a4a"] if big > 0 else [])
	for m: String in ["oven", "clock", "arch", "lamps"]:
		var q := _thing(m)
		var on := Hearth.has(m)
		Game.world.set_fire(m, q.position + {"oven": Vector3(0, 1.1, 1.2), "clock": Vector3(0, 5.4, 1.8), "arch": Vector3(0, 3.0, 0), "lamps": Vector3(0, 3.0, 0)}[m], ({"oven": [0, 4.5, 1.2, "#ff8a3a"], "clock": [0, 7.0, 0.9, "#ffe0a0"], "arch": [0, 7.5, 1.4, "#ffb060"], "lamps": [0, 9.0, 1.1, "#ffc878"]}[m]) if on else [])

var _hood_shows := true
func tick() -> void:
	if Game.ticks % 4 == 0 and _is_evening != evening():
		_is_evening = evening()
		if Hearth.lit() and _is_evening and Hearth.beside(): Game.say("People are coming out to sit by the fire.", Color("#7f0000"))
	var p: Player = Game.player
	if p != null: Game.world.strike_up("fiddles", Hearth.has("band") and evening() and not Game.world.in_depths and p.dist(Vector2i(58, 58)) < 16)
	if p == null or p.tile.x < 40 or p.tile.x > 86 or p.tile.y < 40 or p.tile.y > 86: return
	# The hood is out of the way while the player is behind it.
	if Hearth.has("hood"):
		var cam := p.get_viewport().get_camera_3d()
		var o := hearth()
		var show := cam == null or AABB(o.position + Vector3(-2.0, 2.3, -2.0), Vector3(4.0, 5.0, 4.0)).intersects_segment(cam.global_position, p.position + Vector3(0, 1, 0)) == null
		if show != _hood_shows: _hood_shows = show; _flame()
	for n in Game.world.npcs:
		if not n.awake or n.model == null: continue
		if PLAYERS.has(n.id):
			n.model.position.y = 0.4
			n.face_target = p if p.dist(n.tile) < 8 else null
			if Game.ticks % 3 == PLAYERS.keys().find(n.id): n.play("clap" if n.id == "ha_drum" else ("eat" if n.id == "ha_pipe" else "saw"), 1.4)
		elif FOLK.has(n.id):
			n.face_target = hearth()
			if Game.ticks % 26 == FOLK.keys().find(n.id) * 5: n.play(["nod", "clap", "shrug", "fidget_scratch", "talk"].pick_random(), 1.2)
			if p.dist(n.tile) < 7 and randf() < 0.012: n.say(Words.about(), 5.0)
	_pedlar()

var _is_evening := false
var _tray := -1
## A different tray every day, from every shop there is.
func _pedlar() -> void:
	if _tray == Hearth.today() or not Hearth.has("arch"): return
	_tray = Hearth.today()
	var r := RandomNumberGenerator.new()
	r.seed = hash("tray%d" % _tray)
	var l: Array = []
	for s: String in DB.SHOPS: if s != "ha_pedlar": for i: Array in DB.SHOPS[s].stock: if not i in l and int(DB.items[i[0]].value) >= 5 and not DB.items[i[0]].get("untradeable", false): l.append(i)
	var out: Array = []
	while out.size() < 10:
		var i: Array = l[r.randi() % l.size()]
		if not out.any(func(o: Array) -> bool: return o[0] == i[0]): out.append([i[0], maxi(1, int(i[1]) / 2)])
	DB.SHOPS["ha_pedlar"].stock = out
	Game.shop_stock.erase("ha_pedlar")

## When something is finished, people come and look at it.
func unveil(m: String) -> void:
	var at: Vector3 = hearth().position if m == "hood" else _thing(m).position
	Game.world.burst(at + Vector3(0, 1.4, 0), Color("#ffd27a"), 34)
	for n in Game.world.npcs:
		if n.awake and n.id in ["villager", "ha_wilf", "guide", "gaffer"] and n.dist(Game.player.tile) < 12:
			n.play("clap", 1.6)
			if randf() < 0.5: n.say(["Would you look at that.", "I had a hand in that. This one.", "It's a bit to the left. No, no. Lovely.", "We should have done that years ago.", "Ooh."].pick_random(), 4.0)

# ---------------------------------------------------------------- using things
func act(o: WorldObject, opt: String) -> bool:
	if not o.id.begins_with("ha_"): return false
	var p: Player = Game.player
	p.face_target = o
	if o.id == "ha_hearth":
		match opt:
			"Light":
				if Tales.cold("home"): Packs.named("tales").call("kindle", "home")
				else: _light()
			"Sit-by": _sit()
			"Follow-the-smoke": Packs.named("embers").call("smoke", "")
			_:
				Game.say(o.def.examine)
				if Hearth.lit(): View.open()
		return true
	if o.id == "ha_hive": Game.say(o.def.examine); return true
	var m: String = o.data.make
	if opt == "Give":
		var n := Hearth.give()
		if n == 0: Game.say("It still wants %s. You have none of that on you." % Hearth.wanted()); View.open()
		elif Hearth.site() == m: Game.say("That is %d thing%s in. It still wants %s." % [n, "" if n == 1 else "s", Hearth.wanted()])
		return true
	if opt == "Look-at": Game.say(o.def.examine if Hearth.has(m) else "It is going to be %s. It still wants %s." % [Hearth.MAKE[m].name, Hearth.wanted()]); return true
	if opt == "Cook": return false
	if opt != "Wait" and opt != "Listen" and Hearth.used(m):
		Game.say({"table": "You have had yours today. People are looking.", "beds": "Leave some for the bees. There will be more tomorrow.", "swap": "One a day. It says so, and then it says KEITH.", "tree": "One wish a day. It is a small tree."}[m])
		return true
	match m:
		"table":
			Hearth.use(m)
			p.model.play("eat", 1.4)
			Sfx.play("eat")
			Game.heal(Game.max_hp())
			Game.energy = 100.0
			Game.prayer_points = maxi(Game.prayer_points, Game.lvl("prayer"))
			Game.say("Soup, a pie, and somebody else's pudding. You could walk to Tallowgate.")
			Game.stats_changed.emit()
		"beds":
			Hearth.use(m)
			p.model.play("bend", 1.0)
			var got := _bunch()
			for i: Array in got: Game.give(i[0], i[1])
			Game.say("You pick %s." % ", ".join(got.map(func(i: Array) -> String: return "%d %s" % [i[1], DB.item_name(i[0]).to_lower()])))
		"tree":
			Hearth.use(m)
			p.model.play("use", 1.2)
			Game.flags["lucky"] = 1
			Game.world.burst(o.position + Vector3(0, 2.2, 0), Color("#ffd0e0"), 14)
			Game.say("You tie a ribbon on, and wish. It would be bad luck to say what for, but it was for something rare off something large.")
		"band":
			p.model.play(["dance", "clap"].pick_random(), 2.4)
			Game.say("It is a jig, or possibly two." if evening() else "There is nobody in it. They start at dusk, or when they find the drum.")
		"swap": View.swap()
		"clock": _wait()
	return true

## Seeds and herbs that somebody of this level can use.
func _bunch() -> Array:
	var lv := Game.lvl("farming")
	var seeds: Array = DB.CROPS.keys().filter(func(s: String) -> bool: return int(DB.CROPS[s].get("level", 1)) <= lv and int(DB.CROPS[s].get("level", 1)) >= lv - 45)
	seeds.sort_custom(func(a: String, b: String) -> bool: return int(DB.CROPS[a].level) > int(DB.CROPS[b].level))
	if seeds.is_empty(): seeds = [DB.CROPS.keys()[0]]
	var s: String = seeds.slice(0, 5).pick_random()
	return [[s, randi_range(3, 6)], [DB.CROPS[s].gives, randi_range(2, 4)]]

## It burns, for the first time in eighty years.
func catch() -> void:
	Quest.finish("keeping")
	var h := Hearth.all()
	h.warm = 0.0
	h.step = 0
	Hearth.warm(Hearth.start_from())
	Sfx.play("fire")
	dress()
	Game.world.burst(hearth().position + Vector3(0, 1.0, 0), Color("#ffb050"), 40)
	for n in Game.world.npcs: if n.id == "ha_wilf": n.say("Oh. Oh, that's HOT. Nobody said that it'd be hot.", 5.0); n.play("cheer", 1.6)

func _light() -> void:
	if not Quest.at("keeping", 2): return
	if not Game.has_tool("tinderbox"): Game.say("You need a tinderbox. Odile sells them, and Wilf has never owned one."); return
	var log := ""
	for l: String in DB.LOGS: if Game.has(l) and log == "": log = l
	if log == "": Game.say("It wants one log to start with. Any log."); return
	Game.player.start("light", 4, func() -> bool:
		if not Game.remove_item(log): return false
		catch()
		return false)

func _sit() -> void:
	var p: Player = Game.player
	p.start("sit", 3, func() -> bool:
		Game.energy = minf(100.0, Game.energy + 20.0)
		Game.heal(1)
		return Game.energy < 100.0 or Game.hp < Game.max_hp())
	if Hearth.sit():
		var l := Hearth.favoured().map(func(s: String) -> String: return DB.skill_name(s))
		Game.say("You tell the fire about your day. It listens better than most. Until this time tomorrow it favours %s: a %s more XP." % [", ".join(l.slice(0, -1)) + " and " + l[-1], "third" if Hearth.has("hood") else "quarter"], Color("#7f0000"))
	View.open()

func _wait() -> void:
	var names: Array = HOUR_NAMES.map(func(h: Array) -> String: return h[0])
	Game.hud.choose("The porch is dry, and there is a seat in it. Wait until when?", names + ["Never mind"], func(i: int) -> void:
		if i >= HOUR_NAMES.size(): return
		var by := fposmod(float(HOUR_NAMES[i][1]) - Hours.real(), 1.0)
		await Scene.fade_out(0.6)
		Game.flags["waited"] = fposmod(float(Game.flags.get("waited", 0.0)) + by, 1.0)
		Sfx.play("bell")
		await Scene.fade_in(0.8)
		Game.say("The clock strikes something. It is %s." % Hours.title().to_lower()))

# ---------------------------------------------------------------- the first minute
## A new game begins here: the town, the fire that is out, and somebody coming up the road.
func arrive() -> void:
	var p: Player = Game.player
	var wilf: Npc = null
	for n in Game.world.npcs: if n.id == "ha_wilf": wilf = n
	Scene.begin()
	Scene.may_skip = true
	var hint := Ui.label(Game.hud.root, "Click to skip", Vector2(18, 14), Color(Ui.CREAM, 0.7), 16)
	Game.hud.fader.color.a = 1.0
	# Only the people who live here. The rest of the world turns up afterwards.
	Crowd.clear()
	p.place(Vector2i(46, 62))
	if wilf != null: wilf.place(Vector2i(64, 62)); wilf.scripted = true; wilf.face_target = hearth()
	await Scene.look(Vector2i(62, 61), 62.0, 15.0, 9.0, 0.0)
	Scene.look(Vector2i(62, 61), 24.0, 17.0, 7.5, 9.0)
	await Scene.fade_in(1.6)
	await Scene.caption("There is a town on the moor that was named after its fire.", 3.8)
	await Scene.caption("The fire has been out for eighty years.", 3.4)
	Scene.walk(p, Vector2i(59, 62))
	await Scene.look(Vector2i(56, 62), 78.0, 13.0, 9.0, 3.0)
	await Scene.caption("People come and go, and nobody does anything about it. Then, one evening, you turn up.", 4.0)
	if wilf != null: wilf.face_target = p
	await Scene.look(Vector2i(62, 61), -18.0, 20.0, 8.5, 1.8)
	if wilf != null:
		await Scene.say(wilf, "Somebody's coming! Look busy. ...No, I don't know how either.", 3.6)
		await Scene.say(wilf, "Evening. You've a look about you. As if you might DO something.", 3.8)
		wilf.scripted = false
	await Scene.look(Vector2i(59, 62), 0.0, 34.0, 11.5, 1.6)
	await Scene.fade_out(0.4)
	p.place(Vector2i(60, 63))
	Crowd.start()
	await Scene.fade_in(0.6)
	Game.hud.main.focus = p.position + Vector3(0, 1, 0)
	Scene.finish()
	hint.queue_free()
	Game.hud.fader.color.a = 0.0

# ---------------------------------------------------------------- talk
func talk(t: Talk, who: String, _opt: String) -> bool:
	match who:
		"ha_wilf": await _wilf(t)
		"ha_old": await _old(t)
		"ha_pedlar": await t.npc(["Come a long way, this tray. So have I, but nobody asks.", "It's all real. Most of it was somebody's.", "I'll be gone tomorrow. There'll be another one. Same hat."].pick_random())
		"ha_fiddle": await t.npc("We're called the Damp Fiddles. There was a leak.")
		"ha_drum": await t.npc("Can you hear that? That's the beat. When something draws back to hit you, that's a beat too. You wait for it, and then you don't be there.")
		"ha_pipe": await t.npc("Mmf.")
		_:
			if not FOLK.has(who): return false
			await t.npc(Words.about() if evening() else Words.DAYTIME.pick_random())
	return true

## The things that have been done enough since the game began, or since this began to be counted.
static func three() -> Array:
	var d: Dictionary = Hearth.all().get("ever", Hearth.all().day)
	return d.keys().filter(func(s: String) -> bool: return int(d[s]) >= 10)

func _wilf(t: Talk) -> void:
	match Quest.stage("keeping"):
		0:
			await t.npc("Afternoon. I keep the fire.")
			await t.me("There isn't a fire.")
			await t.npc("No. I was taken on to KEEP it. Nobody said that it'd be out. It went out eighty years ago, and there's been a Keeper every day since. It's a very quiet job.")
			await t.me("Couldn't you just light it?")
			await t.npc("We've tried. It isn't wood that it wants. My gran said that it burns on what folk have been DOING, and then they tell it. And what do we do? We stand about in the same place and say the same three things.")
			await t.npc("You, though. I've been watching you. You go off. You come back with FISH.")
			if await Quest.offer(t, "keeping", "I'll give it something to burn.", "I like it cold."):
				await t.npc("Do a bit of three different things. Anything at all. Chop, dig, cook, hit somebody. Ten goes at each'd be plenty. Then come and tell me, and we'll see if it catches.")
				if three().size() >= 3: await t.npc("...Although, looking at you, you've done that already today.")
		1:
			var l := three()
			if l.size() < 3:
				await t.npc("Three different things, ten goes at each. %s" % ("You've not started." if l.is_empty() else "I make it %d so far: %s." % [l.size(), " and ".join(l.map(func(s: String) -> String: return DB.skill_name(s)))]))
				return
			var n: Array = l.slice(0, 3).map(func(s: String) -> String: return DB.skill_name(s))
			await t.me("%s, %s and %s." % n)
			await t.npc("All of that, since this MORNING? Lean over and say it into the ashes. Go on.")
			await t.npc("...Did you see that? It moved. The nest moved. Quick, put a log on it, any log. Have you got a tinderbox? I've never had one. It never came up.")
			Quest.to("keeping", 2)
			dress()
		2: await t.npc("A log, and a tinderbox. I'd do it myself, but I've only got the coat.")
		_:
			if Hearth.owed() > 0: await t.npc("It's up! It's grown! They want to make something, and nobody can agree on what. You'd better choose. Sit down, and it'll come to you."); View.open(); return
			if Hearth.site() != "": await t.npc("They've started on %s. It still wants %s. Or you can send for it all, if you've the money. I'd not want to carry it." % [Hearth.MAKE[Hearth.site()].name, Hearth.wanted()]); return
			match await t.ask(["How's the fire?", "What does it like?", "What's the fire's favour?", "Mind how you go."]):
				0: await t.npc("%s. I've burned my hand twice. I've never been so happy." % Hearth.title()); View.open()
				1:
					await t.npc("Something different. The first few goes at a thing, it leaps up. By the hundredth it's only being polite. Then you do something else, and up it goes again.")
					await t.npc("It does like a big story, mind. A quest. Something enormous falling over.")
				2: await t.npc("Sit down by it once a day and tell it what you've done. It'll pick a few things that you've been neglecting, and you'll learn those faster until the next day. Gran called it nagging.")
				3: pass

func _old(t: Talk) -> void:
	var l := Hearth.favoured()
	if l.is_empty(): await t.npc("Go and sit by the fire first, and see what it says to you. Then come back, and I'll tell you how it's done. I'm not doing both."); return
	var names: Array = l.map(func(s: String) -> String: return DB.skill_name(s))
	var i := await t.ask(names + ["Nothing, thanks."])
	if i >= l.size(): return
	var way := Advice.best_way(l[i])
	await t.npc("%s? I was the best there was, for about a fortnight. At your level, you want this: %s. That's %s. Off you go." % [names[i], String(way[1]).left(1).to_lower() + String(way[1]).substr(1), way[2]])

func noted(kind: String, what: String, _n: int) -> void:
	match kind:
		"quest": if DB.QUESTS.has(what) and what != "keeping": Hearth.told("\"%s\", was it? They're all talking about it. I'd like to hear your side." % DB.QUESTS[what].name, 24.0)
		"level": Hearth.told("%s, level %d, somebody said. I said, is that a lot? They said yes." % [DB.skill_name(what), Game.lvl(what)] if Game.lvl(what) % 10 == 0 else "", 1.5 + Game.lvl(what) * 0.05)
func killed(n: Npc) -> void:
	if n.def.get("boss", false): Hearth.told("%s? You knocked over %s? What did you do with it all?" % [n.def.name, n.def.name], 6.0)

func gaffer() -> Array: return [["keeping", "I remember that fire. I don't, of course, it's been out for eighty years. But I sat down next to it last night, and I remembered it."]]
func gifts() -> Array: return []
## For pictures: the fire as it is with so many things made.
func show_all(n: int) -> void:
	Game.quests["keeping"] = 100
	var h := Hearth.all()
	h.step = n
	h.warm = float(Hearth.STEPS[n - 1]) if n > 0 else 0.0
	h.made = Hearth.MAKE.keys().slice(0, n)
	dress()
func shots(t: Node) -> void: await load("res://scripts/content/hearth/checks.gd").shots(t, self)
func test(t: Node) -> void: await load("res://scripts/content/hearth/checks.gd").run(t, self)
