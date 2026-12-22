extends RefCounted
## What each boss does besides hitting. brain() is asked every tick of a fight, and returns true if the boss did something else instead of an ordinary blow.
## st holds the fight that is going on. st.go is where a sensible person would be standing, which the checks use.
const R := preload("res://scripts/content/delves/rows.gd")

static var st: Dictionary = {}
static var lv := 0

const OBJECTS := {"dl_wick": {"name": "Tall candle", "model": "dl_candle_off", "opt": ["Snuff"], "ex": "While it burns, so does he.", "h": 1.6}}
const COLOURS := {"RED": "#e03030", "GOLD": "#f0c030", "BLUE": "#3070e8"}
const HOURS := ["", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", "EIGHT", "NINE", "TEN", "ELEVEN", "TWELVE"]

static func going() -> bool: return not st.is_empty()
static func foe() -> Npc: return st.foe if going() and is_instance_valid(st.foe) else null

static func brain(n: Npc) -> bool:
	if n.id in ["dl_b30b", "dl_b30c"] or not going() or st.foe != n:
		if n.id in ["dl_b30b", "dl_b30c"]: return false
		stop()
		lv = int(n.id.trim_prefix("dl_b"))
		st = {"foe": n, "t": 0, "began": Game.ticks, "adds": [], "go": null, "calls": 0, "phase": 0}
	st.t += 1
	if st.get("go_end", 0) <= Game.ticks: st.go = null
	return _act(n, st.t)

static func stop() -> void:
	for a: Variant in st.get("adds", []): if is_instance_valid(a) and not a.dead: Game.world.remove_npc(a)
	if going():
		Hazard.clear()
		R.wipe("boss")
		_candles(false)
	st = {}

## Looks after a fight between ticks. Ends it when nobody is fighting any more.
static func tick() -> void:
	if not going(): return
	var n := foe()
	if n == null or n.dead or n.target == null or Game.player.dying: stop(); return
	st.adds = st.adds.filter(func(a: Variant) -> bool: return is_instance_valid(a) and not a.dead)
	if lv == 25: _drones(n)
	if st.has("orders"): _watch_orders(n)
	if st.has("tilt"): _tilt()

static func _bite(k: float) -> Vector2i: return R.bite(lv, k)
static func _strike(tiles: Array, delay: int, k: float, col := "#ff4020", after := Callable()) -> void:
	var b := _bite(k)
	Hazard.strike(tiles, delay, b.x, b.y, col, after)
static func _hit(k: float, why: String) -> void:
	var b := _bite(k)
	Game.player.hurt(randi_range(b.x, b.y))
	Game.say(why)
static func _go(t: Variant, ticks: int) -> void: st.go = t; st.go_end = Game.ticks + ticks
static func _later(ticks: int, fn: Callable) -> void:
	var now := st
	Game.world.later(ticks, func() -> void: if going() and is_same(now, st) and foe() != null and not foe().dead: fn.call())
static func _floor() -> Array:
	var out: Array = []
	var a := R.arena(lv)
	for z in range(a.position.y, a.end.y): for x in range(a.position.x, a.end.x): if not Game.world.is_blocked(Vector2i(x, z)): out.append(Vector2i(x, z))
	return out
static func _add(id: String, t: Vector2i) -> Npc:
	var a := Game.world._add_npc(id, t, 8)
	a.temp = true
	st.adds.append(a)
	Game.world._wake()
	return a

static func _act(n: Npc, t: int) -> bool:
	var p: Player = Game.player
	var c := n.center_tile()
	match lv:
		15:
			if (n.hp < n.max_hp * 0.66 and st.calls == 0) or (n.hp < n.max_hp * 0.33 and st.calls == 1):
				st.calls += 1
				n.say("MORE LIGHT!")
				_candles(true)
				return true
			var lit := _burning().size()
			if lit > 0 and t % 4 == 0 and n.hp < n.max_hp: n.hp = mini(n.max_hp, n.hp + (lit + 1) / 2); Game.world.burst(n.position + Vector3(0, 2, 0), Color("#ffd060"), 6)
			if t % 14 == 6: n.play("attack", 1.0); _strike(Hazard.around(c, 2), 3, 1.0, "#ffb030"); return true
		20:
			if t % 16 == 7:
				n.say("MIND THE BACKWASH!")
				Sfx.play("splash")
				var z := clampi(p.tile.y + randi_range(-3, 3), R.arena(lv).position.y + 1, R.arena(lv).end.y - 3)
				_strike(_floor().filter(func(q: Vector2i) -> bool: return q.y != z and q.y != z + 1), 5, 1.1, "#5a7a3a")
				return true
		25:
			if t % 24 == 5 and st.adds.size() < 4:
				n.say("To me!")
				var l := _floor().filter(func(q: Vector2i) -> bool: return n.dist(q) >= 5)
				for i in 2: if not l.is_empty(): _add("dl_drone", l.pick_random())
				return true
			if t % 13 == 9: _strike(Hazard.line(c, p.tile, 9), 3, 1.0, "#f0b020"); return true
		30: if t % 15 == 8: n.play("slash", 0.8); _strike(Hazard.around(p.tile, 1), 3, 1.0); return true
		35:
			if n.hp * 4 < n.max_hp * (3 - st.calls) and st.calls < 3:
				st.calls += 1
				_shuffle(n)
				return true
			if t % 12 == 7: _strike(Hazard.around(p.tile, 1), 3, 1.1, "#e0b030"); return true
		40: if t % 20 == 6: _choir(n); return true
		45:
			if t % 18 == 6:
				var z := p.tile.y
				Sfx.play("rake")
				Game.say("The rails start to sing.")
				_later(4, func() -> void: _runaway(z))
				_strike(_floor().filter(func(q: Vector2i) -> bool: return q.y == z), 5, 1.4, "#ff8030", func(_h: bool) -> void:
					if foe() != null and z >= n.tile.y and z < n.tile.y + n.size.y:
						n.say("MY HELMET!")
						n.def = n.def.duplicate()
						n.def["guard"] = {"melee": 0.6, "ranged": 0.6, "magic": 0.6}
						n.stun = 3
						_later(26, func() -> void: n.def = DB.NPCS[n.id]))
			if t == 1: Game.say("Your blows ring off his armour. Something heavier might do it.")
		50:
			if t % 20 == 8:
				st.calls += 1
				var a := R.arena(lv)
				var left: bool = st.calls % 2 == 1
				n.say("HOT ON THE %s!" % ("LEFT" if left else "RIGHT"))
				var half := _floor().filter(func(q: Vector2i) -> bool: return (q.x < a.position.x + a.size.x / 2) == left)
				_strike(half, 5, 1.0, "#ff7040")
				_later(5, func() -> void: var b := _bite(0.4); Hazard.pool(half, 7, b.x, b.y, "#ff7040"))
				return true
		55: if t % 26 == 6: _beams(n, 4); return true
		60:
			if t % 10 == 4: var b := _bite(0.4); Hazard.pool(Hazard.around(p.tile, 1), 28, b.x, b.y, "#c8a050", 2)
			if t % 17 == 9: n.say("DENIED."); _strike(Hazard.line(c, p.tile, 10, 3), 3, 1.3, "#c03030"); return true
		65: if t % 20 == 6: _seeds(n); return true
		70: if t % 26 == 8: _blast(n); return true
		75:
			if t % 20 == 6: _rings(n); return true
			if t % 9 == 2: var b := _bite(0.5); Hazard.pool(Hazard.random(p.tile, 4, 4), 14, b.x, b.y, "#ff5a18")
		80: if t % 20 == 6: _hour(n); return true
		85:
			if t % 24 == 8: _pull(n); return true
			if t % 8 == 3: _shower()
		90:
			if t % 26 == 6: _roll(n); return true
			if t % 13 == 1: var x := p.tile.x; _strike(_floor().filter(func(q: Vector2i) -> bool: return q.x == x), 3, 1.1, "#ff8030")
		95: if t % 18 == 6: _order(n); return true
		100: return _hearth(n, t)
	return false

# ------------------------------------------------ the moves
static func _candles(on: bool) -> void:
	for o in Game.world.objects: if o.id == "dl_wick": o.set_model("dl_candle_on" if on else "dl_candle_off")
static func _burning() -> Array: return Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == "dl_wick" and o.model_id == "dl_candle_on")
static func snuff(o: WorldObject) -> void:
	if o.model_id != "dl_candle_on": Game.say("It is already out."); return
	o.set_model("dl_candle_off")
	Game.say("You pinch it out.")

static func _drones(n: Npc) -> void:
	for a: Npc in st.adds.duplicate():
		if a.id != "dl_drone": continue
		a.target = null
		if n.dist(a.tile) <= 1:
			n.hp = mini(n.max_hp, n.hp + 5)
			n.say("Thank you, dear.")
			st.adds.erase(a)
			Game.world.remove_npc(a)
		elif st.t % 2 == 0: a._chase(n.tile)

static func _shuffle(n: Npc) -> void:
	n.say("WHICH ONE IS LEGAL TENDER?")
	Sfx.play("coins")
	var spots := _floor().filter(func(q: Vector2i) -> bool: return Game.player.tile.distance_to(q) > 3.0 and Game.player.tile.distance_to(q) < 7.0)
	spots.shuffle()
	for a: Variant in st.adds: if is_instance_valid(a): Game.world.remove_npc(a)
	st.adds = []
	n.place(spots[0])
	for i in 2: _add("dl_fake", spots[i + 1]).target = Game.player
	Game.player.stop()

static func _choir(n: Npc) -> void:
	var l := _floor().filter(func(q: Vector2i) -> bool: return Game.player.tile.distance_to(q) < 6.5 and Hazard.around(q, 1).size() == 9)
	l.shuffle()
	var at := {}
	for q: Vector2i in l:
		if at.size() < 3 and at.values().all(func(o: Vector2i) -> bool: return q.distance_to(o) >= 3.5): at[COLOURS.keys()[at.size()]] = q
	var want: String = at.keys().pick_random()
	for k: String in at: for q: Vector2i in Hazard.around(at[k], 1): R.mark(q, COLOURS[k], 8, "boss")
	n.say("%s!" % want, 4.0)
	Game.say("Dame Oriole sings: %s!" % want, Color(COLOURS[want]).darkened(0.3))
	Sfx.play("bell", 0.7)
	_go(at[want], 8)
	_later(8, func() -> void:
		var d: Vector2i = Game.player.tile - at[want]
		if maxi(absi(d.x), absi(d.y)) > 1: _hit(1.5, "The note goes straight through you."))

## Arms of light that turn round the boss.
static func _beams(n: Npc, arms: int) -> void:
	var from := randf() * TAU
	var way := 1.0 if randf() < 0.5 else -1.0
	n.play("attack", 1.0)
	for k in 9: _later(k * 2, func() -> void:
		var l: Array = []
		for a in arms:
			var ang := from + way * k * PI / 16.0 + a * TAU / arms
			for q in Hazard.line(n.center_tile(), n.center_tile() + Vector2i((Vector2(cos(ang), sin(ang)) * 20.0).round()), 9): if not q in l: l.append(q)
		_strike(l, 2 if k > 0 else 4, 0.9, "#f0f0ff"))

## The cart from the puzzle, coming through.
static func _runaway(z: int) -> void:
	if DisplayServer.get_name() == "headless": return
	var mi := MeshInstance3D.new()
	mi.mesh = Models.prop("minecart")
	Game.world.effects.add_child(mi)
	var a := R.arena(lv)
	mi.position = Game.world.map.world_pos(a.position.x + 0.5, z + 0.5)
	var tw := mi.create_tween()
	tw.tween_property(mi, "position:x", float(a.end.x) - 0.5, 0.9)
	tw.tween_callback(mi.queue_free)

static func _seeds(n: Npc) -> void:
	n.say("...")
	var l := Hazard.around(Game.player.tile, 4).filter(func(q: Vector2i) -> bool: return n.dist(q) > 1 and R.arena(lv).has_point(q))
	l.shuffle()
	var left := l.slice(0, 3)
	Game.say("The lily drops seeds. Tread on them!")
	for q: Vector2i in left: R.mark(q, "#50c050", 0, "boss")
	for k in range(1, 13): _later(k, func() -> void:
		var d: Array = left.filter(func(q: Vector2i) -> bool: return Game.player.dist(q) == 0)
		if not d.is_empty():
			left.erase(d[0])
			Sfx.play("hit")
			R.wipe("boss")
			for q: Vector2i in left: R.mark(q, "#50c050", 0, "boss")
		_go(left[0] if not left.is_empty() else null, 2)
		if k == 12:
			R.wipe("boss")
			for q: Vector2i in left: if st.adds.size() < 4: _add("dl_sprout", q).target = Game.player)

## True if a pillar stands between two tiles.
static func hidden(a: Vector2i, b: Vector2i) -> bool:
	var k := maxi(absi(b.x - a.x), absi(b.y - a.y))
	for i in range(1, k): if Game.world.is_blocked(Vector2i((Vector2(a).lerp(Vector2(b), float(i) / k)).round())): return true
	return false
static func _blast(n: Npc) -> void:
	n.say("Hhhhhhh...", 4.0)
	Game.say("Auntie Rime breathes in. Get behind something!", Color("#2050a0"))
	var l := _floor().filter(func(q: Vector2i) -> bool: return hidden(n.center_tile(), q))
	l.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.distance_squared_to(Game.player.tile) < b.distance_squared_to(Game.player.tile))
	if not l.is_empty(): _go(l[0], 9)
	n.stun = 9
	_later(8, func() -> void:
		Sfx.play("magic")
		for q in _floor(): if not hidden(n.center_tile(), q): R.mark(q, "#c0e8ff", 2, "boss")
		if not hidden(n.center_tile(), Game.player.tile): _hit(1.9, "It is like being hit by February."))

static func _rings(n: Npc) -> void:
	n.play("attack", 1.0)
	# Each ring lands just after the one inside it. Only the next few are shown.
	for r in range(2, 8): _later(maxi(1, r - 1), func() -> void: _strike(Hazard.around(n.center_tile(), r, true), 3, 1.2, "#ff6a20"))

static func _hour(n: Npc) -> void:
	var h := randi_range(1, 12)
	n.say("IT IS %s." % HOURS[h], 5.0)
	Game.say("It is %s." % HOURS[h].to_lower(), Color("#7f0000"))
	Sfx.play("bell")
	_go(R.hour(lv, h), 9)
	_later(9, func() -> void:
		var d: Vector2i = Game.player.tile - R.hour(lv, h)
		if maxi(absi(d.x), absi(d.y)) > 1: _hit(1.6, "You are late.")
		else: n.stun = 4; n.say("...so it is."))

static func _pull(n: Npc) -> void:
	var p: Player = Game.player
	n.say("COME HERE.")
	var l := Hazard.around(n.center_tile(), 2, true).filter(func(q: Vector2i) -> bool: return R.arena(lv).has_point(q))
	l.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.distance_squared_to(p.tile) < b.distance_squared_to(p.tile))
	if l.is_empty(): return
	p.stop()
	Game.world.glide(p, l[0], 1, "slide")
	p.busy = 1
	_strike(Hazard.around(n.center_tile(), 3), 6, 1.8, "#ffe080")

static func _shower() -> void: _strike(Hazard.random(Game.player.tile, 2, 7), 3, 0.9, "#a0a0ff")

static func _roll(n: Npc) -> void:
	var d: Vector2i = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].pick_random()
	n.say("HOLD ON TO SOMETHING.")
	Game.say("The ship rolls to the %s." % {Vector2i(1, 0): "east", Vector2i(-1, 0): "west", Vector2i(0, 1): "south", Vector2i(0, -1): "north"}[d])
	var a := R.arena(lv)
	var b := _bite(0.7)
	Hazard.pool(_floor().filter(func(q: Vector2i) -> bool: return (d.x > 0 and q.x >= a.end.x - 3) or (d.x < 0 and q.x < a.position.x + 3) or (d.y > 0 and q.y >= a.end.y - 3) or (d.y < 0 and q.y < a.position.y + 3)), 13, b.x, b.y, "#3080c0", 2)
	st.tilt = d
	st.tilt_end = Game.ticks + 12
static func _tilt() -> void:
	if Game.ticks > int(st.tilt_end): st.erase("tilt"); return
	var p: Player = Game.player
	if Game.ticks % 3 != 0 or p.busy > 0 or Game.world.is_blocked(p.tile + st.tilt) or not Game.world.can_step(p.tile, st.tilt): return
	var goal: Variant = p.path[-1] if not p.path.is_empty() else null
	Game.world.glide(p, p.tile + st.tilt, 1, "slide")
	if goal != null: p.path = Game.world.find_path(p.tile, goal)

const ORDERS := {"SIT!": "Do not move.", "ALL RISE!": "Keep moving.", "SILENCE!": "Do not attack."}
static func _order(n: Npc) -> void:
	var o: String = ORDERS.keys().pick_random()
	n.say(o, 4.0)
	Game.say("%s (%s)" % [o, ORDERS[o]], Color("#7f0000"))
	Sfx.play("smith")
	# No blows while an order stands, or hitting back by itself would count as disobeying.
	n.attack_cd = 10
	st.orders = o
	st.orders_from = Game.ticks + 3
	st.orders_end = Game.ticks + 9
	st.at = Game.player.tile
	st.walked = 0
static func _watch_orders(n: Npc) -> void:
	var p: Player = Game.player
	var moved: bool = p.tile != st.at
	if moved: st.walked += 1
	st.at = p.tile
	if Game.ticks <= int(st.orders_from): return
	var bad: bool = (st.orders == "SIT!" and moved) or (st.orders == "SILENCE!" and p.target == n and p.in_reach())
	var over: bool = Game.ticks >= int(st.orders_end)
	if over and st.orders == "ALL RISE!" and st.walked < 3: bad = true
	if bad: _hit(1.6, "CONTEMPT OF COURT.")
	if bad or over: st.erase("orders")

## The First Fire has been to all of the others, and it was paying attention.
static func _hearth(n: Npc, t: int) -> bool:
	var ph := clampi(4 - ceili(n.hp * 4.0 / n.max_hp), 0, 3)
	if ph != st.phase:
		st.phase = ph
		Hazard.clear()
		n.say(["", "I REMEMBER THE LIGHT.", "I REMEMBER THE HOURS.", "I REMEMBER ALL OF YOU."][ph], 4.0)
		Game.world.burst(n.position + Vector3(0, 1.5, 0), Color("#ff8030"), 24)
		st.t = 0
		return true
	match ph:
		0: if t % 20 == 6: _rings(n); return true
		1: if t % 28 == 6: _beams(n, 4); return true
		2:
			if t % 20 == 6: _hour(n); return true
			if t % 20 == 18: _shower()
		3:
			if t % 40 == 6: _pull(n); return true
			if t % 40 == 20: _order(n); return true
			if t % 40 == 33: _strike(Hazard.line(n.center_tile(), Game.player.tile, 10, 3), 3, 1.3, "#ff8030"); return true
	return false
