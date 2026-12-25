extends Pack
## Noticing: a skill for looking at things. The first time that somebody looks closely at anything, they learn a little. Small things that other people
## walk past lie about for whoever sees them. And Iris Peep, by the south road out of town, plays I spy: she says what a thing is like, in the words
## that anybody gets who looks at it closely, and you go and find what she means.
const Clear := preload("res://scripts/content/vale/rows.gd")
const S := "noticing"

func _init() -> void: id = "notice"
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))

## What people lose, and what it says for itself: [level, name, words]. New ones go at the end, because each has a bit in Game.flags.curios.
const CURIOS := [
	[1, "A button", "Four holes. One of them has been used more than the others."], [1, "Half a biscuit", "The other half is a mystery, and so is this half."], [1, "A very small key", "It's for a very small door. You look round. You look down."],
	[1, "A left glove", "It's pointing at something. You look. It's only pointing."], [3, "A letter to a duck", "It's been opened, neatly, by a beak."], [5, "A marble", "There's a very small moor in it. It's raining in there."],
	[8, "A list", "It says: EGGS. STRING. SORRY."], [10, "The end of a sausage", "Nobody has ever found the beginning."], [12, "A bootlace", "It's still done up."],
	[15, "A pressed flower", "It's from a book that somebody never finished. Page nine."], [18, "A tooth", "Not yours. You check."], [20, "A bus ticket", "You've no idea what a bus is. It's from Tuesday."],
	[22, "Somebody's lucky pebble", "It's got a face drawn on it. It looks as if it's had a bad week."], [25, "A pair of spectacles", "You put them on. Everything is exactly the same, but it's all very pleased to see you."], [28, "A crumb of cheese", "There's a queue of ants. You let them go first."],
	[31, "An apology", "It's folded very small. It doesn't say what for."], [34, "A bell with no clapper", "You ring it. You notice the quiet."], [37, "A thimble", "It's got a dent, from somebody being brave."],
	[40, "A map of this spot", "There's a cross on it. You're standing on the cross."], [43, "A candle end", "It went out in the middle of something."], [46, "Three feathers, tied together", "It's either a charm or a very small duster."],
	[49, "A chess piece", "It's a knight. It's facing the wrong way, and it won't be told."], [52, "A raindrop, dry", "Nobody is going to believe you."], [55, "A joke", "It's written on the back of a receipt. You laugh about it later, by yourself, at night."],
	[58, "A piece of a very big jigsaw", "Sky."], [61, "A lost sock", "You've got the other one. You've had it for years."], [64, "A shadow", "It's not attached to anything. You step over it, to be polite."],
	[67, "The missing page", "It's page nine. It's very good."], [70, "A song, partly hummed", "It's caught on a thistle. It goes on for eleven notes."], [73, "A spare minute", "You put it by. You'll want it later."],
	[76, "Yesterday's paper", "You're in it. \"NOBODY NOTICED,\" it says."], [79, "A snowflake", "It's the only one like it. You're nearly sure."], [83, "Somebody's train of thought", "It left without them."],
	[87, "A hole", "Somebody has lost a hole. You put it back where it goes."], [91, "The point", "You'd heard people miss it."], [96, "A small, exact copy of this moment", "You're in it, looking at something. You wave."]]
## What each level is good for.
const LEARN := [[1, "Look closely at anything new, and learn"], [1, "I spy, in Hearthmoor and close by"], [1, "Small things in the grass, while you walk"], [10, "Notice things while you work"], [15, "I spy, all over the near moor"], [25, "Small things show on the strip at the top"], [40, "I spy, anywhere you've been"], [40, "Two small things at a time"], [70, "Some small things turn out to be two"]]
## Iris never spies these: they are everywhere, or they move about, or they are not really there.
const DULL := ["glint", "fire", "trap", "my_satchel", "patch", "house_spot", "jk_button"]
## Points from Iris buy these.
const SHOP := [["quiz_glass", 6], ["advice_1", 3], ["tr_box_2", 7], ["scrap_easy", 8], ["advice_2", 12], ["scrap_hard", 25]]

func tables() -> Dictionary: return {
	"NPCS": {"no_iris": {"name": "Iris Peep", "examine": "She noticed you some time ago.", "model": "human", "look": "no_iris", "options": ["Talk-to", "I-spy", "Trade"]}},
	"LOOKS": {"no_iris": {"skin": "#b98a64", "hair": "#e8e4dc", "shirt": "#7c5cb4", "legs": "#3a2f4a", "feet": "#2a2028", "trim": "#e8c860", "head": "#4a7a6a", "show": [], "parts": ["hair_bun", "widehat", "bodice", "sleeves_wide", "skirt", "shoes", "necklace"]}},
	"OBJECTS": {"glint": {"name": "Something small", "model": "no_glint", "scale": 1.35, "opt": ["Look-closer"], "ex": "There's something there. You nearly walked past it.", "h": 0.5, "free": true}},
	"DIARIES": {"noticing": {"name": "Noticing Things", "giver": "no_iris", "tiers": {
		"easy": {"tasks": [["no_e1", "Look closely at 25 different things", {"do": ["firstlook", ""], "n": 25}], ["no_e2", "Find something that somebody lost", {"do": ["glint", ""]}], ["no_e3", "Find what Iris spied", {"do": ["spied", ""]}]], "rewards": {"items": [["advice_1", 2], ["coins", 2000]]}},
		"medium": {"tasks": [["no_m1", "Look closely at 150 different things", {"do": ["firstlook", ""], "n": 150}], ["no_m2", "Find what Iris spied 15 times", {"do": ["spied", ""], "n": 15}]], "rewards": {"items": [["advice_1", 6], ["coins", 20000]]}},
		"hard": {"tasks": [["no_h1", "Look closely at 500 different things", {"do": ["firstlook", ""], "n": 500}], ["no_h2", "Find 24 different lost things", {"do": ["curio", ""], "n": 24}]], "rewards": {"items": [["advice_2", 8], ["coins", 150000]]}},
		"elite": {"tasks": [["no_x1", "Find all %d lost things" % CURIOS.size(), {"do": ["curio", ""], "n": CURIOS.size()}], ["no_x2", "Find what Iris spied 100 times", {"do": ["spied", ""], "n": 100}]], "rewards": {"items": [["advice_2", 20], ["coins", 700000]]}}}}},
	"COLLECTION": {"Noticing": ["quiz_glass"]}}

func gifts() -> Array: return ["quiz_glass"]
func build_late(m: MapData) -> void:
	var at: Vector2i = Clear.clear(m, 67, 81)
	m.npc("no_iris", at.x, at.y, 1)

# ---------------------------------------------------------------- looking closely
## Everything that anybody looks at closely comes through here. The first time teaches something.
func looked(kind: String, what: String) -> void:
	_spied(kind, what)
	var k := "%s:%s" % [kind, what]
	var seen: Dictionary = Game.record.get("look", {})
	if seen.has(k): return
	Game.note("look", k)
	Game.note("firstlook")
	Game.add_xp(S, 10.0 + Game.lvl(S) * {"npc": 2.0, "object": 1.6, "item": 0.8}.get(kind, 1.0))
static func looks() -> int: return Game.record.get("look", {}).size()

# ---------------------------------------------------------------- small things
var _next := 60
var _was := Vector2i.ZERO
func started() -> void: _next = 60; _down = Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == "glint")

## The ones that are lying about now.
var _down: Array = []
func glints() -> Array:
	if not _down.is_empty(): _down = _down.filter(func(o: Variant) -> bool: return is_instance_valid(o) and not o.is_queued_for_deletion() and o in Game.world.objects)
	return _down
## Steps between one and the next. It is steps and not time: nobody notices anything new by standing still.
static func gap() -> int: return int(randf_range(70.0, 120.0) * (1.0 - Game.lvl(S) * 0.003) / Knacks.more(S))

func tick() -> void:
	var p: Player = Game.player
	for o: WorldObject in glints():
		o.data.left = int(o.data.left) - 1
		if int(o.data.left) <= 0 or o.dist(p.tile) > 40: Game.world.remove_object(o)
	if p.tile == _was or Game.aboard or p.tile.y >= MapData.SURFACE_H: return
	_was = p.tile
	_next -= 1
	if _next > 0: return
	_next = 12
	if glints().size() >= (2 if Game.lvl(S) >= 40 else 1): return
	if drop() != null: _next = gap()

## Puts one down somewhere near, in the open.
func drop() -> WorldObject:
	var w: World = Game.world
	var p: Player = Game.player
	for go in 24:
		var a := randf() * TAU
		var t := p.tile + Vector2i(Vector2.from_angle(a) * randf_range(4.0, 10.0))
		if not w.map.inside(t.x, t.y) or w.is_blocked(t) or w.object_at(t) != null or not w.paths.same_area(p.tile, t) or w.map.g(t.x, t.y) in MapData.NO_WALK: continue
		_down.append(w._add_object({"id": "glint", "x": t.x, "z": t.y, "rot": 0, "left": 130}))
		return _down[-1]
	return null

func act(o: WorldObject, opt: String) -> bool:
	if o.id != "glint": return false
	if opt != "Look-closer": return false
	Game.player.model.play("bend", 0.7)
	Game.world.remove_object(o)
	find()
	return true

static func curios() -> int:
	var n := 0
	for i in CURIOS.size(): if flag("curios") & (1 << i): n += 1
	return n

## What it turns out to be. Something new, about one time in three, if there is anything new to see at this level.
func find() -> void:
	var lv := Game.lvl(S)
	var fresh: Array = range(CURIOS.size()).filter(func(i: int) -> bool: return int(CURIOS[i][0]) <= lv and not flag("curios") & (1 << i))
	var old: Array = range(CURIOS.size()).filter(func(i: int) -> bool: return int(CURIOS[i][0]) <= lv)
	var is_new := not fresh.is_empty() and randf() < 0.34
	var i: int = (fresh if is_new else old).pick_random()
	var c: Array = CURIOS[i]
	is_new = not flag("curios") & (1 << i)
	Game.say("%s. %s" % [c[1], c[2]])
	Game.add_xp(S, (25.0 + lv * 9.0) * (1.6 if is_new else 1.0))
	Game.note("glint")
	Sfx.play("pickup")
	if is_new:
		Game.flags["curios"] = flag("curios") | (1 << i)
		Game.note("curio", str(i))
		Sfx.jingle("log_entry")
		Game.say("You put it in your pocket, for the shelf. That's %d of %d lost things." % [curios(), CURIOS.size()], Color("#7f0000"))
	_beside(lv)
	if lv >= 70 and randf() < 0.25: _beside(lv)

## What it was lying on, or next to.
func _beside(lv: int) -> void:
	var r := randf()
	if r < 0.55: Game.give("coins", randi_range(4 + lv, 14 + lv * 5))
	elif r < 0.72: Game.give(["mossleaf_seed", "bitterwort_seed", "silverthyme_seed", "emberroot_seed", "dreamcap_seed", "frostbloom_seed"][clampi(randi_range(0, 1 + lv / 18), 0, 5)], randi_range(1, 3))
	elif r < 0.86: Game.give(["mind_rune", "nature_rune", "law_rune", "death_rune"][clampi(randi_range(0, 1 + lv / 25), 0, 3)], randi_range(3, 8 + lv / 6))
	elif r < 0.93: Game.give(["uncut_sapphire", "uncut_emerald", "uncut_ruby", "uncut_diamond"][clampi(randi_range(0, lv / 25), 0, 3)])
	elif r < 0.96 and Game.owned("scrap_easy") == 0: Game.give("scrap_easy")

# ---------------------------------------------------------------- I spy
## Game.flags.spy: {kind, id, where, line}
static func spy() -> Dictionary: return Game.flags.get("spy", {})

## Where on the map something stands, by the smallest named place that holds it.
static func place(t: Vector2i) -> String:
	var best := ""
	var least := 1 << 30
	for a: Dictionary in Game.world.map.areas:
		if String(a.get("name", "")) == "" or not a.rect.has_point(t) or a.rect.get_area() >= least: continue
		best = a.name
		least = a.rect.get_area()
	return best

## Everything that she could mean: out of doors, in a place where the player has been, always there, and with something to say for itself.
static func choices() -> Array:
	var been: Dictionary = Game.record.get("visit", {})
	var lv := Game.lvl(S)
	var reach := 45 if lv < 15 else (110 if lv < 40 else 9999)
	var out := {}
	var add := func(kind: String, id: String, def: Dictionary, t: Vector2i) -> void:
		var line: String = def.get("examine", def.get("ex", ""))
		var k := kind + ":" + id
		if line.length() < 18 or id in DULL or out.has(k) or t.y >= MapData.SURFACE_H or t.distance_to(Vector2i(63, 63)) > reach: return
		var where := place(t)
		if where == "" or not (where == "Hearthmoor" or been.has(where)) or String(def.name).to_lower() in line.to_lower(): return
		out[k] = {"kind": kind, "id": id, "where": where, "line": line}
	for o: WorldObject in Game.world.objects: if not WorldObject.row(o.id).has("if") and not o.depleted: add.call("object", o.id, {"name": o.def.name, "ex": WorldObject.row(o.id).get("ex", "")}, o.tile)
	for n: Npc in Game.world.npcs: if not n.def.has("if") and not n.temp and not n.def.get("called", false) and not n.def.has("disguise"): add.call("npc", n.id, n.def, n.spawn)
	return out.values()

static func ask() -> Dictionary:
	var l := choices()
	var was: Array = Game.flags.get("spy_last", [])
	l = l.filter(func(q: Dictionary) -> bool: return not q.id in was)
	if l.is_empty(): return {}
	var q: Dictionary = l.pick_random()
	Game.flags["spy"] = q
	was.append(q.id)
	Game.flags["spy_last"] = was.slice(-12)
	return q

static func clue() -> String: return "\"I spy, in %s: %s\"" % [spy().where, spy().line] if not spy().is_empty() else ""

## Did they look at the right thing?
static func _spied(kind: String, what: String) -> void:
	var q := spy()
	if q.is_empty() or q.kind != kind or q.id != what: return
	Game.flags.erase("spy")
	var run := flag("spy_run") + 1
	Game.flags["spy_run"] = run
	var pts := 2 if run % 5 == 0 else 1
	Game.flags["peeps"] = flag("peeps") + pts
	Game.add_xp(S, 100.0 + Game.lvl(S) * 26.0)
	Game.note("spied")
	Sfx.jingle("task_done")
	Game.say("That's what she meant! %s for Iris. That's %d in a row." % ["Two points" if pts == 2 else "A point", run], Color("#7f0000"))

func play_spy() -> void:
	if not spy().is_empty():
		Game.hud.choose(clue(), ["I'm still looking.", "I give up. What was it?"], func(i: int) -> void:
			if i != 1: return
			var d: Dictionary = DB.NPCS[spy().id] if spy().kind == "npc" else WorldObject.row(spy().id)
			Game.say("\"It was %s,\" says Iris. \"You'll see it everywhere, now.\"" % Count.many(1, Count.low(d.name)))
			Game.flags.erase("spy"); Game.flags["spy_run"] = 0)
		return
	if ask().is_empty(): Game.say("\"I've run out of things you've been near,\" says Iris. \"Go somewhere, and come back.\""); return
	Game.say(clue(), Color("#2050a0"))
	Game.say("Find it, and look closely at it.")

# ---------------------------------------------------------------- the glass
func item_options(item: String) -> Array: return ["Look-through"] if item == "quiz_glass" else []
func item_act(item: String, _slot: int, opt: String) -> bool:
	if item != "quiz_glass" or opt != "Look-through": return false
	Game.player.model.play("think", 1.2)
	Game.say(through())
	return true

## What can be seen through it: the nearest small thing, or how warm you are.
func through() -> String:
	var p: Player = Game.player
	var l := glints()
	if not l.is_empty(): return "Something glints, %s." % way(l[0].tile)
	if not spy().is_empty():
		var d := 9999.0
		for e: Entity in (Game.world.npcs if spy().kind == "npc" else Game.world.objects): if e.id == spy().id and e.tile.y < MapData.SURFACE_H: d = minf(d, Vector2(e.tile - p.tile).length())
		return "Through the glass, everything looks %s." % ("red hot" if d < 6 else ("hot" if d < 14 else ("warm" if d < 30 else ("a bit warm" if d < 60 else "cold"))))
	return "You can see a very large eye. It's yours."
static func way(t: Vector2i) -> String:
	var d := Vector2(t - Game.player.tile)
	return "%d paces to the %s" % [maxi(1, roundi(d.length())), ["east", "south-east", "south", "south-west", "west", "north-west", "north", "north-east"][wrapi(roundi(d.angle() / (TAU / 8.0)), 0, 8)]]

# ---------------------------------------------------------------- while doing something else
## Whoever is good at it sees things out of the corner of an eye, while they work.
func noted(kind: String, what: String, _n: int) -> void:
	match kind:
		"chop", "mine", "fish": if randf() * 4000.0 < Game.lvl(S) - 9.0: Game.say("You notice something, half under your foot."); find()
		"visit": if what != "" and int(Game.record.get("visit", {}).get(what, 0)) == 1: Game.add_xp(S, 20.0 + Game.lvl(S) * 6.0)
		"corner": Game.add_xp(S, 60.0 + Game.lvl(S) * 14.0)

# ---------------------------------------------------------------- Iris
func npc_act(n: Npc, opt: String) -> bool:
	if n.id != "no_iris": return false
	match opt:
		"I-spy": play_spy()
		"Trade": trade()
		_: return false
	return true

func trade() -> void:
	Game.hud.pick("You have %d of Iris's points." % flag("peeps"), SHOP.map(func(q: Array) -> String: return "%s: %d" % [DB.item_name(q[0]), q[1]]), func(i: int) -> void: buy(i))
func buy(i: int) -> bool:
	if flag("peeps") < int(SHOP[i][1]): Game.say("That's %d points, and you've got %d." % [SHOP[i][1], flag("peeps")]); return false
	if SHOP[i][0] == "quiz_glass" and Game.owns("quiz_glass"): Game.say("You've got one. You're looking through it."); return false
	Game.flags["peeps"] = flag("peeps") - int(SHOP[i][1])
	Game.give(SHOP[i][0])
	return true

func talk(t: Talk, who: String, _opt: String) -> bool:
	if who != "no_iris": return false
	await t.npc("You've got a bit of toast on your collar. It's been there since the bridge." if looks() < 10 else ["You looked at that as if it was a person. That's how you do it.", "Something's different about you. No, don't tell me. ...It's the other boot.", "There. Behind you. No, it's gone."][randi() % 3])
	while true:
		match await t.ask(["What are you looking at?", "Play I spy.", "What have I found?", "Goodbye."]):
			0:
				await t.npc("Everything. Nobody looks at anything. They walk straight past it, to get to something else, and then they walk past that.")
				await t.npc("Look closely at a thing you've never looked at before, and you'll learn something. Every single time. There's hundreds. And keep an eye on the ground when you're out walking. People drop things.")
				await t.npc("Or play I spy with me. I'll tell you what a thing's like, and where it is. You go and look at it.")
			1: t.leave(); play_spy(); return true
			2: t.leave(); shelf(); return true
			_: return true
	return true

## Everything that has been picked up, and what is still out there.
func shelf() -> void:
	var ws: Control = Game.hud.windows
	Game.hud.close_windows()
	var win: Panel = ws.open("shelf", "The shelf", Vector2(560, 480), "parchment")
	Ui.label(win, "Things looked at closely: %d     Lost things found: %d of %d" % [looks(), curios(), CURIOS.size()], Vector2(0, 42), Color("#000080"), 18, 560, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(win, Rect2(14, 72, 532, 396))
	v.add_theme_constant_override("separation", 2)
	# What has been found comes first, then how much more there is to see, now and later.
	var rows: Array = []
	var more := 0
	var later: Array = []
	for i in CURIOS.size():
		if flag("curios") & (1 << i): rows.append(["%s. %s" % [CURIOS[i][1], CURIOS[i][2]], true])
		elif int(CURIOS[i][0]) <= Game.lvl(S): more += 1
		else: later.append(CURIOS[i])
	if more > 0: rows.append(["%s more, lying about somewhere, for you to notice." % Ui.commas(more), false])
	if not later.is_empty(): rows.append(["%s you'd walk straight past, for now. The next is for level %d." % [Count.many(later.size(), "thing"), later[0][0]], false])
	for q: Array in rows:
		var row := Label.new()
		row.text = q[0]
		row.add_theme_font_override("font", Ui.font)
		row.add_theme_font_size_override("font_size", 17)
		row.add_theme_color_override("font_color", Color("#2a1f14") if q[1] else Color("#9a8a6a"))
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.custom_minimum_size.x = 510
		v.add_child(row)

func shots(t: Node) -> void:
	var n: Npc = Game.world.npcs.filter(func(q: Npc) -> bool: return q.id == "no_iris")[0]
	t.go(n.tile.x + 2, n.tile.y + 1, 0, 26, 8); await t.snap("n_iris")
	seed(4); Game.player.teleport(Vector2i(48, 98)); t.go(48, 98, 0, 36, 11); var g := drop(); if g != null: t.go(g.tile.x + 1, g.tile.y, 0, 36, 7)
	await t.snap("n_glint", 1.0)
	Game.xp[S] = float(DB.xp_for(40)); Game.flags["curios"] = 0b1011011101; shelf(); await t.snap("n_shelf", 0.6); Game.hud.close_windows()
	Game.hud.show_tab("stats"); await t.snap("n_skills", 0.6)
	Game.hud.windows.open_guide(S); await t.snap("n_guide", 0.6); Game.hud.close_windows()

func test(t: Node) -> void:
	var p: Player = Game.player
	t.fresh(1)
	for k: String in ["look", "firstlook", "glint", "curio", "spied"]: Game.record.erase(k)
	for k: String in ["curios", "spy", "peeps", "spy_run", "spy_last"]: Game.flags.erase(k)
	var x: float = Game.xp[S]
	looked("npc", "cow"); t.check(Game.xp[S] > x and looks() == 1, "the first look at a cow teaches something"); x = Game.xp[S]
	looked("npc", "cow"); t.check(Game.xp[S] == x, "the second one is only a cow")
	# Small things turn up when somebody walks, and not when they stand about.
	p.teleport(Vector2i(48, 98)); _next = 3; t.ticks(20); t.check(glints().is_empty(), "nothing turns up for somebody who stands still")
	var path := [Vector2i(52, 98), Vector2i(48, 98)]
	for i in 12: if glints().is_empty(): p.walk_to(path[i % 2]); t.ticks(5)
	t.check(glints().size() == 1, "something small turns up when you walk")
	if not glints().is_empty():
		var g: WorldObject = glints()[0]; x = Game.xp[S]
		p.interact(g, "Look-closer"); t.until(func() -> bool: return glints().is_empty(), 30)
		t.check(Game.xp[S] > x and Game.record.has("glint"), "and it's worth a look")
	# Finding things teaches, and a new level can bring something new to find, so this goes on until there is nothing left.
	var there := func() -> int: return CURIOS.filter(func(c: Array) -> bool: return int(c[0]) <= Game.lvl(S)).size()
	seed(5); for i in 300: if curios() < there.call(): find()
	t.check(curios() == there.call(), "at level %d there are %d lost things to find" % [Game.lvl(S), curios()])
	# I spy
	t.fresh(30); Game.record["visit"] = {"Millbrook Farm": 1, "Saltwhistle Docks": 1}
	var l := choices(); t.check(l.size() > 40 and l.all(func(q: Dictionary) -> bool: return q.where in ["Hearthmoor", "Millbrook Farm", "Saltwhistle Docks"]), "Iris has %d things to spy, in places you've been" % l.size())
	var q := ask(); t.check(not q.is_empty() and clue() != "", clue())
	looked("object" if q.kind == "npc" else "npc", q.id); t.check(not spy().is_empty(), "the wrong thing isn't it"); x = Game.xp[S]
	looked(q.kind, q.id); t.check(spy().is_empty() and flag("peeps") == 1 and Game.xp[S] > x + 500.0, "the right one is a point")
	for i in 4: q = ask(); looked(q.kind, q.id)
	t.check(flag("peeps") == 6 and buy(0) and Game.owns("quiz_glass") and flag("peeps") == 0, "five in a row is a point more, and buys a glass")
	ask(); t.check("looks" in through(), through()); drop(); t.check("glints" in through(), through())
	for o: WorldObject in glints(): Game.world.remove_object(o)
	t.check(CURIOS.size() < 60, "there's a bit for every one of them")
	await t.talk("no_iris", {"looking at": 1})
