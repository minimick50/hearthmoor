extends RefCounted
## Plays the Glassmoor from start to finish, and takes its pictures.

## A look at everything: the places, the floors of the tower, a cave, the fight and the light table.
static func shots(k: Pack, t: Node) -> void:
	Game.flags["glass_drops"] = 1.0e12
	_others()
	for q: String in ["gap", "water", "oriel"]: Game.quests[q] = 100
	Game.world.refresh_conditions()
	for s: Array in [["queue", 50, 75, 0, 34, 14], ["pit", 66, 91, 0, 40, 17], ["village", 24, 70, 0, 38, 12], ["altar", 105, 100, -40, 36, 15]]:
		t.go(k.at(s[1], s[2]).x, k.at(s[1], s[2]).y, s[3], s[4], s[5])
		await t.snap("a_" + s[0], 1.0)
	Game.quests["water"] = 5
	k.Water.rest()
	await t.snap("a_night1", 3.2)
	await t.snap("a_night2", 5.0)
	await t.get_tree().create_timer(14.0).timeout
	Game.quests["oriel"] = 4
	var c: Vector2i = k.Boss.spot(14, 16)
	t.go(c.x, c.y, 0, 48, 17)
	k.Boss.rise()
	await t.snap("b_boss", 3.0)
	k.Boss.dismiss()
	k.Panels.new().mirrors(5, func() -> void: pass)
	await t.snap("b_mirrors", 0.6)
	k.Panels.shut()

static func _obj(id: String, key := "", v: Variant = null) -> WorldObject:
	for o in Game.world.objects: if o.id == id and (key == "" or o.data.get(key) == v): return o
	return null

static func _leads(a: Vector2i, b: Vector2i) -> bool:
	var way: Array = Game.world.find_path(a, b)
	return a == b or (not way.is_empty() and way.back() == b)

static func _use(t: Node, o: WorldObject, opt: String, n := 3) -> void:
	if o.def.free: Game.player.teleport(o.tile)
	else: t.near(o)
	Game.player.interact(o, opt)
	t.ticks(n)

static func run(k: Pack, t: Node) -> void:
	seed(11)
	await _water(k, t)
	_gathering(k, t)
	_digging(k, t)
	await _tower(k, t)
	_after(k, t)
	await _other(k, t)

# ---------------------------------------------------------------- Water, Water
static func _water(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	var fen := Vector2i(56, 287)
	t.fresh(90)
	w.refresh_conditions()
	t.check(not _leads(fen, k.at(37, 45)), "nobody crosses the causeway before the quest")
	for a: Vector2i in [Vector2i(92, 240), Vector2i(120, 248), Vector2i(140, 248)]: t.check(w.is_blocked(a) or not _leads(a, k.at(37, 45)), "and there is no way round from %s" % a)
	await t.talk("glass_eamon_gate", {"go across": 1, "look into it": 1})
	t.check(not Quest.started("water"), "Mind the Gap comes first")
	_others(); Game.quests["gap"] = 100
	await t.talk("glass_eamon_gate", {"go across": 1, "look into it": 1})
	t.check(Quest.at("water", 1), "Eamon starts Water, Water")
	t.check(_leads(fen, k.at(37, 45)), "you can walk from Stiltwick to Lantern Wells")
	t.check(_leads(k.at(37, 45), k.at(101, 0)) and _leads(k.at(37, 45), k.at(127, 42)), "roads run to the northern and eastern edges")
	t.check(t.npc("glass_eamon").present() and not t.npc("glass_eamon_gate").present(), "Eamon goes on ahead, backwards")
	await t.talk("glass_idris", {})
	t.check(Quest.at("water", 1), "no flask, no talk")
	await t.talk("glass_nettie", {})
	t.check(Game.has("glass_pipe"), "Nettie hands over a blowpipe")
	Game.give("bucket")
	_use(t, _obj("glass_sandpile"), "Scoop", 6)
	t.check(Game.has("sand"), "sand from the pile")
	Actions.produce(DB.recipes_for_station("glass_kiln")[0], 1, _obj("glass_kiln"))
	t.ticks(6)
	t.check(Game.has("molten_glass") and Game.has("bucket"), "sand melts in the kiln")
	Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "water_flask")[0], 1)
	t.ticks(6)
	t.check(Game.has("water_flask"), "blow a flask")
	await t.talk("glass_idris", {})
	t.check(Quest.at("water", 2) and is_instance_valid(k.Panels.open), "Idris brings out his jugs")
	for s: String in ["fill8", "8to5", "empty5", "8to5", "fill8"]: k.Panels.open.jug(s)
	t.check(Quest.at("water", 2) and k.Panels.open.eight == 8 and k.Panels.open.five == 3, "eight in the one and three in the other")
	k.Panels.open.jug("8to5")
	t.check(Quest.at("water", 3), "six cups, exactly")
	# The glare
	p.teleport(k.at(62, 32))
	Game.flags["glass_sips"] = 0
	Game.flags["glass_sip"] = 0
	Game.hp = 50
	t.ticks(52)
	t.check(Game.hp in [42, 43, 44, 45], "the glare costs 6 Health in half a minute, left with %d" % Game.hp)
	Game.flags["glass_sips"] = 2
	Game.hp = 50
	t.ticks(60)
	t.check(Game.hp >= 50 and k.Water.sips() == 1, "not with water in the flask")
	p.teleport(k.at(37, 45))
	Game.flags["glass_sip"] = 0
	t.ticks(40)
	t.check(Game.hp >= 50 and k.Water.sips() == 1, "there is no glare in the camp")
	Game.give("coins", 40)
	var purse := Game.count("coins")
	_use(t, _obj("glass_well"), "Draw-water")
	t.check(k.Water.sips() == 4 and Game.count("coins") == purse - 40, "forty coins to fill it")
	# Down the well
	Game.equip = {"weapon": {"id": "sunsteel_sword", "qty": 1}, "body": {"id": "sunsteel_platebody", "qty": 1}, "legs": {"id": "sunsteel_platelegs", "qty": 1}, "shield": {"id": "sunsteel_shield", "qty": 1}}
	_use(t, _obj("glass_well_dry"), "Climb-into", 2)
	t.check(w.is_in("The Dry Wells"), "the dry well leads down")
	Game.give("bronze_pickaxe")
	_use(t, _obj("glass_nest"), "Clear-away", 20)
	t.check(Quest.at("water", 3), "the beetles come first")
	var n := 0
	for b in w.npcs:
		if b.id != "glass_beetle" or w.map.zone_at(b.spawn).get("name", "") != "The Dry Wells" or n == 4: continue
		t.near(b)
		p.interact(b, "Attack")
		t.until(func() -> bool:
			Game.hp = 90
			if p.target == null and not b.dead: p.interact(b, "Attack")
			return b.dead, 500)
		n += 1
	t.check(k.flag("glass_nest") == 4, "four beetles, counted %d" % k.flag("glass_nest"))
	p.stop()
	_use(t, _obj("glass_nest"), "Clear-away", 24)
	t.check(Quest.at("water", 4) and _obj("glass_spring").visible and not _obj("glass_nest").visible, "the spring runs")
	await t.talk("glass_idris", {})
	t.check(Quest.at("water", 5), "Idris is thrilled")
	await k.Water.rest()
	t.check(Quest.at("water", 6) and not Scene.playing, "Idris pours it away at night")
	await t.talk("glass_idris", {"second guide": 1})
	t.check(Quest.done("water") and k.flag("glass_idris") == 2 and Game.has("mirror_shard"), "Idris gets a better job")
	Game.flags["glass_sips"] = 0
	for o in w.objects: if o.id in ["glass_well", "glass_well_dry"]: Game.flags["glass_sips"] = 0; _use(t, o, "Draw-water"); t.check(k.Water.sips() == k.Water.full(), "%s at %s fills a flask for nothing" % [o.id, o.tile - k.at(0, 0)])
	t.check(Goals.is_done("glass_e4") and Goals.is_done("glass_e1"), "area tasks: a flask, and all three wells")
	for s: String in DB.TRAVEL.glass_walk.stops: if s != "glass_altar": t.check(Travel.go("glass_walk", s) and not w.is_blocked(p.tile), "the guide goes to " + s)
	# Somebody who comes from the north meets Idris first, and may prefer to tell everybody.
	t.fresh(90)
	_others(); Game.quests["gap"] = 100
	await t.talk("glass_idris", {"look into it": 1})
	t.check(Quest.at("water", 1), "Idris can start it as well")
	Game.quests["water"] = 6
	await t.talk("glass_idris", {"ought to know": 1})
	t.check(Quest.done("water") and Game.count("coins") >= 12000, "or the camp finds out")

# ---------------------------------------------------------------- skills
static func _gathering(k: Pack, t: Node) -> void:
	var p: Player = Game.player
	for q: Array in [["petrified_tree", "Chop down", "petrified_logs", "woodcutting"], ["rock_starstone", "Mine", "uncut_starstone", "mining"], ["fish_mirror", "Fly-cast", "raw_mirror_carp", "fishing"]]:
		t.fresh(92)
		for i: String in ["sunsteel_axe", "sunsteel_pickaxe", "fly_rod"]: Game.give(i)
		Game.give("feather", 100)
		t.gather(_obj(q[0]), q[1], q[2], q[3])
		if q[0] == "petrified_tree": t.check(Game.xp.mining > DB.xp_for(92) + 50.0, "a pickaxe helps with a tree that is a rock")
	for r: Dictionary in DB.recipes:
		if not r.out in ["star_orb", "glasswing_body", "glasswing_coif", "glasswing_chaps", "glasswing_vambraces", "starstone", "starstone_amulet", "shard_arrowtips", "glass_hammer", "shard_arrow", "mirror_carp", "glare_drops", "greater_ranging_potion_3", "greater_magic_potion_3", "lens", "glass_orb"]: continue
		t.fresh(99)
		for i: String in r["in"]: Game.give(i, r["in"][i])
		for i: String in r.tools: Game.give(i)
		var at: WorldObject = null
		if r.station != "": at = _obj("furnace" if r.station == "furnace" else "range"); t.near(at)
		Actions.produce(r, 1, at)
		t.ticks(8)
		t.check(Game.has(r.out, r.qty), "make %s" % r.out)
	t.fresh(90)
	Game.give("greater_magic_potion_3")
	Actions.drink(t.slot("greater_magic_potion_3"), DB.items["greater_magic_potion_3"])
	t.check(Game.cur("magic") == 90 + 18, "a greater spellwork draught gives 18 levels at 90")
	Game.give("glare_drops")
	Actions.item_action(t.slot("glare_drops"), "Blink-in")
	p.teleport(k.at(62, 32))
	Game.hp = 50
	t.ticks(40)
	t.check(Game.hp >= 50, "glare drops keep the glare out")
	Game.give("cloth", 4); Game.give("oak_plank", 2); Game.give("nails", 10); Game.give("hammer")
	_use(t, _obj("glass_awning_torn"), "Mend")
	t.check(k.flag("glass_awnings") == 1 and _obj("glass_awning_mended").visible and Goals.is_done("glass_m5"), "the awnings are mended")
	_use(t, _obj("glass_loot"), "Force-lock")
	t.check(Game.count("coins") >= 400 and _obj("glass_loot").depleted, "the raiders' strongbox opens")
	_use(t, _obj("glass_bedroll"), "Rest")
	t.check(Game.hp == Game.max_hp(), "a rest on the bedroll")

static func _digging(k: Pack, t: Node) -> void:
	t.fresh(90)
	Game.give("sunsteel_pickaxe")
	var o := _obj("glass_dig")
	_use(t, o, "Excavate", 4)
	t.check(not Game.player.activity.is_valid(), "no digging before the wells are mended")
	Game.quests["water"] = 100
	var x: float = Game.xp.mining
	var got := [0]
	for i in 40:
		if got[0] > 0: break
		for q in Game.world.objects: if q.id == "glass_dig" and not q.depleted: o = q; break
		_use(t, o, "Excavate", 2)
		t.until(func() -> bool:
			for s: Array in k.Digs.SETS: for r: String in s[2]: if Game.has(r): got[0] += 1
			return got[0] > 0 or not Game.player.activity.is_valid(), 400)
		Game.player.stop()
		for i2 in Game.INV_SIZE: if Game.inv[i2] != null and not Game.inv[i2].id in ["sunsteel_pickaxe"] and not String(Game.inv[i2].id).begins_with("relic_"): Game.inv[i2] = null
	t.check(got[0] > 0 and Goals.is_done("glass_e2") and Game.xp.mining > x, "a relic turns up")
	Game.inv.fill(null)
	for s: Array in k.Digs.SETS:
		for r: String in s[2]: Game.give(r)
		k.Digs.hand_in()
		t.check(k.Digs.set_done(s), "a full set: " + s[1])
	t.check(Game.owns("digger_hat") and Goals.is_done("glass_x3"), "all six sets, and the Professor's second best hat")
	Game.inv.fill(null)
	Game.give("relic_comb", 2)
	k.Digs.hand_in()
	t.check(Game.count("coins") == 3000 and not Game.has("relic_comb"), "she buys the spares")

# ---------------------------------------------------------------- The Lady Who Looked
static func _tower(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	var Tower: Script = k.Tower
	t.fresh(88)
	w.refresh_conditions()
	k.started()
	_use(t, _obj("glass_stairs_in"), "Climb-down")
	t.check(p.tile.y < MapData.SURFACE_H, "the tower is by invitation")
	Game.hud.auto_choose = 0
	_use(t, _obj("glass_telescope"), "Look-through")
	t.check(not Quest.started("oriel"), "the wells come first")
	_others(); Game.quests["gap"] = 100; Game.quests["water"] = 100
	_use(t, _obj("glass_telescope"), "Look-through")
	Game.hud.auto_choose = -1
	t.check(Quest.at("oriel", 1), "two cups")
	_use(t, _obj("glass_stairs_in"), "Climb-down", 2)
	t.check(Tower.floor_at(p.tile) == 1, "the first floor down")
	var stairs: Array = []
	for n in range(1, 9): for o in w.objects: if o.id == "glass_stairs_down" and Tower.floor_at(o.tile) == n: stairs.append(o)
	t.check(stairs.size() == 8, "eight flights of stairs")
	for n in range(1, 9):
		if n == 6: Tower.act(stairs[5], "Climb-down")
		else: _use(t, stairs[n - 1], "Climb-down", 2)
		t.check(Tower.floor_at(p.tile) == n, "floor %d is locked" % n)
		match n:
			1:
				for i: int in [2, 1, 0]: Tower._pull(i)
				t.check(not Tower.solved(1), "the notice is not read forwards")
				for i: int in Tower.ORDER: Tower._pull(i)
			2, 5, 8:
				var marks: int = "".join(k.Panels.BOARDS[n].rows).count("m")
				var ways: Array = []
				for q in 1 << marks:
					var turns: Array = []
					for i in marks: turns.append(q & (1 << i) != 0)
					if k.Panels.trace(n, turns)[1]: ways.append(turns)
				t.check(ways.size() == 1 and ways[0].count(true) > 0, "one way to turn the %d mirrors on floor %d" % [marks, n])
				_use(t, _obj("glass_light_table", "floor", n), "Use-mirrors", 2)
				t.check(is_instance_valid(k.Panels.open), "the light table opens")
				for i in marks: if ways[0][i]: k.Panels.open.turn(i)
			3:
				# Only one tin makes exactly one label true.
				var fit: Array = []
				for tea in 3: if int(tea == 0) + int(tea != 1) + int(tea != 0) == 1: fit.append(tea)
				t.check(fit == [Tower.TEA], "the labels point at one tin")
				Game.hud.auto_choose = 0; Tower._tins()
				t.check(not Tower.solved(3), "pepper")
				Game.hud.auto_choose = 1; Tower._tins()
				Game.hud.auto_choose = -1
				t.check(Game.has("glass_tea_leaves"), "tea")
			4:
				var best: Array = []
				for q in 512:
					var now: int = Tower.lamps()
					for i in 9: if q & (1 << i): now = Tower.pressed(now, i)
					if now == 511: best = range(9).filter(func(i: int) -> bool: return q & (1 << i) != 0)
				t.check(best.size() >= 3, "the lamps take %d presses" % best.size())
				for i: int in best: Tower._press(i)
			6:
				var way: Array = Tower.way()
				for i in way.size() - 1: t.check(maxi(absi(way[i].x - way[i + 1].x), absi(way[i].y - way[i + 1].y)) == 1, "the floor holds together at step %d" % i)
				p.teleport(Tower._dark(8, 16))
				t.ticks(1)
				t.check(p.tile == Tower._dark(12, 17), "there was no floor there")
				Game.auto_retaliate = false
				for q: Vector2i in way: p.place(q); t.ticks(1); t.check(p.tile == q, "the floor holds at %s" % (q - Tower._dark(8, 8)))
				Game.auto_retaliate = true
				p.place(Tower._dark(9, 7)); t.ticks(1)
			7:
				Game.flags["glass_clock"] = 2
				Tower._clock(0, "Try-door")
				t.check(not Tower.solved(7), "a wooden bird")
				Tower._clock(int(Game.flags.glass_clock), "Read-clock")
				Tower._clock(int(Game.flags.glass_clock), "Try-door")
		t.check(Tower.solved(n), "floor %d is solved" % n)
		Game.hp = Game.max_hp()
		_use(t, stairs[n - 1], "Climb-down", 2)
		t.check(Tower.floor_at(p.tile) == n + 1, "and on to floor %d" % (n + 1))
	t.check(Goals.is_done("glass_m2"), "area task: the fourth floor down")
	await t.talk("glass_oriel", {})
	t.check(Quest.at("oriel", 2) and not Game.has("glass_tea_leaves"), "Oriel takes the tea")
	Tower.act(_obj("glass_novel"), "Read"); Tower.act(_obj("glass_musicbox"), "Wind-up")
	t.check(k.flag("glass_clues") == 3, "two clues")
	await t.talk("glass_oriel", {"The sea": 1})
	t.check(Quest.at("oriel", 2), "she has seen the sea")
	await t.talk("glass_oriel", {"An ending": 1})
	t.check(Quest.at("oriel", 3), "she has never seen an ending")
	Tower.act(_obj("glass_novel"), "Read")
	t.check(Quest.at("oriel", 4) and Game.has("glass_last_page"), "the last page")
	Game.inv.fill(null)
	Tower.act(_obj("glass_novel"), "Read")
	t.check(Game.has("glass_last_page"), "it can be fetched again")
	Game.equip = _gear()
	await t.talk("glass_oriel", {})
	t.check(k.fighting() and not t.npc("glass_oriel").present(), "the lens opens")
	p.teleport(k.at(66, 90))
	t.ticks(2)
	t.check(not k.fighting(), "leaving puts it back to sleep")
	for dodge: bool in [true, false]: _fight(k, t, dodge)
	t.check(Quest.at("oriel", 5), "Oriel Vane can be beaten")
	t.ticks(14)
	p.teleport(k.Boss.spot(13, 14))
	await t.talk("glass_oriel", {})
	t.check(Quest.done("oriel") and Game.has("tally_oriel"), "she marries the gardener")

static func _gear() -> Dictionary: return {"weapon": {"id": "sunsteel_sword", "qty": 1}, "body": {"id": "sunsteel_platebody", "qty": 1}, "legs": {"id": "sunsteel_platelegs", "qty": 1}, "head": {"id": "sunsteel_helm", "qty": 1}, "shield": {"id": "sunsteel_shield", "qty": 1}}

## Somebody at level 88 in made armour, who does or does not step off the marks. Damage is added up instead of eaten away.
static func _fight(k: Pack, t: Node, dodge: bool) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	Game.quests["oriel"] = 4
	p.teleport(k.Boss.spot(14, 14))
	k.Boss.rise()
	var lost := [0]
	var clock := [0]
	Game.hp = Game.max_hp()
	t.until(func() -> bool:
		clock[0] += 1
		lost[0] += Game.max_hp() - Game.hp
		Game.hp = Game.max_hp()
		var m: Npc = k.Boss.npc
		if not is_instance_valid(m) or m.dead: return true
		var bad := {}
		for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
		if dodge and k.Boss.gaze_at >= 0:
			if not p.tile in k.Boss.safe and p.path.is_empty():
				var best: Vector2i = k.Boss.safe[0]
				for q: Vector2i in k.Boss.safe: if Vector2(q - p.tile).length() < Vector2(best - p.tile).length(): best = q
				p.walk_to(best)
			return false
		if dodge and bad.has(p.tile):
			var best := p.tile
			for z in range(-4, 5): for x in range(-4, 5):
				var q := p.tile + Vector2i(x, z)
				if not bad.has(q) and not w.is_blocked(q) and (best == p.tile or Vector2(q - p.tile).length() < Vector2(best - p.tile).length()): best = q
			if best != p.tile: p.walk_to(best)
		elif p.target == null and p.path.is_empty(): p.interact(m, "Attack")
		return false, 2400)
	print("    Oriel Vane, level 88, %s the marks: %d damage in %d seconds, looked at: %s" % ["stepping off" if dodge else "standing in", lost[0], int(clock[0] * 0.6), k.Boss.looked])
	if dodge: t.check(not k.Boss.looked and Goals.is_done("glass_x2"), "she never catches somebody who moves")
	else: t.check(k.Boss.looked, "and always catches somebody who does not")
	t.ticks(14)

# ---------------------------------------------------------------- what the quests open
static func _after(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.check(_leads(k.at(104, 97), k.at(109, 98)), "the splinters stand aside")
	Game.give("rune_essence", 20)
	var altar := _obj("rune_altar", "rune", "star")
	for x: String in ["runecraft", "magic", "agility"]: Game.xp[x] = float(DB.xp_for(90))
	_use(t, altar, "Craft-rune")
	t.check(Game.count("star_rune") == 20 and Game.xp.runecraft > DB.xp_for(90) + 270.0, "star motes")
	for s: String in ["great_gale", "great_torrent", "great_landslip", "great_wildfire"]:
		for r: String in DB.spell(s).runes: Game.give(r, 20)
		t.check(Actions.can_cast(s, true), "can cast " + s)
	Game.equip = {"weapon": {"id": "lens_staff", "qty": 1}}
	t.check(Actions.rune_free("star_rune"), "the lens staff saves star motes")
	Game.give("law_rune", 5); Game.give("earth_rune", 5); Game.give("fire_rune", 5)
	Actions.cast_self("wells_tele")
	t.ticks(8)
	t.check(w.is_in("Lantern Wells"), "Road to the Wells")
	# The run down, and the ride back up.
	_use(t, _obj("glass_stairs_in"), "Climb-down", 2)
	for n in range(1, 9):
		Game.hp = Game.max_hp()
		for o in w.objects: if o.id == "glass_stairs_down" and k.Tower.floor_at(o.tile) == n: _use(t, o, "Slide-down", 2)
	t.check(k.flag("glass_runs") == 1 and k.Tower.floor_at(p.tile) == 9, "a run from top to bottom counts once")
	_use(t, _obj("glass_lift"), "Ride", 2)
	t.check(p.tile.y < MapData.SURFACE_H, "the dumb waiter goes up")
	_use(t, _obj("glass_lift_top"), "Ride", 2)
	t.check(k.Tower.floor_at(p.tile) == 9, "and down")
	Game.hud.auto_choose = 0
	_use(t, _obj("glass_lens"), "Look-into", 2)
	Game.hud.auto_choose = -1
	t.check(k.fighting(), "the lens will fight again")
	k.Boss.dismiss()

# ---------------------------------------------------------------- The Other You
static func _other(k: Pack, t: Node) -> void:
	for pick: int in [0, 1]:
		t.fresh(88)
		_others()
		for q: String in ["gap", "water", "oriel"]: Game.quests[q] = 100
		Game.kills["chicken"] = 40
		Game.xp["magic"] = float(DB.xp_for(95))
		await t.talk("glass_helper", {"wasn't me": 1})
		t.check(Quest.at("other", 1), "Dorrit Plum liked the other one")
		for who: String in k.Other.CLUES: await t.talk(who, {})
		t.check(Quest.at("other", 2), "wrong hand, wrong arm, late laugh")
		await t.talk("glass_double_2", {}); await t.talk("glass_double_3", {})
		t.check(Quest.at("other", 2), "an actor and a scarecrow")
		await t.talk("glass_double", {"41.": 1})
		t.check(Quest.at("other", 3), "found it, but got the chickens wrong")
		var right := {}
		for q: Array in k.Other.questions(): right["%s." % q[1][0]] = 1
		right[["One a day", "somebody else"][pick]] = 1
		await t.talk("glass_double", right)
		t.check(Quest.done("other") and k.flag("glass_double") == pick + 1, "you are you")
		if pick == 1:
			t.check(Game.count("mirror_shard") == 3 and not t.npc("glass_double").present(), "it goes off to be somebody else")
			k.Other.wave()
		t.check(t.npc("glass_double").present(), "it is by the fountain")
		Game.patches["herb_1"] = {"weeds": 0, "seed": "mossleaf_seed", "at": Game.clock, "dies_at": 1}
		await t.talk("glass_double", {"farming patches": 1} if pick == 0 else {"some ore": 1})
		if pick == 0: t.check(Farming.state(Game.patches["herb_1"]) == "ready" and Farming.state(Game.patches.get("herb_2", {})) == "empty", "it has been round the patches")
		else: t.check(Game.bank_index("verdite_ore") >= 0, "it has been down a mine")
		Game.bank.clear()
		await t.talk("glass_double", {"some logs": 1})
		t.check(Game.bank.is_empty(), "once a day")
	Game.equip.clear()

## Quests from other packs that these ones also ask for, when they are in the game.
static func _others() -> void: for q: String in ["pressure", "kettle", "jarl"]: if DB.QUESTS.has(q): Game.quests[q] = 100
