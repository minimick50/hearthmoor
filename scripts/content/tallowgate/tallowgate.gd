extends Pack
## The Low Road and Tallowgate, the candle city: five quests, the tide, and four things to come back for:
## the lamp round, shifts at Crumb's, the Pit and odd jobs.

const Map := preload("map.gd")
const Rows := preload("rows.gd")
const Jobs := preload("jobs.gd")
const Kitchen := preload("kitchen.gd")
const Heist := preload("heist.gd")

func _init() -> void: id = "tallowgate"

func tables() -> Dictionary: return Rows.tables(self)

func recipes() -> void:
	DB.recipe("cooking", 1, 6.0, {"fat": 1}, "tallow", 1, "cook", [], {"verb": "melt", "sfx": "cook"})
	DB.recipe("crafting", 5, 14.0, {"tallow": 1, "thread": 1}, "candle", 2, "", [], {"verb": "dip", "event": "craft"})
	DB.recipe("crafting", 20, 40.0, {"honey": 1, "thread": 1}, "wax_candle", 1, "", [], {"verb": "dip", "event": "craft", "returns": ["pot"]})
	DB.NPCS.cow.always.append(["fat", 1, 1])
	DB.NPCS.fisher.options = ["Talk-to", "Trade"]

func build(m: MapData) -> void: Map.build(m)

func arrivals() -> Array[Vector2i]: return [city(52, 47)]

func gifts() -> Array: return ["mitts_1", "mitts_2", "mitts_3", "mitts_4", "mitts_5", "pit_mark", "pit_wraps", "pit_boots", "pit_cape", "notched_stick", "rat_letter", "rat_treaty", "wax_seal", "bank_scroll", "advice_1", "advice_2", "tiny_crown", "first_candle", "honey"]

static func city(x: int, z: int) -> Vector2i: return Map.CITY_AT + Vector2i(x, z)
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))

# ---------------------------------------------------------------- the tide
const TIDE := 125
const DRY := 42
static var _road: Dictionary = {}
static var _safe := Vector2i.ZERO
static var _water: MeshInstance3D
static var _warned := false

static func road() -> Dictionary:
	if _road.is_empty(): _road = Map.road()
	return _road

static func tide_in() -> bool: return Game.ticks % TIDE >= DRY
## Seconds until the tide turns.
static func tide_left() -> int: return int(((TIDE if tide_in() else DRY) - Game.ticks % TIDE) * DB.TICK)
static func _high(at: Vector2i) -> bool: return at.y <= 3 or at.y >= 38 or Vector2(at - Map.ROCK).length() < 5.5

func _tide() -> void:
	var p: Player = Game.player
	var at := p.tile - Map.ROAD_AT
	var near := Rect2i(-20, -20, 102, 82).has_point(at)
	_show_water(near)
	if not near or Quest.done("low_road") or Game.aboard or not road().has(at): return
	var turn := Game.ticks % TIDE
	if _high(at):
		_safe = p.tile
		if turn == 0 and Quest.started("low_road"): Game.say("The second bell rings. The road's dry, for the next %d seconds." % tide_left(), Color("#1a3a8a"))
		return
	if turn == DRY - 10: Game.say("The third bell rings. The water is coming back.", Color("#1a3a8a"))
	if not tide_in() or p.dying: return
	# With wet feet, and no further in than that, anybody turns round.
	if _safe != Vector2i.ZERO and maxi(absi(p.tile.x - _safe.x), absi(p.tile.y - _safe.y)) <= 3:
		if p.path.is_empty() or p.path[-1] != _safe:
			p.walk_to(_safe)
			Game.say("That's as far as your boots go. The road will be dry in %s." % Count.many(maxi(1, tide_left()), "second"), Color("#1a3a8a"))
		return
	p.teleport(_safe if _safe != Vector2i.ZERO else Map.ROAD_AT + Vector2i(14, 1))
	p.hurt(mini(3, Game.hp - 1))
	Sfx.play("splashspell")
	Game.say("The tide picks you up, turns you over and puts you back where you started.", Color("#1a3a8a"))

## The sea over the causeway. It rises and falls with the tide.
func _show_water(near: bool) -> void:
	if DisplayServer.get_name() == "headless": return
	if not is_instance_valid(_water):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# Clear at the edges, so that it runs into the sea on both sides.
		var far := {}
		for t: Vector2i in road(): if t.y >= 2 and t.y <= 40: far[t] = 0
		var edge: Array = far.keys()
		for ring in range(1, 6):
			var next: Array = []
			for t: Vector2i in edge: for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]: if not far.has(t + d): far[t + d] = ring; next.append(t + d)
			edge = next
		var clear := func(x: int, z: int) -> float:
			var sum := 0.0
			for d: Array in [[0, 0], [-1, 0], [0, -1], [-1, -1]]: sum += float(far.get(Vector2i(x + d[0], z + d[1]), 6))
			return 0.62 * clampf(1.0 - (sum / 4.0 - 1.0) / 3.5, 0.0, 1.0)
		for t: Vector2i in far:
			for c: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				st.set_color(Color("#2f6f9f", clear.call(t.x + c[0], t.y + c[1])))
				st.add_vertex(Vector3(t.x + c[0], 0, t.y + c[1]))
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.render_priority = Models.OVER_INK
		mat.vertex_color_use_as_albedo = true
		_water = MeshInstance3D.new()
		_water.mesh = st.commit()
		_water.material_override = mat
		Game.world.effects.add_child(_water)
		_water.position = Vector3(Map.ROAD_AT.x, -0.9, Map.ROAD_AT.y)
	_water.visible = near and not Quest.done("low_road")
	if not _water.visible: return
	var turn := Game.ticks % TIDE
	var rise := clampf((turn - DRY + 6) / 8.0, 0.0, 1.0) - clampf((turn - TIDE + 6) / 6.0, 0.0, 1.0)
	_water.create_tween().tween_property(_water, "position:y", lerpf(-0.9, 0.16, rise), DB.TICK)

# ---------------------------------------------------------------- every tick
func started() -> void:
	_fight.clear()
	_row.clear()
	_lit.clear()
	_safe = Vector2i.ZERO
	Heist.reset()
	_peace()
	Game.world.refresh_conditions()

func tick() -> void:
	_tide()
	_ring_check()
	Heist.tick()

func noted(kind: String, what: String, n: int) -> void: Jobs.noted(kind, what, n)

## Rats with a treaty do not bite first.
func _peace() -> void:
	if Quest.done("rats") and flag("rats_treaty") == 1: DB.NPCS.sewer_rat.erase("aggro")
	else: DB.NPCS.sewer_rat["aggro"] = 4

# ---------------------------------------------------------------- things to click
func act(o: WorldObject, opt: String) -> bool:
	if Heist.act(o, opt): return true
	match o.id:
		"tide_bell":
			Sfx.play("bell")
			if Quest.done("low_road"): Game.say("You no longer need the bell. Your feet know the tides.")
			elif tide_in(): Game.say("The road is under water. It'll be dry in %d seconds." % tide_left())
			else: Game.say("The road is dry for another %d seconds." % tide_left())
		"candle_gate": _gate()
		"manhole_shut", "ladder_shut":
			if Quest.done("rats"): Actions.travel(o, opt)
			else: Game.say("It's bolted. A small brass plate says: BY APPOINTMENT TO HIS EXCELLENCY.")
		"museum_drawers": _drawers()
		"odd_board":
			if not Quest.done("notches"): Game.say("Odd jobs, for people the Provost trusts. She hasn't heard of you. Mr. Thackle at the museum might put in a word.")
			elif opt == "Spend-seals": Jobs.shop()
			else: Jobs.board()
		"city_lamp": _city_lamp(o)
		"row_lamp": _row_lamp(o)
		_: return false
	return true

func _gate() -> void:
	if Quest.stage("low_road") < 3:
		Game.say("\"One candle each, and a warden's word,\" says the watchman. \"Warden Hale. He's on the rock in the road. Has been for ages.\"" if Quest.started("low_road") else "\"One candle each, and a warden's word,\" says the watchman. \"Any warden. There's one in Hearthmoor, isn't there?\"")
		return
	if not Game.remove_item("candle"): Game.say("You need a candle to go in. Everybody brings one."); return
	Game.flags["candle_gate"] = true
	Game.world.refresh_conditions()
	Game.note("open", "candle_gate")
	Game.say("The watchman takes your candle, looks at it for a long time, and lifts the bar.")
	Sfx.play("door")
	Quest.finish("low_road")

func npc_act(n: Npc, opt: String) -> bool:
	if n.id == "holt" and opt == "Fight": next_bout(); return true
	if n.id == "excellency_court" and opt == "Duel":
		if Quest.done("rats"): _duel()
		else: Game.say("He's far too busy to be hit by you. He says so without looking up.")
		return true
	return false

func item_options(item: String) -> Array:
	match item:
		"bank_scroll", "advice_1", "advice_2", "notched_stick", "rat_letter": return ["Read"]
	return []

func item_act(item: String, _slot: int, opt: String) -> bool:
	if opt != "Read": return false
	match item:
		"bank_scroll":
			if Game.player.under_attack_by != null: Game.say("Not while something's trying to hit you."); return true
			Game.remove_item(item)
			Game.hud.open_bank()
		"advice_1", "advice_2":
			var worth := 500 if item == "advice_1" else 2500
			var names: Array = DB.SKILLS.map(func(s: String) -> String: return DB.skill_name(s))
			Game.hud.pick("%s XP in which skill?" % Ui.commas(worth), names, func(i: int) -> void:
				if Game.remove_item(item): Game.add_xp(DB.SKILLS[i], worth); Game.say("You read it twice. It was good advice."))
		"notched_stick": Game.say("Three notches as wide as your palm, two as wide as your thumb, one as wide as a finger, and four like barleycorns.")
		"rat_letter": Game.say("\"Dear City. We have some concerns.\" It goes on for nine pages. The signature is a paw.")
		_: return false
	return true

# ---------------------------------------------------------------- the lamps
const STREETS := ["AB", "BC", "DE", "EF", "AD", "BE", "CF", "AE"]
const CORNER := {"A": "Dip", "B": "Wick", "C": "Snuff", "D": "Drip", "E": "Crossing", "F": "Soap"}
static var _row: Array = []
static var _lit: Dictionary = {}

func _row_lamps(on: Array) -> void:
	for o: WorldObject in Game.world.of("row_lamp"): o.set_model("lamp_post" if o.data.corner in on else "lamp_unlit")

func _row_lamp(o: WorldObject) -> void:
	var c: String = o.data.corner
	if not Quest.at("night", 2): Game.say("This is the %s lamp. Lighting it is Jory's job." % CORNER[c]); return
	if _row.is_empty():
		_row = [c]
		_row_lamps(_row)
		Game.say("You light the %s lamp. Now walk each of the eight streets once, from lamp to lamp." % CORNER[c])
		Sfx.play("fire", 0.6)
		return
	var last: String = _row[-1]
	if last == c: return
	var street := last + c if last < c else c + last
	if not street in STREETS: Game.say("No street runs straight from %s to %s." % [CORNER[last], CORNER[c]]); return
	if street in _walked():
		_row.clear()
		_row_lamps([])
		Game.say("You've already walked that street tonight. Behind you the lamps go out, one by one. You'll have to start again.", Color("#7f0000"))
		return
	_row.append(c)
	_row_lamps(_row)
	Sfx.play("fire", 0.6)
	var left := STREETS.size() - _walked().size()
	if left > 0: Game.say("%s to %s. %d street%s to go." % [CORNER[last], CORNER[c], left, "" if left == 1 else "s"]); return
	Game.note("light", "lamp_row")
	_row_lamps([])
	_row.clear()
	Quest.to("night", 3)
	Game.say("All six are lit. Then, very quietly, all six go out. Somebody is standing by the Crossing lamp.", Color("#7f0000"))

func _walked() -> Array:
	var out: Array = []
	for i in _row.size() - 1: out.append(_row[i] + _row[i + 1] if _row[i] < _row[i + 1] else _row[i + 1] + _row[i])
	return out

## The round of 24 lamps. Each one takes a candle.
func _city_lamp(o: WorldObject) -> void:
	if not Quest.done("night"): Game.say("Lighting these is Jory's job."); return
	var n: int = o.data.lamp
	if _lit.has(n): Game.say("This one is lit already. %d to go." % (Map.LAMPS.size() - _lit.size())); return
	if not Actions.need("firemaking", 20, "light the street lamps"): return
	if not Game.has_tool("tinderbox"): Game.say("You need a tinderbox."); return
	if not Game.remove_item("candle"): Game.say("You're out of candles. Jory and Tobias Wick sell them."); return
	Game.player.model.play("use", 0.8)
	Game.player.busy = 2
	Sfx.play("fire", 0.6)
	_lit[n] = true
	o.set_model("lamp_post")
	Game.add_xp("firemaking", 60.0)
	if _lit.size() < Map.LAMPS.size(): Game.say("You light the lamp. %d to go." % (Map.LAMPS.size() - _lit.size())); return
	_lit.clear()
	Game.add_xp("firemaking", 600.0)
	var pay := 1200 if Goals.claimed("tallowgate", "medium") else 600
	Game.give("coins", pay)
	Game.note("light", "lamp_round")
	Game.say("That's all twenty-four. Jory's knees thank you, and so does the city: %d coins." % pay, Color("#7f0000"))
	Game.world.later(8, func() -> void: for q: WorldObject in Game.world.of("city_lamp"): if not _lit.has(q.data.lamp): q.set_model("lamp_unlit"))

# ---------------------------------------------------------------- the Pit, and His Excellency
## The bout going on now: {who, rank, box}. Nobody loses anything in one of these.
static var _fight: Dictionary = {}
static func fighting() -> bool: return not _fight.is_empty()
func court_open() -> bool: return Quest.stage("rats") < 100 or _fight.get("rank", -1) != 0

func _begin(who: String, rank: int, at: Vector2i, stand: Vector2i, box: Rect2i) -> void:
	Game.hud.fade()
	Game.player.teleport(stand)
	var n := Game.world._add_npc(who, at, 0)
	n.temp = true
	_fight = {"who": n, "rank": rank, "box": box}
	Game.world._wake()
	Game.world.refresh_conditions()
	n.target = Game.player

func next_bout() -> void:
	if fighting(): return
	var best := flag("pit_rank")
	if Quest.stage("low_road") < 100: return
	var names: Array = []
	if best >= Rows.FIGHTERS.size(): names.append("Everybody, one after another (best: wave %d)" % flag("pit_waves"))
	for i in mini(best + 1, Rows.FIGHTERS.size()): names.append("%s (level %d)" % [Rows.FIGHTERS[i][0], Rows.FIGHTERS[i][1]])
	var waves := best >= Rows.FIGHTERS.size()
	names.reverse()
	Game.hud.pick("Who do you want to fight?", names, func(k: int) -> void:
		var i := names.size() - 1 - k
		if waves and i == 0: wave(1)
		else: bout(i + (0 if waves else 1)))

func bout(rank: int) -> void:
	if fighting(): return
	_begin("pit_%d" % rank, rank, city(84, 65), city(78, 65), Rect2i(Map.CITY_AT + Map.RING.position, Map.RING.size))
	Game.say("%s steps on to the sand. If you fall here, you only lose the bout." % Rows.FIGHTERS[rank - 1][0], Color("#7f0000"))

## After the champion: one fighter after another, each a little tougher, until you fall or walk out.
func wave(n: int) -> void:
	var rank := mini(Rows.FIGHTERS.size(), 1 + (n - 1) * 2 / 3)
	if n == 1: _begin("pit_%d" % rank, rank, city(84, 65), city(78, 65), Rect2i(Map.CITY_AT + Map.RING.position, Map.RING.size))
	else:
		var f := Game.world._add_npc("pit_%d" % rank, city(84, 65) if Game.player.tile.x < city(82, 65).x else city(77, 65), 0)
		f.temp = true
		_fight["who"] = f
		_fight["rank"] = rank
		Game.world._wake()
		f.target = Game.player
	_fight["wave"] = n
	var who: Npc = _fight.who
	who.max_hp = int(who.max_hp * (0.6 + n * 0.03))
	who.hp = who.max_hp
	Game.say("Wave %d: %s." % [n, Rows.FIGHTERS[rank - 1][0]], Color("#7f0000"))

func _duel() -> void:
	if fighting(): return
	var t: Vector2i = court().tile
	_begin("excellency", 0, t, t + Vector2i(0, 5), Rect2i(t - Vector2i(9, 8), Vector2i(20, 18)))
	Game.say("His Excellency puts down his pen. \"For sport, then.\"", Color("#7f0000"))

func court() -> Npc:
	for n in Game.world.npcs: if n.id == "excellency_court": return n
	return null

func _ring_check() -> void:
	if not fighting(): return
	var n: Npc = _fight.who if is_instance_valid(_fight.who) else null
	if n == null: _end(); return
	if n.dead: return
	if not (_fight.box as Rect2i).has_point(Game.player.tile):
		Game.world.remove_npc(n)
		Game.say("You leave, and that's that. Nobody says anything. It's quite loud, how they don't say it.")
		_end()
	elif n.target == null and not Game.player.dying: n.target = Game.player

func _end() -> void:
	_fight.clear()
	Game.world.refresh_conditions()

func killed(n: Npc) -> void:
	if not fighting() or n != _fight.who: return
	var rank: int = _fight.rank
	Hazard.clear()
	if _fight.has("wave"):
		var w: int = _fight.wave
		Game.flags["pit_waves"] = maxi(flag("pit_waves"), w)
		Game.note("kill", "pit_wave_%d" % w)
		Game.give("pit_mark", (1 + w / 3) * (2 if Goals.claimed("tallowgate", "hard") else 1))
		wave(w + 1)
		return
	_end()
	if rank == 0:
		if Quest.at("rats", 2): Game.flags["rats_treaty"] = 0; Game.remove_item("rat_letter"); Game.give("tiny_crown"); Quest.to("rats", 3); Game.say("You take the very small crown.")
		else: Game.say("\"Well fought,\" says His Excellency, from the floor.")
		return
	var first := rank > flag("pit_rank")
	var pay := rank * (4 if first else 1) * (2 if Goals.claimed("tallowgate", "hard") else 1)
	Game.give("pit_mark", pay)
	Game.say("You beat %s. Sergeant Holt nods, about a millimetre. You're paid %d pit mark%s." % [Rows.FIGHTERS[rank - 1][0], pay, "" if pay == 1 else "s"], Color("#7f0000"))
	if not first: return
	Game.flags["pit_rank"] = rank
	if rank == Rows.FIGHTERS.size():
		Game.give("pit_cape")
		Game.say("You're the champion of the Pit. There's a cape. Nobody mentions what happened to the last person who wore it.", Color("#7f0000"))

func rescued() -> bool:
	if not fighting(): return false
	var p: Player = Game.player
	var rank: int = _fight.rank
	if is_instance_valid(_fight.who): Game.world.remove_npc(_fight.who)
	Hazard.clear()
	_end()
	Game.hp = Game.max_hp()
	p.dying = false
	p.model.shot = ""
	Game.hud.fade()
	p.teleport(city(72, 65) if rank > 0 else court().tile + Vector2i(0, 5))
	Game.say("You wake up under a bucket of water. Sergeant Holt is holding the bucket." if rank > 0 else "\"Do get up,\" says His Excellency. \"You're on the carpet.\"")
	Game.stats_changed.emit()
	return true

static func _square(c: Vector2i, r: int) -> Array:
	var out: Array = []
	for z in range(-r, r + 1): for x in range(-r, r + 1): out.append(c + Vector2i(x, z))
	return out

static func _lines(c: Vector2i) -> Array:
	var out: Array = []
	for i in range(-5, 6): out.append(c + Vector2i(i, 0)); if i != 0: out.append(c + Vector2i(0, i))
	return out

func pit_brain(n: Npc) -> bool:
	var trick: String = Rows.FIGHTERS[int(n.id.substr(4)) - 1][2]
	if trick == "" or Game.ticks % 14 != 0: return false
	var hard: int = n.def.max
	var wide: bool = trick == "slam" or (trick == "both" and Game.ticks % 28 == 0)
	n.say("Mind your feet!" if wide else "Left, right, left!")
	n.play("slash", 0.8)
	Hazard.strike(_square(Game.player.tile, 1) if wide else _lines(Game.player.tile), 3, hard, hard + hard / 2)
	n.attack_cd = 4
	return true

func excellency_brain(n: Npc) -> bool:
	if Game.ticks % 16 != 0: return false
	n.say("Clause four!" if Game.ticks % 32 == 0 else "Kindly stand aside!")
	Hazard.strike(_square(Game.player.tile, 1), 3, 6, 12, "#c8b030")
	return true

# ---------------------------------------------------------------- the museum
func _drawers() -> void:
	if not Quest.at("notches", 2) and not Quest.at("notches", 1): Game.say("Row after row of half sticks. Somebody has dusted them."); return
	Game.hud.choose("Which drawer?", ["349", "394", "439", "934"], func(i: int) -> void:
		if i != 0: Game.say("A half stick, but its notches don't meet yours. Palm 100, thumb 20, finger 5, barleycorn 1."); return
		if not Game.has("notched_stick"): Game.say("You need the stick to try it against."); return
		Quest.to("notches", 3)
		Game.world.refresh_conditions()
		Game.say("The two halves close like a mouth. The card in the drawer says: OSMUND. 349 YEARS. Not coins. Years.", Color("#7f0000")))

# ---------------------------------------------------------------- conversations
func talk(t: Talk, who: String, _opt: String) -> bool:
	if await Heist.talk(t, who): return true
	match who:
		"guide": return await _tobin(t)
		"fisher": await _pike(t)
		"hale": await _hale(t)
		"candle_boy": await _boy(t)
		"tg_clerk": await t.npc(["Eleven minutes. That's what we get. I've spent four of them finding a bench.", "I file things. Then somebody asks for them, and I file the asking.", "The Provost reads three things at once. We write four.", "There's a form for lunch. I'm filling it in now. It's cheese.", "I came here to see the big candle. That was nineteen years ago. I've got a very nice stapler."][randi() % 5])
		"watchman": await t.npc(["Mind the wax.", "I saw nothing. Nothing at all. Put that down.", "Nice evening. It's always a nice evening. That's the candle."][randi() % 3])
		"jory": await _jory(t)
		"evening_staff": await _staff(t)
		"moll": await _moll(t)
		"crisp": await _crisp(t)
		"excellency_court": await _excellency(t)
		"thackle": await _thackle(t)
		"quill": await _quill(t)
		"holt": await _holt(t)
		"crumb": await Kitchen.talk(t)
		"loam":
			await t.npc("Staves, motes, and one eyebrow that glows. I don't sell the eyebrow.")
			if await t.ask(["Show me the rest.", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("loam")
		"wick":
			await t.npc("Melt the fat for tallow, wind the thread, dip it twice. That's a candle. That's the whole city, really.")
			if await t.ask(["What have you got?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("wick")
		_: return false
	return true

func _tobin(t: Talk) -> bool:
	var s := Quest.stage("low_road")
	if s == 0 and Game.quest_points() < 2: return false
	if s >= 100 or s >= 3:
		if flag("hale_truth") != 1 or flag("tobin_told") == 1: return false
		Game.flags["tobin_told"] = 1
		await t.npc("Hale wrote to me. It was a short letter. It was mostly about sandwiches.")
		return false
	if await t.ask(["Is there anything past the beach?" if s == 0 else "About the Low Road...", "Something else."]) != 0: return false
	if s > 0:
		await t.npc("Ask Old Pike about the tide first. He's at the fishing shop by the docks. Then take the road from the beach in the south-west.")
		return true
	await t.npc("The Low Road. It runs to the mainland when it isn't under the sea.")
	await t.npc("Warden Hale keeps the far end. He used to write every week. Then he stopped, some time in spring.")
	await t.me("And nobody went to look?")
	await t.npc("I meant to. There was a form. It's on my desk somewhere. Under a sandwich, I think.")
	if await Quest.offer(t, "low_road", "I'll go and look."): await t.npc("Speak to Old Pike at the docks before you set foot on it. He knows the tides. They nearly know him.")
	return true

func _pike(t: Talk) -> void:
	if Quest.at("low_road", 1):
		await t.me("How do I cross the Low Road?")
		await t.npc("First bell, wet boots. Second bell, dry road. Third bell, run.")
		await t.npc("It's dry for about as long as it takes to fry a herring. Then it's wet for two herrings.")
		await t.npc("Run it in one if you've the legs. If not, there's a rock half way that stays dry. Ring the bells. They'll tell you how long you've got.")
		Quest.to("low_road", 2)
	elif Quest.active("low_road"): await t.npc("Still dry? It's the beach in the south-west you want. Ring the bell before you go.")
	else: await t.npc("The fish are in the sea. I keep a few here, for people in a hurry.")
	if await t.ask(["What have you got?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("fishing")

func _hale(t: Talk) -> void:
	if Quest.at("low_road", 2) or Quest.at("low_road", 1):
		await t.npc("Are you the relief?")
		await t.me("I'm just passing.")
		await t.npc("Everyone's just passing. That's what a road is.")
		await t.npc("I sat down to wait for the relief in spring. Is it still spring?")
		if await t.ask(["Your relief order is on Tobin's desk, under a sandwich.", "The post is slow this year."]) == 0:
			Game.flags["hale_truth"] = 1
			await t.npc("Under a sandwich.")
			await t.npc("What kind of sandwich?")
			await t.me("I didn't ask.")
			await t.npc("No. Well. Thank you for telling me. Most people look at the sea and say it's a nice view.")
		else:
			Game.flags["hale_truth"] = 0
			await t.npc("It's slow. It's the tide, I expect. He's a good man, Tobin. He'd not forget.")
		await t.npc("You'll want to get into Tallowgate. Take my word with you: that's what it's for. The north gate, and bring a candle. Everyone does.")
		await t.item("candle", "One candle. Cows give fat, fat melts to tallow, and tallow and thread make candles. Or buy one.")
		Quest.to("low_road", 3)
	elif flag("hale_truth") == 1: await t.npc("I could go home now, I suppose. But I've got used to the chair.")
	elif Quest.started("low_road"): await t.npc("If you see the relief, tell them I've kept the chair warm.")
	else: await t.npc("Mind the tide. It doesn't mind you.")

func _boy(t: Talk) -> void:
	if Game.flags.get("candle_gate", false): await t.npc("Already in? I do a very good price on second candles. Forty-five."); return
	await t.npc("Candle, is it? Everyone needs a candle for the gate. Forty coins.")
	await t.me("They're fourteen in the shops.")
	await t.npc("The shops are inside.")
	if await t.ask(["Fine. Forty coins.", "I'll make my own."]) != 0: await t.npc("Suit yourself. Fat, fire, thread. Takes ages."); return
	if Game.remove_item("coins", 40): Game.give("candle"); await t.item("candle", "You buy a candle. He was going to accept thirty.")
	else: await t.npc("That's not forty. I can count, you know. It's most of the job.")

func _jory(t: Talk) -> void:
	match Quest.stage("night"):
		0:
			await t.npc("Up the ladder, down the ladder. That's the whole job. Twenty-four lamps, two bad knees.")
			if await Quest.offer(t, "night", "I could do it tonight."): await t.npc("Could you? Bring me six candles, then. The Row first. It's six lamps, and it's the clever bit.")
		1:
			if not await t.take([["candle", 6]]): await t.npc("Six candles. Tallow and thread. Wick sells both, by the square, if you've no cows."); return
			await t.npc("Now listen. Chandlers' Row is six lamps with eight streets between them. Walk every street once, from lamp to lamp. Never the same street twice.")
			await t.me("Is it bad luck?")
			await t.npc("It's bad knees.")
			await t.npc("The streets are in your journal. A word from an old man: only two of those corners have an odd number of streets. Start at one of them.")
			Quest.to("night", 2)
		2: await t.npc("Every street once, none twice. Think about where you start. Dip has three streets to it. So does Wick.")
		3: await t.npc("Gone out again? They've been doing that. I thought it was me.")
		4:
			await t.npc("Well? Who was it?")
			if await t.ask(["Three people in soft shoes. They're sorry.", "It was the wind."]) == 0: await t.npc("The Evening Staff! They could have asked. I'd have left them a lamp to put out.")
			else: await t.npc("The wind. In soft shoes, was it? I'm old, not daft. You're a kind liar.")
			Quest.finish("night")
		_:
			await t.npc("The round's yours whenever you like: all twenty-four, one candle each. Bring a tinderbox. The city pays when the last one's lit.")
	if Quest.done("night") and await t.ask(["Can I buy some candles?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("jory")

func _staff(t: Talk) -> void:
	await t.me("You put my lamps out.")
	await t.npc("You weren't meant to see that. Nobody's meant to see that. That's the entire point of us.")
	await t.npc("We're the Evening Staff. We practise in the dark. It's very hard to find any, here.")
	await t.me("You could ask Jory.")
	await t.npc("We're burglars. We don't ask. ...Do you think he'd mind?")
	Quest.to("night", 4)

func _moll(t: Talk) -> void:
	match Quest.stage("rats"):
		0:
			await t.npc("I used to catch rats. Then they sent a letter. It's got a letterhead. You can't put a net over a letterhead.")
			if await Quest.offer(t, "rats", "Let me see the letter."):
				Game.give("rat_letter")
				await t.item("rat_letter", "Moll hands you the letter. It smells of cheese and confidence.")
				await t.npc("Take it to the Provost, in the Moot. South-west of the square, the big stone one. I'll wait here and look busy.")
		1: await t.npc("The Provost's in the Moot, south-west of the square. She'll give you eleven minutes. Use nine.")
		2: await t.npc("His Excellency's right in the middle, under the square. Down this manhole and follow the smell of ink.")
		3: await t.npc("Settled? Then tell the Provost, before he writes again.")
		_: await t.npc("No more nets. I'm Liaison now. It's the same tunnels but I have to knock." if flag("rats_treaty") == 1 else "He'll have a new crown by spring. They breed, crowns.")

func _crisp(t: Talk) -> void:
	if Quest.at("notches", 4):
		await t.npc("Thackle says you can read small print. Nobody reads small print. I've been here eleven years and I'm nearly out of people.")
		await t.npc("There's a board outside this building. Everyone in the city wants something done. Do some of it. You'll be paid, and I'll be left alone.")
		Quest.finish("notches")
	elif Quest.at("rats", 1):
		if not Game.has("rat_letter"): Game.give("rat_letter")
		await t.npc("I have eleven minutes. You've used one.")
		await t.npc("A treaty. With rats. Fine: I've signed worse, with worse.")
		await t.npc("They don't get all the cheese. The cats stay in the city. Nobody with a tail gets a vote. And it's cheese or a chair at the table, not both.")
		await t.me("What do the rats want?")
		await t.npc("That's the part I'm sending you for.")
		Quest.to("rats", 2)
	elif Quest.at("rats", 2): await t.npc("Not all the cheese, the cats stay, no votes, and not cheese and a chair both. Down you go.")
	elif Quest.at("rats", 3):
		if flag("rats_treaty") == 1:
			await t.take([["rat_treaty", 1]])
			await t.npc("Bells on the cats, one chair, no vote. And no cheese? They didn't want any?")
			await t.me("They had cheese. They wanted to be asked.")
			await t.npc("Hm. I'll have a chair brought down. A small one.")
		else:
			await t.npc("You hit him. I see. Well, that's a kind of answer. I'd hoped for the other kind.")
		Quest.finish("rats")
		_peace()
	elif Quest.done("notches"): await t.npc("The board is outside. The seals are real wax. You have ten minutes left, and I'd like them back.")
	else: await t.npc("I have eleven minutes. If it's about the rats, see Moll. If it's about the wax, it's always been like that.")

func _excellency(t: Talk) -> void:
	if Quest.done("rats"):
		await t.npc("Ah. The ambassador. You may use the side doors: one by the harbour, one by the orchard.")
		if flag("rats_treaty") == 1: await t.npc("I have a chair now. I don't sit in it. I like to know where it is.")
		return
	if not Quest.at("rats", 2):
		await t.npc("You will address me as Your Excellency.")
		await t.me("You're a rat.")
		await t.npc("And you are standing in a sewer. Do you have an appointment? No? Then good evening.")
		return
	await t.npc("You have read our letter. All nine pages. Good. We have three points.")
	while true:
		match await t.ask(["What do you want?", "Let us write a treaty.", "No treaty. (Fight him)", "I need to think."]):
			0:
				await t.npc("The cats cannot go on as they are. They are very quiet, and it is not fair.")
				await t.npc("We do not leave with nothing. Cheese, or a chair at the table.")
				await t.npc("But no cheese without a chair. A rat who has only been fed is a pet.")
			1: if await _treaty(t): return
			2:
				await t.npc("Then the letter was wasted, and it was a good letter.")
				t.leave()
				_duel()
				return
			_: return

func _treaty(t: Talk) -> bool:
	var cheese := await t.ask(["No cheese.", "A wheel of cheese a week.", "All the cheese."])
	var cats := await t.ask(["The cats stay as they are.", "The cats stay, with bells on.", "The cats leave the city."])
	var chair := await t.ask(["No chair.", "A chair, without a vote.", "A chair and a vote."])
	var no := ""
	if cheese == 2: no = "The Provost would never sign that. She would like some cheese left."
	elif cats == 2: no = "The Provost would never sign that. The cats stay."
	elif chair == 2: no = "The Provost would never sign that. A vote! I would not sign it myself."
	elif cheese == 1 and chair == 1: no = "Cheese and a chair? The Provost said one or the other. She underlines things."
	elif cats == 0: no = "And the cats go on as before? Have you ever been looked at by one?"
	elif cheese == 1: no = "Cheese, and no chair. So we are pets. No."
	elif chair == 0: no = "Nothing at all, then. We need not have used the good paper."
	if no != "": await t.npc(no); return false
	await t.npc("No cheese. Bells on the cats. One chair.")
	await t.me("You don't want the cheese?")
	await t.npc("We have cheese. We wanted to be asked.")
	Game.flags["rats_treaty"] = 1
	Game.remove_item("rat_letter")
	Game.give("rat_treaty")
	Quest.to("rats", 3)
	await t.item("rat_treaty", "He signs it with great care, and then with a small flourish. Take it to the Provost.")
	return true

func _thackle(t: Talk) -> void:
	match Quest.stage("notches"):
		0:
			await t.npc("Welcome to the Museum of Mislaid Things. Everything here is priceless. Please don't have it valued.")
			if await t.ask(["Has anything been mislaid lately?", "I'll look around."]) != 0: return
			await t.npc("Something was left, for once. Half a stick, on the front step, with notches in it. I have hundreds of the other halves.")
			if await Quest.offer(t, "notches", "I'll find where it belongs."):
				Game.give("notched_stick")
				await t.item("notched_stick", "Mr. Thackle gives you the stick. He seems glad to be rid of it.")
				await t.npc("It's a tally. You borrowed money, they cut the sum across a stick, and split it. You kept one half. The lender kept the other.")
				await t.npc("The wider the notch, the bigger the number. A palm is 100, a thumb is 20, a finger is 5, a barleycorn is 1.")
				Quest.to("notches", 2)
		1, 2:
			if not Game.has("notched_stick"): Game.give("notched_stick"); await t.npc("You left this on the step. People do.")
			await t.npc("Palm 100, thumb 20, finger 5, barleycorn 1. Read your stick, then try the drawers at the back.")
		3: await t.npc("There's a gentleman waiting. He came in without the bell ringing. The bell always rings.")
		4: await t.npc("The Provost wants a word with you. A good one, I think. I may have mentioned you.")
		_: await t.npc("Three hundred and forty-nine years. What do you borrow, that you pay for in years?")

func _quill(t: Talk) -> void:
	await t.npc("Good evening. Mr. Quill. I'm so sorry to bother you. It's about the stick.")
	await t.npc("I only need it for my records.")
	await t.me("Whose records?")
	await t.npc("That is a very good question. Would you sign for it?")
	var kept := await t.ask(["Give him the stick.", "Give him a copy. (Handcraft 15)", "Keep the stick."])
	if kept == 1 and Game.lvl("crafting") < 15: await t.npc("That is a pencil with a line drawn on it. I'll make a note that you were helpful."); kept = 2
	elif kept == 1: await t.npc("How very well made. Nearly the same weight. I'll file it with the others that are nearly the same.")
	elif kept == 0: Game.remove_item("notched_stick"); await t.npc("Thank you. You have no idea how rarely people simply hand things over.")
	else: await t.npc("Of course. It will keep. That is what they are for.")
	Game.flags["quill_stick"] = kept
	await t.npc("And the visitors' book, if you would. Name here. Just the name.")
	if await t.ask(["Sign your name.", "Draw a chicken."]) == 0:
		Game.flags["quill_signed"] = 1
		await t.npc("Lovely. %s. What a lot of room there is after it." % Game.player_name)
	else:
		Game.flags["quill_signed"] = 0
		await t.npc("That is a chicken.")
		await t.me("It's how I spell it.")
		await t.npc("I see. I'm sure we'll meet again, and you can show me how you say it.")
	Quest.to("notches", 4)

const GOODS := [["Pit wraps", "pit_wraps", 25], ["Pit boots", "pit_boots", 60], ["Brawn draught", "strength_potion_3", 3], ["Page of advice", "advice_1", 8]]
func _holt(t: Talk) -> void:
	await t.npc("This is the Pit. Ten fighters, one at a time. Bleed on the sand, not the steps.")
	while true:
		match await t.ask(["I want to fight.", "What do I get?", "How does it work?", "Goodbye."]):
			0: t.leave(); next_bout(); return
			1:
				var names: Array = GOODS.map(func(g: Array) -> String: return "%s (%d marks)" % [g[0], g[2]])
				var k := await t.ask(names + ["Nothing."])
				if k >= GOODS.size(): continue
				if not Game.can_hold(GOODS[k][1]): await t.npc("Your hands are full. That's a bad start."); continue
				if not Game.remove_item("pit_mark", GOODS[k][2]): await t.npc("You have %d marks. Hit more people." % Game.count("pit_mark")); continue
				Game.give(GOODS[k][1])
				await t.npc("There. Try not to be buried in it.")
			2:
				await t.npc("Beat one and the next will see you. If you go down, I throw a bucket of water on you. You lose the bout and nothing else.")
				await t.npc("The good ones shout before they do something clever. When the sand changes colour, stop standing on it.")
				await t.npc("Four times the marks for a first win. After that it's just practice.")
			_: return

# ---------------------------------------------------------------- checks
func test(t: Node) -> void: await load("res://scripts/content/tallowgate/checks.gd").run(self, t)

func shots(t: Node) -> void:
	Game.quests["night"] = 100
	Game.quests["heist"] = 3
	Game.world.refresh_conditions()
	var box: Rect2i = Heist.floor_box()
	t.go(box.position.x + 9, box.position.y + 6, 0, 55, 14)
	await t.snap("h_museum", 3.0)
	for n: Npc in Game.world.npcs: if n.id == "harriet": t.go(n.tile.x + 1, n.tile.y, 0, 45, 9); break
	await t.snap("h_harriet", 1.5)
	for o: WorldObject in Game.world.of("wall_safe"): t.go(o.tile.x, o.tile.y + 1, 0, 45, 9); break
	await t.snap("h_safe", 1.5)
