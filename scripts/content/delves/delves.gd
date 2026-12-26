extends Pack
## The Unders: eighteen dungeons, one for every five combat levels from 15 to 100. Each has two kinds of monster, a puzzle, a boss with a trick, and something to keep.
## rows.gd holds what they are, tricks.gd the puzzles and bosses.gd the fights.
const R := preload("res://scripts/content/delves/rows.gd")
const Tricks := preload("res://scripts/content/delves/tricks.gd")
const Bosses := preload("res://scripts/content/delves/bosses.gd")
const T := MapData.T

func _init() -> void: id = "delves"

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
## How much ground each way in stands on, and how tall it is for the mouse. The rest are three by two.
## What each boss room is lit by.
const LIGHT := {15: "candle_stand", 20: "glow_shroom", 25: "lt_honey", 30: "brazier", 35: "gas_lamp", 40: "lt_drowned", 45: "hang_lamp", 50: "gas_lamp", 55: "glass_lantern", 60: "sands_brazier", 65: "ruin_lantern", 70: "lt_ice", 75: "brazier", 80: "candle_stand", 85: "lt_star", 90: "hang_lamp", 95: "gas_lamp", 100: "brazier"}
const WIDE := {"dm_wax": [2, 2], "dm_clock": [2, 2], "dm_barrow": [3, 3], "dm_hull": [4, 2]}
const TALL := {"dm_wax": 1.4, "dm_clock": 4.4, "dm_star": 1.2, "dm_hearth": 4.4, "dm_barrow": 2.0, "dm_glacier": 2.4, "dm_hull": 2.2, "dm_choir": 2.2, "dm_baths": 2.3, "dm_kilns": 2.3, "dm_garden": 2.2, "dl_sandmouth": 2.2, "dm_court": 1.6}

static func cleared(lv: int) -> int: return flag("dl_%d" % lv)
static func total() -> int: return R.ALL.filter(func(d: Dictionary) -> bool: return cleared(d.lv) > 0).size()
## A door is there until its puzzle has been solved. Somebody who has beaten the boss before can walk straight through.
static func shut(lv: int) -> bool: return cleared(lv) == 0 and not (Tricks.lv == lv and Tricks.done())

func tables() -> Dictionary:
	var things := {
		"dl_out": {"name": "Rope", "model": "dl_rope", "opt": ["Climb-out"], "ex": "Orla's rope. It has knots in it, and a biscuit.", "h": 2.4},
		"dl_chest": {"name": "Heavy chest", "model": "strongbox", "opt": ["Open"], "ex": "It opens for whoever beat the last person to say it was theirs.", "h": 1.0},
		"dl_cache": {"name": "Delver's cache", "model": "crate", "opt": ["Search"], "ex": "Somebody left this for the next person, and then didn't come back.", "h": 0.9}}
	things.merge(Tricks.OBJECTS)
	things.merge(Bosses.OBJECTS)
	for d in R.ALL:
		things["dl_in_%d" % d.lv] = {"name": "%s (level %d)" % [d.mouth[1], d.lv], "model": d.mouth[0], "opt": ["Enter", "Look-at"], "ex": "%s. Orla has chalked %d on it." % [d.name, d.lv], "h": TALL.get(d.mouth[0], 1.6), "size": WIDE.get(d.mouth[0], [3, 2])}
		things["dl_gate_%d" % d.lv] = {"name": "Heavy door", "model": "shut_door", "opt": ["Look-at"], "ex": "It's waiting for something to happen in this room.", "h": 2.4, "gate": true, "if": shut.bind(d.lv)}
	var lvs := func(a: int, b: int) -> Array: return R.ALL.filter(func(d: Dictionary) -> bool: return d.lv >= a and d.lv <= b).map(func(d: Dictionary) -> Array: return ["dl_t%d" % d.lv, "Clear %s" % String(d.name).replace("The ", "the "), {"do": ["delve", str(d.lv)]}])
	return {"NPCS": R.npcs(Bosses.brain), "LOOKS": R.LOOKS, "OBJECTS": things,
		"GLOW": {"dl_out": [2.2, 7.0, 1.7, "#ffe9b8"], "lt_honey": [1.4, 6.5, 2.2, "#ffb040"], "lt_drowned": [1.4, 6.5, 2.0, "#8fe8d8"], "lt_star": [0.9, 6.0, 1.9, "#c8b0ff"], "lt_ice": [0.9, 6.0, 1.6, "#a8e0ff"]},
		"TRACKS": {"under": ["Candle, String, Biscuit", "The Unders, near the top."], "under_deep": ["No Candle", "The Unders, further down."]},
		"CLIMATES": {"dl_honey": ["#0a0602", "#140c04", 13.0, 36.0, "#c0a070", 0.62, "#ffd080", 0.40], "dl_choir": ["#040c0c", "#081616", 13.0, 36.0, "#88b0a8", 0.62, "#b8f0e0", 0.34], "dl_hearth": ["#0c0604", "#1a0c06", 15.0, 42.0, "#c0a090", 0.66, "#ffc080", 0.44]},
		"COLLECTION": {"The Unders": R.ALL.map(func(d: Dictionary) -> String: return d.item) + ["dl_lamp", "dl_hat", "dl_coat", "dl_trews"]},
		"DIARIES": {"unders": {"name": "The Unders", "giver": "dl_orla", "tiers": {
			"easy": {"tasks": lvs.call(15, 30), "rewards": {"items": [["advice_1", 2], ["coins", 4000]]}},
			"medium": {"tasks": lvs.call(35, 50), "rewards": {"items": [["advice_2", 2], ["coins", 30000]]}},
			"hard": {"tasks": lvs.call(55, 75), "rewards": {"items": [["advice_2", 6], ["coins", 150000]]}},
			"elite": {"tasks": lvs.call(80, 100) + [["dl_t_all", "Open 100 boss chests in the Unders", {"do": ["delve", ""], "n": 100}]], "rewards": {"items": [["advice_2", 20], ["coins", 1000000]]}}}}}}

func gifts() -> Array: return R.ALL.map(func(d: Dictionary) -> String: return d.item) + ["dl_lamp", "dl_hat", "dl_coat", "dl_trews"]

# ---------------------------------------------------------------- the map
func build(m: MapData) -> void: for d in R.ALL: _dig(m, d)

func _dig(m: MapData, d: Dictionary) -> void:
	var lv: int = d.lv
	var p := m.cave(d.name, R.W, R.H, d.track, d.climate)
	var pl := R.plan(lv)
	var road := {}
	var to := R.box(lv, pl.boss)
	var mid := to.position + to.size / 2
	for w: Array in pl.ways:
		var pts: Array = w[0].map(func(q: Array) -> Array: var t := R.turn(lv, q[0], q[1]); return [t.x, t.y])
		if w == pl.ways[-1]: pts.append([mid.x, mid.y])
		p.path(pts, w[1], d.hall)
		for k in pts.size() - 1: for i in 41: road[Vector2i(Vector2(pts[k][0], pts[k][1]).lerp(Vector2(pts[k + 1][0], pts[k + 1][1]), i / 40.0).round())] = true
	var halls: Array = pl.halls.map(func(r: Array) -> Rect2i: return R.box(lv, r))
	var first := R.box(lv, pl["in"])
	for r: Rect2i in halls + [first]: _room(p, r, d.floor, d.round, 5.0)
	_room(p, R.box(lv, pl.trick), d.floor, false, 5.0)
	_room(p, to, d.hall, d.round, 3.0)
	if d.round: p.blob(mid.x + 0.5, mid.y + 0.5, to.size.x / 2.0 - 2.5, to.size.y / 2.0 - 2.5, d.floor, 0.08, d.hall)
	else: p.rect(to.position.x + 2, to.position.y + 2, to.size.x - 4, to.size.y - 4, d.floor)
	# The way in, with a rope in the first room and another by the boss.
	var up := first.position + first.size / 2
	p.obj("dl_out", up.x, up.y)
	var g := R.turn(lv, pl.gate[0], pl.gate[1])
	p.obj("dl_gate_%d" % lv, g.x, g.y, pl.gate[2])
	var ends: Array = [Vector2i(mid.x, to.position.y + 1), Vector2i(mid.x, to.end.y - 2), Vector2i(to.position.x + 1, mid.y), Vector2i(to.end.x - 2, mid.y)]
	ends.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.distance_squared_to(g) > b.distance_squared_to(g))
	p.obj("dl_chest", ends[0].x, ends[0].y)
	p.obj("dl_out", ends[1].x, ends[1].y)
	var kept := {up: true, ends[0]: true, ends[1]: true}
	Tricks.build(p, lv)
	# The boss, and what stands about in its room.
	var big: int = int(R.BOSSES[lv][3].get("size", 1)) / 2
	p.npc("dl_b%d" % lv, mid.x - big, mid.y - big, 3)
	match lv:
		15: for q: Vector2i in [Vector2i(-5, -4), Vector2i(5, -4), Vector2i(-5, 4), Vector2i(5, 4)]: p.obj("dl_wick", mid.x + q.x, mid.y + q.y)
		30: p.npc("dl_b30b", mid.x - 4, mid.y + 1, 2); p.npc("dl_b30c", mid.x + 4, mid.y + 1, 2)
		70: for q: Vector2i in [Vector2i(-4, -2), Vector2i(4, -2), Vector2i(-4, 3), Vector2i(4, 3), Vector2i(0, -4), Vector2i(0, 5)]: p.put("ice_pillar", mid.x + q.x + 0.5, mid.y + q.y + 0.5, 0, 1.0, 0, true)
		80, 100:
			for h in range(1, 13): var a := h * PI / 6.0; p.put("plate_sun", mid.x + roundi(sin(a) * 5.0) + 0.5, mid.y + roundi(-cos(a) * 5.0) + 0.5)
			p.put("candle_ring", mid.x + 0.5, mid.y - 4.5)
	# Furniture along the walls, small things on the floor, and torches.
	for r: Rect2i in halls + [first]:
		_dress(p, r, d.props, road, kept, 7, true)
		_dress(p, r, d.small, road, kept, 8, false)
	p.put("dl_floor_%d" % lv, mid.x + 0.5, mid.y + 0.5)
	_dress(p, to, [LIGHT[lv]], road, kept, 6, true)
	_dress(p, to, d.props, road, kept, 5, true)
	for i in halls.size():
		var r: Rect2i = halls[i]
		for k in (5 if halls.size() == 1 else 4): p.npc(R.mob_id(lv, k % 2), r.position.x + p.rng.randi_range(2, r.size.x - 3), r.position.y + p.rng.randi_range(2, r.size.y - 3), 3)
	var far: Rect2i = halls[-1]
	for i in 40:
		var q := Vector2i(far.position.x + p.rng.randi_range(1, far.size.x - 2), far.position.y + p.rng.randi_range(1, far.size.y - 2))
		if _free(p, q, road, kept): p.obj("dl_cache", q.x, q.y); break
	p.cave_walls(d.wall)

func _room(p: Plot, r: Rect2i, t: int, soft: bool, power: float) -> void:
	if soft: p.blob(r.position.x + r.size.x / 2.0, r.position.y + r.size.y / 2.0, r.size.x / 2.0, r.size.y / 2.0, t, 0.06, -1, power)
	else: p.rect(r.position.x, r.position.y, r.size.x, r.size.y, t)

func _free(p: Plot, q: Vector2i, road: Dictionary, kept: Dictionary) -> bool:
	var i := p.m.idx(p.x0 + q.x, p.z0 + q.y)
	if p.g(q.x, q.y) == T.VOID or p.m.blocked[i] == 1 or p.m.taken[i] == 1: return false
	for b in range(-2, 3): for a in range(-2, 3): if road.has(q + Vector2i(a, b)): return false
	for b in range(-1, 2): for a in range(-1, 2): if kept.has(q + Vector2i(a, b)): return false
	return true

func _dress(p: Plot, r: Rect2i, list: Array, road: Dictionary, kept: Dictionary, n: int, solid: bool) -> void:
	for i in n * 6:
		if n <= 0: return
		var q := Vector2i(r.position.x + p.rng.randi_range(0, r.size.x - 1), r.position.y + p.rng.randi_range(0, r.size.y - 1))
		if solid:
			# Against a wall.
			match p.rng.randi_range(0, 3):
				0: q.x = r.position.x
				1: q.x = r.end.x - 1
				2: q.y = r.position.y
				3: q.y = r.end.y - 1
		if not _free(p, q, road, kept): continue
		kept[q] = true
		p.put(list[p.rng.randi() % list.size()], q.x + 0.5, q.y + 0.5, p.rng.randi_range(0, 3) * 90.0 if solid else p.rng.randf_range(0, 360), 1.0 if solid else p.rng.randf_range(0.7, 1.0), 0.0, solid)
		n -= 1

func build_late(m: MapData) -> void:
	var clear: Callable = preload("res://scripts/content/vale/rows.gd").clear
	for d in R.ALL:
		var big: Array = WIDE.get(d.mouth[0], [3, 2])
		var at := Vector2i(d.at[0], d.at[1]) if d.get("just", false) else _stand(m, d.at[0] - big[0] / 2, d.at[1] - big[1] / 2, big[0], big[1])
		m.obj("dl_in_%d" % d.lv, at.x, at.y)
		for b in big[1]: for a in big[0]: m.taken[m.idx(at.x + a, at.y + b)] = 1
		m.icons.append(["dungeon", at.x + big[0] / 2, at.y])
		# Orla has been here with her chalk. Her board goes on whichever side there is room.
		var right: bool = not d.get("left", false) and not m.blocked[m.idx(at.x + big[0], at.y + big[1] - 1)] and not m.walls[m.idx(at.x + big[0], at.y + big[1] - 1)]
		var bx: float = at.x + big[0] + 0.65 if right else at.x - 0.65
		for q: String in ["dl_post", "dl_no_%d" % d.lv]: m.put(q, bx, at.y + big[1] - 0.25, -6.0 if right else 6.0)
	var o: Vector2i = clear.call(m, 60, 71)
	m.npc("dl_orla", o.x, o.y, 1)

## The nearest place where something this big can stand, with a way to walk past it and a step's room in front.
static func _stand(m: MapData, x: int, z: int, w: int, h: int) -> Vector2i:
	for r in 16:
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			if maxi(absi(i), absi(j)) != r: continue
			var ok := true
			for b in range(0, h + 2): for a in range(-1, w + 1):
				var u := Vector2i(x + i + a, z + j + b)
				if not m.inside(u.x, u.y): ok = false; break
				var k := m.idx(u.x, u.y)
				if m.taken[k] or m.blocked[k] or m.walls[k] or m.g(u.x, u.y) in MapData.NO_WALK or m.g(u.x, u.y) in [T.WATER, T.DOCK, T.LAVA]: ok = false; break
			if ok: return Vector2i(x + i, z + j)
	push_error("no room for a %dx%d way in near %d,%d" % [w, h, x, z])
	return Vector2i(x, z)

func arrivals() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d in R.ALL:
		out.append(_landing(d.lv))
		out.append(R.middle(d.lv) + Vector2i(0, 2))
		out.append(R.at(d.lv, 1, 5))
		out.append(R.at(d.lv, 10, 5))
	return out

static func _landing(lv: int) -> Vector2i:
	var b := R.box(lv, R.plan(lv)["in"])
	return R.org(lv) + b.position + b.size / 2 + Vector2i(0, 1)

static func mouth(lv: int) -> Vector2i:
	for o: WorldObject in Game.world.of("dl_in_%d" % lv): return o.tile + Vector2i(o.size.x / 2, o.size.y)
	return Vector2i(63, 65)

# ---------------------------------------------------------------- going in and out
var _here := 0

## The last door has a lamp for every dungeon, in order round the arch, and one over the top for its own. tools/packs/ways.py has the same sum.
func lamps() -> void:
	for o in Game.world.objects:
		if o.id != "dl_in_100": continue
		var had: Node = o.get_node_or_null("lit")
		if had != null: had.free()
		var lit := Node3D.new()
		lit.name = "lit"
		o.add_child(lit)
		for i in R.ALL.size():
			if cleared(R.ALL[i].lv) == 0: continue
			var a := PI * i / 16.0
			var l := MeshInstance3D.new()
			l.mesh = Models.prop("dm_lamp")
			l.position = Vector3(0, 2.86, 0.50) if i == 17 else Vector3(-cos(a) * 1.16, 1.30 + sin(a) * 1.14, 0.50)
			lit.add_child(l)

func started() -> void:
	lamps()
	R._org.clear()
	_here = 0
	Bosses.stop()
	Tricks.close()

func act(o: WorldObject, opt: String) -> bool:
	if not o.id.begins_with("dl_"): return false
	if o.id.begins_with("dl_in_"):
		var lv := int(o.id.trim_prefix("dl_in_"))
		var d := R.spec(lv)
		if opt == "Look-at": Game.say("%s, for about renown %d. You're level %d. %s" % [d.name, lv, Game.combat_level(), "You've beaten it %d times." % cleared(lv) if cleared(lv) > 0 else "You haven't beaten it."]); return true
		if Game.combat_level() < lv - 7: Game.hud.choose("This is for about renown %d, and you're level %d. Go in anyway?" % [lv, Game.combat_level()], ["Not yet.", "Go in."], func(i: int) -> void: if i == 1: enter(lv))
		else: enter(lv)
	elif o.id.begins_with("dl_gate_"): Game.say("It's shut, and it has no keyhole. It wants something done in this room.")
	elif o.id == "dl_out": leave()
	elif o.id == "dl_chest": _open(o)
	elif o.id == "dl_cache": _cache()
	elif o.id == "dl_wick": Bosses.snuff(o)
	else:
		# Somebody who has only just arrived: the room has to be laid out first.
		_arrive()
		return Tricks.act(o, opt)
	return true

func enter(lv: int) -> void:
	Game.hud.fade()
	Game.player.teleport(_landing(lv))
	Game.world.region_check(true)
	_arrive()
	Game.say(R.spec(lv).name + ". " + ("The doors know you here." if cleared(lv) > 0 else "You're holding the end of a rope."), Color("#7f0000"))

func leave() -> void:
	var lv := R.which(Game.player.tile)
	if lv == 0: return
	Game.hud.fade()
	Game.player.teleport(mouth(lv))
	Game.world.region_check(true)
	_arrive()

## Sets up the puzzle of the dungeon that the player is in now, or clears the last one away.
func _arrive() -> void:
	var now := R.which(Game.player.tile)
	if now == _here: return
	_here = now
	_brothers()
	Bosses.stop()
	Tricks.close()
	if now > 0: Tricks.setup(now, cleared(now) > 0); Company.tell("delves", "in", now)
	Game.world.refresh_conditions()

## A door that one of you has opened is open for everybody who is in there.
func heard(f: Friend, what: String, v: Array) -> void:
	if _here == 0 or int(v[0]) != _here or R.which(f.tile) != _here and what != "in": return
	match what:
		"solved": if not Tricks.done() and cleared(_here) == 0: Tricks.solve("%s has done it." % f.called)
		"in": if Tricks.done() and cleared(_here) == 0: Company.tell("delves", "solved", _here)

func tick() -> void:
	if _here == 0 and Game.player.tile.y < MapData.SURFACE_H: return
	_arrive()
	Tricks.tick()
	Bosses.tick()

# ---------------------------------------------------------------- winning
func killed(n: Npc) -> void:
	if not n.id.begins_with("dl_b"): return
	var lv := int(n.id.trim_prefix("dl_b").trim_suffix("b").trim_suffix("c"))
	if lv == 30:
		var left := Game.world.npcs.filter(func(o: Npc) -> bool: return o.id.begins_with("dl_b30") and o != n and not o.dead and R.which(o.tile) == 30)
		if not left.is_empty():
			for o: Npc in left: o.say("NOW look what you've done!"); o.def = o.def.duplicate(); o.def.speed = maxi(3, int(o.def.speed) - 1); o.target = Game.player
			return
		Game.world.later(45, _brothers)
	Bosses.stop()
	Game.flags["dl_owed_%d" % lv] = flag("dl_owed_%d" % lv) + 1
	Game.say("The chest in the corner unlocks itself.", Color("#7f0000"))

## The brothers get up together or not at all.
func _brothers() -> void: for n in Game.world.npcs: if n.id.begins_with("dl_b30") and n.dead: n._respawn()

func _open(_o: WorldObject) -> void:
	var lv := R.which(Game.player.tile)
	if flag("dl_owed_%d" % lv) <= 0: Game.say("It's shut. It's waiting to see who wins."); return
	Game.flags["dl_owed_%d" % lv] = flag("dl_owed_%d" % lv) - 1
	pay(lv)

func pay(lv: int) -> void:
	var d := R.spec(lv)
	var first := cleared(lv) == 0
	Game.flags["dl_%d" % lv] = cleared(lv) + 1
	lamps()
	var marks := lv / 5 * (3 if first else 1)
	Game.flags["dl_marks"] = flag("dl_marks") + marks
	for i in (3 if first else 2): _roll(lv)
	Game.say("You've beaten %s %s. Orla will give you %d marks for it." % [d.name, "for the first time" if first else "%d times" % cleared(lv), marks], Color("#7f0000"))
	if not Game.owns(d.item) and (first or randf() < 0.2):
		Game.give(d.item)
		Game.hud.toast("The Unders", DB.item_name(d.item))
		Game.say("At the bottom of the chest: %s." % DB.item_name(d.item), Color("#7f0000"))
	if first: Game.give("advice_1" if lv < 50 else "advice_2", 1 + lv / 50)
	Sfx.jingle("treasure")
	Game.note("delve", str(lv))
	Game.world.refresh_conditions()
	Game.stats_changed.emit()

func _roll(lv: int) -> void:
	for b: Array in R.LOOT:
		if lv >= int(b[0]): continue
		var sum := 0
		for l: Array in b[1]: sum += int(l[3])
		var k := randi_range(1, sum)
		for l: Array in b[1]:
			k -= int(l[3])
			if k <= 0: Game.give(l[0], randi_range(l[1], l[2])); return

func _cache() -> void:
	var key := "dl_cache_%d" % _here
	if Game.clock < float(Game.flags.get(key, -9999.0)): Game.say("You've already had what was in it. Leave it a while."); return
	Game.flags[key] = Game.clock + 1200.0
	Game.give(R.food(_here), 3)
	Game.say("Three meals, wrapped in a map of somewhere else.")

# ---------------------------------------------------------------- Orla
## The dungeon that suits the player best: the first one not yet beaten, if they are ready for it.
## The hardest one that this player is ready for and hasn't been through. When those are all done, the easiest that's left.
static func next() -> Dictionary:
	var cb := Game.combat_level()
	var l: Array = R.ALL.filter(func(d: Dictionary) -> bool: return cleared(d.lv) == 0)
	if l.is_empty(): return {}
	var ready_for: Array = l.filter(func(d: Dictionary) -> bool: return int(d.lv) <= cb + 4)
	return l[0] if ready_for.is_empty() else ready_for[-1]

func npc_act(n: Npc, opt: String) -> bool:
	if n.id != "dl_orla" or not opt in ["Trade", "Dungeons", "Ropes"]: return false
	if opt == "Trade": _sell()
	elif opt == "Ropes": _ropes()
	else: window()
	return true

## What Orla says to somebody that she hasn't met.
func greet(t: Talk) -> void:
	if Game.flags.has("dl_met"): return
	Game.flags["dl_met"] = true
	await t.npc("Mind the rope. There's a whole second world under this one, and I've been in the top bit of nearly all of it.")
	await t.npc("Eighteen dungeons. I've chalked a number on each door. That's how handy you should be in a fight before you go in. They go up in fives, from fifteen to a hundred.")

func talk(t: Talk, who: String, _opt: String) -> bool:
	if who != "dl_orla": return false
	await greet(t)
	var d := next()
	if d.is_empty(): await t.npc("You've done all eighteen. I've stopped chalking numbers. I just write your name.")
	elif Game.combat_level() < int(d.lv) - 4: await t.npc("The next one for you is %s. That's a %d, and you're a %d. Toughen up a little first." % [d.name, d.lv, Game.combat_level()])
	else: await t.npc("You're about ready for %s. It's a %d. The way in is at: %s." % [d.name, d.lv, d.where])
	match await t.ask(["Any advice about it?", "Show me the list.", "What will you give me for my marks?", "Goodbye."]):
		0: await t.npc(d.hint if not d.is_empty() else "Take a sandwich.")
		1: t.leave(); window()
		2: t.leave(); _sell()
	return true

## Once the ropes have been joined up, Orla can lower somebody straight into any dungeon that they have beaten.
func _ropes() -> void:
	if not Quest.done("stairs"): Game.say("Orla has one rope, and she's using it. Her brother has ideas about more."); return
	var l: Array = R.ALL.filter(func(d: Dictionary) -> bool: return cleared(d.lv) > 0)
	if l.is_empty(): Game.say("She'll only lower you into places you've come out of."); return
	Game.hud.pick("Which one?", l.map(func(d: Dictionary) -> String: return "%d  %s" % [d.lv, d.name]), func(i: int) -> void: enter(l[i].lv))

func _sell() -> void:
	Game.hud.pick("You have %s marks." % Ui.commas(flag("dl_marks")), R.SHOP.map(func(q: Array) -> String: return "%s: %d marks" % [DB.item_name(q[0]), q[1]]), func(i: int) -> void: buy(i))

func buy(i: int) -> bool:
	var q: Array = R.SHOP[i]
	if flag("dl_marks") < int(q[1]): Game.say("You need %d marks for that. Every boss chest is worth some." % q[1]); return false
	Game.flags["dl_marks"] = flag("dl_marks") - int(q[1])
	Game.give(q[0])
	Game.say("Orla rubs out some chalk and hands you: %s." % DB.item_name(q[0]))
	return true

func window() -> void:
	Game.hud.close_windows()
	var win: Panel = Game.hud.windows.open("unders", "The Unders", Vector2(560, 480), "parchment")
	Ui.label(win, "Beaten: %d of 18    Marks: %s    Your renown: %d" % [total(), Ui.commas(flag("dl_marks")), Game.combat_level()], Vector2(0, 42), Color("#000080"), 18, 560, HORIZONTAL_ALIGNMENT_CENTER)
	for q: Array in [["Level", 20], ["Dungeon", 74], ["Beaten", 266], ["The way in", 330]]: Ui.label(win, q[0], Vector2(q[1], 66), Color("#7f0000"), 17)
	var v := Ui.scroll(win, Rect2(14, 88, 532, 380))
	v.add_theme_constant_override("separation", 0)
	var up := next()
	for d in R.ALL:
		var row := Control.new()
		row.custom_minimum_size.y = 32
		v.add_child(row)
		var col := Color("#005f00") if cleared(d.lv) > 0 else (Color("#a01818") if d == up else Color("#6a5a40"))
		Ui.label(row, str(d.lv), Vector2(14, 6), Color.BLACK, 18)
		Ui.label(row, d.name, Vector2(60, 6), col, 18)
		Ui.label(row, str(cleared(d.lv)), Vector2(270, 6), Color.BLACK, 18)
		Ui.label(row, d.where, Vector2(316, 8), Color("#4a3f2c"), 15)

func gaffer() -> Array: return []

func shots(t: Node) -> void: await load("res://scripts/content/delves/shots.gd").run(t, self)
func test(t: Node) -> void: await load("res://scripts/content/delves/checks.gd").run(t, self)
