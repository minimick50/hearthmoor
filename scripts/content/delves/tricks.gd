extends RefCounted
## The puzzles, one in front of each boss. setup() starts one when the player comes in, tick() runs it, act() handles what they click.
const R := preload("res://scripts/content/delves/rows.gd")

static var s: Dictionary = {}
static var lv := 0

const OBJECTS := {
	"dl_candle": {"name": "Candle", "model": "dl_candle_off", "opt": ["Touch"], "ex": "It leans towards the ones next to it.", "h": 1.2},
	"dl_barrel": {"name": "Barrel", "model": "barrel", "opt": ["Push"], "ex": "It is full of something heavy. Best not to know.", "h": 1.1},
	"dl_chain": {"name": "Chain", "model": "valve_brass", "opt": ["Pull"], "ex": "PUT IT BAK, says the sign.", "h": 1.4},
	"dl_dance": {"name": "Dancing bee", "model": "plate_flower", "opt": ["Watch"], "ex": "Left a bit. Left a bit. Waggle.", "h": 1.2},
	"dl_grave": {"name": "Open coffin", "model": "coffin", "opt": ["Read", "Leave-something"], "ex": "There is a space in it, about the size of something.", "h": 0.9},
	"dl_scales": {"name": "Coin scales", "model": "big_scales", "opt": ["Weigh", "Pay-the-door"], "ex": "Two goes, says the sign. It has been underlined.", "h": 1.6},
	"dl_bell": {"name": "Chapel bell", "model": "handbells", "opt": ["Ring"], "ex": "It is very slightly flat.", "h": 1.2},
	"dl_hymn": {"name": "Hymn board", "model": "notice_board", "opt": ["Listen"], "ex": "Today's hymn: number 0.", "size": [2, 1], "h": 2.0},
	"dl_points": {"name": "Points lever", "model": "dl_lever", "opt": ["Throw"], "ex": "It changes the points for a moment, and then thinks better of it.", "h": 1.4},
	"dl_jug5": {"name": "Five-pint jug", "model": "big_pot", "opt": ["Pour-into-three", "Fill", "Empty"], "ex": "It holds five pints.", "h": 1.0},
	"dl_jug3": {"name": "Three-pint jug", "model": "sands_jar", "opt": ["Pour-into-five", "Fill", "Empty"], "ex": "It holds three pints.", "h": 1.0},
	"dl_boiler": {"name": "Fussy boiler", "model": "boiler", "opt": ["Pour-in-the-five"], "ex": "FOUR PINTS. NOT THREE. NOT FIVE. I WILL KNOW.", "h": 2.0},
	"dl_mirror": {"name": "Turning mirror", "model": "glass_mirror", "opt": ["Turn"], "ex": "You look tired.", "h": 1.8},
	"dl_lens": {"name": "Dark lens", "model": "lens_lamp_dark", "opt": ["Look-at"], "ex": "It is waiting for the light.", "h": 1.8},
	"dl_source": {"name": "Bright lens", "model": "lens_lamp", "opt": ["Look-at"], "ex": "The light has to come from somewhere.", "h": 1.8},
	"dl_heart": {"name": "Heart scales", "model": "big_scales", "opt": ["Look-at"], "ex": "One heart, dried, in a jar. It is heavier than it looks.", "h": 1.6},
	"dl_stone": {"name": "Weighing stone", "model": "dl_stone_0", "opt": ["Move"], "ex": "It has a number cut in it.", "h": 0.9},
	"dl_flower": {"name": "Sleeping flower", "model": "j_lily", "opt": ["Look-at"], "ex": "It is snoring, a little.", "h": 1.0},
	"dl_clock": {"name": "Clock face", "model": "steam_clock", "opt": ["Look-at", "Short-hand", "Long-hand", "Start"], "ex": "It stopped. Somebody wrote down when.", "h": 2.6},
	"dl_air": {"name": "Diving bell", "model": "tide_bell", "opt": ["Look-at"], "ex": "There is a bubble of air under it, and it smells of rope.", "h": 1.8, "free": true},
	"dl_dock": {"name": "Witness", "model": "podium", "opt": ["Question", "Accuse"], "ex": "Somebody is standing in it. You can nearly see them.", "h": 1.6},
	"dl_light": {"name": "Lamp", "model": "lamp_unlit", "opt": ["Look-at"], "ex": "It is one of seventeen.", "h": 2.4}}

const NOTES := ["Do", "Re", "Mi", "Fa", "So"]
const GRAVES := [["Aldous", "HE NEVER ONCE LET GO OF THE ARGUMENT, OR THE HANDLE.", "a rusty sword"], ["Berrin", "HE COULD HIT ANYTHING, AS LONG AS IT WAS A LONG WAY OFF.", "a bundle of arrows"], ["Cuthwin", "HE READ TO US. WE WISH THAT WE HAD LISTENED.", "a damp book"]]
const PANS := [[[1, 2, 3], [4, 5, 6]], [[1, 2, 3, 4], [5, 6, 7, 8]], [[1, 2], [3, 4]], [[1], [2]], [[4], [5]], [[7], [8]], [[5, 6], [7, 8]]]
const WITNESSES := ["the Clerk", "the Usher", "the Cook"]
## Mirrors as [c, r]. The light starts at (1, 2) and has to reach (10, 8).
const MIRRORS := [[4, 2], [4, 7], [7, 7], [7, 3], [10, 3]]
const FACES := [1, 1, 0, 0, 1]

# ---------------------------------------------------------------- building
static func build(p: Plot, at_lv: int) -> void:
	var o := func(id: String, c: int, r: int, k := 0, rot := 0) -> void:
		var t := R.pt(at_lv, c, r)
		p.obj(id, t.x, t.y, rot, {"k": k})
	var solid := func(m: String, c: int, r: int, size := 1.0) -> void:
		var t := R.pt(at_lv, c, r)
		p.put(m, t.x + 0.5, t.y + 0.5, (c * 53 + r * 31) % 360, size, 0.0, true)
	var strip := func(t: int) -> void: for c in range(3, 9): for r in 10: var q := R.pt(at_lv, c, r); p.rect(q.x, q.y, 1, 1, t)
	match R.spec(at_lv).trick:
		"candles": for k in 5: o.call("dl_candle", 2 + k * 2, 4 + (k % 2), k)
		"barrels":
			o.call("dl_chain", 1, 8)
			for a: Array in [[5, 1], [5, 6], [7, 4], [3, 8]]: solid.call("pipe_riser", a[0], a[1])
			for a: Array in [[9, 2], [6, 8]]: var q := R.pt(at_lv, a[0], a[1]); p.put("plate_root", q.x + 0.5, q.y + 0.5)
		"dance": strip.call(MapData.T.CLAY); o.call("dl_dance", 1, 1)
		"graves": for k in 3: o.call("dl_grave", 3 + k * 3, 5, k)
		"coins": o.call("dl_scales", 6, 5)
		"bells":
			o.call("dl_hymn", 4, 1)
			for k in 5: o.call("dl_bell", 2 + k * 2, 6 + absi(k - 2) / 2, k)
		"points":
			o.call("dl_points", 6, 5)
			for q: Array in loop(): var t := R.pt(at_lv, q[0], q[1]); p.put("mine_track", t.x + 0.5, t.y + 0.5, 0.0 if q[1] in [1, 8] else 90.0)
		"jugs": o.call("dl_jug5", 4, 3); o.call("dl_jug3", 7, 3); o.call("dl_boiler", 5, 7)
		"mirrors":
			o.call("dl_source", 1, 2); o.call("dl_lens", 10, 8)
			for k in MIRRORS.size(): o.call("dl_mirror", MIRRORS[k][0], MIRRORS[k][1], k)
		"weights":
			o.call("dl_heart", 6, 2)
			for k in 4: o.call("dl_stone", 3 + k * 2, 6, k)
		"sleepers": strip.call(MapData.T.JUNGLE); for k in 6: o.call("dl_flower", 3 + k, 0 if k % 2 == 0 else 9, k)
		"ice":
			strip.call(MapData.T.ICE)
			var l := rocks(p.rng)
			for q: Vector2i in l: solid.call("boulder_snow" if q.x < 9 else "ice_pillar", q.x, q.y, 0.8)
		"gauntlet": strip.call(MapData.T.SCORCHED)
		"clock": o.call("dl_clock", 6, 3)
		"breath":
			strip.call(MapData.T.SAND)
			for r in 9: solid.call("crate", 4, r); solid.call("crate_stack" if r % 3 == 0 else "crate", 6, r + 1); solid.call("barrel", 8, r)
			o.call("dl_air", 5, 8); o.call("dl_air", 7, 1)
		"witness": for k in 3: o.call("dl_dock", 3 + k * 3, 4, k)
		"lamps":
			for k in 17: o.call("dl_light", 1 + (k % 9), 1 if k < 9 else 8, k)

## The track that the runaway goes round.
static func loop() -> Array:
	var l: Array = []
	for c in range(3, 10): l.append([c, 1])
	for r in range(2, 9): l.append([9, r])
	for c in range(8, 2, -1): l.append([c, 8])
	for r in range(7, 1, -1): l.append([3, r])
	return l

# ------------------------------------------------ ice
## Where somebody comes to rest who sets off from q. Tiles are [c, r] in the puzzle room; the ice is columns 3 to 8.
static func slid(q: Vector2i, d: Vector2i, shut: Callable) -> Vector2i:
	while true:
		var n := q + d
		if n.y < 0 or n.y > 9 or n.x < 2 or shut.call(n): return q
		q = n
		if q.x < 3 or q.x > 8: return q
	return q

## The fewest slides from the near side to the far side, or 99.
static func slides(l: Array) -> int:
	var shut := func(q: Vector2i) -> bool: return q in l
	var seen := {}
	var edge: Array = []
	for r in 10: edge.append(Vector2i(2, r)); seen[Vector2i(2, r)] = 0
	while not edge.is_empty():
		var q: Vector2i = edge.pop_front()
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if q.x < 3 and d.x != 1: continue
			var n := slid(q, d, shut)
			if n.x > 8: return seen[q] + 1
			if not seen.has(n): seen[n] = seen[q] + 1; edge.append(n)
	return 99

## Rocks that make the crossing worth thinking about. Column 9 is a wall with one gap.
static func rocks(rng: RandomNumberGenerator) -> Array:
	var best: Array = []
	var most := 0
	for i in 600:
		var l: Array = []
		var gap := rng.randi_range(0, 9)
		for r in 10: if r != gap: l.append(Vector2i(9, r))
		for k in 9: l.append(Vector2i(rng.randi_range(3, 8), rng.randi_range(0, 9)))
		var n := slides(l)
		if n < 99 and n > most: most = n; best = l
		if most >= 7: break
	return best

# ---------------------------------------------------------------- playing
static func done() -> bool: return s.get("done", false)
static func things(id: String) -> Array: return Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == id and R.which(o.tile) == lv)
static func cell(t: Vector2i) -> Vector2i:
	for r in 10: for c in 12: if R.at(lv, c, r) == t: return Vector2i(c, r)
	return Vector2i(-1, -1)
static func crossing(q: Vector2i) -> bool: return q.x >= 3 and q.x <= 8

static func setup(at_lv: int, known: bool) -> void:
	close()
	lv = at_lv
	s = {"done": known, "prev": Game.player.tile, "t": 0}
	match R.spec(lv).trick:
		"candles":
			s.lit = [false, false, false, false, false]
			while not s.lit.has(true) or s.lit.count(true) == 5:
				for k in 5: if randf() < 0.5: _touch(k)
			if known: s.lit = [true, true, true, true, true]
			_candles()
		"barrels": _barrels()
		"dance": s.way = _way()
		"graves": s.given = [-1, -1, -1]
		"coins": _batch()
		"bells": s.tune = range(5).map(func(_i: int) -> int: return randi_range(0, 4)); s.rung = []
		"points": s.i = 0; s.open = 0; _cart()
		"jugs": s.five = 0; s.three = 0
		"mirrors":
			s.face = FACES.duplicate()
			if not known:
				while s.face == FACES: for k in 5: s.face[k] = randi_range(0, 1)
			_beam()
		"weights":
			s.heart = [5, 7, 11, 14, 16, 19, 22, 25, 32, 35].pick_random()
			s.side = [0, 0, 0, 0]
			for o: WorldObject in things("dl_stone"): o.set_model("dl_stone_%d" % int(o.data.k))
		"stars": _stars()
		"clock":
			s.want = [randi_range(1, 12), randi_range(1, 12)]
			while s.want[0] == s.want[1]: s.want[1] = randi_range(1, 12)
			s.set = [12, 12]
		"witness": _case()
		"lamps":
			for o: WorldObject in things("dl_light"): o.set_model("lamp_post" if cleared(R.ALL[o.data.k].lv) > 0 else "lamp_unlit")
			s.done = lamps() >= 12

static func cleared(l: int) -> int: return int(Game.flags.get("dl_%d" % l, 0))
static func lamps() -> int: return R.ALL.filter(func(d: Dictionary) -> bool: return d.lv < 100 and cleared(d.lv) > 0).size()

static func close() -> void:
	R.wipe()
	if s.has("node") and is_instance_valid(s.node): s.node.queue_free()
	for o: Variant in s.get("barrels", []): _lift(o)
	s = {}
	lv = 0

static func solve(why: String) -> void:
	if done(): return
	s.done = true
	Company.tell("delves", "solved", lv)
	Game.say(why, Color("#7f0000"))
	Game.say("Somewhere ahead of you, a door gives up.")
	Sfx.play("door")
	Game.world.refresh_conditions()
	if not Game.flags.has("dl_solved_%d" % lv):
		Game.flags["dl_solved_%d" % lv] = true
		Game.add_xp(R.spec(lv).skill, lv * lv * 1.2)

static func sting(k: float, why: String) -> void:
	var b := R.bite(lv, k)
	Game.player.hurt(mini(maxi(0, Game.hp - 1), randi_range(b.x, b.y)))
	Game.say(why)

## Sends the player back to the near side of the room.
static func back() -> void:
	var p: Player = Game.player
	p.stop()
	var to := R.at(lv, 1, clampi(cell(p.tile).y, 2, 7))
	Game.world.glide(p, to, 1, "")
	p.busy = 1
	s.prev = to

static func act(o: WorldObject, opt: String) -> bool:
	if not OBJECTS.has(o.id): return false
	if lv == 0: return true
	var k := int(o.data.get("k", 0))
	if opt == "Look-at": _look(o, k); return true
	if done() and o.id != "dl_bell": Game.say("You have already done this one."); return true
	match o.id:
		"dl_candle":
			_touch(k)
			_candles()
			Sfx.play("fire")
			if s.lit.count(true) == 5: solve("All five candles are alight, and none of them is happy about it.")
		"dl_barrel": _push(o)
		"dl_chain": _barrels(); Game.say("There is a gurgle, and everything goes back to where it was.")
		"dl_dance":
			for i: int in s.way.size(): Game.world.later(i / 2, func() -> void: if s.has("way"): R.mark(R.at(lv, s.way[i].x, s.way[i].y), "#ffd040", 5))
			Game.say("The bee dances: %s." % _steps())
		"dl_grave": _grave(k, opt)
		"dl_scales": _coins(opt)
		"dl_hymn":
			for i: int in s.tune.size(): Game.world.later(1 + i * 2, func() -> void: if s.has("tune"): _note(s.tune[i]))
			s.rung = []
			Game.say("The board hums to itself: %s." % ", ".join(s.tune.map(func(n: int) -> String: return NOTES[n])))
		"dl_bell":
			_note(k)
			if done(): return true
			s.rung.append(k)
			if s.rung != s.tune.slice(0, s.rung.size()): s.rung = []; sting(0.6, "Something under the floor boos.")
			elif s.rung.size() == s.tune.size(): solve("You ring the last note, and a congregation that is not there sits down.")
		"dl_points":
			s.open = Game.ticks + 3
			Sfx.play("click")
			Game.say("Clunk.")
		"dl_jug5", "dl_jug3": _jug(o.id, opt)
		"dl_boiler":
			if s.five == 4: solve("Four pints. The boiler rumbles, and says that it is about time.")
			else: sting(0.8, "%s. The boiler spits it back at you." % ["That is empty", "One pint", "Two pints", "Three pints", "", "Five pints"][s.five]); s.five = 0
		"dl_mirror": s.face[k] = 1 - int(s.face[k]); Sfx.play("click"); _beam()
		"dl_stone":
			s.side[k] = {0: 1, 1: -1, -1: 0}[int(s.side[k])]
			Game.say("The %d stone is %s." % [[1, 3, 9, 27][k], {0: "on the floor", 1: "across from the heart", -1: "next to the heart"}[int(s.side[k])]])
			_heart()
		"dl_clock": _clock(opt)
		"dl_dock": _court(k, opt)
	return true

static func _look(o: WorldObject, _k: int) -> void:
	match o.id:
		"dl_heart": _heart()
		"dl_clock": Game.say("On the back of the door: THE HANDS ADD UP TO %d. ONE IS %d MORE THAN THE OTHER. THE SHORT ONE IS THE %s. It shows %d and %d." % [s.want[0] + s.want[1], absi(s.want[0] - s.want[1]), "BIGGER" if s.want[0] > s.want[1] else "SMALLER", s.set[0], s.set[1]])
		"dl_light":
			var d: Dictionary = R.ALL[int(o.data.k)]
			Game.say("%s: %s. %d of 17 are lit, and the door wants 12." % [d.name, "lit" if cleared(d.lv) > 0 else "dark. It is at: %s" % d.where, lamps()])
		_: Game.say(o.def.examine)

static func tick() -> void:
	if lv == 0: return
	R.wipe("", true)
	var p: Player = Game.player
	s.t += 1
	if done() or p.dying: s.prev = p.tile; return
	var q := cell(p.tile)
	var moved: bool = p.tile != s.prev
	match R.spec(lv).trick:
		"dance":
			if moved:
				for t in _between(s.prev, p.tile): if crossing(t) and not t in s.way: sting(0.7, "Wrong tile. The bees come up through the floor."); back(); return
				if q.x >= 9: solve("You have danced across. The bees are polite about it.")
		"sleepers":
			var beat: int = s.t % 13
			if beat == 7: _flowers("#e8d040"); Game.say("The flowers stir.")
			if beat == 9: _flowers("#e04030"); Game.say("The flowers open their eyes.", Color("#7f0000"))
			if beat == 0: R.wipe("eyes"); Game.say("The flowers go back to sleep.")
			if beat > 9 and moved and crossing(q): sting(1.0, "They saw that."); back(); return
			if q.x >= 9: solve("You are across. Behind you, somebody snores.")
		"ice": if moved: _slide(q)
		"gauntlet":
			if R.room(lv).has_point(p.tile) and s.t % 2 == 0:
				var b := R.bite(lv, 0.7)
				for c in range(3, 9): if posmod(c - s.t / 2, 3) == 0: Hazard.strike(range(10).map(func(r: int) -> Vector2i: return R.at(lv, c, r)), 2, b.x, b.y, "#ff5a18")
			if q.x >= 9: solve("You are through, and only a little toasted.")
		"breath": _breathe(q)
		"stars": if moved: _tread(q)
		"points": _roll()
	s.prev = p.tile

## The tiles that somebody went over since the last tick, as [c, r].
static func _between(a: Vector2i, b: Vector2i) -> Array:
	var d := b - a
	if maxi(absi(d.x), absi(d.y)) != 2 or absi(d.x) == 1 or absi(d.y) == 1: return [cell(b)]
	return [cell(a + d / 2), cell(b)]

# ------------------------------------------------ candles, barrels, bees
static func _touch(k: int) -> void: for i in range(maxi(0, k - 1), mini(5, k + 2)): s.lit[i] = not s.lit[i]
static func _candles() -> void: for o: WorldObject in things("dl_candle"): o.set_model("dl_candle_on" if s.lit[int(o.data.k)] else "dl_candle_off")

const PLATES := [Vector2i(9, 2), Vector2i(6, 8)]
static func _barrels() -> void:
	for o: Variant in s.get("barrels", []): _lift(o)
	s.barrels = []
	for q: Vector2i in ([Vector2i(4, 3), Vector2i(8, 6)] if not done() else PLATES): s.barrels.append(_drop(R.at(lv, q.x, q.y)))
static func _drop(t: Vector2i) -> WorldObject:
	Game.world.set_open(t, false)
	return Game.world._add_object({"id": "dl_barrel", "x": t.x, "z": t.y, "rot": 0})
static func _lift(o: Variant) -> void:
	if not is_instance_valid(o): return
	Game.world.set_open(o.tile, true)
	Game.world.remove_object(o)

static func _push(o: WorldObject) -> void:
	var d := o.tile - Game.player.tile
	if absi(d.x) + absi(d.y) != 1: Game.say("Stand straight behind it to push it."); return
	var to := o.tile + d
	if not R.room(lv).has_point(to) or Game.world.is_blocked(to) or Game.world.object_at(to) != null: Game.say("It will not go any further that way."); return
	var was := o.tile
	s.barrels.erase(o)
	_lift(o)
	s.barrels.append(_drop(to))
	Game.player.walk_to(was)
	Sfx.play("rake", 0.6)
	if PLATES.all(func(q: Vector2i) -> bool: return s.barrels.any(func(b: WorldObject) -> bool: return b.tile == R.at(lv, q.x, q.y))): solve("Both plates are down. A snib somewhere shouts: IT WORKS.")

static func _way() -> Array:
	var q := Vector2i(3, randi_range(2, 7))
	var l: Array = [q]
	while q.x < 8:
		var turns := randi_range(0, 3)
		var d := 1 if q.y < 5 else -1
		for i in turns: q += Vector2i(0, d); l.append(q)
		for i in (1 if turns > 0 else 2): if q.x < 8: q += Vector2i(1, 0); l.append(q)
	return l
static func _steps() -> String:
	var out: Array = ["row %d" % (int(s.way[0].y) + 1)]
	for i in range(1, s.way.size()):
		var d: Vector2i = s.way[i] - s.way[i - 1]
		out.append("on" if d.x != 0 else ("up a row" if d.y > 0 else "down a row"))
	return ", ".join(out)

# ------------------------------------------------ graves, coins, bells
static func _grave(k: int, opt: String) -> void:
	if opt == "Read": Game.say("%s. %s" % [GRAVES[k][0].to_upper(), GRAVES[k][1]]); return
	Game.hud.pick("What was %s buried without?" % GRAVES[k][0], GRAVES.map(func(g: Array) -> String: return String(g[2]).capitalize()), func(i: int) -> void: bury(k, i))
static func bury(k: int, i: int) -> void:
	s.given[k] = i
	Game.say("You leave %s with %s." % [GRAVES[i][2], GRAVES[k][0]])
	if s.given.has(-1): return
	if s.given == [0, 1, 2]: solve("Three lids slide shut. For the first time in six hundred years, nobody is arguing.")
	else: s.given = [-1, -1, -1]; sting(1.0, "There is a dreadful row. Everything comes flying back out.")

static func _batch() -> void: s.light = randi_range(1, 8); s.goes = 2
static func _coins(opt: String) -> void:
	if opt == "Pay-the-door": Game.hud.pick("Which coin is light?", range(1, 9).map(func(i: int) -> String: return "Coin %d" % i), func(i: int) -> void: pay(i + 1)); return
	if s.goes <= 0: Game.say("You have had your two goes. Pay the door with the light one."); return
	Game.hud.pick("Weigh what against what? (%d left)" % s.goes, PANS.map(func(q: Array) -> String: return "%s against %s" % [", ".join(q[0].map(str)), ", ".join(q[1].map(str))]), func(i: int) -> void: weigh(i))
static func weigh(i: int) -> int:
	s.goes -= 1
	var out: int = -1 if s.light in PANS[i][0] else (1 if s.light in PANS[i][1] else 0)
	Game.say({-1: "The left side is lighter.", 1: "The right side is lighter.", 0: "They are the same."}[out])
	return out
static func pay(i: int) -> void:
	if i == s.light: solve("The slot takes the light coin without looking at it.")
	else: _batch(); sting(1.0, "THIS IS REAL MONEY, says the door, and hits you. It gives you eight more.")

static func _note(k: int) -> void:
	Sfx.play("bell", 0.5 + k * 0.1)
	for o: WorldObject in things("dl_bell"): if int(o.data.k) == k: R.mark(o.tile + Vector2i(0, 1), "#ffe070", 2)
	Game.say("%s." % NOTES[k])

# ------------------------------------------------ the runaway, jugs, mirrors, weights
static func _cart() -> void:
	if DisplayServer.get_name() == "headless": return
	var mi := MeshInstance3D.new()
	mi.mesh = Models.prop("minecart")
	Game.world.effects.add_child(mi)
	s.node = mi
	var q: Array = loop()[0]
	var t := R.at(lv, q[0], q[1])
	mi.position = Game.world.map.world_pos(t.x + 0.5, t.y + 0.5)

## The points are at the corner nearest the door.
static func corner() -> int:
	var l := loop()
	var best := 0
	for i in l.size(): if (R.at(lv, l[i][0], l[i][1]) - R.gate(lv)).length_squared() < (R.at(lv, l[best][0], l[best][1]) - R.gate(lv)).length_squared(): best = i
	return best

static func _roll() -> void:
	var l := loop()
	s.i = (int(s.i) + 1) % l.size()
	var t := R.at(lv, l[s.i][0], l[s.i][1])
	if s.has("node") and is_instance_valid(s.node):
		var to := Game.world.map.world_pos(t.x + 0.5, t.y + 0.5)
		s.node.rotation.y = 0.0 if absf(to.x - s.node.position.x) > absf(to.z - s.node.position.z) else PI / 2
		s.node.create_tween().tween_property(s.node, "position", to, DB.TICK)
	if s.t % 26 == 1: R.wipe("points"); var c: Array = l[corner()]; R.mark(R.at(lv, c[0], c[1]), "#ff5030", 0, "points")
	if Game.player.tile == t: sting(1.2, "You have been hit by a cart. It does not stop.")
	if s.i == corner() and Game.ticks <= int(s.open):
		if s.has("node") and is_instance_valid(s.node): s.node.queue_free()
		Sfx.play("smith")
		solve("The cart takes the points, leaves the rails and goes through the door. There is a pause, and then a very long crash.")

static func _jug(id: String, opt: String) -> void:
	var me := "five" if id == "dl_jug5" else "three"
	var other := "three" if me == "five" else "five"
	var most := {"five": 5, "three": 3}
	match opt:
		"Fill": s[me] = most[me]
		"Empty": s[me] = 0
		_:
			var n := mini(int(s[me]), int(most[other]) - int(s[other]))
			s[me] -= n
			s[other] += n
	Sfx.play("splash", 0.5)
	Game.say("The big jug has %d in it, and the small one has %d." % [s.five, s.three])

static func _beam() -> void:
	R.wipe("beam")
	var q := Vector2i(1, 2)
	var d := Vector2i(1, 0)
	for i in 60:
		q += d
		if q.x < 0 or q.x > 11 or q.y < 0 or q.y > 9: break
		if q == Vector2i(10, 8):
			for o: WorldObject in things("dl_lens"): o.set_model("lens_lamp")
			solve("The light lands on the lens, and the lens wakes up.")
			return
		var m := MIRRORS.find([q.x, q.y])
		if m >= 0: d = Vector2i(d.y, d.x) if int(s.face[m]) == 1 else Vector2i(-d.y, -d.x)
		else: R.mark(R.at(lv, q.x, q.y), "#fff4a0", 0, "beam")

static func _heart() -> void:
	var n: int = s.heart
	for k in 4: n -= [1, 3, 9, 27][k] * int(s.side[k])
	if n == 0: solve("The scales are level. His heart weighs exactly as much as it ought to, which will come as a shock to everybody.")
	else: Game.say("The heart's side is %s." % ("heavier" if n > 0 else "lighter"))

# ------------------------------------------------ flowers, ice, air, stars
static func _flowers(col: String) -> void:
	R.wipe("eyes")
	for o: WorldObject in things("dl_flower"):
		for r in range(1, 9): if (int(o.data.k) + r) % 2 == 0: R.mark(R.at(lv, 3 + int(o.data.k), r), col, 0, "eyes")

static func _slide(q: Vector2i) -> void:
	var p: Player = Game.player
	var from := cell(s.prev)
	if not crossing(q) and not crossing(from):
		if q.x >= 9 and from.x >= 0: solve("You have stopped. It is a wonderful feeling.")
		return
	if from.x < 0: from = Vector2i(2, q.y)
	# They go the way that they were trying to go, and they keep going.
	var goal := cell(p.path[-1]) if not p.path.is_empty() else q
	if goal.x < 0: goal = q
	var v := goal - from
	if v == Vector2i.ZERO: v = q - from
	var d := Vector2i(signi(v.x), 0) if absi(v.x) >= absi(v.y) else Vector2i(0, signi(v.y))
	if from.x < 3: d = Vector2i(1, 0)
	var to := slid(from, d, func(c: Vector2i) -> bool: return c.x > 11 or Game.world.is_blocked(R.at(lv, c.x, c.y)))
	p.stop()
	var n := maxi(1, (absi(to.x - from.x) + absi(to.y - from.y)) / 3)
	Game.world.glide(p, R.at(lv, to.x, to.y), n, "slide")
	p.busy = n
	if to.x >= 9: solve("You shoot out of the far side and stop. It is a wonderful feeling.")

const LUNGS := 9
static func _breathe(q: Vector2i) -> void:
	if not crossing(q):
		s.air = LUNGS
		if q.x >= 9: solve("You come up on the far side with a great deal to say about it.")
	else:
		s.air = int(s.get("air", LUNGS)) - 1
		for a: Vector2i in [Vector2i(5, 8), Vector2i(7, 1)]: if maxi(absi(a.x - q.x), absi(a.y - q.y)) <= 1:
			if s.air < LUNGS - 2: Sfx.play("splash", 0.4); Game.say("You take a breath under the bell.")
			s.air = LUNGS
		if s.air in [5, 3, 1]: Game.player.say("%d" % s.air, 1.0)
		if s.air < 0: sting(0.5, "You are out of air.")

static func _stars() -> void:
	var l: Array = []
	while l.size() < 13:
		l = [Vector2i(randi_range(3, 8), randi_range(2, 7))]
		for i in 40:
			var q: Vector2i = l[-1] + [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].pick_random()
			if q.x < 3 or q.x > 9 or q.y < 1 or q.y > 8 or q in l: continue
			l.append(q)
			if l.size() == 13: break
	s.stars = l
	s.lit = []
	if not done(): _sky()
static func _sky() -> void:
	R.wipe("sky")
	for q: Vector2i in s.stars: R.mark(R.at(lv, q.x, q.y), "#ffe070" if q in s.lit else "#4060d0", 0, "sky")
static func _tread(q: Vector2i) -> void:
	for t in _between(s.prev, R.at(lv, q.x, q.y) if q.x >= 0 else Game.player.tile):
		if t in s.stars and not t in s.lit: s.lit.append(t); Sfx.play("bell", 0.3)
		elif not s.lit.is_empty(): s.lit = []; Game.say("The stars go out. Once you start, you must not step off, or tread on one twice.")
	_sky()
	if s.lit.size() == s.stars.size(): solve("Every star is lit. Something far below you looks up.")

# ------------------------------------------------ the clock, the court
static func _clock(opt: String) -> void:
	match opt:
		"Start":
			if s.set == s.want: solve("Tick, says the clock. It sounds surprised.")
			else: sting(1.0, "The clock strikes. It strikes you.")
		_:
			var i := 0 if opt == "Short-hand" else 1
			Game.hud.pick("Where should the %s hand point?" % ["short", "long"][i], range(1, 13).map(str), func(k: int) -> void: s.set[i] = k + 1; Game.say("The clock shows %d and %d." % [s.set[0], s.set[1]]))

## What each witness says: [kind, about whom]. 0: "it was them", 1: "it was not them", 2: "they are lying".
static func _case() -> void:
	while true:
		s.says = range(3).map(func(k: int) -> Array: var kind := randi_range(0, 2); return [kind, (k + randi_range(1, 2)) % 3 if kind == 2 else randi_range(0, 2)])
		var l := verdicts()
		if l.size() == 1: s.guilty = l[0]; return
## Everybody who could have done it, if exactly one witness tells the truth.
static func verdicts() -> Array:
	var out: Array = []
	for g in 3: for t in 3:
		if range(3).all(func(k: int) -> bool: return _true(s.says[k], g, t) == (k == t)) and not g in out: out.append(g)
	return out
static func _true(c: Array, g: int, t: int) -> bool: return c[1] == g if c[0] == 0 else (c[1] != g if c[0] == 1 else c[1] != t)
static func _court(k: int, opt: String) -> void:
	if opt == "Question":
		var c: Array = s.says[k]
		var whom: String = "me" if c[1] == k and c[0] < 2 else WITNESSES[c[1]]
		Game.say("%s says: \"%s\"" % [WITNESSES[k].capitalize(), ["It was %s." % whom, "It was not %s." % whom, "%s is lying." % whom.capitalize()][c[0]]], Color("#000080"))
		return
	if k == s.guilty: solve("%s goes very quiet, and then goes out like a candle. The door is opened for you." % WITNESSES[k].capitalize())
	else: _case(); sting(1.1, "CONTEMPT, says the room. They all change their stories.")
