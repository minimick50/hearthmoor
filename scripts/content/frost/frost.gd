extends Pack
## Old Jack's Yard. Jack is February, and he is a giant, and he has sat down in the snow. He will not go while he is cold, and nobody has ever made him
## anything. So six people knit him a cardigan: wool from four sheep, each in its own colour, on four big frames that are particular about which
## colour comes next. When it has reached his neck somebody has to find the buttons. It pays by level, so anybody can come.
const T := MapData.T
const YARD := "Old Jack's Yard"
const W := 38
const H := 32
const FRAMES := [[9, 8], [27, 8], [9, 23], [27, 23]]
const SHEEP := [[3, 15], [34, 15], [18, 3], [19, 28]]
## The four colours, by the item that is a ball of it, and what each is called.
const WOOL := ["jk_logs", "jk_kindling", "jk_moss", "jk_heather"]
const COLOURS := ["ember", "gold", "moss", "heather"]
const PANELS := ["left sleeve", "right sleeve", "back", "front"]
const HELPERS := 5
## Stitches in the whole cardigan, how many of one colour there are before a frame wants another, and how many buttons it has.
const STITCHES := 150
const STRIPE := 6
const BUTTONS := 6
const REST := 40
const WANT := 300
const SHOP := [["jk_skates", 40], ["jk_earmuffs", 50], ["jk_scarf", 45], ["jk_mittens", 45], ["jk_globe", 25], ["tr_box_2", 9], ["advice_1", 14], ["advice_2", 42]]

func _init() -> void: id = "frost"
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))

func tables() -> Dictionary: return {
	"NPCS": {
		"jk_jack": {"name": "Old Jack", "examine": "He isn't cruel. He's only cold, and he's never been anything else.", "model": "jack_0", "size": 3, "scale": 1.55, "options": ["Sew-on-a-button", "Look-at"]},
		"jk_nan": {"name": "Bridie Tinder", "examine": "She's got four needles going, and she's counting under her breath. Don't ask her anything until the end of the row.", "model": "human", "look": "jk_nan", "options": ["Talk-to", "Trade"]},
		"jk_helper": {"name": "Helper", "examine": "They came for the parcels, and stayed to see how it turned out.", "model": "human", "look": "jk_helper", "options": ["Wrap-up", "Look-at"], "called": true}},
	"LOOKS": {"jk_nan": {"skin": "#d8a080", "hair": "#e8e8e4", "shirt": "#a8402a", "legs": "#4a3a34", "feet": "#2a1f18", "trim": "#f0d890", "show": [], "parts": ["hair_bun", "bodice", "sleeves", "apron", "skirt", "boots"]},
		"jk_helper": {"skin": "#d8a880", "hair": "#4a3424", "shirt": "#3f6a8a", "legs": "#3a3a42", "feet": "#2a231c", "trim": "#d8d0b8", "show": [], "parts": ["hood", "tunic", "sleeves", "gauntlets", "trousers", "boots"], "head": "#3f6a8a", "variants": [{"shirt": "#8a3a30", "head": "#8a3a30"}, {"shirt": "#4a7a3a", "head": "#4a7a3a", "skin": "#8a5a3a"}, {"shirt": "#6a4a8a", "head": "#6a4a8a"}, {"shirt": "#b08a3a", "head": "#b08a3a", "skin": "#5f3d28"}, {"shirt": "#3f6a8a"}]}},
	"OBJECTS": {
		"jk_gate": {"name": "Frozen gate", "model": "way_frost", "opt": ["Go-through", "Look-at"], "ex": "Cold comes out of it like water. Somebody has written BRING SHEARS.", "h": 2.4},
		"jk_out": {"name": "Way out", "model": "way_up", "opt": ["Climb-out"], "ex": "It's warmer up there. It's warmer everywhere.", "h": 2.4},
		"jk_fire": {"name": "Knitting frame", "model": "jk_frame_0", "opt": ["Knit"], "ex": "The ball on top is the colour it wants next. It's very particular.", "size": [2, 1], "h": 2.4},
		"jk_roots": {"name": "Coloured sheep", "model": "jk_sheep_0", "opt": ["Shear"], "ex": "It grows its wool ready dyed. Nobody has asked how.", "h": 1.5},
		"jk_button": {"name": "Button", "model": "jk_button", "opt": ["Pick-up"], "ex": "As big as a dinner plate, and very easy to lose in the snow.", "h": 0.5, "free": true}},
	"CLIMATES": {"jk_yard": ["#8aa8c8", "#c8dcec", 14.0, 44.0, "#b0c4dc", 0.74, "#e8f0ff", 0.60]},
	"COLLECTION": {"Old Jack": ["jk_skates", "jk_earmuffs", "jk_scarf", "jk_mittens", "jk_globe", "pet_flake"]},
	"DIARIES": {"frost": {"name": "Old Jack's Yard", "giver": "jk_nan", "tiers": {
		"easy": {"tasks": [["jk_e1", "See Old Jack off, in a cardigan", {"do": ["jack", ""]}], ["jk_e2", "Wrap somebody up", {"do": ["thaw", ""]}]], "rewards": {"items": [["advice_1", 1], ["coins", 2000]]}},
		"medium": {"tasks": [["jk_m1", "See Old Jack off 10 times", {"do": ["jack", ""], "n": 10}], ["jk_m2", "Carve 10 needles", {"do": ["jackmend", ""], "n": 10}]], "rewards": {"items": [["advice_2", 2], ["coins", 20000]]}},
		"hard": {"tasks": [["jk_h1", "Earn 1,000 points in one sitting", {"do": ["jackbig", ""]}], ["jk_h2", "See Old Jack off 50 times", {"do": ["jack", ""], "n": 50}]], "rewards": {"items": [["advice_2", 8], ["coins", 150000]]}},
		"elite": {"tasks": [["jk_x1", "See Old Jack off 150 times", {"do": ["jack", ""], "n": 150}]], "rewards": {"items": [["advice_2", 20], ["coins", 700000]]}}}}}}

func gifts() -> Array: return WOOL + ["jk_skates", "jk_earmuffs", "jk_scarf", "jk_mittens", "jk_globe", "jk_parcel", "pet_flake"]

func build(m: MapData) -> void:
	var p := m.cave(YARD, W, H, "frost", "jk_yard")
	p.blob(W / 2.0, H / 2.0, W / 2.0 - 1, H / 2.0 - 1, T.SNOW, 0.04, -1, 4.0)
	p.blob(W / 2.0, H / 2.0, 7, 6, T.ICE, 0.1)
	for i in FRAMES.size(): p.obj("jk_fire", FRAMES[i][0], FRAMES[i][1], 0, {"k": i})
	for i in SHEEP.size(): p.obj("jk_roots", SHEEP[i][0], SHEEP[i][1], [1, 3, 0, 2][i], {"k": i})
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
## Stitches still to go. When there are none, _buttons are what is left.
var _left := 0
var _buttons := 0
var _wait := 0
var _points := 0
## Each frame: st is "knit", "loose" (dropped stitches, running) or "snapped" (it needs a new needle). want is a colour, and run how many more of it.
var _frames: Array = []
var _objs: Array = []
var _team: Array = []
var _jack: Npc
var _worn := -1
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
func sewing() -> bool: return running() and _left <= 0
func done() -> float: return 1.0 - float(_left) / STITCHES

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
	_run()
	_blow()
	for h: Dictionary in _team: _help(h)
	_grow()
	_show()
	if _left <= 0 and _buttons <= 0: _done()

func _enter() -> void:
	_on = true
	_wait = 12
	_points = 0
	_objs = Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == "jk_fire")
	_objs.sort_custom(func(a: WorldObject, b: WorldObject) -> bool: return int(a.data.k) < int(b.data.k))
	for o in _flock(): o.set_model("jk_sheep_%d" % int(o.data.k))
	_reset()
	var names: Array = Game.folk.map(func(m: Dictionary) -> String: return m.name)
	names.shuffle()
	for i in HELPERS:
		var n := Game.world._add_npc("jk_helper", org() + Vector2i(14 + i * 2, 22), 0)
		n.temp = true
		n.scripted = true
		n.def = n.def.duplicate()
		n.def.name = names[i] if i < names.size() else "Helper"
		_team.append({"n": n, "job": "shear", "bag": 0, "wool": i % 4, "path": [] as Array[Vector2i], "t": 0, "frame": i % 4, "frozen": false, "button": null})
	Game.world._wake()
	Game.say("Old Jack is about to sit down. Shear the sheep, and knit on the frames, in the colours they ask for.", Color("#2050a0"))

## Jack never meant anybody any harm. Whoever falls over in his yard is carried out by Bridie, and keeps everything.
func rescued() -> bool:
	if not _on: return false
	var p: Player = Game.player
	Game.hp = Game.max_hp()
	p.dying = false
	p.model.shot = ""
	_leave()
	for o in Game.world.objects: if o.id == "jk_gate": p.teleport(o.tile + Vector2i(0, 1)); break
	Game.say("You wake up outside the gate, in a blanket. Bridie has gone back in for the others.", Color("#7f0000"))
	Game.stats_changed.emit()
	return true

func _reset() -> void:
	_frames.clear()
	for i in FRAMES.size(): _frames.append({"st": "knit", "want": (i * 2 + 1) % 4, "run": STRIPE, "t": 0}); _paint(i)
	_sweep()

func _sit() -> void:
	_left = STITCHES
	_buttons = BUTTONS
	_points = 0
	_gust = Game.ticks + 25
	_reset()
	_worn = -1
	_jack = Game.world._add_npc("jk_jack", org() + Vector2i(W / 2 - 1, H / 2 - 1), 0)
	_jack.temp = true
	_jack.scripted = true
	_jack.def = _jack.def.duplicate()
	_grow()
	Game.world._wake()
	_jack.say("Oof. Brr. Don't mind me.", 4.0)
	Game.say("Old Jack sits down. It gets very cold.", Color("#2050a0"))
	Sfx.play("wind")

func _leave() -> void:
	_on = false
	_team.clear()
	_jack = null
	if Game.world != null:
		for n: Npc in Game.world.npcs.duplicate(): if n.id in ["jk_helper", "jk_jack"]: Game.world.remove_npc(n)
		_sweep()
	Hazard.clear()
	if is_instance_valid(_panel): _panel.queue_free()
	_panel = null
	if Game.world == null: return
	for i: String in WOOL: if Game.count(i) > 0: Game.remove_item(i, Game.count(i))

func _found() -> Array: return Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == "jk_button")
func _sweep() -> void: if Game.world != null: for o: WorldObject in _found(): Game.world.remove_object(o)

func _paint(i: int) -> void:
	if i >= _objs.size(): return
	var o: WorldObject = _objs[i]
	var f: Dictionary = _frames[i]
	o.set_model({"knit": "jk_frame_%d" % f.want, "loose": "jk_frame_loose", "snapped": "jk_frame_snapped"}[f.st])
	o.def.options = {"knit": ["Knit"], "loose": ["Pick-up-the-stitches"], "snapped": ["Carve-a-needle"]}[f.st]

## How much of it he has on. What he has to say about it, he says once.
const SAYS := ["", "Is that... is that for ME?", "It's got stripes. I've never had stripes.", "It's a bit itchy. Don't stop.", "Mind my ears.", "It's got POCKETS."]
func _grow() -> void:
	var k := 5 if _left <= 0 and _buttons <= 0 else (4 if _left <= 0 else mini(3, int(done() * 4.4)))
	if k == _worn or not is_instance_valid(_jack): return
	var first := _worn < 0
	_worn = k
	_jack.def.model = "jack_%d" % k
	if _jack.model != null: _jack.model.queue_free(); _jack.model = null; _jack._dress()
	if not first and SAYS[k] != "": _jack.say(SAYS[k], 4.0)

## Dropped stitches go on running until somebody picks them up.
func _run() -> void:
	if _left <= 0: return
	for f: Dictionary in _frames:
		if f.st != "loose": continue
		f.t = int(f.t) + 1
		if int(f.t) % 8 == 0: _left = mini(STITCHES, _left + 1)

## One stitch in the right colour.
func _stitch(i: int) -> void:
	var f: Dictionary = _frames[i]
	_left = maxi(0, _left - 1)
	f.run -= 1
	if f.run <= 0:
		f.run = STRIPE
		f.want = (int(f.want) + 1 + randi() % 3) % 4
		_paint(i)
	if _left <= 0: _scatter()

## The last row is done. Bridie throws the buttons, and she has never been any good at throwing.
func _scatter() -> void:
	Hazard.clear()
	for i in _frames.size(): _frames[i].st = "knit"; _paint(i)
	for h: Dictionary in _team: h.path = [] as Array[Vector2i]; h.t = 4 + _slow(h); h.job = "button"; h.button = null
	var n := 0
	for go in 200:
		if n >= BUTTONS: break
		var t := org() + Vector2i(randi_range(6, W - 7), randi_range(6, H - 7))
		if Game.world.is_blocked(t) or Game.world.object_at(t) != null or (is_instance_valid(_jack) and _jack.dist(t) < 3): continue
		Game.world._add_object({"id": "jk_button", "x": t.x, "z": t.y, "rot": 0})
		n += 1
	Game.world._wake()
	Sfx.jingle("task_done")
	Game.say("That's the last row! Bridie throws the buttons. They go everywhere. Find them, and sew them on him.", Color("#2050a0"))
## Nobody looks up from their knitting at quite the same moment.
static func _slow(h: Dictionary) -> int: return hash(h.n.def.name) % 9

## Jack sneezes. It drops somebody's stitches, snaps a needle, or freezes whoever is standing about.
func _blow() -> void:
	if Game.ticks < _gust: return
	_gust = Game.ticks + randi_range(16, 28)
	if not is_instance_valid(_jack): return
	_jack.play("attack", 1.0)
	Sfx.play("wind", 0.7)
	match randi_range(0, 3):
		0:
			var l := range(4).filter(func(i: int) -> bool: return _frames[i].st == "knit")
			if l.is_empty() or _left <= 0: return
			var i: int = l.pick_random()
			_frames[i].st = "snapped" if randf() < 0.45 else "loose"
			_frames[i].t = 0
			_paint(i)
			Game.say("Jack sneezes. %s." % (("The needle on the %s snaps" if _frames[i].st == "snapped" else "The stitches on the %s are running") % PANELS[i]), Color("#2050a0"))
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
		"shear":
			if h.bag >= STRIPE:
				h.job = "knit"
				h.frame = _wants(h.wool, h.frame)
				# Somebody who has seen that a frame is in trouble goes there first, if nobody else is on the way.
				for i in 4: if _frames[i].st != "knit" and randf() < 0.6 and not _team.any(func(q: Dictionary) -> bool: return q != h and q.job == "knit" and int(q.frame) == i): h.frame = i; break
				_go(h, _objs[h.frame])
				return
			var o: WorldObject = _sheep(h.wool)
			if n.dist(o.tile) > 1: _go(h, o); return
			n.face_target = o
			n.play("use", 0.6)
			h.bag += 1
			h.t = 4
		"knit":
			var i: int = h.frame
			if n.dist(_objs[i].tile) > 1 and n.dist(_objs[i].tile + Vector2i(1, 0)) > 1: _go(h, _objs[i]); return
			n.face_target = _objs[i]
			var f: Dictionary = _frames[i]
			n.play("use", 0.5)
			if f.st != "knit": f.st = "knit"; h.t = 9; _paint(i); return
			# It has changed its mind about the colour, so somebody else will have to. Unless nobody does.
			if int(f.want) != int(h.wool):
				var other := _wants(h.wool, i)
				if other != i: h.frame = other; _go(h, _objs[other]); return
				h.bag = 0; h.wool = f.want; h.job = "shear"; return
			_stitch(i)
			h.bag -= 1
			h.t = 3
			if h.bag <= 0 and h.job == "knit": h.job = "shear"; h.wool = _short(h)
		"button":
			if _buttons <= 0: return
			if h.button == true:
				if not is_instance_valid(_jack): return
				if n.dist(_jack.tile) > 1 and not _by_jack(n.tile): _go(h, _jack); return
				n.face_target = _jack
				n.play("use", 0.7)
				_buttons -= 1
				h.button = null
				h.t = 3
				return
			var best: WorldObject = null
			for o: WorldObject in _found(): if best == null or o.dist(n.tile) < best.dist(n.tile): best = o
			if best == null: return
			if best.dist(n.tile) > 0: h.path = Game.world.find_path(n.tile, best.tile); if h.path.is_empty(): h.t = 3
			else: Game.world.remove_object(best); h.button = true; h.t = 1

func _by_jack(t: Vector2i) -> bool: return is_instance_valid(_jack) and Rect2i(_jack.tile, Vector2i(3, 3)).grow(1).has_point(t)
## A frame that wants this colour, or the one they are at.
func _wants(wool: int, was: int) -> int:
	if _frames[was].want == wool and _frames[was].st == "knit": return was
	for st: String in ["knit", "loose", "snapped"]:
		var l := range(4).filter(func(i: int) -> bool: return int(_frames[i].want) == wool and _frames[i].st == st)
		if not l.is_empty(): return l[0]
	return was
## The colour that most frames want and fewest people are carrying.
func _short(h: Dictionary) -> int:
	var l: Array = range(4)
	var need := func(c: int) -> int: return _frames.filter(func(f: Dictionary) -> bool: return int(f.want) == c).size() * 2 - _team.filter(func(q: Dictionary) -> bool: return q != h and int(q.wool) == c).size()
	l.shuffle()
	l.sort_custom(func(a: int, b: int) -> bool: return need.call(a) > need.call(b))
	return l[0]

func _flock() -> Array: return Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == "jk_roots")
func _sheep(c: int) -> WorldObject:
	for o: WorldObject in _flock(): if int(o.data.k) == c: return o
	return null

func _go(h: Dictionary, o: Entity) -> void:
	h.path = Game.world.path_to_entity(h.n.tile, o)
	# Stop short of a place where somebody is already standing.
	while h.path.size() > 1 and o.dist(h.path[-2]) <= 1 and _team.any(func(q: Dictionary) -> bool: return q != h and is_instance_valid(q.n) and q.n.tile == h.path[-1]): h.path.pop_back()
	if h.path.is_empty(): h.t = 4

# ---------------------------------------------------------------- what the player does
func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"jk_gate":
			if opt == "Look-at": Game.say("%s You've seen him off %d times." % [o.def.examine, flag("jk_wins")])
			else: Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "It's like walking into a wall, if the wall were February.")
		"jk_out": Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "You can feel your ears again. You wish you couldn't.")
		"jk_roots": _shear(o)
		"jk_fire": _tend(o)
		"jk_button": _pick(o)
		_: return false
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if e.id == "jk_fire" and (item in WOOL or item == "knife"): _tend(e as WorldObject); return true
	return false

func item_options(item: String) -> Array: return ["Open"] if item == "jk_parcel" else (["Shake"] if item == "jk_globe" else [])

func item_act(item: String, slot: int, opt: String) -> bool:
	match [item, opt]:
		["jk_parcel", "Open"]: Game.remove_at(slot); _open()
		["jk_globe", "Shake"]: Game.world.burst(Game.player.position + Vector3(0, 2.2, 0), Color.WHITE, 30); Game.say("It snows, a little, on you.")
		_: return false
	return true

func _shear(o: WorldObject) -> void:
	if not running(): Game.say("Wait until he's sat down."); return
	if sewing(): Game.say("That's enough wool. It wants buttons, now."); return
	if not Game.has_tool("shears"): Game.say("You need shears. Bridie has a spare pair."); return
	if Game.free_slots() == 0: Game.no_room(); return
	var p: Player = Game.player
	var id: String = WOOL[int(o.data.k)]
	p.face_target = o
	p.start("use", 3, func() -> bool:
		if not running() or sewing() or Game.free_slots() == 0: return Actions._end_gather()
		Sfx.play("craft", 0.5)
		if randf() > clampf(0.55 + Game.cur("farming") * 0.004, 0.0, 0.95): return true
		Game.add_item(id)
		Game.add_xp("farming", 3.0 + Game.lvl("farming") * 0.4)
		return true)

func _tend(o: WorldObject) -> void:
	var i := int(o.data.k)
	if not running(): Game.say("Wait until he's sat down."); return
	if sewing(): Game.say("The knitting's finished. Find the buttons!"); return
	var p: Player = Game.player
	p.face_target = o
	var f: Dictionary = _frames[i]
	match f.st:
		"snapped":
			if not Game.has_tool("knife"): Game.say("You need a knife to carve another needle. A big one. The needle, not the knife."); return
			p.start("craft", 5, func() -> bool:
				if _frames[i].st == "snapped":
					_frames[i].st = "knit"
					_paint(i)
					Game.add_xp("fletching", 20.0 + Game.lvl("fletching") * 4.0)
					_score(25)
					Game.note("jackmend")
					Sfx.play("craft")
				return false)
		"loose":
			p.start("craft", 3, func() -> bool:
				if _frames[i].st == "loose":
					_frames[i].st = "knit"
					_paint(i)
					Game.add_xp("crafting", 15.0 + Game.lvl("crafting") * 3.5)
					_score(25)
					Sfx.play("pickup")
				return false)
		_:
			var want: String = WOOL[int(f.want)]
			if not Game.has(want): Game.say("It wants %s next, and you haven't got any. That's the %s sheep." % [COLOURS[int(f.want)], ["west", "east", "north", "south"][int(f.want)]]); return
			p.start("craft", 2, func() -> bool:
				if not running() or sewing() or _frames[i].st != "knit": return false
				var c: String = WOOL[int(_frames[i].want)]
				if not Game.has(c): Game.say("Now it wants %s." % COLOURS[int(_frames[i].want)]); return false
				Game.remove_item(c)
				Game.add_xp("crafting", 5.0 + Game.lvl("crafting") * 2.0)
				_score(15)
				Game.note("craft", "jk_cardigan")
				Sfx.play("craft", 0.4)
				_stitch(i)
				return not sewing())

var _holding := false
func _pick(o: WorldObject) -> void:
	if _holding: Game.say("One at a time. They're the size of dinner plates."); return
	Game.world.remove_object(o)
	_holding = true
	Game.player.model.play("bend", 0.7)
	Sfx.play("pickup")
	Game.say("You've got a button. Now sew it on him.")

func npc_act(n: Npc, opt: String) -> bool:
	match [n.id, opt]:
		["jk_helper", "Wrap-up"]: _thaw(n)
		["jk_helper", "Look-at"]: Game.say(n.def.examine)
		["jk_jack", "Sew-on-a-button"]: _sew()
		["jk_jack", "Look-at"]: Game.say("%s The cardigan's about %d%% done." % [n.def.examine, roundi(done() * 100.0)] if not sewing() else "It fits. It only wants %d button%s." % [_buttons, "" if _buttons == 1 else "s"])
		["jk_nan", "Trade"]: _swap()
		_: return false
	return true

func _sew() -> void:
	if not sewing(): Game.say("There's nothing to button up yet."); return
	if not _holding: Game.say("You need a button. They're in the snow, everywhere but here."); return
	Game.player.start("craft", 2, func() -> bool:
		if not sewing() or not _holding: return false
		_holding = false
		_buttons -= 1
		Game.add_xp("crafting", 20.0 + Game.lvl("crafting") * 5.0)
		_score(40)
		Sfx.play("craft")
		Game.say("You sew it on. He holds his breath, to help." if _buttons > 0 else "You sew on the last one.")
		return false)

func _thaw(n: Npc) -> void:
	for h: Dictionary in _team:
		if h.n != n: continue
		if not h.frozen: n.say("I'm all right! What does the north one want?", 2.0); return
		h.frozen = false
		h.t = 2
		Game.player.play("use", 0.7)
		Game.add_xp("hitpoints", 8.0 + Game.lvl("hitpoints") * 1.2)
		_score(30)
		Game.note("thaw")
		n.say(["Oh, that's BETTER.", "Thanks! I could hear everything, you know.", "Is it still today?"].pick_random(), 3.0)

# ---------------------------------------------------------------- the end of it
func _done() -> void:
	_wait = REST
	_holding = false
	Hazard.clear()
	_sweep()
	_grow()
	if is_instance_valid(_jack):
		var j := _jack
		Game.world.later(9, func() -> void: if is_instance_valid(j): Game.world.remove_npc(j))
		_jack = null
	Sfx.jingle("task_done")
	for h: Dictionary in _team: h.frozen = false; h.path = [] as Array[Vector2i]; h.bag = 0; h.job = "shear"; h.button = null
	for i: String in WOOL: if Game.count(i) > 0: Game.remove_item(i, Game.count(i))
	_reset()
	if _points < WANT: Game.say("Old Jack gets up, does a little turn, and goes. You earned %d points, and a parcel wants %d." % [_points, WANT], Color("#7f0000")); return
	Game.flags["jk_wins"] = flag("jk_wins") + 1
	Game.add_xp("crafting", 40.0 + Game.lvl("crafting") * 45.0)
	var n := 1 + _points / 700
	for i in n: Game.give("jk_parcel")
	Game.flags["jk_flakes"] = flag("jk_flakes") + 1 + _points / 350
	Game.note("jack")
	if _points >= 1000: Game.note("jackbig")
	Game.say("Old Jack gets up, does a little turn, and goes to show somebody. %d points: %d parcel%s, and %d snowflakes for Bridie's shelf." % [_points, n, "" if n == 1 else "s", 1 + _points / 350], Color("#7f0000"))

## What is in a parcel goes by the skills that are used here.
func _open() -> void:
	var lv := (Game.lvl("crafting") * 2 + Game.lvl("farming") + Game.lvl("fletching")) / 4
	var gem: String = "sapphire" if lv < 30 else ("emerald" if lv < 48 else ("ruby" if lv < 70 else "diamond"))
	var hide: String = "leather" if lv < 28 else ("wolfhide" if lv < 56 else "drakehide")
	var l: Array = [["coins", 60 + lv * 25, 200 + lv * 110], [hide, 3, 9], ["uncut_" + gem, 1, 3], ["feather", 40, 160], ["cloth", 2, 6 + lv / 12], ["thread", 20, 60], [["trout", "tuna", "swordfish", "shark"][clampi(lv / 25, 0, 3)], 3, 8], [["mossleaf_seed", "silverthyme_seed", "emberroot_seed", "frostbloom_seed"][clampi(lv / 22, 0, 3)], 1, 4]]
	for i in 3: var q: Array = l.pick_random(); Game.give(q[0], randi_range(q[1], q[2]))
	Game.note("open", "jk_parcel")
	Sfx.play("pickup")
	for q: Array in [["jk_skates", 60], ["jk_earmuffs", 60], ["jk_scarf", 60], ["jk_mittens", 60], ["pet_flake", 220]]:
		if randi_range(1, q[1]) == 1 and not Game.owns(q[0]): Game.give(q[0]); Game.say("At the bottom, in tissue paper: %s." % Count.thing(q[0]), Color("#7f0000"))

func _swap() -> void:
	Game.hud.pick("You have %d snowflakes." % flag("jk_flakes"), SHOP.map(func(q: Array) -> String: return "%s: %d" % [DB.item_name(q[0]), q[1]]), func(i: int) -> void: buy(i))
func buy(i: int) -> bool:
	if flag("jk_flakes") < int(SHOP[i][1]): Game.say("That's %d snowflakes. See him off a few more times." % SHOP[i][1]); return false
	Game.flags["jk_flakes"] = flag("jk_flakes") - int(SHOP[i][1])
	Game.give(SHOP[i][0])
	Game.say("Bridie wraps it up for you: %s." % Count.thing(SHOP[i][0]))
	return true

func talk(t: Talk, who: String, _opt: String) -> bool:
	if who != "jk_nan": return false
	await t.npc("That's Jack. He comes and sits. He doesn't mean anything by it. But every time he sits down, it's February in Hearthmoor until he gets up again. We tried fires, for years. It turns out nobody had asked him. He's cold.")
	match await t.ask(["What do I do?", "What are the snowflakes for?", "I haven't got the tools.", "Goodbye."]):
		0:
			await t.npc("We're knitting him a cardigan. There's four sheep by the walls, and they come ready dyed. Shear them, and knit it on the frames. Look at the ball on top: that's the colour it wants. It'll change its mind. They do.")
			await t.npc("He sneezes. If the stitches run, pick them up. If a needle snaps, carve another. If somebody freezes, wrap them up, or you'll be doing it all on your own. And if the snow goes blue under you, MOVE. When it's done, I'll throw you the buttons.")
		1: t.leave(); _swap()
		2:
			for i: String in ["shears", "knife"]: if not Game.has_tool(i): Game.give(i)
			await t.npc("There. Shears, and a knife for the needles. I want them back in one piece. I won't get them, but I want them.")
	return true

# ---------------------------------------------------------------- the line at the top of the screen
func _show() -> void:
	if DisplayServer.get_name() == "headless": return
	if not is_instance_valid(_panel):
		_panel = Control.new()
		_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Game.hud.add_child(_panel)
		_label = Ui.label(_panel, "", Vector2(307, 72), Color("#fff4d8"), 20, 660, HORIZONTAL_ALIGNMENT_CENTER)
		_label.add_theme_color_override("font_outline_color", Color("#2a1c3a")); _label.add_theme_constant_override("outline_size", 6)
	_label.text = "Old Jack will sit down in %d seconds" % ceili(_wait * DB.TICK) if _wait > 0 else ("The cardigan: %d%%     Points: %d%s" % [roundi(done() * 100.0), _points, ("" if _points >= WANT else " of %d" % WANT) + "\nWanted: " + ", ".join(_frames.map(func(f: Dictionary) -> String: return COLOURS[int(f.want)] if f.st == "knit" else "help!"))] if _left > 0 else "Buttons to go: %d%s     Points: %d" % [_buttons, ". You've got one" if _holding else "", _points])

func gaffer() -> Array: return []
func shots(t: Node) -> void: await load("res://scripts/content/frost/checks.gd").shots(t, self)
func test(t: Node) -> void: await load("res://scripts/content/frost/checks.gd").run(t, self)
