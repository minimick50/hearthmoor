extends Pack
## The Runaway Kettle. Every so often Dolly gets away: a kettle the size of a shed, on wheels, going down one of the roads out of Hearthmoor. Whoever is
## there keeps her hot, knocks her dents out, clears the road in front of her and keeps the snibs off. It can be done alone, and it was made for a crowd.
##
## In a room she is in one person's game, and so are the snibs and whatever is in the road (see Company). The others send in what they have done.
const R := preload("res://scripts/content/runaway/rows.gd")
const Gauge := preload("res://scripts/content/runaway/gauge.gd")

const GAP := 1700.0
const SOON := 360.0
const WAIT := 90
## What is being run, or nothing. host is 0 when it is in this game, and otherwise the number of the friend that it is in.
var r: Dictionary = {}
var _gauge: Control

func _init() -> void: id = "runaway"
static func flag(k: String) -> float: return float(Game.flags.get(k, 0.0))
func tables() -> Dictionary: return R.tables()
func gifts() -> Array: return ["ra_chest", "ra_cosy", "pet_dinky"] + R.CUPS + R.SET
func build_late(m: MapData) -> void:
	var at: Vector2i = preload("res://scripts/content/vale/rows.gd").clear(m, 59, 74)
	m.npc("ra_bart", at.x, at.y, 1)

func on() -> bool: return not r.is_empty()
func ours() -> bool: return on() and int(r.host) == 0
func dolly() -> Npc:
	if not on(): return null
	if r.dolly != null and is_instance_valid(r.dolly): return r.dolly
	for n: Npc in Game.world.npcs: if n.id == "ra_dolly": r.dolly = n; return n
	return null
## How many bits of the stoker's set you have on. Each makes you a little better at looking after her.
static func dressed() -> int: return Game.equip.values().filter(func(e: Dictionary) -> bool: return e.id in R.SET).size()

func started() -> void:
	_clear()
	if not Game.flags.has("ra_next"): Game.flags["ra_next"] = Game.clock + 1100.0

func _busy() -> bool: return Game.aboard or not Packs.named("night").r.is_empty() or Packs.named("frost")._on or Packs.named("giants")._now != ""

func tick() -> void:
	if not on():
		if not Game.flags.has("ra_next"): Game.flags["ra_next"] = Game.clock + 1100.0
		if Game.ticks % 10 == 5 and Game.clock >= flag("ra_next") and not _busy() and Company.lead(): go(randi() % R.WAYS.size())
		return
	if ours(): _run()
	else: _ride()
	if on() and Game.hud.main.playing: _show()

# ---------------------------------------------------------------- setting off
func go(k: int, host := 0, wait := WAIT) -> void:
	_clear()
	var w: Dictionary = R.WAYS[k]
	r = {"k": k, "tiles": R.tiles(k), "i": 0, "steam": 40.0, "wait": wait, "host": host, "dolly": null, "t": 0, "next": 0, "push": 0.0, "lone": 0, "blocks": [], "raids": [], "snibs": [], "said": -99, "points": 0.0, "over": "", "warned": -1, "halted": false, "lowest": 100}
	Game.say("Bartleby Spout, out of breath: \"DOLLY'S LOOSE! She's off to %s! %s\"" % [w.to, w.why], Color("#a02010"))
	Sfx.play("bell", 0.5)
	r["icon"] = ["kettle", R.FROM.x, R.FROM.y]
	Game.world.map.icons.append(r.icon)
	if host > 0: return
	Company.tell("runaway", "go", k, wait)
	var d := _put("ra_dolly", R.FROM, 100)
	d.face(Game.world.map.world_pos(r.tiles[1].x + 0.5, r.tiles[1].y + 0.5))
	r.dolly = d
	var kinds := R.BLOCKS.keys(); kinds.shuffle()
	var last: int = r.tiles.size() - 1
	for q: Array in [[0.24, 0], [0.52, 1], [0.80, 2]]:
		var id_: String = kinds[q[1]]
		var i := int(last * q[0]) + randi_range(-2, 2)
		r.blocks.append({"i": i, "n": _put(id_, r.tiles[i], _much(R.JOBS[R.BLOCKS[id_][0]]))})
	for f: float in [0.14, 0.40, 0.68, 0.90]: r.raids.append(int(last * f))
	Game.world._wake()

## Everything here is three tiles wide, with its middle on the road.
func _put(what: String, at: Vector2i, hp: int) -> Npc:
	var n := Game.world._add_npc(what, at, 0)
	n.temp = true; n.scripted = true
	n.max_hp = hp; n.hp = hp
	n.place(at - Vector2i(1, 1))
	return n

## Real people close enough to be any use, you included.
func crowd() -> int:
	var d := dolly()
	if d == null: return 0
	return (1 if d.dist(Game.player.tile) < 22 and not Game.player.dying else 0) + Company.friends().values().filter(func(f: Friend) -> bool: return Company.on and f.dist(d.tile) < 22).size()
func _much(skill: String) -> int: return roundi((4.0 + Game.lvl(skill) / 8.0) * (9.0 + 4.0 * maxi(0, _people() - 1)))
func _people() -> int: return 1 + (Company.friends().size() if Company.on else 0)

func _clear() -> void:
	if on() and r.has("icon"): Game.world.map.icons.erase(r.icon)
	if Game.world != null: for n: Npc in Game.world.npcs.duplicate(): if (n.id in ["ra_dolly", "ra_snib"] or R.BLOCKS.has(n.id)) and not n.borrowed: Game.world.remove_npc(n)
	r = {}
	if is_instance_valid(_gauge): _gauge.queue_free()
	_gauge = null

func _end() -> void:
	Game.flags["ra_next"] = Game.clock + GAP * randf_range(0.8, 1.3)
	_clear()

# ---------------------------------------------------------------- the road, in whoever's game it is
func _run() -> void:
	var d := dolly()
	if d == null: _end(); return
	r.t += 1
	r.icon[1] = d.tile.x + 1; r.icon[2] = d.tile.y + 1
	if r.over != "":
		r.wait -= 1
		if r.wait <= 0: _end()
		return
	var n := crowd()
	r.lone = 0 if n > 0 else r.lone + 1
	if r.lone > 130: Game.say("Dolly has gone on by herself. Somebody will find her. Somebody always does.", Color("#2050a0")); Company.tell("runaway", "gone"); _end(); return
	if r.t % 4 == 0: Company.tell("runaway", "at", r.i, roundi(r.steam * 10.0), r.wait, d.hp)
	if r.wait > 0:
		r.wait -= 1
		r.steam = minf(60.0, r.steam + 0.2)
		if r.wait == 25 and n > 0: d.say("Here I go! Here I GO!", 3.0)
		if r.wait == 0 and n > 0: Sfx.play("bell", 0.7); d.say("TOOT!", 3.0)
		return
	if n == 0: return
	# Standing about costs her less than rolling does.
	r.steam = maxf(0.0, r.steam - (0.32 + 0.16 * (n - 1)) * (0.35 if r.halted else 1.0))
	r.halted = false
	r.lowest = mini(r.lowest, d.hp)
	_snibs(d)
	if d.hp <= 0: _over(false); return
	if r.steam <= 0.0 and r.t % 25 == 0: d.say(R.COLD.pick_random(), 3.0)
	elif r.t % 60 == 0 and r.steam > 30.0: d.say(R.SAYS.pick_random(), 3.0)
	# Something in the way?
	for b: Dictionary in r.blocks:
		if not is_instance_valid(b.n) or b.n.dead: continue
		if b.i - r.i > 3: break
		if r.warned != b.i:
			r.warned = b.i
			_shout(R.BLOCKS[b.n.id][2])
		r.halted = true
		return
	var pace := 2 if r.steam >= 60.0 else (3 if r.steam >= 25.0 else 5)
	if r.steam <= 0.0:
		if r.push < 5.0: return
		r.push = 0.0
	elif r.t < r.next: return
	r.next = r.t + pace
	r.i += 1
	d.pace = float(pace)
	d.travel([r.tiles[r.i] - Vector2i(1, 1)] as Array[Vector2i])
	if r.i >= r.tiles.size() - 1: _over(true); return
	if r.i in r.raids: _raid(d, n)
	_mind_out(d)

## People get out of the road when she comes. Most of them say something about it.
func _mind_out(d: Npc) -> void:
	var c: Vector2i = r.tiles[mini(r.i + 1, r.tiles.size() - 1)]
	for n: Npc in Game.world.npcs:
		if n == d or n.temp or n.borrowed or n.scripted or not n.awake or n.target != null or n.def.has("work") or maxi(absi(n.tile.x - c.x), absi(n.tile.y - c.y)) > 1: continue
		var free := Hazard.around(c, 3).filter(func(t: Vector2i) -> bool: return maxi(absi(t.x - c.x), absi(t.y - c.y)) >= 2 and Vector2(t - n.tile).length() < 3.0)
		if free.is_empty(): continue
		n.travel([free.pick_random()] as Array[Vector2i])
		if n.def.get("model", "") == "human" and randf() < 0.6: n.say(["Whoa!", "Mind out!", "My foot!", "It's got a FACE.", "Not again.", "Good morning, Dolly.", "Is that ours?"].pick_random(), 2.5)

const SNIBS := "Snibs! They want her for the soup."
static func _words() -> Array: return R.BLOCKS.values().map(func(b: Array) -> String: return b[2]) + [SNIBS]
func _shout(text: String) -> void:
	Game.say(text, Color("#a02010"))
	Company.tell("runaway", "word", _words().find(text))

func _raid(d: Npc, n: int) -> void:
	var lv := Game.combat_level()
	# They come out of the hedges, not out of somebody's kitchen: there has to be a short way from where they start to her.
	var ring := Hazard.around(d.center_tile(), 9).filter(func(t: Vector2i) -> bool: return maxi(absi(t.x - r.tiles[r.i].x), absi(t.y - r.tiles[r.i].y)) >= 6)
	ring.shuffle()
	var from: Array[Vector2i] = []
	for t: Vector2i in ring:
		if from.size() >= 2 + n: break
		var way := Game.world.find_path(t, r.tiles[r.i])
		if not way.is_empty() and way[-1] == r.tiles[r.i] and way.size() <= 14: from.append(t)
	for t: Vector2i in from:
		var s := Game.world._add_npc("ra_snib", t, 60)
		s.temp = true
		s.def = s.def.duplicate()
		s.def.level = maxi(2, lv - 3); s.def.atk = int(lv * 0.75); s.def["def"] = int(lv * 0.6); s.def.max = 1 + lv / 11
		s.max_hp = 5 + int(lv * 0.36); s.hp = s.max_hp
		r.snibs.append(s)
	Game.world._wake()
	if not r.snibs.is_empty(): r.snibs[-1].say(R.SNIBS.pick_random(), 3.0)
	_shout(SNIBS)

## They go for her, unless somebody goes for them.
func _snibs(d: Npc) -> void:
	for s: Variant in r.snibs.duplicate():
		if not is_instance_valid(s) or s.dead: r.snibs.erase(s); continue
		if s.target != null: continue
		if s.dist(d.center_tile()) <= 2:
			s.face_target = d
			if (Game.ticks + s.spawn.x) % 6 == 0:
				s.play("slash", 0.5)
				var hurt := randi_range(0, 2)
				d.hp = maxi(0, d.hp - hurt)
				d.last_hit_tick = Game.ticks
				Game.world.hitsplat(d, hurt)
				if hurt > 0: Sfx.play("hit", 0.4)
				if randf() < 0.08: d.say(R.HURT.pick_random(), 2.5)
		else: s._chase(d.center_tile())

func _over(won: bool) -> void:
	r.over = "won" if won else "lost"
	r.wait = 24
	for s: Variant in r.snibs: if is_instance_valid(s) and not s.dead: Game.world.remove_npc(s)
	var d := dolly()
	d.say("I DID it! I went to a PLACE!" if won else "I think I'll stop here.", 5.0)
	Company.tell("runaway", "over", 1 if won else 0, r.lowest)
	_pay(won, r.lowest)

# ---------------------------------------------------------------- the road, for everybody else
func heard(f: Friend, what: String, v: Array) -> void:
	match what:
		"go": if int(v[0]) >= 0 and int(v[0]) < R.WAYS.size() and not (ours() and Company.me < f.number): go(int(v[0]), f.number, clampi(int(v[1]), 0, 400))
		"at":
			if not on() and int(v[0]) >= 0: return
			if int(r.host) != f.number: return
			r.i = clampi(int(v[0]), 0, r.tiles.size() - 1); r.steam = clampf(int(v[1]) / 10.0, 0.0, 100.0); r.wait = clampi(int(v[2]), 0, 400)
			var d := dolly()
			if d != null and r.wait <= 0: _mind_out(d)
			if d != null: d.pace = 2.0 if r.steam >= 60.0 else (3.0 if r.steam >= 25.0 else 5.0)
		"word": if on() and int(r.host) == f.number and int(v[0]) in [0, 1, 2, 3]: Game.say(_words()[int(v[0])], Color("#a02010"))
		"do": if ours() and r.over == "": _done(clampi(int(v[0]), 0, 2), clampf(int(v[1]) / 10.0, 0.0, 30.0))
		"over": if on() and int(r.host) == f.number and r.over == "": r.over = "won" if int(v[0]) == 1 else "lost"; r["bye"] = Game.ticks + 24; _pay(int(v[0]) == 1, clampi(int(v[1]), 0, 100))
		"gone": if on() and int(r.host) == f.number: _end()

func _ride() -> void:
	if not Company.friends().has(int(r.host)) or (r.has("bye") and Game.ticks > int(r.bye)): _end(); return
	var d := dolly()
	if d != null: r.icon[1] = d.tile.x + 1; r.icon[2] = d.tile.y + 1
	if r.wait > 0: r.wait -= 1

# ---------------------------------------------------------------- looking after her
func npc_act(n: Npc, opt: String) -> bool:
	if n.id == "ra_bart" and opt == "Dolly": _ask(); return true
	if not on() or not R.JOBS.has(opt): return false
	if r.over != "": Game.say("She is all right now. You can put that down."); return true
	var p: Player = Game.player
	var anim: String = {"Stoke": "use", "Mend": "smith", "Push": "use"}.get(opt, R.BLOCKS.get(n.id, ["", "use"])[1])
	p.face_target = n
	p.start(anim, 3, func() -> bool: return _job(n, opt), 2)
	return true

## One go at something. True to carry on.
func _job(n: Npc, opt: String) -> bool:
	var p: Player = Game.player
	if not is_instance_valid(n) or n.dead or not on() or r.over != "": return false
	# She does not wait for anybody.
	if n.dist(p.tile) > 2:
		p.path = Game.world.path_to_entity(p.tile, n)
		return not p.path.is_empty()
	p.face_target = n
	var skill: String = R.JOBS[opt]
	var lv := Game.lvl(skill)
	var better := 1.0 + 0.05 * dressed()
	match opt:
		"Stoke":
			if r.steam >= 97.0: Game.say("She is as hot as she will go. Her lid is humming."); return false
			var fuel := ""
			for l: String in DB.LOGS: if Game.has(l) and int(DB.LOGS[l][0]) <= lv and fuel == "": fuel = l
			if fuel != "":
				Game.remove_item(fuel); Game.inv_changed.emit()
				_tell(0, (7.0 + lv / 14.0) * better)
				Game.add_xp(skill, float(DB.LOGS[fuel][1]) * 0.7)
				Game.note("stoke"); r.points += 2.0
			else:
				_tell(0, (4.0 + lv / 40.0) * better)
				Game.add_xp(skill, 4.0 + lv * 0.6); r.points += 1.0
				if Game.ticks - int(r.said) > 60: r.said = Game.ticks; Game.say("There is only the coal dust at the bottom of the box. Logs would do her more good.")
			Sfx.play("fire", 0.5)
			Game.world.burst(n.position + Vector3(0, 1.2, 0), Color("#ff9a3a"), 6)
		"Mend":
			if n.hp >= n.max_hp: Game.say("There is not a dent on her."); return false
			_tell(1, (3.0 + lv / 25.0) * better)
			Game.add_xp(skill, 5.0 + lv * 0.9); r.points += 1.5
			Sfx.play("smith", 0.5)
		"Push":
			if r.steam > 0.0: Game.say("She has enough steam to be going on with. Pushing only annoys her."); return false
			if r.wait > 0 or _blocked(): Game.say("She is not going anywhere just now."); return false
			_tell(2, 2.0 * better)
			Game.add_xp(skill, 4.0 + lv * 0.5); r.points += 1.0
		_:
			var was := n.hp
			Company.work(n, maxi(1, roundi(randf_range(0.6, 1.4) * (4.0 + lv / 8.0) * better)))
			Game.add_xp(skill, 7.0 + lv * 1.0); r.points += 1.5
			Sfx.play({"Break-up": "mine", "Chop-up": "chop"}.get(opt, "saw"), 0.6)
			if was > 0 and n.dead: Game.say("That is out of the way."); Game.note("clearway"); return false
	return true

func _blocked() -> bool: return Game.world.npcs.any(func(n: Npc) -> bool: return R.BLOCKS.has(n.id) and not n.dead and n.dist(r.tiles[r.i]) <= 4)
func _tell(what: int, much: float) -> void:
	if ours(): _done(what, much)
	else: Company.tell("runaway", "do", what, roundi(much * 10.0))
func _done(what: int, much: float) -> void:
	var d := dolly()
	match what:
		0: r.steam = minf(100.0, r.steam + much)
		1: if d != null: d.hp = mini(d.max_hp, d.hp + roundi(much))
		2: r.push += much

func noted(kind: String, what: String, _n: int) -> void:
	if on() and kind == "kill" and what == "ra_snib": r.points += 4.0; if r.over == "": Game.note("snibbed")

# ---------------------------------------------------------------- afterwards
func _pay(won: bool, lowest: int) -> void:
	var p: float = r.points
	var where: String = R.WAYS[r.k].to
	if won:
		Sfx.jingle("treasure")
		var d := dolly()
		if d != null: for k in 3: Game.world.later(k * 2, func() -> void: if is_instance_valid(d): Game.world.burst(d.position + Vector3(0, 3.0, 0), Color(["#ffd860", "#6ff0c8", "#ff8a70"][k]), 26))
	if p < 5.0: Game.say("Dolly has %s. You did not have much to do with it." % ("got to " + where if won else "sat down in the road"), Color("#2050a0")); return
	var n := (1 + (1 if p >= 24.0 else 0) + (1 if p >= 55.0 else 0)) if won else (1 if p >= 24.0 else 0)
	if won: Game.say("Dolly has got to %s! For your trouble: %s." % [where, "a tea chest" if n == 1 else "%d tea chests" % n], Color("#a02010"))
	else: Game.say("Dolly has sat down in the road, and that is that.%s" % (" There is a tea chest for you all the same." if n > 0 else ""), Color("#a02010"))
	if n > 0: Game.give("ra_chest", n)
	if not won: return
	Game.player.play("cheer", 1.4)
	Game.note("dolly", str(int(r.k)))
	if lowest >= 80: Game.note("dollyfine")
	var been: Dictionary = Game.flags.get("ra_been", {})
	been[str(int(r.k))] = int(been.get(str(int(r.k)), 0)) + 1
	Game.flags["ra_been"] = been
	if been.size() == R.WAYS.size(): Game.note("dollyall")

func item_options(item: String) -> Array: return ["Open"] if item == "ra_chest" else (["Drink-from"] if item in R.CUPS else [])
func item_act(item: String, slot: int, opt: String) -> bool:
	if item in R.CUPS and opt == "Drink-from":
		Game.player.play("drink", 1.0)
		Game.say("You are not to use that one. It tastes like being told off." if item == "ra_cup_gold" else "It is a nice cup of tea.")
		return true
	if item != "ra_chest" or opt != "Open": return false
	Game.remove_at(slot)
	open_chest()
	return true

func open_chest() -> void:
	var lv := (Game.lvl("firemaking") + Game.lvl("smithing") + Game.lvl("mining") + Game.lvl("woodcutting") + Game.lvl("construction")) / 5
	var a := clampi(lv / 16, 0, 5)
	var pool: Array = [["coins", 150 + lv * 25, 400 + lv * 70], ["coins", 150 + lv * 25, 400 + lv * 70], [["normal_logs", "oak_logs", "willow_logs", "maple_logs", "yew_logs", "elder_logs"][a], 5, 12], [["bronze_bar", "iron_bar", "steel_bar", "cobalt_bar", "verdite_bar", "verdite_bar"][a], 2, 6],
		["coal", 6, 16], [["plank", "oak_plank", "willow_plank", "maple_plank", "yew_plank", "elder_plank"][a], 3, 8], [["bread", "trout", "pike", "lobster", "swordfish", "shark"][a], 3, 7]].filter(func(q: Array) -> bool: return DB.items.has(q[0]))
	pool.shuffle()
	for q: Array in pool.slice(0, 3): Game.give(q[0], randi_range(int(q[1]), int(q[2])))
	Sfx.play("pickup")
	Game.note("open", "ra_chest")
	# The cups come one after another. The good one is always the last.
	var cups := R.CUPS.filter(func(c: String) -> bool: return not Game.owns(c))
	if cups.is_empty() and not Game.owns("ra_cosy"):
		Game.give("ra_cosy")
		Game.say("You have the whole set now, so somebody has knitted you something. It is a tea cosy. It is also a cloak.", Color("#7f0000"))
		Sfx.jingle("rare_drop")
	if not cups.is_empty() and randf() < 0.34:
		var c: String = cups.pick_random() if cups.size() == 1 else cups.filter(func(q: String) -> bool: return q != "ra_cup_gold").pick_random()
		Game.give(c)
		Game.say("Wrapped in newspaper: %s." % DB.item_name(c).to_lower(), Color("#7f0000"))
		Sfx.jingle("rare_drop")
	var bits := R.SET.filter(func(c: String) -> bool: return not Game.owns(c))
	if not bits.is_empty() and randi_range(1, 16) == 1: Game.give(bits[0]); Game.say("At the bottom of the chest: %s!" % DB.item_name(bits[0]).to_lower(), Color("#7f0000")); Sfx.jingle("rare_drop")
	if not Game.owns("pet_dinky") and randi_range(1, 110) == 1: Game.give("pet_dinky"); Game.say("Something in the chest goes toot.", Color("#7f0000")); Sfx.jingle("rare_drop")

# ---------------------------------------------------------------- Bartleby
func _ask() -> void:
	if on():
		Game.say("Dolly is %s, and %s." % ["about to leave" if r.wait > 0 else "%d steps from %s" % [r.tiles.size() - 1 - int(r.i), R.WAYS[r.k].to], "she would be glad of the company"]); return
	var wait := flag("ra_last") + SOON - Game.clock if Game.flags.has("ra_last") else 0.0
	if wait > 0.0: Game.say("Dolly is cooling down. Bartleby thinks that she will be ready again in %d minutes." % ceili(wait / 60.0)); return
	if not Company.lead() and Company.friends().size() > 0 and Packs.named("giants")._now != "": Game.say("Not while there is something that big about."); return
	Game.hud.pick("Where would Dolly like to go?", R.WAYS.map(func(w: Dictionary) -> String: return "To %s" % w.to), func(i: int) -> void:
		if on(): return
		Game.flags["ra_last"] = Game.clock
		go(i, 0, 30))

func talk(t: Talk, who: String, _opt: String) -> bool:
	if who != "ra_bart": return false
	await t.npc("Have you seen a kettle? Big. Blue. Wheels. ...No, she's there. She's THERE. Good. Don't look at her, it encourages her.")
	while true:
		match await t.ask(["What is she?", "What do I have to do?", "Shall we let her go?", "Goodbye."]):
			0:
				await t.npc("That's Dolly. The town had her made for the fair, to do teas. Somebody put wheels on her so she could be moved. That was me. Then somebody lit her.")
				await t.npc("She's never been anywhere, you see. She only wants to look at things. She gets to the end of a road, has a look, and I walk her home.")
			1:
				await t.npc("Keep her hot. Logs, any logs. If she goes cold she stops, and you'll have to push. If she gets dented, knock it out. The hammer's on a string.")
				await t.npc("There's always something in the road, so shift it before she gets there. And there's snibs. They've only got the one pot, and they've seen her, and they've had an idea.")
				await t.npc("Bring your friends, if you've got any. She likes a crowd. I'd come, but it's my knees.")
			2: t.leave(); _ask(); return true
			_: return true
	return true

func _show() -> void:
	if is_instance_valid(_gauge) or DisplayServer.get_name() == "headless": return
	_gauge = Gauge.new()
	_gauge.pack = self
	Game.hud.root.add_child(_gauge)
	Game.hud.root.move_child(_gauge, Game.hud.chat.get_index() + 1)

func gaffer() -> Array: return []
func shots(t: Node) -> void: await load("res://scripts/content/runaway/checks.gd").shots(t, self)
func test(t: Node) -> void: await load("res://scripts/content/runaway/checks.gd").run(t, self)
