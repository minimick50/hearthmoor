extends Pack
## Number Thirteen: a house in Tallowgate that is only there some of the time. Four people go in: the player, and three adventurers. There are
## five rooms, picked from eight. Some want a fight and some want work doing. Then there is the Landlady. Nothing is lost by falling over.
##
## Friends take the places of the three. The house is then in one person's game (r.host is 0 there): it opens the doors, makes whoever lives in it and counts
## the work. The others say what they have done, and have the furniture for themselves. If that person goes home, the lowest number left takes over.
const R := preload("res://scripts/content/night/rows.gd")

## How many doors have been opened. Outside the house it is high, so none are shut.
static var step := 99
var r: Dictionary = {}
## A friend's night that you could still walk in on: {who, tier, rooms, when}.
var offer: Dictionary = {}
var _panel: Control
var _label: Label

func _init() -> void: id = "night"
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
func tables() -> Dictionary: return R.tables(func() -> int: return step)
func build(m: MapData) -> void: R.build(m)
func build_late(m: MapData) -> void: R.build_late(m)
func gifts() -> Array: return ["n13_tray", "n13_dish", "n13_dinner", "n13_lump", "pet_smudge"] + R.KEEP
func arrivals() -> Array[Vector2i]: return [org() + Vector2i(6, 8)] as Array[Vector2i]

func org() -> Vector2i:
	for z: Dictionary in Game.world.map.zones: if z.name == R.ZONE: return z.rect.position
	return Vector2i.ZERO
func here() -> bool: return Game.world.map.zone_at(Game.player.tile).get("name", "") == R.ZONE
func room(i: int) -> Vector2i: return org() + Vector2i(R.FIRST + i * R.STEP, 3)
func floor_of(i: int) -> Array:
	var b := Rect2i(room(i), R.ROOM) if i < 5 else Rect2i(org() + R.HALL.position, R.HALL.size)
	var out: Array = []
	for z in range(b.position.y, b.end.y): for x in range(b.position.x, b.end.x): if not Game.world.is_blocked(Vector2i(x, z)): out.append(Vector2i(x, z))
	return out
func home() -> Vector2i:
	for o in Game.world.objects: if o.id == "n13_door": return o.tile + Vector2i(0, 1)
	return Vector2i(86, 204)
func kind() -> String: return "" if r.is_empty() or int(r.i) < 0 else ("lady" if int(r.i) >= 5 else String(r.rooms[r.i]))
func tier() -> int: return int(r.tier)
func ours() -> bool: return int(r.get("host", 0)) == 0
## Everybody in the house who is a real person, you first.
func party() -> Array:
	var out: Array = [Game.player]
	for n: int in r.get("party", {}): if Company.friends().has(n): out.append(Company.friends()[n])
	return out
func _anybody() -> Mover: return party().pick_random()

# ---------------------------------------------------------------- going in and coming out
func ask() -> void:
	if not _offered().is_empty(): _join(); return
	Game.hud.pick("How much of the night?", R.TIERS.map(func(t: Array) -> String: return "%s (renown %d or so)" % t), func(i: int) -> void:
		if Game.combat_level() < int(R.TIERS[i][1]) - 12: Game.hud.choose("That is for about level %d, and you are level %d. All the same?" % [R.TIERS[i][1], Game.combat_level()], ["Not yet.", "All the same."], func(k: int) -> void: if k == 1: enter(i))
		else: enter(i))

func _offered() -> Dictionary: return offer if not offer.is_empty() and Company.friends().has(int(offer.who)) and Game.ticks - int(offer.when) < 60 else {}
static func _pack(rooms: Array) -> int:
	var n := 0
	for k: String in rooms: n = n * 10 + (R.FIGHTS + R.WORKS).find(k)
	return n
static func _unpack(n: int) -> Array:
	var out: Array = []
	for i in 5: out.push_front((R.FIGHTS + R.WORKS)[clampi(n % 10, 0, 7)]); n /= 10
	return out

## In with a friend, who has already knocked.
func _join() -> void:
	var o := _offered()
	if o.is_empty(): Game.say("The door is not there any more."); return
	if Game.player.dying or Game.aboard or Game.player.under_attack_by != null or Spar.busy(): Game.say("Not in the middle of this."); return
	enter(int(o.tier), _unpack(int(o.rooms)), int(o.who))

func enter(t: int, rooms: Array = [], host := 0) -> void:
	_clear()
	if rooms.is_empty():
		var f := R.FIGHTS.duplicate()
		var w := R.WORKS.duplicate()
		f.shuffle()
		w.shuffle()
		rooms = [w[0], f[0], w[1], f[1], w[2]] if randf() < 0.5 else [f[0], w[0], w[1], f[1], w[2]]
	r = {"host": host, "party": {}, "lifted": [], "tier": t, "rooms": rooms, "i": -1, "t": 0, "since": 0, "points": 0, "falls": 0, "team": [], "mobs": [], "things": [], "wait": 14, "solved": false, "own": 0, "work": 0.0, "quiet": 0, "dead": [0, 0], "wave": 0, "calls": 0, "won": false, "last": 0}
	step = 0
	Game.world.refresh_conditions()
	Actions.travel_fade(org() + Vector2i(6, 8), "The door opens before you have finished knocking. It closes in much the same way.")
	if host > 0:
		r.party[host] = true
		r.wait = 0
		Company.tell("night", "join", host)
		Game.say("You go in with %s. Whatever one of you gets done is done for everybody." % Company.called(host), Color("#2050a0"))
		return
	# Friends have half a minute to say yes. Trying the door saves waiting.
	if Company.together():
		r.wait = 50
		Company.tell("night", "open", t, _pack(rooms), 1)
	var folk: Array = Game.folk.duplicate()
	folk.shuffle()
	folk.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return bool(a.get("friend", false)) and not bool(b.get("friend", false)))
	for i in 3:
		var n := Game.world._add_npc("n13_mate", org() + Vector2i(8 + i, 10), 0)
		n.temp = true
		n.scripted = true
		n.def = n.def.duplicate()
		var m: Dictionary = folk[i] if i < folk.size() else {}
		if not m.is_empty(): n.def.name = m.name
		r.team.append({"n": n, "me": m, "far": not m.is_empty() and m.kind in ["archer", "mage"], "cd": 3 + i, "down": 0, "dressed": false, "path": [] as Array[Vector2i]})
	Game.world._wake()
	Game.say("With you: %s. The first door opens when everybody has stopped looking at the wallpaper." % ", ".join(r.team.map(func(h: Dictionary) -> String: return h.n.def.name)), Color("#2050a0"))
	if Company.together(): Game.say("Your friends have been asked, and have half a minute to say yes. Try the door if you would rather not wait.", Color("#2050a0"))

func _clear() -> void:
	for n: Npc in Game.world.npcs.duplicate(): if n.id.begins_with("n13_") and n.id != "n13_pym": Game.world.remove_npc(n)
	for o: WorldObject in r.get("things", []): if is_instance_valid(o): _take_away(o)
	Hazard.clear()
	r = {}
	step = 99
	Game.world.refresh_conditions()
	if is_instance_valid(_panel): _panel.queue_free()
	_panel = null
	_empty_pockets()

## Her things stay in her house.
func _empty_pockets() -> void: for i: String in ["n13_tray", "n13_dish", "n13_dinner", "n13_lump"]: if Game.count(i) > 0: Game.remove_item(i, Game.count(i))

func leave(msg := "It is much later than it was. The door is not there any more.") -> void:
	if not r.is_empty() and not r.won and Company.together(): Company.tell("night", "left")
	_clear()
	Actions.travel_fade(home(), msg)

func started() -> void:
	r = {}
	step = 99
	_empty_pockets()
	if here(): Game.player.teleport(home()); Game.say("You wake up on the step of a house that is not there.")

## Falling over costs points, and nothing else. After four times the others carry you out.
func rescued() -> bool:
	if r.is_empty(): return false
	var p: Player = Game.player
	Game.hp = Game.max_hp()
	Game.prayer_points = maxf(Game.prayer_points, Game.lvl("prayer") / 2.0)
	p.dying = false
	p.model.shot = ""
	r.falls += 1
	r.points = maxi(0, int(r.points) - 60)
	Hazard.clear()
	for n: Npc in r.mobs: if is_instance_valid(n): n.target = null
	if int(r.falls) >= 4 and r.party.is_empty(): leave("The others carry you out. \"We nearly had her,\" says somebody, kindly."); Game.stats_changed.emit(); return true
	p.teleport(org() + Vector2i(15 + maxi(0, int(r.i)) * R.STEP, 8) + Vector2i(1, 0) if int(r.i) >= 0 else org() + Vector2i(6, 8))
	Game.say("Somebody has propped you up by the door. That is %d%s." % [r.falls, " of 4" if r.party.is_empty() else ", and nobody is counting but you"], Color("#7f0000"))
	Game.stats_changed.emit()
	return true

# ---------------------------------------------------------------- every tick
func tick() -> void:
	if r.is_empty():
		if here(): Game.player.teleport(home())
		return
	if not here(): Company.tell("night", "left"); _clear(); return
	r.t += 1
	for n: int in r.party.keys(): if not Company.friends().has(n): _gone(n)
	if not ours(): _along(); _show(); return
	if Company.together():
		if int(r.t) % 20 == 10 and not r.won: Company.tell("night", "open", tier(), _pack(r.rooms))
		if not r.party.is_empty() and int(r.t) % 3 == 0: _say_how()
	if int(r.wait) > 0:
		r.wait -= 1
		if int(r.wait) == 0: _next()
	r.mobs = r.mobs.filter(func(n: Variant) -> bool: return is_instance_valid(n) and not (n as Npc).dead)
	for h: Dictionary in r.team: _mate(h)
	if int(r.i) >= 0 and not r.solved and _inside():
		match kind():
			"hallway": if r.mobs.is_empty(): _done()
			"twins": _twins()
			"cellar": _cellar()
			"pantry": _show_work("dishes", _goal(6)); _shared(34)
			"boiler": _boiler()
			"glasshouse": _glasshouse()
			"gallery": _gallery()
			"library": pass
			"lady": _lady()
	_show()

## Nothing starts until somebody goes in.
func _inside() -> bool:
	if r.get("in", false): return true
	var from := org() + Vector2i(R.FIRST + int(r.i) * R.STEP, 0)
	r["in"] = party().any(func(e: Mover) -> bool: return e.tile.x >= from.x and e.tile.y >= from.y and e.tile.y < from.y + R.H)
	if r["in"]: _fill()
	return r["in"]

func _next() -> void:
	r.i += 1
	r.solved = false
	r["in"] = false
	r.since = r.t
	r.work = 0.0
	r.mobs = []
	r.lifted = []
	step = int(r.i) + 1
	if ours() and not r.party.is_empty(): _say_how()
	Game.world.refresh_conditions()
	Sfx.play("door")
	Game.say("The door opens. %s." % R.NAMES[kind()], Color("#2050a0"))
	if kind() == "lady": Game.note("n13far")

func _done(fought := true) -> void:
	r.solved = true
	Hazard.clear()
	var secs := (int(r.t) - int(r.since)) * DB.TICK
	var got := 100 + maxi(0, 150 - int(secs / 1.2))
	if ours() and not r.party.is_empty(): _say_how(); Company.tell("night", "done", got, 1 if fought else 0, int(r.i))
	_finished(got, fought)
	r.wait = 6

## A room is finished, and it does not matter who did it.
func _finished(got: int, fought: bool) -> void:
	r.solved = true
	r.points += got
	if kind() == "pantry": _supper()
	if not fought: Game.note("n13work")
	var all: Dictionary = Game.flags.get("n13_rooms", {})
	all[kind()] = 1
	Game.flags["n13_rooms"] = all
	if all.size() >= 8: Game.note("n13all")
	Game.say("%s is finished: %d points." % [R.NAMES[kind()], got], Color("#005f00"))
	Sfx.jingle("task_done")
	for h: Dictionary in r.team: h.down = 0; h.n.play("cheer", 1.2)

func _goal(n: int) -> int: return n + tier() * 2
func _lv(s: String) -> int: return Game.lvl(s)

func _thing(o_id: String, at: Vector2i, extra := {}) -> WorldObject:
	var d := {"id": o_id, "x": at.x, "z": at.y, "rot": 0}
	d.merge(extra)
	var o := Game.world._add_object(d)
	for j in o.size.y: for i in o.size.x: Game.world.set_open(o.tile + Vector2i(i, j), false)
	r.things.append(o)
	return o
## The same thing in everybody's game: the k-th of its kind.
func _nth(what: String, k: int) -> WorldObject:
	for o: Variant in r.things: if is_instance_valid(o) and o.id == what and int(o.data.get("k", -1)) == k: return o
	return null
func _take_away(o: WorldObject) -> void:
	# It may be under somebody's hands, if a friend was quicker.
	if Game.player.activity.is_valid() and Game.player.face_target == o: Game.player.stop()
	for j in o.size.y: for i in o.size.x: Game.world.set_open(o.tile + Vector2i(i, j), true); Game.world.object_tiles.erase(o.tile + Vector2i(i, j))
	Game.world.remove_object(o)

func _mob(m_id: String, at: Vector2i, much := 1.0) -> Npc:
	if not ours(): return null
	var n := Game.world._add_npc(m_id, at, 8)
	var lv: int = R.TIER_LEVEL[tier()]
	n.temp = true
	n.def = n.def.duplicate()
	n.def.merge({"level": int(int(n.def.level) * lv / 40.0), "atk": lv - 2, "def": int(lv * 0.72), "max": maxi(2, int([5, 9, 14][tier()] * (0.6 if m_id == "n13_rat" else (1.35 if m_id == "n13_lady" else 1.0))))}, true)
	n.max_hp = int(int(n.def.hp) * R.SWELL[tier()] * much * (1.0 + 0.15 * r.party.size() + 0.2 * maxi(0, r.party.size() - 3)))
	n.hp = n.max_hp
	r.mobs.append(n)
	return n

## Sets out a room as somebody walks into it.
func _fill() -> void:
	var o := room(int(r.i))
	for b: Array in R.BITS.get(kind(), []):
		if Game.world.is_blocked(o + Vector2i(b[1], b[2])): continue
		var q := _thing("n13_bit", o + Vector2i(b[1], b[2]), {"rot": b[3], "name": b[4]})
		q.set_model(b[0])
	match kind():
		"hallway":
			for q: Vector2i in [Vector2i(6, 2), Vector2i(9, 3), Vector2i(9, 8), Vector2i(6, 9)]: _mob("n13_sheet", o + q)
			_mob("n13_chair", o + Vector2i(10, 6))
		"twins": r["twins"] = [_mob("n13_left", o + Vector2i(8, 3)), _mob("n13_right", o + Vector2i(8, 8))]; r.dead = [0, 0]; Game.say("\"We do everything together,\" says Miss Left. \"Everything,\" says Miss Right.", Color("#7f0000"))
		"cellar": r.wave = 0
		"pantry":
			_thing("n13_larder", o + Vector2i(2, 1)); _thing("n13_stove", o + Vector2i(6, 0)); _thing("n13_stove", o + Vector2i(8, 0)); _thing("n13_table", o + Vector2i(6, 8))
			Game.say("There is a table laid for eleven, and nothing on it. Take trays from the larder, cook them, and serve %d dishes." % _goal(6), Color("#2050a0"))
		"boiler":
			_thing("n13_coal", o + Vector2i(1, 2)); _thing("n13_boiler", o + Vector2i(6, 5))
			for k in 3: _thing("n13_pipe", o + [Vector2i(4, 0), Vector2i(9, 0), Vector2i(11, 9)][k], {"k": k})
			r.work = 20.0
			Game.say("The boiler is going out. Mine coal, stoke it to a hundred, and mend any pipe that bursts.", Color("#2050a0"))
		"glasshouse":
			for k in 6:
				var q := _thing("n13_plant", o + [Vector2i(3, 2), Vector2i(6, 2), Vector2i(9, 2), Vector2i(3, 8), Vector2i(6, 8), Vector2i(9, 8)][k], {"k": k})
				if ours(): _sicken(q)
				else: _ill(q, k % 3)
			Game.say("The plants are ill, and cross about it. Wilting ones want water, pale ones want feeding, and tangled ones want pruning.", Color("#2050a0"))
		"gallery":
			for k in _goal(3): if not k in r.lifted: _thing("n13_frame", o + Vector2i(1 + k * 11 / maxi(1, _goal(3) - 1), 0), {"k": k})
			Game.say("Every picture in here is stolen. Lift all %d of them back. Mind the light." % _goal(3), Color("#2050a0"))
		"library":
			for k in 4: _thing("n13_word", o + [Vector2i(3, 2), Vector2i(9, 2), Vector2i(3, 9), Vector2i(9, 9)][k], {"k": k, "name": "Lectern: " + R.RUNES[k]})
			_thing("n13_globe", o + Vector2i(6, 5))
			r["said"] = []
			r["order"] = r.get("order", []) if not ours() else []
			if ours(): _compose()
			Game.say("The books want their words said in the right order. The globe in the middle knows it.", Color("#2050a0"))
		"lady":
			if not ours(): return
			var l := _mob("n13_lady", org() + R.HALL.position + Vector2i(11, 6))
			r["lady"] = l
			r.last = l.hp
			l.say("You are NOT on the LIST.", 4.0)
	# Whoever comes in late has to hear what the room is like by now.
	if ours() and not r.party.is_empty(): _tell_room()

# ---------------------------------------------------------------- the others
func _mate(h: Dictionary) -> void:
	var n: Npc = h.n
	if not is_instance_valid(n): return
	if n.model and not h.dressed:
		h.dressed = true
		if not h.me.is_empty():
			var e := {}
			for sl: String in h.me.gear: e[sl] = {"id": h.me.gear[sl], "qty": 1}
			n.model.wear(e, h.me.look)
	if int(h.down) > 0: h.down -= 1; return
	h.cd -= 1
	var foe: Npc = null
	for m: Npc in r.mobs: if foe == null or m.dist(n.tile) < foe.dist(n.tile): foe = m
	var reach := 6 if h.far else 1
	if foe != null and foe.dist(n.tile) <= reach:
		n.face_target = foe
		if h.cd > 0 or int(r.quiet) > 0: return
		h.cd = 5
		n.play("shoot" if h.far else "slash", 0.6)
		var dmg := mini(foe.hp, randi_range(0, [6, 12, 20][tier()]))
		foe.hp -= dmg
		foe.last_hit_tick = Game.ticks
		Game.world.hitsplat(foe, dmg)
		if foe.hp <= 0: foe.die(); _fell(foe)
		elif randf() < 0.02: h.down = 45; n.say("I'm all right. I'm just lying down.", 4.0); n.play("bend", 1.2)
		return
	var goal: Vector2i = foe.tile if foe != null else Game.player.tile
	var gap := maxi(absi(goal.x - n.tile.x), absi(goal.y - n.tile.y))
	if foe == null and gap <= 3: return
	if h.path.is_empty() or Game.ticks % 6 == 0:
		var way := Game.world.path_to_entity(n.tile, foe) if foe != null else Game.world.find_path(n.tile, goal)
		while way.size() > 1 and r.team.any(func(q: Dictionary) -> bool: return q != h and is_instance_valid(q.n) and q.n.tile == way[-1]): way.pop_back()
		h.path = way
	if not h.path.is_empty():
		var go: Array[Vector2i] = [h.path.pop_front()]
		if gap > 5 and not h.path.is_empty(): go.append(h.path.pop_front())
		n.travel(go)

## In the working rooms each of the others does a bit every so often.
func _shared(every: int) -> void:
	for k in r.team.size():
		var h: Dictionary = r.team[k]
		if int(h.down) == 0 and (int(r.t) + k * 11) % every == 0: h.n.play("use", 0.8); _work(1.0)
func _work(by: float) -> void:
	if not ours(): Company.tell("night", "work", roundi(by * 10.0), int(r.i)); return
	r.work += by
	if r.solved: return
	match kind():
		"pantry": if r.work >= _goal(6): _done(false)
		"boiler": if r.work >= 100.0: _done(false)
		"glasshouse": if r.work >= _goal(8): _done(false)
		"gallery": if r.work >= _goal(3): _done(false)
func _show_work(_what: String, _n: int) -> void: pass

func _fell(n: Npc) -> void:
	r.points += 5
	if n.id == "n13_left": r.dead[0] = r.t
	if n.id == "n13_right": r.dead[1] = r.t
	if n.id == "n13_lady": _win()

func killed(n: Npc) -> void:
	if r.is_empty() or not n.id.begins_with("n13_"): return
	r.own += 1
	_fell(n)

## What you help to bring down in a friend's house counts for you as well.
func noted(kind_: String, who: String, _n: int) -> void:
	if kind_ == "kill" and who.begins_with("n13_") and not r.is_empty() and not ours(): r.own += 1; r.points += 5

# ---------------------------------------------------------------- with friends
## How things stand, for everybody else in the house.
func _say_how() -> void: Company.tell("night", "at", int(r.i) + 1 + (100 if r.solved else 0), roundi(r.work * 10.0), int(r.t), int(r.wave))
## All of what is in a room by now.
func _tell_room() -> void:
	_say_how()
	for o: Variant in r.things:
		if not is_instance_valid(o): continue
		match o.id:
			"n13_pipe": if o.data.get("burst", false): Company.tell("night", "pipe", int(o.data.k), 1, int(r.i))
			"n13_plant": Company.tell("night", "plant", int(o.data.k), int(o.data.need) if int(o.data.need) >= 0 else 9, int(r.i))
	for k: int in r.lifted: Company.tell("night", "frame", k, 0, int(r.i))
	if kind() == "library" and not r.solved:
		Company.tell("night", "page", _digits(r.order), r.order.size(), int(r.i))
		for k: int in r.said: Company.tell("night", "said", k, 0, int(r.i))

func heard(f: Friend, what: String, v: Array) -> void:
	if what == "open":
		var fresh := offer.is_empty() or int(offer.who) != f.number
		offer = {"who": f.number, "tier": clampi(int(v[0]), 0, 2), "rooms": maxi(0, int(v[1])), "when": Game.ticks}
		if int(v[2]) == 1 or fresh: _invite(f)
		return
	if what == "left" and not offer.is_empty() and int(offer.who) == f.number: offer = {}
	if r.is_empty(): return
	if what == "join":
		# Everybody hears who has come in. The one it is about makes room, and says how things are.
		if int(v[0]) != (Company.me if ours() else int(r.host)) or r.won: return
		r.party[f.number] = true
		Game.say("%s has come in." % f.called, Color("#2050a0"))
		if not ours(): return
		if not r.team.is_empty():
			var h: Dictionary = r.team.pop_back()
			if is_instance_valid(h.n): h.n.say("Oh, you've got somebody. I'll wait on the step.", 2.0); var n: Npc = h.n; Game.world.later(3, func() -> void: if is_instance_valid(n): Game.world.remove_npc(n))
		for n: int in r.party: Company.tell("night", "with", n)
		_tell_room()
		return
	if not r.party.has(f.number): return
	match what:
		"left": _gone(f.number); return
		"now": if ours() and int(r.i) < 0: r.wait = 1
		"work": if ours() and int(v[1]) == int(r.i): _work(clampf(int(v[0]) / 10.0, 0.0, 60.0))
		"word": if ours() and int(v[1]) == int(r.i) and kind() == "library" and not r.solved and r.has("order"): _spoken(clampi(int(v[0]), 0, 3), f.number)
		"fed": for h: Dictionary in r.team: if is_instance_valid(h.n) and h.n.mark == int(v[0]) and int(h.down) > 0: h.down = 0; h.n.say("Right. Where were we?", 3.0)
		"pipe", "plant", "frame": if int(v[2]) == int(r.i): _changed(what, int(v[0]), int(v[1]))
	if ours() or f.number != int(r.host): return
	match what:
		"with": if int(v[0]) != Company.me: r.party[int(v[0])] = true
		"at":
			var i := int(v[0]) % 100 - 1
			while int(r.i) < mini(i, 5): _next()
			r.solved = int(v[0]) >= 100
			r.work = int(v[1]) / 10.0; r.t = clampi(int(v[2]), 0, 100000); r.wave = int(v[3])
		"done": if not r.solved or int(v[2]) == int(r.i): _finished(clampi(int(v[0]), 0, 250), int(v[1]) == 1)
		"page":
			if int(v[2]) != int(r.i): return
			_set_out()
			r["said"] = []
			r["order"] = _undigits(int(v[0]), clampi(int(v[1]), 1, 6))
			_recite()
		"said": if int(v[2]) == int(r.i) and r.has("order") and not r.order.is_empty() and r.said.size() < r.order.size(): _spoken(clampi(int(v[0]), 0, 3), int(v[1]))
		"quiet": _hush()
		"won":
			while int(r.i) < 5: _next()
			r.t = clampi(int(v[0]), 0, 100000)
			_win()

## News of a room can get here before the room has been set out.
func _set_out() -> void: if not r.get("in", false): r["in"] = true; _fill()
func _changed(what: String, k: int, how: int) -> void:
	_set_out()
	var o := _nth("n13_" + what, k)
	if o == null: return
	match what:
		"pipe":
			_burst(o, how == 1, true)
			if how == 1: Game.say("A pipe bursts.", Color("#7f0000"))
		"plant":
			if how == 9: _well(o)
			else: _ill(o, clampi(how, 0, 2))
		"frame": _down(o, true)

func _invite(f: Friend) -> void:
	if not r.is_empty(): return
	var o := offer
	var text := "%s is going into Number Thirteen (%s, renown %d or so)." % ([f.called] + [String(R.TIERS[o.tier][0]).to_lower(), R.TIERS[o.tier][1]])
	if Game.player.dying or Game.aboard or Game.player.under_attack_by != null or Scene.playing or Spar.busy() or Game.hud.talk_state != "":
		Game.say(text + " Knock at the door in Chandlers' Row if you would like to go as well.", Color("#2050a0"))
		return
	Game.hud.choose(text + " Shall you go as well?", ["Wait for me!", "Not tonight."], func(i: int) -> void: if i == 0: _join())

## Somebody has gone home, or their line has gone dead.
func _gone(n: int) -> void:
	if not r.party.has(n): return
	r.party.erase(n)
	Game.say("%s is not in the house any more." % Company.called(n), Color("#2050a0"))
	if int(r.host) != n: return
	# It was their house. The lowest number of those who are left has it now, and the room begins again.
	r.host = 0
	for k: int in r.party: if k < Company.me and (int(r.host) == 0 or k < int(r.host)): r.host = k
	for o: Variant in r.things.duplicate(): if is_instance_valid(o): _take_away(o)
	r.things = []
	r["in"] = false
	r.lifted = []
	r.work = 0.0
	r.wave = 0
	r.quiet = 0
	r.calls = 0
	if ours():
		r.wait = 6 if r.solved or int(r.i) < 0 else 0
		r.since = r.t
		Game.say("The house takes a moment to notice, and then it begins the room again.", Color("#7f0000"))

## Each tick, for somebody who is in a friend's house.
func _along() -> void:
	if int(r.i) < 0 or r.solved or not _inside(): return
	match kind():
		"gallery": if int(r.t) % 9 == 4 and Game.player.last_hit_tick < Game.ticks - 9: Game.add_xp("agility", 6.0 + _lv("agility") * 2.2)
		"lady":
			for n: Npc in Game.world.npcs:
				if n.id != "n13_lady" or n.dead: continue
				r["lady"] = n
				r.last = n.hp
				_hushed(n)

# ---------------------------------------------------------------- the rooms that want a fight
func _twins() -> void:
	var o := room(int(r.i))
	for k in 2:
		if int(r.dead[k]) == 0 or int(r.dead[1 - k]) != 0: continue
		# One of them is down. If the other is still up in fifteen seconds, so is she.
		if int(r.t) - int(r.dead[k]) < 25: continue
		r.dead[k] = 0
		r.twins[k] = _mob(["n13_left", "n13_right"][k], o + Vector2i(8, [3, 8][k]), 0.4)
		r.twins[k].say(["I only tripped.", "She only tripped."][k], 3.0)
	if int(r.dead[0]) != 0 and int(r.dead[1]) != 0: _done()

func _cellar() -> void:
	if r.mobs.size() > 1: return
	if int(r.wave) >= 3:
		if r.mobs.is_empty(): _done()
		return
	r.wave += 1
	var l := floor_of(int(r.i)).filter(func(q: Vector2i) -> bool: return maxi(absi(q.x - Game.player.tile.x), absi(q.y - Game.player.tile.y)) > 3)
	for i in 4: if not l.is_empty(): _mob("n13_rat", l.pick_random()).target = _anybody() if i < 2 else null
	Game.say("Something comes out from behind the coal. Several somethings. (%d of 3)" % r.wave, Color("#7f0000"))

## The Landlady.
func _lady() -> void:
	var n: Npc = r.lady if is_instance_valid(r.get("lady")) else null
	if n == null or n.dead: return
	r.last = n.hp
	var t := int(r.t) - int(r.since)
	if _hushed(n): return
	var p := _anybody()
	if n.target == null and not Game.player.dying: n.target = p
	if n.hp * 3 < n.max_hp * (2 - int(r.calls)) and int(r.calls) < 2:
		r.calls += 1
		n.say("LODGERS! There is a PERSON in the HOUSE!", 4.0)
		var l := floor_of(5)
		for i in 2 + tier(): _mob("n13_sheet", l.pick_random(), 0.7)
		return
	var lo: int = [3, 6, 9][tier()]
	var hi: int = [8, 14, 22][tier()]
	match t % 45:
		10: n.say("RENT!", 2.0); n.play("slash", 1.0); Hazard.strike(Hazard.line(n.center_tile(), p.tile, 14, 3), 4, lo, hi, "#c8a040")
		22: Company.tell("night", "quiet") if not r.party.is_empty() else null; n.say("Shhh. LISTEN.", 4.0); _hush()
		36:
			n.say("LOOK at this FLOOR.", 3.0)
			var safe := clampi(p.tile.y + randi_range(-4, 4), org().y + R.HALL.position.y + 1, org().y + R.HALL.end.y - 3)
			Hazard.strike(floor_of(5).filter(func(q: Vector2i) -> bool: return q.y != safe and q.y != safe + 1), 6, lo, hi, "#8a6ab0")

func _hush() -> void:
	r.quiet = 9
	Game.say("She is listening. Stop fighting until she has finished.", Color("#7f0000"))
	Sfx.play("bell", 0.3)
## Nobody makes a noise while she is listening. Each of you answers for your own.
func _hushed(n: Npc) -> bool:
	var loud := n.mine > int(r.get("loud", 0)) and Game.player.fighting
	r["loud"] = n.mine
	if int(r.quiet) <= 0: return false
	r.quiet -= 1
	if loud: r.quiet = 0; n.say("I HEARD THAT.", 3.0); Game.player.hurt(randi_range(2, 5) + tier() * 4 + Game.max_hp() / 10)
	return true

func _win() -> void:
	if r.won: return
	if ours() and not r.party.is_empty(): Company.tell("night", "won", int(r.t))
	# From here on everybody is on their own: whoever is first out of the door does not take it with them.
	r.host = 0
	r.party = {}
	r.won = true
	r.solved = true
	Hazard.clear()
	for n: Npc in r.mobs.duplicate(): if is_instance_valid(n) and n.id != "n13_lady": n.die()
	var secs := int(int(r.t) * DB.TICK)
	r.points += 250 + maxi(0, 200 - (int(r.t) - int(r.since)) / 2)
	Game.say("\"Well,\" says the Landlady, from the floor. \"You had better take your things.\" %s, %d points." % [clock(secs), r.points], Color("#7f0000"))
	var best: Dictionary = Game.flags.get("n13_best", {})
	var k := str(tier())
	if not best.has(k) or secs < int(best[k]): best[k] = secs; Game.say("That is your best time.", Color("#000080"))
	Game.flags["n13_best"] = best
	Game.flags["n13_wins"] = flag("n13_wins") + 1
	Game.note("n13", k)
	if int(r.falls) == 0: Game.note("n13clean")
	if tier() == 2 and secs < 420: Game.note("n13fast")
	Sfx.jingle("quest_medium")
	for h: Dictionary in r.team: h.down = 0; h.n.play("cheer", 1.5)
	r["in"] = true
	_thing("n13_chest", org() + R.HALL.position + Vector2i(9, 3))
static func clock(s: int) -> String: return "%d:%02d" % [s / 60, s % 60]

# ---------------------------------------------------------------- the rooms that want work
func _supper() -> void:
	for i in 3: Game.give("n13_dinner")
	Game.say("There are three left over. They are still hot.", Color("#005f00"))

func _boiler() -> void:
	var burst := 0
	for o: WorldObject in r.things: if is_instance_valid(o) and o.id == "n13_pipe" and o.data.get("burst", false):
		burst += 1
		if int(r.t) % 15 == 0: Hazard.strike(Hazard.around(o.tile, 1), 3, 1 + tier() * 2, 4 + tier() * 4, "#f0f0f0")
	r.work = maxf(5.0, r.work - burst * 0.16)
	if int(r.t) % 46 == 0:
		var l: Array = r.things.filter(func(o: WorldObject) -> bool: return is_instance_valid(o) and o.id == "n13_pipe" and not o.data.get("burst", false))
		if not l.is_empty(): _burst(l.pick_random(), true); Game.say("A pipe bursts.", Color("#7f0000"))
	for k in r.team.size(): if (int(r.t) + k * 9) % 24 == 0: r.team[k].n.play("use", 0.8); _work(3.0)
func _burst(o: WorldObject, on: bool, said := false) -> void:
	if not said and not r.party.is_empty(): Company.tell("night", "pipe", int(o.data.k), 1 if on else 0, int(r.i))
	o.data["burst"] = on
	o.set_model("tap_on" if on else "tap_off")
	o.def.name = "Burst pipe" if on else "Hot pipe"

const ILLS := [["Wilting plant", "crop_dead"], ["Pale plant", "beet_plant"], ["Tangled plant", "j_bush"]]
func _sicken(o: WorldObject) -> void:
	var k := randi() % 3
	if not r.party.is_empty(): Company.tell("night", "plant", int(o.data.k), k, int(r.i))
	_ill(o, k)
func _ill(o: WorldObject, k: int) -> void:
	o.data["need"] = k
	o.def.name = ILLS[k][0]
	o.set_model(ILLS[k][1])
func _well(o: WorldObject) -> void:
	o.data["need"] = -1
	o.data["well"] = int(r.t) + 45
	o.def.name = "Happy plant"
	o.set_model("flowers")
func _glasshouse() -> void:
	_shared(40)
	if r.solved: return
	for o: WorldObject in r.things:
		if not is_instance_valid(o) or o.id != "n13_plant": continue
		if int(o.data.need) < 0 and int(r.t) > int(o.data.well): _sicken(o)
	if int(r.t) % 20 == 7:
		var o: WorldObject = r.things.filter(func(q: WorldObject) -> bool: return is_instance_valid(q) and q.id == "n13_plant").pick_random()
		Hazard.strike(Hazard.around(o.tile, 1), 4, 1 + tier() * 2, 4 + tier() * 4, "#6a9a3a")

func _gallery() -> void:
	if int(r.t) % 80 == 40: _work(1.0) ; _hang()
	if r.solved: return
	if int(r.t) % 9 != 0: return
	var o := room(int(r.i))
	var p: Vector2i = _anybody().tile
	var beam: Array = []
	if int(r.t) % 18 == 0: for z in R.ROOM.y: beam.append(Vector2i(p.x, o.y + z))
	else: for x in R.ROOM.x: beam.append(Vector2i(o.x + x, p.y))
	Hazard.strike(beam.filter(func(q: Vector2i) -> bool: return not Game.world.is_blocked(q)), 4, 2 + tier() * 3, 6 + tier() * 5, "#ffe070", func(hit: bool) -> void:
		if hit: Game.say("The light finds you. So does the thing that is holding it.")
		elif not r.is_empty(): Game.add_xp("agility", 6.0 + _lv("agility") * 2.2))
## The others have taken one down.
func _hang() -> void:
	for o: WorldObject in r.things: if is_instance_valid(o) and o.id == "n13_frame": _down(o); return
func _down(o: WorldObject, said := false) -> void:
	if not said and not r.party.is_empty(): Company.tell("night", "frame", int(o.data.k), 0, int(r.i))
	r.lifted.append(int(o.data.k))
	r.things.erase(o)
	_take_away(o)

func _compose() -> void:
	r["order"] = []
	for i in 3 + tier(): r.order.append(randi() % 4)
	r.said = []
	if not r.party.is_empty(): Company.tell("night", "page", _digits(r.order), r.order.size(), int(r.i))
	_recite()
static func _digits(l: Array) -> int: return l.reduce(func(a: int, k: int) -> int: return a * 4 + k, 0)
static func _undigits(n: int, long: int) -> Array:
	var out: Array = []
	for i in long: out.push_front(n % 4); n /= 4
	return out
func _recite() -> void:
	Game.say("The globe says: %s." % ", ".join(r.order.map(func(k: int) -> String: return R.RUNES[k].to_lower())), Color("#000080"))

# ---------------------------------------------------------------- what the player does
func act(o: WorldObject, opt: String) -> bool:
	if not o.id.begins_with("n13_"): return false
	var p: Player = Game.player
	p.face_target = o
	match o.id:
		"n13_door":
			if opt == "Knock": ask()
			else: Game.say("%s You have been all the way through %d times." % [o.def.examine, flag("n13_wins")])
		"n13_out": Game.hud.choose("Leave now? The others will understand. They will talk about it, but they will understand.", ["Stay.", "Leave."], func(i: int) -> void: if i == 1: leave())
		"n13_chest": _open_chest()
		"n13_larder":
			if r.solved: Game.say("That was the last of it."); return true
			while Game.free_slots() > 0 and Game.count("n13_tray") < 4: Game.add_item("n13_tray")
			if Game.free_slots() == 0 and Game.count("n13_tray") == 0: Game.say("You have no room for a tray.")
		"n13_stove": _cook()
		"n13_table":
			var n := Game.count("n13_dish")
			if n == 0: Game.say("There is nothing to serve yet."); return true
			Game.remove_item("n13_dish", n)
			Game.add_xp("cooking", n * (10.0 + _lv("cooking") * 4.0))
			r.points += n * 4
			Sfx.play("pickup")
			_work(n)
		"n13_coal": _mine(o)
		"n13_boiler":
			var n := Game.count("n13_lump")
			if n == 0: Game.say("You have no coal. The heap is by the wall."); return true
			Game.remove_item("n13_lump", n)
			Game.add_xp("firemaking", n * (10.0 + _lv("firemaking") * 4.0))
			r.points += n * 3
			Sfx.play("fire")
			_work(n * (7.0 - tier()))
		"n13_pipe":
			if not o.data.get("burst", false): Game.say("It is holding."); return true
			p.start("smith", 3, func() -> bool:
				if is_instance_valid(o) and o.data.get("burst", false): _burst(o, false); Game.add_xp("construction", 30.0 + _lv("construction") * 8.0); Sfx.play("smith"); r.points += 10
				return false)
		"n13_plant": _tend(o, opt)
		"n13_frame": _lift(o)
		"n13_bit": Game.say(o.def.examine)
		"n13_globe": if r.has("order") and not r.solved: _recite()
		"n13_word": _say_word(int(o.data.k))
		"n13_gate_0" when int(r.get("i", 0)) < 0:
			if ours(): r.wait = 1
			else: Company.tell("night", "now")
		_: if o.id.begins_with("n13_gate_"): Game.say("It is shut. It opens when this room is finished with you.")
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if e is WorldObject and {"n13_tray": "n13_stove", "n13_dish": "n13_table", "n13_lump": "n13_boiler"}.get(item, "-") == e.id: return act(e as WorldObject, "")
	return false

func _cook() -> void:
	if not Game.has("n13_tray"): Game.say("You have nothing to cook. The larder is in the corner."); return
	Game.player.start("bend", 3, func() -> bool:
		if not Game.has("n13_tray") or r.is_empty(): return false
		Game.remove_item("n13_tray")
		if randf() < clampf(0.6 + _lv("cooking") * 0.004, 0.0, 0.98): Game.add_item("n13_dish"); Game.add_xp("cooking", 12.0 + _lv("cooking") * 3.5); Sfx.play("fire", 0.4)
		else: Game.say("SORRY, says the stove.")
		return Game.has("n13_tray"))

func _mine(_o: WorldObject) -> void:
	var pick := Game.best_tool("pickaxe", "mining")
	Game.player.start("mine", 3, func() -> bool:
		if r.is_empty() or r.solved or Game.free_slots() == 0: return false
		Sfx.play("mine", 0.6)
		if randf() < clampf(0.45 + _lv("mining") * 0.004 + maxi(0, pick) * 0.03, 0.0, 0.97): Game.add_item("n13_lump"); Game.add_xp("mining", 10.0 + _lv("mining") * 3.0)
		return true)

func _tend(o: WorldObject, opt: String) -> void:
	if int(o.data.need) < 0: Game.say("It is feeling much better, thank you."); return
	Game.player.start("bend", 2, func() -> bool:
		if not is_instance_valid(o) or r.is_empty() or int(o.data.need) < 0: return false
		if opt != ["Water", "Feed", "Prune"][int(o.data.need)]:
			Game.say("It did not want that. It says so, with a leaf.")
			Game.player.hurt(randi_range(1, 4 + tier() * 4))
			return false
		_well(o)
		if not r.party.is_empty(): Company.tell("night", "plant", int(o.data.k), 9, int(r.i))
		Game.add_xp("farming", 25.0 + _lv("farming") * 8.0)
		Game.add_xp("herblore", 15.0 + _lv("herblore") * 5.0)
		r.points += 6
		Sfx.play("pickup", 0.5)
		_work(1.0)
		return false)

func _lift(o: WorldObject) -> void:
	Game.player.start("use", 4, func() -> bool:
		if not is_instance_valid(o) or r.is_empty(): return false
		if randf() > clampf(0.4 + _lv("thieving") * 0.005, 0.0, 0.92): return true
		_down(o)
		Game.add_xp("thieving", 50.0 + _lv("thieving") * 14.0)
		r.points += 15
		Game.say("It comes off the wall with a small sigh.")
		Sfx.play("pickup")
		_work(1.0)
		return false)

func _say_word(k: int) -> void:
	if not r.has("order") or r.solved or kind() != "library": return
	Game.player.play("pray", 0.6)
	if ours(): _spoken(k, Company.me if Company.together() else 0)
	else: Company.tell("night", "word", k, int(r.i))

## A word has been said, by whoever it was. The game that keeps the house says whether it was the right one.
func _spoken(k: int, who: int) -> void:
	var you := who == (Company.me if Company.together() else 0)
	if ours() and not r.party.is_empty():
		# Two people who say the same word at the same time have said it once.
		var last: Array = r.get("last_word", [-1, 0, -99])
		if last[0] == k and last[1] != who and Game.ticks - int(last[2]) < 6 and (r.said.is_empty() or int(r.order[r.said.size()]) != k): return
		r["last_word"] = [k, who, Game.ticks]
		Company.tell("night", "said", k, who, int(r.i))
	r.said.append(k)
	var n: int = r.said.size()
	if int(r.order[n - 1]) != k:
		r.said = []
		Game.say("The books slam. %s was not it." % ("That" if you else "What %s said" % Company.called(who)))
		if you: Game.player.hurt(randi_range(2, 5 + tier() * 5))
		_recite()
		return
	Sfx.play("magic", 0.5)
	if n < r.order.size(): Game.say("\"%s,\" %s. A page turns." % [R.RUNES[k], "you say" if you else "says " + Company.called(who)]); return
	for s: String in ["magic", "runecraft"]: Game.add_xp(s, 120.0 + _lv(s) * 32.0)
	r.points += 25
	if not ours(): r.said = []; return
	r.work += 1.0
	if r.work >= 2.0: Game.say("Every book in the room shuts, quite gently."); _done(false)
	else: Game.say("One more page."); _compose()

func npc_act(n: Npc, opt: String) -> bool:
	match [n.id, opt]:
		["n13_mate", "Cheer-on"]: Game.player.play("cheer", 1.2); n.say(["Same to you!", "Which way?", "Is there a cellar?"].pick_random(), 2.0)
		["n13_mate", "Feed"]:
			if not ours(): Company.tell("night", "fed", n.mark); n.say("Ta.", 2.0); return true
			for h: Dictionary in r.get("team", []):
				if h.n != n: continue
				if int(h.down) == 0: n.say("I'm fine! Mind yourself!", 2.0); return true
				for i in Game.INV_SIZE:
					if Game.inv[i] == null or not DB.items[Game.inv[i].id].has("heal"): continue
					Game.remove_at(i); h.down = 0; r.points += 10
					Game.add_xp("hitpoints", 15.0 + _lv("hitpoints") * 2.0)
					n.say("Right. Where were we?", 3.0)
					return true
				Game.say("You have nothing to eat on you.")
		["n13_pym", "Go-in"]: ask()
		["n13_pym", "Best-times"]:
			var b: Dictionary = Game.flags.get("n13_best", {})
			Game.say("Your best: %s. All the way through %d times." % [", ".join(range(3).map(func(k: int) -> String: return "%s %s" % [String(R.TIERS[k][0]).to_lower(), clock(int(b[str(k)])) if b.has(str(k)) else "not yet"])), flag("n13_wins")], Color("#000080"))
		_: return false
	return true

# ---------------------------------------------------------------- lost property
func _open_chest() -> void:
	if not r.get("won", false): return
	loot(tier(), int(r.points))
	leave("You take your things, and one or two that might have been. The door is not there any more.")

func loot(t: int, points: int) -> void:
	var pool: Array = [["coins", [1500, 6000, 15000][t], [4000, 15000, 40000][t]], ["coins", [1500, 6000, 15000][t], [4000, 15000, 40000][t]], [["lobster", "shark", "shark"][t], 5, 12], [["grimy_emberroot", "grimy_dreamcap", "grimy_frostbloom"][t], 4, 10], [["steel_bar", "cobalt_bar", "verdite_bar"][t], 6, 14],
		[["willow_plank", "maple_plank", "yew_plank"][t], 8, 20], ["uncut_" + ["emerald", "ruby", "diamond"][t], 2, 5], [["chaos_rune", "nature_rune", "death_rune"][t], 40, 120], [["emberroot_seed", "dreamcap_seed", "frostbloom_seed"][t], 2, 5], [["coal", "coal", "coal"][t], 40, 120], ["prayer_potion_3", 1 + t, 3 + t]]
	for i in 2 + clampi(points / 350, 0, 4): var q: Array = pool.pick_random(); Game.give(q[0], randi_range(int(q[1]), int(q[2])))
	Game.note("open", "n13_chest")
	Sfx.play("pickup")
	var odds: float = [0.05, 0.09, 0.15][t] * clampf(points / 1000.0, 0.3, 1.3)
	if randf() < odds:
		var l: Array = R.KEEP.slice(0, [2, 3, 6][t]).filter(func(i: String) -> bool: return not Game.owns(i))
		if l.is_empty(): l = R.KEEP.slice(0, [2, 3, 6][t])
		var got: String = l.pick_random()
		Game.give(got)
		Game.note("rare", got)
		Sfx.jingle("rare_drop")
		Game.say("Under everything else, with a label on it that has your name: %s!" % DB.item_name(got).to_lower(), Color("#7f0000"))
	if randf() < 0.008 * (t + 1) and not Game.owns("pet_smudge"): Game.give("pet_smudge"); Game.say("One of the dust sheets has followed you out.", Color("#7f0000"))

func item_options(item: String) -> Array: return ["Jangle"] if item == "n13_keys" else []
func item_act(item: String, _slot: int, opt: String) -> bool:
	if item != "n13_keys" or opt != "Jangle": return false
	Game.say("Somewhere, a very long way away, somebody says: \"WHO is THAT?\"")
	return true

func talk(t: Talk, who: String, _opt: String) -> bool:
	if who != "n13_pym": return false
	await t.npc("Eleven, twelve, fourteen. You'll have noticed. Everybody notices, and then they walk on.")
	match await t.ask(["What is Number Thirteen?", "Who goes with me?", "What do we have to do?", "Goodbye."]):
		0:
			await t.npc("It's a very nice house. I've had the back bedroom for nineteen years. It's only here at night, and it's always night when you go in.")
			await t.npc("The Landlady keeps everything that anybody leaves behind. If you get as far as the dining room and she takes to you, or she can't get up, you can have some of it.")
		1: await t.npc("Three of whoever's about. I put a card in the window. They come. If one of them has a lie down in the middle, give them something to eat.")
		2:
			await t.npc("Five rooms, and never the same five. Some of them want a fight. Some of them want the washing up done, more or less. Then there's Her.")
			await t.npc("When she says LISTEN, you put your sword down and you don't breathe. I can't tell you how important that is. And if you fall over, you're only put out by the door. She doesn't like a mess.")
	return true

# ---------------------------------------------------------------- the line at the top of the screen
func status() -> String:
	if r.is_empty(): return ""
	var s := clock(int(int(r.t) * DB.TICK))
	if int(r.i) < 0: return "Number Thirteen     %s" % s
	var w := ""
	if not r.solved:
		match kind():
			"pantry": w = "Dishes %d of %d" % [r.work, _goal(6)]
			"boiler": w = "Pressure %d of 100" % r.work
			"glasshouse": w = "Plants %d of %d" % [r.work, _goal(8)]
			"gallery": w = "Pictures %d of %d" % [r.work, _goal(3)]
			"library": w = "Pages %d of 2, word %d of %d" % [r.work, r.get("said", []).size() + 1, r.get("order", [0]).size()]
			"cellar": w = "Wave %d of 3" % r.wave
			"lady": w = "Shhh." if int(r.quiet) > 0 else "Left: %d%%" % (100.0 * r.last / maxf(1.0, r.lady.max_hp if is_instance_valid(r.get("lady")) else 1.0))
	else: w = "Done"
	return "%s     %s     %s     %d points" % [R.NAMES[kind()], w, s, r.points]

func _show() -> void:
	if DisplayServer.get_name() == "headless": return
	if not is_instance_valid(_panel):
		_panel = Control.new()
		_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Game.hud.add_child(_panel)
		_label = Ui.label(_panel, "", Vector2(180, 34), Color("#ffe8b0"), 20, 720, HORIZONTAL_ALIGNMENT_CENTER)
	_label.text = status()

func shots(t: Node) -> void: await load("res://scripts/content/night/checks.gd").shots(t, self)
func test(t: Node) -> void: await load("res://scripts/content/night/checks.gd").run(t, self)
