class_name Company
extends RefCounted
## One world for everybody in a room. Together carries the words; what is said is decided here.
##
## Every creature is looked after by one person's game: whoever is close to it, and of those the one with the lowest number in the room. That game moves it,
## chooses whom it goes for, and says when it falls. The others show what they are told, and send in their blows. So there is one snib, with one row of
## hitpoints, wherever you look at it from. Everybody who has hit it gets their own kill, their own things and their own experience out of it.
## Your satchel, bank, quests and levels stay yours. Nobody can take anything: things can only be given.

const NEAR := 26
## Creatures that somebody's game made while it ran have their maker's number in front: 300007 was the seventh that number 3 made.
const MADE := 100000
const KINDS := ["melee", "ranged", "magic"]
## How much more is learned with a friend close by, and how close that is.
const BESIDE := 1.1
const CLOSE := 12
const GREEN := Color("#0f7a5c")

## Whether this room passes these things on, and your number in it.
static var on := false
static var me := 0
static var by_mark: Dictionary = {}
static var _out: Array = []
static var _told: Dictionary = {}
static var _made: Dictionary = {}
static var _count := 0
static var _quiet := false
static var _health := [-1, -1]
static var _giving: Dictionary = {}
static var _nonce := 0
static var _slept := 0
static var _taught := false
## How far their day is from yours: seconds of weather, and parts of a day.
static var clock_off := 0.0
static var hour_off := 0.0

static func friends() -> Dictionary: return Together.one.friends if Together.one != null else {}
## True while you share a world with somebody.
static func together() -> bool: return on and not friends().is_empty()

# ---------------------------------------------------------------- coming and going
static func begin(number: int, shared: bool) -> void:
	end()
	me = number
	on = shared
	by_mark.clear()
	for n in Game.world.npcs: if n.mark >= 0: by_mark[n.mark] = n
	_crowd()

static func end() -> void:
	var was := on
	for n in Game.world.npcs.duplicate(): if n.borrowed: Game.world.remove_npc(n)
	for n in Game.world.npcs:
		n.kept = 0; n.seen = -999; n.mine = 0
		if n.mark >= MADE: n.mark = -1
		if n.target is Friend: n.target = null; n.face_target = null
	for k: int in _giving.keys(): _back(k, "")
	on = false; me = 0; _out.clear(); _told.clear(); _made.clear(); _health = [-1, -1]; clock_off = 0.0; hour_off = 0.0
	if was: _crowd()

static func came() -> void:
	_told.clear(); _health = [-1, -1]; _slept = 0
	if on and friends().size() == 1: _crowd()

static func went(f: Friend) -> void:
	Spar.gone(f)
	for n in Game.world.npcs.duplicate():
		if n.borrowed and n.mark / MADE == f.number: Game.world.remove_npc(n); continue
		if n.kept == f.number: n.kept = 0
		if n.target == f: n.target = null; n.face_target = null
	if on and friends().is_empty(): _crowd()

## The made-up adventurers make room for real people. Each game has its own, so nobody would agree about them.
static func _crowd() -> void: if Game.hud != null and Game.hud.main != null and Game.hud.main.playing: Crowd.start()

# ---------------------------------------------------------------- who looks after what
static func _by(n: Npc, t: Vector2i) -> bool:
	var w := Game.world
	if w._realm(t) != n.realm: return false
	var d := n.tile + n.shift - w.map.below(t)
	return absi(d.x) <= NEAR and absi(d.y) <= NEAR

static func _there(n: Npc, who: int) -> bool:
	if who == me: return _by(n, Game.player.tile)
	var f: Friend = friends().get(who)
	return f != null and _by(n, f.tile)

static func keeper(n: Npc) -> int:
	if n.mark >= MADE: return n.mark / MADE
	if n.kept > 0 and _there(n, n.kept): return n.kept
	var best := me if _there(n, me) else 0
	for id: int in friends(): if (best == 0 or id < best) and _there(n, id): best = id
	return best if best > 0 else me

static func ours(n: Npc) -> bool: return not together() or n.mark < 0 or keeper(n) == me

## Asks for a creature, because something of yours is about to happen to it.
static func claim(n: Npc) -> void:
	if not together() or n.mark < 0 or n.mark >= MADE or n.kept == me: return
	n.kept = me
	_out.append(["k", n.mark, me])

## What a creature that somebody else looks after does here: next to nothing.
static func follow(n: Npc) -> void:
	if n.lure != null or n.lure_left > 0: claim(n); return
	if n.stun > 0: _out.append(["s", n.mark, mini(n.stun, 20)]); n.stun = 0
	if n.dead:
		n.hidden_ticks += 1
		if n.hidden_ticks == 3: n.visible = false
		return
	n.face_target = n.target

## People close enough for a creature to take an interest in.
static func beside(n: Npc, reach: int) -> Array:
	if not together(): return []
	return friends().values().filter(func(f: Friend) -> bool: return not f.dying and not f.aboard() and n.dist(f.tile) <= reach and Game.world.same_floor(f.tile, n.tile))

static func wants(n: Npc) -> bool:
	for f: Friend in beside(n, int(n.def.aggro)):
		if not n.def.get("boss", false) and f.rank > int(n.def.level) * 2: continue
		if is_instance_valid(f.under_attack_by) and f.under_attack_by != n and not f.under_attack_by.dead and f.under_attack_by.target == f and not n.def.get("pack", false): continue
		if not Game.world.clear_line(n.center_tile(), f.tile): continue
		turn_on(n, f)
		return true
	return false

## A creature goes for a friend. One that has ideas of its own only knows how to fight whoever's game it is in, so it goes there.
static func turn_on(n: Npc, f: Friend) -> void:
	if n.def.has("brain") and n.mark < MADE:
		n.kept = f.number
		n.target = null
		_out.append(["k", n.mark, f.number])
		return
	n.target = f
	f.under_attack_by = n

# ---------------------------------------------------------------- blows
## You have hit something. True if somebody else has to say what comes of it.
static func hit(n: Npc, dmg: int, kind: String) -> bool:
	n.mine += dmg
	if not together() or n.mark < 0: return false
	_out.append(["h", n.mark, dmg, maxi(0, KINDS.find(kind))])
	return keeper(n) != me

## Something that you look after has struck at you. The others see it.
static func struck(n: Npc, kind: String) -> void:
	if together() and n.mark >= 0 and keeper(n) == me: _out.append(["a", n.mark, me, KINDS.find(kind), 0])

## Something that you look after strikes at a friend. Their own game works out what it does to them, with their armour and their vows.
static func strike(n: Npc, f: Friend, kind: String, force: float, heavy: bool) -> void:
	if n.target == f: f.under_attack_by = n
	n.last_hit_tick = Game.ticks
	_show(n, f, kind)
	_out.append(["b" if heavy else "a", n.mark, f.number, KINDS.find(kind), roundi(force * 100.0)])

static func _show(n: Npc, at: Mover, kind: String) -> void:
	if not n.awake: return
	if kind == "melee": n.play("slash" if n.def.get("look", "") != "" else "attack", 0.6); return
	n.play("cast" if kind == "magic" else "bow", 0.7)
	Game.world.projectile(n, at, Color("#7fe0d8") if kind == "magic" else Color("#b58a55"), 1 + n.dist(at.tile) / 5, kind == "magic")

## Some work on a thing that is in the way. True once it is out of it.
static func work(n: Npc, dmg: int) -> void:
	if n.dead: return
	dmg = mini(dmg, n.hp)
	n.last_hit_tick = Game.ticks
	Game.world.hitsplat(n, dmg)
	var theirs := hit(n, dmg, "melee")
	n.hp = maxi(1 if theirs else 0, n.hp - dmg)
	if n.hp <= 0: fallen(n)

## A creature is down. Everybody who had a hand in it has earned something.
static func fallen(n: Npc) -> void:
	if n.dead: return
	n.hp = 0
	if n.def.has("work"): n.die(); return
	# With something big, whoever is there is in it, and somebody who only kept the others on their feet has done as much as anybody.
	var in_it: bool = n.def.get("boss", false) and not Game.player.dying and n.dist(Game.player.tile) <= 14 and Game.world.same_floor(n.tile, Game.player.tile)
	if n.mine > 0 or in_it or (n.mark >= MADE and not n.borrowed): Combat.kill(Game.player, n, n.how)
	else:
		n.die()
		Sfx.shout(n, "death")
		if Game.player.target == n: Game.player.stop()

# ---------------------------------------------------------------- anything else that a part of the game has to say
static func send(row: Array) -> void: if together(): _out.append(row)
## Told to the same pack in everybody else's game: see Pack.heard.
static func tell(pack: String, what: String, a := 0, b := 0, c := 0, d := 0) -> void: send(["x", pack, what, a, b, c, d])
## True for one of you: whoever has the lowest number. For things that only one game should begin.
static func lead() -> bool: return not together() or friends().keys().min() > me
static func called(id: int) -> String: return Game.player_name if id == me else (friends()[id].called if friends().has(id) else "Somebody")

## The ground is about to be a bad place to stand. It is just as bad for a friend.
static var _marks := 0
static var _coming: Dictionary = {}
static func marks(h: Dictionary) -> void:
	if _quiet or not together() or h.tiles.is_empty() or h.tiles.size() > 120: return
	var c: Vector2i = h.tiles[0]
	if not friends().values().any(func(f: Friend) -> bool: return f.visible and f.dist(c) <= 26 and Game.world.same_floor(f.tile, Game.player.tile)): return
	_marks = (_marks + 1) % 100000
	var span: int = int(h.end) - Game.ticks if int(h.every) > 0 else int(h.at) - Game.ticks
	send(["m", _marks, span, int(h.lo), int(h.hi), Color(h.col).to_rgba32() >> 8, int(h.every), h.tiles.size()])
	for i in range(0, h.tiles.size(), 6): send(["t", _marks] + h.tiles.slice(i, i + 6).map(func(t: Vector2i) -> int: return t.y * MapData.W + t.x))
static func unmarked() -> void: if not _quiet and together() and not Hazard.live.is_empty(): send(["u"])

static func _mark(f: Friend, e: Array) -> void:
	var k := "%d:%d" % [f.number, _i(e, 1)]
	if e[0] == "m":
		if _coming.size() > 40: _coming.clear()
		_coming[k] = {"span": _i(e, 2, 1, 60), "lo": _i(e, 3, 0, 60), "hi": _i(e, 4, 0, 90), "col": "#%06x" % _i(e, 5, 0, 0xffffff), "every": _i(e, 6, 0, 20), "n": _i(e, 7, 1, 120), "tiles": []}
		return
	var h: Dictionary = _coming.get(k, {})
	if h.is_empty(): return
	for i in range(2, e.size()): var at := _i(e, i, 0, MapData.W * MapData.H - 1); h.tiles.append(Vector2i(at % MapData.W, at / MapData.W))
	if h.tiles.size() < h.n: return
	_coming.erase(k)
	if f.dist(h.tiles[0]) > 40: return
	_quiet = true
	if h.every > 0: Hazard.pool(h.tiles, h.span, h.lo, maxi(h.lo, h.hi), h.col, h.every)
	else: Hazard.strike(h.tiles, h.span, h.lo, maxi(h.lo, h.hi), h.col)
	Hazard.live[-1]["from"] = f.number
	_quiet = false

# ---------------------------------------------------------------- finding each other
static func point(at: Vector3) -> void:
	send(["p", roundi(at.x * 10.0), roundi(at.z * 10.0)])
	Game.hud.overlay.ping(Game.player_name, at)

## A cart to wherever a friend is, if you have been there before.
static var _carted := -999
static func far(f: Friend) -> bool: return f.dist(Game.player.tile) > 24 or not Game.world.same_floor(f.tile, Game.player.tile)
static func join(f: Friend) -> void:
	var p: Player = Game.player
	if p.dying or p.under_attack_by != null or Game.aboard or Spar.busy() or not Packs.named("night").r.is_empty(): Game.say("Not in the middle of this."); return
	if f.aboard(): Game.say("%s is at sea." % f.called); return
	if f.tile.y >= MapData.SURFACE_H: Game.say("%s is under the ground, or upstairs. You'll have to find your own way there." % f.called); return
	var place := FriendsView.place_of(f)
	if not known(f.tile): Game.say("You've never been to %s. The first time, you have to find it yourself." % place); return
	if Game.ticks - _carted < 50: Game.say("The cart is still on its way back. Give it half a minute."); return
	_carted = Game.ticks
	for r in range(1, 6): for t: Vector2i in Hazard.around(f.tile, r, true):
		if Game.world.paths.same_area(t, f.tile): Actions.travel_fade(t, "Hattie knows somebody with a cart. It's a very fast cart."); return

## Whether you have been to the place that a tile is in.
static func known(t: Vector2i) -> bool:
	var seen: Dictionary = Game.record.get("visit", {})
	for a: Dictionary in Game.world.map.areas: if a.name != "" and a.rect.has_point(t) and a.rect.get_area() < 6000: return int(seen.get(a.name, 0)) > 0 or a.name == "Hearthmoor"
	return true

# ---------------------------------------------------------------- things
static func emptied(o: WorldObject, ticks: int) -> void:
	if not _quiet and together() and o.mark >= 0 and _common(o): _out.append(["o", o.mark, clampi(ticks, 1, 2000)])
## Trees, rocks and crops are everybody's. Chests and secrets are for each to find.
static func _common(o: WorldObject) -> bool: return o.def.stump != "" or o.id.begins_with("rock_") or o.id in ["wheat", "flax", "beet", "palm"]

static func lit(t: Vector2i, ticks: int) -> void: if not _quiet and together(): _out.append(["f", t.x, t.y, clampi(ticks, 1, 1000)])

static func can_give(id: String) -> bool: return id == "coins" or Exchange.tradeable(id)

static func give(f: Friend, slot: int, n: int) -> void:
	var s: Variant = Game.inv[slot]
	if s == null or not can_give(s.id): return
	if not _reach(f): return
	var id: String = s.id
	n = mini(n, Game.count(id))
	if n <= 0 or not Game.remove_item(id, n): return
	Game.inv_changed.emit()
	_nonce += 1
	_giving[_nonce] = [id, n, f.called, Game.ticks]
	_out.append(["g", f.number, _nonce, id, n])
	Game.player.face(f.position); Game.player.model.play("use")

static func feed(f: Friend, slot: int) -> void:
	var s: Variant = Game.inv[slot]
	if s == null or not DB.items[s.id].has("heal") or not _reach(f): return
	if f.hp >= f.max_hp: Game.say("%s isn't hurt." % f.called); return
	var good := int(DB.items[s.id].heal)
	var id: String = s.id
	Game.remove_at(slot, 1)
	Game.inv_changed.emit()
	_out.append(["e", f.number, clampi(good, 1, 60)])
	Game.player.face(f.position); Game.player.model.play("use")
	Game.say("You give %s some %s to eat." % [f.called, Count.thing(id)], GREEN)

## The food in your satchel that is worth least, or -1. Nobody wants to give away their best pie by accident.
static func food() -> int:
	var best := -1
	for i in Game.INV_SIZE:
		if Game.inv[i] == null or not DB.items[Game.inv[i].id].has("heal") or not can_give(Game.inv[i].id): continue
		if best < 0 or int(DB.items[Game.inv[i].id].heal) < int(DB.items[Game.inv[best].id].heal): best = i
	return best

static func _reach(f: Friend) -> bool:
	if not together(): Game.say("The room can't pass things on just now."); return false
	if f.dist(Game.player.tile) > 6 or not Game.world.same_floor(f.tile, Game.player.tile): Game.say("Get a bit closer to %s." % f.called); return false
	return true

static func _back(k: int, why: String) -> void:
	var g: Array = _giving.get(k, [])
	if g.is_empty(): return
	_giving.erase(k)
	Game.give(g[0], g[1])
	if why != "": Game.say(why % g[2])

## A tenth more is learned with a friend beside you, whatever you are both doing.
static func beside_you() -> bool:
	if not together(): return false
	for f: Friend in friends().values(): if f.visible and f.dist(Game.player.tile) <= CLOSE and Game.world.same_floor(f.tile, Game.player.tile): return true
	return false
static func help() -> float:
	if not beside_you(): return 1.0
	if not _taught: _taught = true; Game.say("You learn a tenth more with a friend beside you.", GREEN)
	return BESIDE

# ---------------------------------------------------------------- once for each tick
static func tick() -> void:
	if not together(): _out.clear(); return
	Spar.tick()
	var w := Game.world
	for k: int in _giving.keys(): if Game.ticks - int(_giving[k][3]) > 15: _back(k, "It didn't reach %s, so you still have it.")
	# How you are.
	var h := [maxi(0, Game.hp), Game.max_hp()]
	if _health[1] < 0: _out.append(["w", version()])
	if h != _health: _health = h; _out.append(["v", h[0], h[1]])
	# Whoever has the lowest number says what time it is.
	if friends().keys().min() > me:
		if _slept <= 0: _slept = 100; _out.append(["c", int(Game.clock), roundi(Hours.real() * 100000.0)])
		_slept -= 1
	for m: int in _made.keys(): if not is_instance_valid(_made[m]) or not _made[m] in w.npcs: _made.erase(m); _told.erase(m); _out.append(["-", m])
	for n in w.npcs:
		if _out.size() > 70: break
		if n is Adventurer or n.borrowed or not (n.awake or n.dead or n.target != null): continue
		if n.mark < 0:
			if friends().values().any(func(f: Friend) -> bool: return _by(n, f.tile)): _count += 1; n.mark = me * MADE + _count; _made[n.mark] = n; by_mark[n.mark] = n
			else: continue
		if n.kept == me and n.target == null and n.lure == null and (n.dead or n.hp >= n.max_hp):
			n.idle_kept += 1
			if n.idle_kept > 20: n.kept = 0; n.idle_kept = 0; _out.append(["k", n.mark, 0])
		else: n.idle_kept = 0
		if keeper(n) != me: _told.erase(n.mark); continue
		var who := 0
		for id: int in friends(): if _there(n, id): who |= 1 << id
		if who == 0: _told.erase(n.mark); continue
		var st := [n.tile.x, n.tile.y, n.hp, _aim(n)]
		var was: Array = _told.get(n.mark, [])
		if not was.is_empty() and was[0] == st and was[1] == who: continue
		if n.mark >= MADE and (was.is_empty() or was[1] != who): _out.append(["+", n.mark, n.id, n.tile.x, n.tile.y, n.max_hp])
		_told[n.mark] = [st, who]
		_out.append(["n", n.mark] + st)

static func _aim(n: Npc) -> int: return -1 if n.dead else (-2 if n.hiding else (me if n.target == Game.player else ((n.target as Friend).number if n.target is Friend else 0)))

## Everything there is to say, a boxful at a time.
static func post() -> Array:
	if _out.is_empty() or not together(): _out.clear(); return []
	var some := _out.slice(0, 80)
	_out = _out.slice(80)
	return some

## This version as one number: 6.2.0 is 60200. Creatures are told apart by their place in the list, so everybody in a room needs the same list.
static func version() -> int:
	var p := String(ProjectSettings.get_setting("application/config/version")).split(".")
	return int(p[0]) * 10000 + int(p[1]) * 100 + int(p[2]) if p.size() == 3 else 0

# ---------------------------------------------------------------- what the others say
static func _i(e: Array, k: int, lo := -2000000000, hi := 2000000000) -> int: return clampi(int(e[k]), lo, hi) if k < e.size() and (e[k] is float or e[k] is int) else 0

static func _t(e: Array, k: int) -> Vector2i: return Vector2i(_i(e, k, 1, MapData.W - 2), _i(e, k + 1, 1, MapData.H - 2))

static func hear(f: Friend, rows: Array) -> void:
	if not on: return
	for r: Variant in rows.slice(0, 90): if r is Array and not (r as Array).is_empty() and r[0] is String: _one(f, r)

static func _one(f: Friend, e: Array) -> void:
	var w := Game.world
	match e[0]:
		"x":
			var pk := Packs.named(e[1]) if e.size() >= 3 and e[1] is String and e[2] is String else null
			if pk != null: pk.heard(f, e[2], [_i(e, 3), _i(e, 4), _i(e, 5), _i(e, 6)])
			return
		"m", "t":
			_mark(f, e)
			return
		"u":
			for h: Dictionary in Hazard.live.duplicate(): if int(h.get("from", 0)) == f.number: Hazard._end(h)
			return
		"p":
			var at := w.map.world_pos(clampf(_i(e, 1) / 10.0, 0.0, MapData.W - 1.0), clampf(_i(e, 2) / 10.0, 0.0, MapData.H - 1.0))
			Game.hud.overlay.ping(f.called, at)
			return
		"d":
			if _i(e, 1) == me: Spar.hear(f, _i(e, 2))
			return
		"i":
			if _i(e, 1) == me: Spar.struck(f, KINDS[_i(e, 2, 0, 2)], _i(e, 3, 0, 1000000), _i(e, 4, 1, 100))
			return
	var known_as: Variant = by_mark.get(_i(e, 1)) if e[0] in ["n", "h", "a", "b", "k", "s", "-"] else null
	var n: Npc = known_as if is_instance_valid(known_as) else null
	if n == null and known_as != null: by_mark.erase(_i(e, 1))
	match e[0]:
		"n": if n != null: _told_of(n, f, _t(e, 2), _i(e, 4, 0, 100000), _i(e, 5))
		"h":
			if n == null or n.dead: return
			var dmg := _i(e, 2, 0, 2000)
			w.hitsplat(n, dmg)
			n.last_hit_tick = Game.ticks
			if n.awake: n.play("block", 0.4)
			if keeper(n) != me: n.hp = maxi(1, n.hp - dmg); return
			if n.hiding: n.reveal(f)
			n.hp = maxi(0, n.hp - dmg)
			if n.hp <= 0: fallen(n)
			elif n.target == null and not f.dying and n.attackable(): turn_on(n, f); n.attack_cd = maxi(n.attack_cd, 1)
		"a", "b":
			if n == null or n.dead: return
			var to := _i(e, 2)
			var kind: String = KINDS[_i(e, 3, 0, 2)]
			if to != me:
				var at: Mover = friends().get(to)
				if at != null: _show(n, at, kind)
				return
			# It is your game that knows how well you are dressed. Nothing can strike more often than every other tick, or from far away.
			if keeper(n) != f.number or Game.ticks - n.struck_at < 2 or n.dist(Game.player.tile) > maxi(3, int(n.def.get("range", 1)) + 2) or Game.player.dying or Game.aboard: return
			n.struck_at = Game.ticks
			if e[0] == "b": Beat.wind(n, Game.player, kind)
			else: Combat.npc_attack(n, Game.player, kind, clampf(_i(e, 4) / 100.0, 0.0, 1.5))
		"k":
			if n == null or n.mark >= MADE: return
			var who := _i(e, 2)
			if who == 0 and n.kept == f.number: n.kept = 0
			elif who > 0 and (who == f.number or keeper(n) == f.number):
				n.kept = who
				if who == me and n.mine > 0 and n.target == null and not n.dead: n.target = Game.player
		"s": if n != null and keeper(n) == me: n.stun = maxi(n.stun, _i(e, 2, 0, 1 if n.def.get("boss", false) else 20))
		"+":
			var m := _i(e, 1)
			if m / MADE != f.number or n != null or by_mark.has(m) or e.size() < 6 or not DB.NPCS.has(e[2]): return
			if w.npcs.filter(func(q: Npc) -> bool: return q.borrowed).size() > 60: return
			var made := w._add_npc(e[2], _t(e, 3), 0)
			made.mark = m; made.borrowed = true; made.temp = true; made.max_hp = _i(e, 5, 0, 100000); made.hp = made.max_hp; made.seen = Game.ticks
			by_mark[m] = made
		"-": if n != null and n.borrowed and n.mark / MADE == f.number: by_mark.erase(n.mark); w.remove_npc(n)
		"w": f.version = _i(e, 1, 0, 100000000)
		"v":
			var hp := _i(e, 1, 0, 200)
			if not f.told_hp and f.version != version(): Game.say("%s has %s version of the game, so your worlds won't quite match. Whoever has the old one should load the page again, or fetch the new download." % [f.called, "an older" if f.version < version() else "a newer"], Color("#a00000"))
			if f.told_hp and hp < f.hp and f.visible: w.hitsplat(f, f.hp - hp); f.last_hit_tick = Game.ticks
			elif f.told_hp and hp > f.hp: f.last_hit_tick = Game.ticks
			f.max_hp = _i(e, 2, 1, 200); f.hp = hp; f.told_hp = true
			f.dying = hp <= 0
		"o":
			var o: WorldObject = w.marked[_i(e, 1)] if _i(e, 1) >= 0 and _i(e, 1) < w.marked.size() else null
			if o != null and is_instance_valid(o) and not o.depleted and _common(o): _quiet = true; o.deplete(_i(e, 2, 1, 2000)); _quiet = false
		"f":
			var t := _t(e, 1)
			if f.dist(t) <= 3 and not w.is_blocked(t) and not w.object_tiles.has(t): _quiet = true; w.spawn_fire(t, _i(e, 3, 1, 1000)); _quiet = false
		"g":
			if _i(e, 1) != me or e.size() < 5: return
			var ok: bool = e[3] is String and DB.items.has(e[3]) and can_give(e[3]) and _i(e, 4) > 0
			_out.append(["y" if ok else "z", f.number, _i(e, 2)])
			if not ok: return
			Game.give(e[3], _i(e, 4, 1, 2000000000))
			Game.say("%s gives you %s." % [f.called, _some(e[3], _i(e, 4))], GREEN)
			Sfx.play("coins", 0.5)
		"y":
			if _i(e, 1) != me or not _giving.has(_i(e, 2)): return
			var g: Array = _giving[_i(e, 2)]
			_giving.erase(_i(e, 2))
			Game.say("You give %s %s." % [g[2], _some(g[0], g[1])], GREEN)
		"z": if _i(e, 1) == me: _back(_i(e, 2), "%s can't take that.")
		"e":
			if _i(e, 1) != me or Game.player.dying: return
			Game.heal(_i(e, 2, 1, 60))
			Game.say("%s gives you something to eat. That's better." % f.called, GREEN)
			Sfx.play("eat", 0.6)
		"c":
			if f.number != friends().keys().min() or f.number > me: return
			clock_off = _i(e, 1, 0) - Game.clock
			hour_off += wrapf(_i(e, 2, 0, 100000) / 100000.0 - Hours.real(), -0.5, 0.5)

static func _some(id: String, n: int) -> String: return Count.items(id, n)

## How somebody else's creature is. Only whoever ought to be looking after it is believed.
static func _told_of(n: Npc, f: Friend, t: Vector2i, hp: int, aim: int) -> void:
	var k := keeper(n)
	if n.scripted or (k != f.number and (n.kept > 0 or f.number > k)): return
	if n.mark >= MADE and n.mark / MADE != f.number: return
	n.seen = Game.ticks
	if aim == -1: fallen(n); return
	if hp >= n.max_hp and aim <= 0: n.mine = 0
	if n.dead: n._respawn()
	n.max_hp = maxi(n.max_hp, hp) if n.borrowed else n.max_hp
	n.hp = mini(hp, n.max_hp)
	if n.def.has("disguise") and n.hiding != (aim == -2): n.hiding = aim == -2; n._idle = 0; n.refresh()
	if t != n.tile:
		if maxi(absi(t.x - n.tile.x), absi(t.y - n.tile.y)) == 1: n.travel([t])
		else: n.place(t)
	n.target = Game.player if aim == me else (friends().get(aim) if aim > 0 else null)
	if n.target is Friend: (n.target as Friend).under_attack_by = n
