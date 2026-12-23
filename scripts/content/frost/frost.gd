extends Pack
## Old Jack's Yard. Jack sits down in the snow, and it gets colder for as long as he stays. Six people keep four braziers going until he is warm
## enough to get up and leave. It uses Woodcutting, Fletching, Firemaking and Construction, and pays by level, so anybody can come.
const T := MapData.T
const YARD := "Old Jack's Yard"
const W := 38
const H := 32
const FIRES := [[9, 8], [28, 8], [9, 23], [28, 23]]
const ROOTS := [[3, 15], [34, 15], [18, 3], [19, 28]]
const HELPERS := 5
## How cold Jack is when he sits down. Every fire takes some away each tick, and he gets some back when there is none.
const COLD := 1000.0
const REST := 40
const WANT := 300
const SHOP := [["jk_skates", 40], ["jk_earmuffs", 50], ["jk_scarf", 45], ["jk_mittens", 45], ["jk_globe", 25], ["tr_box_2", 9], ["advice_1", 14], ["advice_2", 42]]

func _init() -> void: id = "frost"
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))

func tables() -> Dictionary: return {
	"NPCS": {
		"jk_jack": {"name": "Old Jack", "examine": "He is not cruel. He is just sitting down for a bit. He is minus forty.", "model": "slump", "size": 3, "scale": 1.7, "tint": {"vc": "#d8ecff", "glow": "#80c8ff"}, "options": ["Look-at"]},
		"jk_nan": {"name": "Nan Tinder", "examine": "She has lit more fires than you have had hot dinners. She made the dinners as well.", "model": "human", "look": "jk_nan", "options": ["Talk-to", "Trade"]},
		"jk_helper": {"name": "Helper", "examine": "They came for the parcels, and stayed because their boots froze.", "model": "human", "look": "jk_helper", "options": ["Thaw", "Look-at"], "called": true}},
	"LOOKS": {"jk_nan": {"skin": "#d8a080", "hair": "#e8e8e4", "shirt": "#a8402a", "legs": "#4a3a34", "feet": "#2a1f18", "trim": "#f0d890", "show": [], "parts": ["hair_bun", "bodice", "sleeves", "apron", "skirt", "boots"]},
		"jk_helper": {"skin": "#d8a880", "hair": "#4a3424", "shirt": "#3f6a8a", "legs": "#3a3a42", "feet": "#2a231c", "trim": "#d8d0b8", "show": [], "parts": ["hood", "tunic", "sleeves", "gauntlets", "trousers", "boots"], "head": "#3f6a8a", "variants": [{"shirt": "#8a3a30", "head": "#8a3a30"}, {"shirt": "#4a7a3a", "head": "#4a7a3a", "skin": "#8a5a3a"}, {"shirt": "#6a4a8a", "head": "#6a4a8a"}, {"shirt": "#b08a3a", "head": "#b08a3a", "skin": "#5f3d28"}, {"shirt": "#3f6a8a"}]}},
	"OBJECTS": {
		"jk_gate": {"name": "Frozen gate", "model": "way_frost", "opt": ["Go-through", "Look-at"], "ex": "Cold comes out of it like water. Somebody has written BRING AN AXE.", "h": 2.4},
		"jk_out": {"name": "Way out", "model": "ladder", "opt": ["Climb-out"], "ex": "It is warmer up there. It is warmer everywhere.", "h": 2.4},
		"jk_fire": {"name": "Brazier", "model": "jk_brazier_cold", "opt": ["Light"], "ex": "One of four.", "h": 1.6},
		"jk_roots": {"name": "Frozen roots", "model": "big_root", "opt": ["Chop"], "ex": "Dead wood, and a lot of it.", "h": 1.4}},
	"CLIMATES": {"jk_yard": ["#8aa8c8", "#c8dcec", 14.0, 44.0, "#b0c4dc", 0.74, "#e8f0ff", 0.60]},
	"COLLECTION": {"Old Jack": ["jk_skates", "jk_earmuffs", "jk_scarf", "jk_mittens", "jk_globe", "pet_flake"]},
	"DIARIES": {"frost": {"name": "Old Jack's Yard", "giver": "jk_nan", "tiers": {
		"easy": {"tasks": [["jk_e1", "See Old Jack off", {"do": ["jack", ""]}], ["jk_e2", "Thaw somebody out", {"do": ["thaw", ""]}]], "rewards": {"items": [["advice_1", 1], ["coins", 2000]]}},
		"medium": {"tasks": [["jk_m1", "See Old Jack off 10 times", {"do": ["jack", ""], "n": 10}], ["jk_m2", "Mend 10 braziers", {"do": ["jackmend", ""], "n": 10}]], "rewards": {"items": [["advice_2", 2], ["coins", 20000]]}},
		"hard": {"tasks": [["jk_h1", "Earn 1,000 points in one sitting", {"do": ["jackbig", ""]}], ["jk_h2", "See Old Jack off 50 times", {"do": ["jack", ""], "n": 50}]], "rewards": {"items": [["advice_2", 8], ["coins", 150000]]}},
		"elite": {"tasks": [["jk_x1", "See Old Jack off 150 times", {"do": ["jack", ""], "n": 150}]], "rewards": {"items": [["advice_2", 20], ["coins", 700000]]}}}}}}

func gifts() -> Array: return ["jk_logs", "jk_kindling", "jk_skates", "jk_earmuffs", "jk_scarf", "jk_mittens", "jk_globe", "jk_parcel", "pet_flake"]

func build(m: MapData) -> void:
	var p := m.cave(YARD, W, H, "frost", "jk_yard")
	p.blob(W / 2.0, H / 2.0, W / 2.0 - 1, H / 2.0 - 1, T.SNOW, 0.04, -1, 4.0)
	p.blob(W / 2.0, H / 2.0, 7, 6, T.ICE, 0.1)
	for i in FIRES.size(): p.obj("jk_fire", FIRES[i][0], FIRES[i][1], 0, {"k": i})
	for a: Array in ROOTS: p.obj("jk_roots", a[0], a[1])
	p.obj("jk_out", 18, 25)
	p.npc("jk_nan", 21, 25, 1)
	for a: Array in [[5, 5], [32, 5], [5, 26], [32, 26], [13, 4], [24, 4], [13, 27], [25, 27]]: p.put("snow_drift", a[0] + 0.5, a[1] + 0.5, a[0] * 40, 1.2, 0, false)
	for a: Array in [[4, 11], [33, 11], [4, 20], [33, 20]]: p.put("snow_pine", a[0] + 0.5, a[1] + 0.5, 0, 1, 0, true)
	p.cave_walls("icewall")

func build_late(m: MapData) -> void:
	var at: Vector2i = preload("res://scripts/content/vale/rows.gd").clear(m, 80, 44)
	var c: Array = m.plots[YARD]
	m.obj("jk_gate", at.x, at.y, 0, {"to": [c[0] + 18, c[1] + 26]})
	for o: Dictionary in m.objects: if o.id == "jk_out": o["to"] = [at.x, at.y + 1]
	m.icons.append(["dungeon", at.x, at.y])

# ---------------------------------------------------------------- a sitting
var _on := false
var _cold := 0.0
var _wait := 0
var _points := 0
var _fires: Array = []
var _objs: Array = []
var _team: Array = []
var _jack: Npc
var _gust := 0
var _panel: Control
var _label: Label

func org() -> Vector2i:
	var c: Array = Game.world.map.plots.get(YARD, [0, 0]) if Game.world.map.plots.has(YARD) else []
	if not c.is_empty(): return Vector2i(c[0], c[1])
	for z: Dictionary in Game.world.map.zones: if z.name == YARD: return z.rect.position
	return Vector2i.ZERO
func here() -> bool: return Game.world.map.zone_at(Game.player.tile).get("name", "") == YARD
func running() -> bool: return _on and _wait <= 0
func lit() -> int: return _fires.filter(func(f: Dictionary) -> bool: return f.st == "lit").size()

func started() -> void:
	_leave()
	_objs.clear()

func tick() -> void:
	if not here():
		if _on: _leave()
		return
	if not _on: _enter()
	if _wait > 0:
		_wait -= 1
		if _wait == 0: _sit()
		_show()
		return
	_burn()
	_blow()
	for h: Dictionary in _team: _help(h)
	_show()
	if _cold <= 0.0: _done()

func _enter() -> void:
	_on = true
	_wait = 12
	_points = 0
	_objs = Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == "jk_fire")
	_objs.sort_custom(func(a: WorldObject, b: WorldObject) -> bool: return int(a.data.k) < int(b.data.k))
	_reset()
	var names: Array = Game.folk.map(func(m: Dictionary) -> String: return m.name)
	names.shuffle()
	for i in HELPERS:
		var n := Game.world._add_npc("jk_helper", org() + Vector2i(14 + i * 2, 22), 0)
		n.temp = true
		n.scripted = true
		n.def = n.def.duplicate()
		n.def.name = names[i] if i < names.size() else "Helper"
		_team.append({"n": n, "job": "chop", "bag": 0, "path": [] as Array[Vector2i], "t": 0, "fire": i % 4, "root": i + 1, "frozen": false})
	Game.world._wake()
	Game.say("Old Jack is about to sit down. Chop the roots, carve them, and keep the braziers fed.", Color("#2050a0"))

## Jack never meant anybody any harm. Whoever falls over in his yard is carried out by Nan, and keeps everything.
func rescued() -> bool:
	if not _on: return false
	var p: Player = Game.player
	Game.hp = Game.max_hp()
	p.dying = false
	p.model.shot = ""
	_leave()
	for o in Game.world.objects: if o.id == "jk_gate": p.teleport(o.tile + Vector2i(0, 1)); break
	Game.say("You wake up outside the gate, in a blanket. Nan has gone back in for the others.", Color("#7f0000"))
	Game.stats_changed.emit()
	return true

func _reset() -> void:
	_fires.clear()
	for i in FIRES.size(): _fires.append({"st": "cold", "fuel": 0}); _paint(i)

func _sit() -> void:
	_cold = COLD
	_points = 0
	_gust = Game.ticks + 25
	_reset()
	_jack = Game.world._add_npc("jk_jack", org() + Vector2i(W / 2 - 1, H / 2 - 1), 0)
	_jack.temp = true
	_jack.scripted = true
	Game.world._wake()
	_jack.say("Oof. That's better.", 4.0)
	Game.say("Old Jack sits down. It gets very cold.", Color("#2050a0"))
	Sfx.play("wind")

func _leave() -> void:
	_on = false
	_team.clear()
	_jack = null
	if Game.world != null: for n: Npc in Game.world.npcs.duplicate(): if n.id in ["jk_helper", "jk_jack"]: Game.world.remove_npc(n)
	Hazard.clear()
	if is_instance_valid(_panel): _panel.queue_free()
	_panel = null
	if Game.world == null: return
	for i: String in ["jk_logs", "jk_kindling"]: if Game.count(i) > 0: Game.remove_item(i, Game.count(i))

func _paint(i: int) -> void:
	if i >= _objs.size(): return
	var o: WorldObject = _objs[i]
	var st: String = _fires[i].st
	o.set_model({"lit": "jk_brazier_lit", "cold": "jk_brazier_cold", "broken": "jk_brazier_broken"}[st])
	o.def.options = {"lit": ["Feed"], "cold": ["Light"], "broken": ["Mend"]}[st]

func _burn() -> void:
	for i in _fires.size():
		var f: Dictionary = _fires[i]
		if f.st != "lit": continue
		f.fuel -= 1
		if f.fuel <= 0: f.st = "cold"; _paint(i)
	# More people in the yard make the same difference as a warm day.
	_cold = clampf(_cold - [-0.7, 0.55, 1.15, 1.8, 2.5][lit()], 0.0, COLD)

## Jack breathes out. It puts a fire out, breaks one, or freezes whoever is standing about.
func _blow() -> void:
	if Game.ticks < _gust: return
	_gust = Game.ticks + randi_range(16, 28)
	if not is_instance_valid(_jack): return
	_jack.play("attack", 1.0)
	Sfx.play("wind", 0.7)
	match randi_range(0, 3):
		0:
			var l := range(4).filter(func(i: int) -> bool: return _fires[i].st == "lit")
			if l.is_empty(): return
			var i: int = l.pick_random()
			_fires[i] = {"st": "broken" if randf() < 0.45 else "cold", "fuel": 0}
			_paint(i)
			Game.say("Jack sneezes. The %s brazier %s." % [["north-west", "north-east", "south-west", "south-east"][i], "falls to bits" if _fires[i].st == "broken" else "goes out"], Color("#2050a0"))
		1:
			var l := _team.filter(func(h: Dictionary) -> bool: return not h.frozen)
			if l.is_empty(): return
			var h: Dictionary = l.pick_random()
			h.frozen = true
			h.thaw = Game.ticks + 70
			h.n.say("I c-c-can't f-f-feel my...", 4.0)
			Game.say("%s has frozen solid." % h.n.def.name, Color("#2050a0"))
		_:
			var lv := Game.combat_level()
			Hazard.strike(Hazard.around(Game.player.tile, 1), 4, 1 + lv / 25, 3 + lv / 9, "#a0d8ff", func(hit: bool) -> void: if hit: Game.player.stunned = 3; Game.say("A drift lands on your head."))

func _score(n: int) -> void: _points += n

# ---------------------------------------------------------------- the others
func _help(h: Dictionary) -> void:
	var n: Npc = h.n
	if not is_instance_valid(n): return
	if h.frozen:
		if Game.ticks > int(h.get("thaw", 0)): h.frozen = false
		return
	if not h.path.is_empty():
		n.travel([h.path.pop_front()] as Array[Vector2i])
		return
	if h.t > 0: h.t -= 1; return
	match h.job:
		"chop":
			if h.bag >= 5:
				h.job = "feed"
				h.fire = _needy(h.fire)
				_go(h, _objs[h.fire])
				return
			# Everybody has their own favourite corner, and stands a little apart from the others.
			var o: WorldObject = _roots()[h.root % ROOTS.size()]
			if n.dist(o.tile) > 1: _go(h, o); return
			n.face_target = o
			n.play("chop", 0.6)
			h.bag += 1
			h.t = 5
		"feed":
			var i: int = h.fire
			if n.dist(_objs[i].tile) > 1: h.fire = _needy(i); _go(h, _objs[h.fire]); return
			n.face_target = _objs[i]
			var f: Dictionary = _fires[i]
			n.play("use", 0.5)
			match f.st:
				"broken": f.st = "cold"; h.t = 9
				"cold": f.st = "lit"; f.fuel = 22; h.t = 5
				"lit":
					f.fuel = mini(90, f.fuel + 9)
					h.bag -= 1
					h.t = 3
			_paint(i)
			if h.bag <= 0: h.job = "chop"

## The brazier that most needs somebody, with a liking for the one they are at.
func _needy(was: int) -> int:
	var l: Array = range(4)
	l.sort_custom(func(a: int, b: int) -> bool: return int(_fires[a].fuel) - (12 if a == was else 0) < int(_fires[b].fuel) - (12 if b == was else 0))
	return l[0] if randf() < 0.6 else l[1]

func _nearest(t: Vector2i) -> WorldObject:
	var best: WorldObject = null
	for o in Game.world.objects: if o.id == "jk_roots" and (best == null or o.dist(t) < best.dist(t)): best = o
	return best

func _roots() -> Array: return Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == "jk_roots")

func _go(h: Dictionary, o: WorldObject) -> void:
	h.path = Game.world.path_to_entity(h.n.tile, o)
	# Stop short of a place where somebody is already standing.
	while h.path.size() > 1 and o.dist(h.path[-2]) <= 1 and _team.any(func(q: Dictionary) -> bool: return q != h and is_instance_valid(q.n) and q.n.tile == h.path[-1]): h.path.pop_back()
	if h.path.is_empty(): h.t = 4

# ---------------------------------------------------------------- what the player does
func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"jk_gate":
			if opt == "Look-at": Game.say("%s You have seen him off %d times." % [o.def.examine, flag("jk_wins")])
			else: Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "It is like walking into a wall, if the wall were February.")
		"jk_out": Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "You can feel your ears again. You wish that you could not.")
		"jk_roots": _chop(o)
		"jk_fire": _tend(o)
		_: return false
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if e.id == "jk_fire" and item in ["jk_logs", "jk_kindling", "tinderbox", "hammer"]: _tend(e as WorldObject); return true
	return false

func item_options(item: String) -> Array: return ["Carve"] if item == "jk_logs" else (["Open"] if item == "jk_parcel" else (["Shake"] if item == "jk_globe" else []))

func item_act(item: String, slot: int, opt: String) -> bool:
	match [item, opt]:
		["jk_logs", "Carve"]: _carve()
		["jk_parcel", "Open"]: Game.remove_at(slot); _open()
		["jk_globe", "Shake"]: Game.world.burst(Game.player.position + Vector3(0, 2.2, 0), Color.WHITE, 30); Game.say("It snows, a little, on you.")
		_: return false
	return true

func use_items(a: String, b: String, _x: int, _y: int) -> bool:
	if a == "knife" and b == "jk_logs": _carve(); return true
	return false

func _chop(o: WorldObject) -> void:
	if not running(): Game.say("Wait until he has sat down."); return
	var axe := Game.best_tool("axe", "woodcutting")
	if axe < 0: Game.say("You need an axe. Nan has a spare one."); return
	if Game.free_slots() == 0: Game.say("Your satchel is full."); return
	var p: Player = Game.player
	p.model.hold(DB.TOOLS[axe] + "_axe", "")
	p.face_target = o
	p.start("chop", 3, func() -> bool:
		if not running() or Game.free_slots() == 0: return Actions._end_gather()
		Sfx.play("chop", 0.7)
		if randf() > clampf(0.45 + Game.cur("woodcutting") * 0.004 + axe * 0.03, 0.0, 0.95): return true
		Game.add_item("jk_logs")
		Game.add_xp("woodcutting", 3.0 + Game.lvl("woodcutting") * 0.4)
		return true)

func _carve() -> void:
	if not Game.has("jk_logs"): return
	if not Game.has_tool("knife"): Game.say("You need a knife."); return
	Game.player.start("craft", 2, func() -> bool:
		if not Game.has("jk_logs") or not here(): return false
		Game.remove_item("jk_logs")
		Game.add_item("jk_kindling")
		Game.add_xp("fletching", 4.0 + Game.lvl("fletching") * 0.6)
		_score(2)
		Sfx.play("craft", 0.5)
		return true)

func _tend(o: WorldObject) -> void:
	var i := int(o.data.k)
	if not running(): Game.say("Wait until he has sat down."); return
	var p: Player = Game.player
	p.face_target = o
	var f: Dictionary = _fires[i]
	match f.st:
		"broken":
			if not Game.has_tool("hammer"): Game.say("You need a hammer to put it back together."); return
			p.model.hold("hammer", "")
			p.start("smith", 5, func() -> bool:
				if _fires[i].st == "broken":
					_fires[i].st = "cold"
					_paint(i)
					Game.add_xp("construction", 20.0 + Game.lvl("construction") * 4.0)
					_score(25)
					Game.note("jackmend")
					Sfx.play("smith")
				return Actions._end_gather())
		"cold":
			if not Game.has("tinderbox"): Game.say("You need a tinderbox."); return
			p.start("craft", 3, func() -> bool:
				if _fires[i].st == "cold":
					_fires[i] = {"st": "lit", "fuel": 24}
					_paint(i)
					Game.add_xp("firemaking", 20.0 + Game.lvl("firemaking") * 5.0)
					_score(25)
					Sfx.play("fire")
				return false)
		_:
			if not Game.has("jk_logs") and not Game.has("jk_kindling"): Game.say("You have nothing to burn. The roots are by the walls."); return
			p.start("bend", 2, func() -> bool:
				if not running() or _fires[i].st != "lit": return false
				var good := Game.has("jk_kindling")
				if not good and not Game.has("jk_logs"): return false
				Game.remove_item("jk_kindling" if good else "jk_logs")
				_fires[i].fuel = mini(90, int(_fires[i].fuel) + (14 if good else 8))
				Game.add_xp("firemaking", (6.0 + Game.lvl("firemaking") * 3.0) if good else (4.0 + Game.lvl("firemaking") * 1.8))
				_score(15 if good else 8)
				Game.note("light", "jk_kindling" if good else "jk_logs")
				Sfx.play("fire", 0.4)
				return true)

func npc_act(n: Npc, opt: String) -> bool:
	match [n.id, opt]:
		["jk_helper", "Thaw"]: _thaw(n)
		["jk_helper", "Look-at"]: Game.say(n.def.examine)
		["jk_jack", "Look-at"]: Game.say("%s He is about %d%% as cold as he was when he sat down." % [n.def.examine, roundi(_cold / COLD * 100.0)])
		["jk_nan", "Trade"]: _swap()
		_: return false
	return true

func _thaw(n: Npc) -> void:
	for h: Dictionary in _team:
		if h.n != n: continue
		if not h.frozen: n.say("I'm all right! Get the north one!", 2.0); return
		h.frozen = false
		h.t = 2
		Game.player.play("use", 0.7)
		Game.add_xp("hitpoints", 8.0 + Game.lvl("hitpoints") * 1.2)
		_score(30)
		Game.note("thaw")
		n.say(["Oh, that's BETTER.", "Thanks! I could hear everything, you know.", "Is it still today?"].pick_random(), 3.0)

# ---------------------------------------------------------------- the end of it
func _done() -> void:
	_cold = 0.0
	_wait = REST
	Hazard.clear()
	if is_instance_valid(_jack):
		_jack.say("Hm. Stuffy in here.", 4.0)
		var j := _jack
		Game.world.later(5, func() -> void: if is_instance_valid(j): Game.world.remove_npc(j))
		_jack = null
	Sfx.jingle("task_done")
	for h: Dictionary in _team: h.frozen = false; h.path = [] as Array[Vector2i]; h.bag = 0; h.job = "chop"
	if _points < WANT: Game.say("Old Jack gets up and goes. You earned %d points, and a parcel wants %d." % [_points, WANT], Color("#7f0000")); _reset(); return
	Game.flags["jk_wins"] = flag("jk_wins") + 1
	Game.add_xp("firemaking", 40.0 + Game.lvl("firemaking") * 55.0)
	var n := 1 + _points / 700
	for i in n: Game.give("jk_parcel")
	Game.flags["jk_flakes"] = flag("jk_flakes") + 1 + _points / 350
	Game.note("jack")
	if _points >= 1000: Game.note("jackbig")
	Game.say("Old Jack gets up and goes. %d points: %d parcel%s, and %d snowflakes for Nan's shelf." % [_points, n, "" if n == 1 else "s", 1 + _points / 350], Color("#7f0000"))
	_reset()

## What is in a parcel goes by the skills that are used here.
func _open() -> void:
	var lv := (Game.lvl("firemaking") + Game.lvl("woodcutting") + Game.lvl("fletching") + Game.lvl("construction")) / 4
	var log: String = "normal" if lv < 18 else ("oak" if lv < 32 else ("willow" if lv < 46 else ("maple" if lv < 62 else ("yew" if lv < 78 else "elder"))))
	var l: Array = [["coins", 60 + lv * 25, 200 + lv * 110], [log + "_logs", 8, 20], [log + "_plank", 2, 6], ["feather", 40, 160], ["nails", 20, 80], ["tr_charcoal", 6, 18], [["trout", "tuna", "swordfish", "shark"][clampi(lv / 25, 0, 3)], 3, 8], [["tr_acorn", "tr_willow_seed", "tr_maple_seed", "tr_yew_seed"][clampi(lv / 24, 0, 3)], 1, 2], ["uncut_" + ["sapphire", "emerald", "ruby", "diamond"][clampi(lv / 25, 0, 3)], 1, 3]]
	for i in 3: var q: Array = l.pick_random(); Game.give(q[0], randi_range(q[1], q[2]))
	Game.note("open", "jk_parcel")
	Sfx.play("pickup")
	for q: Array in [["jk_skates", 60], ["jk_earmuffs", 60], ["jk_scarf", 60], ["jk_mittens", 60], ["pet_flake", 220]]:
		if randi_range(1, q[1]) == 1 and not Game.owns(q[0]): Game.give(q[0]); Game.say("At the bottom, in tissue paper: %s." % DB.item_name(q[0]).to_lower(), Color("#7f0000"))

func _swap() -> void:
	Game.hud.pick("You have %d snowflakes." % flag("jk_flakes"), SHOP.map(func(q: Array) -> String: return "%s: %d" % [DB.item_name(q[0]), q[1]]), func(i: int) -> void: buy(i))
func buy(i: int) -> bool:
	if flag("jk_flakes") < int(SHOP[i][1]): Game.say("That is %d snowflakes. See him off a few more times." % SHOP[i][1]); return false
	Game.flags["jk_flakes"] = flag("jk_flakes") - int(SHOP[i][1])
	Game.give(SHOP[i][0])
	Game.say("Nan wraps it up for you: %s." % DB.item_name(SHOP[i][0]).to_lower())
	return true

func talk(t: Talk, who: String, _opt: String) -> bool:
	if who != "jk_nan": return false
	await t.npc("That's Jack. He comes and sits. He doesn't mean anything by it. But every time he sits down, it's February in Hearthmoor until he gets up again.")
	match await t.ask(["What do I do?", "What are the snowflakes for?", "I haven't got the tools.", "Goodbye."]):
		0:
			await t.npc("Chop the roots by the walls. Carve them with a knife, if you've time, because kindling burns better. Then feed the braziers. The more that are lit, the sooner he goes.")
			await t.npc("He sneezes. If one goes out, light it. If one falls to bits, hammer it. If somebody freezes, thaw them, or you'll be doing it all on your own. And if the snow goes blue under you, MOVE.")
		1: t.leave(); _swap()
		2:
			for i: String in ["bronze_axe", "knife", "tinderbox", "hammer"]: if not Game.has_tool(i): Game.give(i)
			await t.npc("There. An axe, a knife, a tinderbox and a hammer. I want them back in one piece. I won't get them, but I want them.")
	return true

# ---------------------------------------------------------------- the line at the top of the screen
func _show() -> void:
	if DisplayServer.get_name() == "headless": return
	if not is_instance_valid(_panel):
		_panel = Control.new()
		_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Game.hud.add_child(_panel)
		_label = Ui.label(_panel, "", Vector2(210, 34), Color("#e8f4ff"), 20, 660, HORIZONTAL_ALIGNMENT_CENTER)
	_label.text = "Old Jack will sit down in %d seconds" % ceili(_wait * DB.TICK) if _wait > 0 else "Old Jack: %d%% cold     Fires: %d of 4     Points: %d%s" % [ceili(_cold / COLD * 100.0), lit(), _points, "" if _points >= WANT else " of %d" % WANT]

func gaffer() -> Array: return []
func shots(t: Node) -> void: await load("res://scripts/content/frost/checks.gd").shots(t, self)
func test(t: Node) -> void: await load("res://scripts/content/frost/checks.gd").run(t, self)
