extends Pack
## The trades: more to do with the skills that are not fighting, and a floor to practise the ones that are.
## rows.gd holds the tables, orders.gd the jobs on the boards, grow.gd trees, birdhouses and shrines, and yard.gd the Rungs, the drill and repairs.
## What helps in the rest of the game (charms, carriers, runes of two kinds) is in scripts/core/charms.gd.
const R := preload("res://scripts/content/trades/rows.gd")
const Orders := preload("res://scripts/content/trades/orders.gd")
const Grow := preload("res://scripts/content/trades/grow.gd")
const Yard := preload("res://scripts/content/trades/yard.gd")
const T := MapData.T
const CELLAR := "The Trades Cellar"

func _init() -> void: id = "trades"

func tables() -> Dictionary: return {
	"NPCS": R.NPCS, "LOOKS": R.LOOKS, "OBJECTS": R.OBJECTS, "DIARIES": {"trades": R.DIARY},
	"TRACKS": {"trades": ["Thursday, They Said", "The Trades Cellar."]},
	"ROCKS": {"paydirt": {"level": 25, "xp": 29.0, "ore": "paydirt", "hard": 2.2, "respawn": 0, "grows": 0.022}},
	"BONES": {"tr_old_bones": 34.0},
	"TREES": {"hazel": {"level": 18, "xp": 54.0, "log": "hazel_pole", "hard": 1.75, "logs": 6, "respawn": 8}},
	"LOGS": {"hazel_pole": [18, 76.0]}, "TREE_SHADE": {"hazel": 1.05},
	"SITES": {"hazels": {"act": "chop", "what": "hazel", "at": [Hazel.SPOTS[0][0] + 1, Hazel.SPOTS[0][1] + 1], "r": 9, "low": 18, "high": 40, "cap": 2, "bank": "docks"}},
	"POTIONS": {"angler": ["fishing", "cooking"], "sneaking": ["thieving", "agility"], "workshop": ["smithing", "crafting", "fletching", "construction"], "greater_battle": ["attack", "strength", "defence", "ranged"], "greater_prayer": [], "greater_energy": []},
	"SPELLS": [{"id": "loafcraft", "name": "Loafcraft", "level": 15, "runes": {"nature_rune": 1, "earth_rune": 2, "water_rune": 2}, "xp": 25.0, "type": "item", "col": "#d8a860", "desc": "Turns all the bones in your satchel into bread."},
		{"id": "straighten", "name": "Straighten", "level": 43, "runes": {"nature_rune": 1, "air_rune": 4, "earth_rune": 4}, "xp": 52.0, "type": "item", "col": "#a87840", "desc": "Turns a log into a plank, without a sawmill or a fee."}],
	"COLLECTION": {"The Trades": Charms.LASTS.keys() + Charms.CARRIERS.keys() + Charms.OUTFIT + R.FIREWORKS.keys() + R.BOXES.keys()}}

func recipes() -> void:
	var brew := {"ticks": 2, "event": "brew", "verb": "mix"}
	DB.recipe("herblore", 17, 58.0, {"vial_water": 1, "bitterwort": 1, "kelp": 1}, "angler_potion_3", 1, "", [], brew)
	DB.recipe("herblore", 22, 64.0, {"vial_water": 1, "silverthyme": 1, "feather": 1}, "sneaking_potion_3", 1, "", [], brew)
	DB.recipe("herblore", 45, 104.0, {"vial_water": 1, "dreamcap": 1, "tr_charcoal": 1}, "workshop_potion_3", 1, "", [], brew)
	DB.recipe("herblore", 72, 172.0, {"energy_potion_3": 1, "emberroot": 1, "honey": 1}, "greater_energy_potion_3", 1, "", [], brew)
	DB.recipe("herblore", 79, 192.0, {"prayer_potion_3": 1, "frostbloom": 1, "lemon": 1}, "greater_prayer_potion_3", 1, "", [], brew)
	DB.recipe("herblore", 88, 280.0, {"greater_attack_potion_3": 1, "greater_strength_potion_3": 1, "greater_defence_potion_3": 1, "tr_old_bones": 1}, "greater_battle_potion_3", 1, "", [], brew.merged({"returns": ["vial", "vial"]}))
	# Charcoal does the work of coal.
	var melt := {"ticks": 5, "event": "smelt", "verb": "smelt", "anim": "use", "sfx": "fire"}
	DB.recipe("smithing", 30, 17.5, {"iron_ore": 1, "tr_charcoal": 2}, "steel_bar", 1, "furnace", [], melt)
	DB.recipe("smithing", 50, 30.0, {"cobalt_ore": 1, "tr_charcoal": 3}, "cobalt_bar", 1, "furnace", [], melt)
	DB.recipe("smithing", 70, 37.5, {"verdite_ore": 1, "tr_charcoal": 5}, "verdite_bar", 1, "furnace", [], melt)
	DB.recipe("smithing", 85, 50.0, {"sunsteel_ore": 1, "tr_charcoal": 6}, "sunsteel_bar", 1, "furnace", [], melt)
	var tiers := ["bronze", "iron", "steel", "cobalt", "verdite", "sunsteel"]
	for i in 6:
		DB.recipe("smithing", [3, 17, 32, 52, 72, 87][i], [12.5, 25.0, 37.5, 50.0, 62.5, 75.0][i], {tiers[i] + "_bar": 1}, "tr_%s_tips" % tiers[i], 12, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
		DB.recipe("fletching", [8, 22, 37, 52, 67, 82][i], [18.0, 36.0, 72.0, 110.0, 148.0, 190.0][i], {"tr_%s_tips" % tiers[i]: 12, "feather": 12}, "tr_%s_dart" % tiers[i], 12, "", [], {"event": "fletch", "verb": "fletch", "ticks": 2})
	var woods := ["normal", "oak", "willow", "maple", "yew", "elder"]
	for i in 6: DB.recipe("fletching", [6, 19, 32, 47, 62, 77][i], [16.0, 38.0, 76.0, 122.0, 170.0, 225.0][i], {woods[i] + "_logs": 2, "nails": 2}, "tr_house_" + woods[i], 1, "", ["hammer", "knife"], {"event": "fletch", "verb": "build"})
	DB.recipe("fletching", 89, 290.0, {"kingswood_logs": 2, "nails": 2}, "tr_house_kingswood", 1, "", ["hammer", "knife"], {"event": "fletch", "verb": "build"})
	var stones := [["sapphire", "oak", 24, 90.0], ["emerald", "willow", 34, 140.0], ["ruby", "maple", 48, 210.0], ["diamond", "yew", 63, 300.0], ["starstone", "elder", 79, 420.0]]
	for q: Array in stones: DB.recipe("fletching", q[2], q[3], {q[1] + "_logs": 2, q[0]: 1, "nature_rune": 5}, "tr_staff_" + q[0], 1, "", ["knife"], {"event": "fletch", "verb": "carve"})
	for q: Array in [["vambraces", 10, 24.0, 4], ["coif", 11, 26.0, 4], ["chaps", 13, 34.0, 8], ["body", 16, 48.0, 12]]: DB.recipe("crafting", q[1], q[2], {"leather_" + q[0]: 1, "nails": q[3]}, "tr_riveted_" + q[0], 1, "", ["hammer"], {"event": "craft", "verb": "rivet"})
	DB.recipe("fletching", 18, 14.0, {"hazel_pole": 1}, "arrow_shaft", 40, "", ["knife"], {"event": "fletch", "verb": "carve"})
	DB.recipe("crafting", 18, 96.0, {"hazel_pole": 5}, "tr_hurdle", 1, "", ["knife"], {"event": "craft", "verb": "weave"})
	DB.recipe("fletching", 22, 130.0, {"hazel_pole": 2, "bowstring": 1}, "hazel_rod", 1, "", ["knife"], {"event": "fletch", "verb": "whip"})
	DB.recipe("crafting", 26, 84.0, {"leather": 1, "cloth": 1, "mind_rune": 30, "thread": 1}, "tr_primer", 1, "", ["needle"], {"event": "craft", "verb": "bind"})
	DB.recipe("crafting", 49, 190.0, {"tr_primer": 1, "wolfhide": 1, "chaos_rune": 25, "thread": 1}, "tr_grimoire", 1, "", ["needle"], {"event": "craft", "verb": "bind"})
	var bake := {"ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook"}
	DB.recipe("cooking", 24, 112.0, {"flour": 1, "apple": 3}, "apple_pie", 1, "range", [], bake.merged({"burn": 56, "returns": ["pot"]}))
	DB.recipe("cooking", 38, 158.0, {"flour": 1, "pear": 3}, "pear_tart", 1, "range", [], bake.merged({"burn": 68, "returns": ["pot"]}))
	DB.recipe("cooking", 52, 188.0, {"quince": 3, "sugar": 1}, "quince_jelly", 1, "cook", [], bake.merged({"burn": 80, "verb": "boil"}, true))
	DB.recipe("cooking", 66, 218.0, {"flour": 1, "egg": 1, "cherries": 3}, "cherry_cake", 1, "range", [], bake.merged({"burn": 92, "returns": ["pot"]}))
	DB.recipe("cooking", 81, 258.0, {"bucket_milk": 1, "sugar": 1, "lemon": 2}, "lemon_posset", 1, "cook", [], bake.merged({"burn": 99, "verb": "whisk", "returns": ["bucket"]}, true))
	var pack_it := {"ticks": 3, "verb": "pack", "event": ""}
	DB.recipe("firemaking", 12, 30.0, {"tr_charcoal": 1, "copper_ore": 1, "arrow_shaft": 1}, "tr_popper", 1, "", [], pack_it)
	DB.recipe("firemaking", 34, 80.0, {"tr_charcoal": 2, "silver_ore": 1, "arrow_shaft": 1}, "tr_fizzer", 1, "", [], pack_it)
	DB.recipe("firemaking", 56, 165.0, {"tr_charcoal": 3, "cobalt_ore": 1, "desert_salt": 1, "arrow_shaft": 1}, "tr_comet", 1, "", [], pack_it)
	DB.recipe("firemaking", 78, 300.0, {"tr_charcoal": 4, "gold_ore": 1, "desert_salt": 2, "arrow_shaft": 1}, "tr_cathedral", 1, "", [], pack_it)
	var ench := {"ticks": 5, "verb": "enchant", "anim": "pray", "sfx": "magic"}
	DB.recipe("runecraft", 22, 190.0, {"gold_ring": 1, "fire_rune": 60, "earth_rune": 30}, "tr_ring_forge", 1, "runebench", [], ench)
	DB.recipe("runecraft", 34, 310.0, {"gold_ring": 1, "air_rune": 90, "law_rune": 2}, "tr_ring_guild", 1, "runebench", [], ench)
	DB.recipe("runecraft", 46, 480.0, {"emerald_amulet": 1, "nature_rune": 12, "water_rune": 60}, "tr_amulet_harvest", 1, "runebench", [], ench)
	DB.recipe("runecraft", 58, 690.0, {"gold_ring": 1, "ruby": 1, "chaos_rune": 25, "earth_rune": 80}, "tr_ring_magpie", 1, "runebench", [], ench)
	DB.recipe("runecraft", 70, 960.0, {"diamond_amulet": 1, "death_rune": 20, "mind_rune": 120}, "tr_amulet_hush", 1, "runebench", [], ench)

func gifts() -> Array: return R.TIMBER.keys() + R.FRUIT.keys() + ["apple", "pear", "quince", "cherries", "lemon", "tr_charcoal", "paydirt", "tr_old_bones"] + Charms.PAIRS.keys() + Charms.CARRIERS.keys() + Charms.OUTFIT + R.BOXES.keys() + _doses()
func _doses() -> Array:
	var out: Array = []
	for q: String in ["angler", "sneaking", "workshop", "greater_energy", "greater_prayer", "greater_battle"]: for d in 2: out.append("%s_potion_%d" % [q, d + 1])
	return out

# ---------------------------------------------------------------- the Cellar
func build(m: MapData) -> void:
	var p := m.cave(CELLAR, 56, 40, "trades", "dl_hearth")
	for w: Array in [[[[15, 11], [24, 11]], 3], [[[34, 11], [42, 11]], 3], [[[28, 14], [28, 26]], 3]]: p.path(w[0], w[1], T.COBBLE)
	p.rect(19, 4, 19, 13, T.STONE)
	p.rect(21, 6, 15, 9, T.WOOD)
	p.rect(26, 8, 5, 5, T.CARPET)
	# The Rungs, the drill floor and the workshop.
	p.rect(2, 3, 14, 16, T.WOOD)
	p.rect(41, 4, 13, 12, T.SAND)
	p.rect(14, 23, 30, 13, T.COBBLE)
	p.rect(16, 25, 26, 9, T.WOOD)
	for k in 9: p.obj("tr_post", 4 + (k % 3) * 5, 5 + (k / 3) * 6, 0, {"k": k})
	for a: Array in [[6, 8, 0], [11, 8, 90], [6, 14, 90], [11, 14, 0], [9, 11, 0]]: p.put("hurdle", a[0] + 0.5, a[1] + 0.5, a[2], 1, 0, true)
	for k in 5: p.obj("tr_drill_%d" % k, 43 + k * 2 + (1 if k > 2 else 0), 7 if k in [1, 2, 3] else 9)
	p.npc("tr_serjeant", 47, 13, 0)
	p.npc("tr_bettany", 28, 6, 1)
	p.npc("tr_hob", 34, 9, 2)
	p.obj("tr_board", 23, 5)
	p.obj("bank_chest", 32, 5)
	p.obj("tr_bench", 21, 12, 0)
	m.obj("ladder_up", p.x0 + 36, p.z0 + 14, 0, {"to": [0, 0]})
	for a: Array in [["furnace", 17, 25], ["anvil", 21, 26], ["anvil", 23, 26], ["sawmill", 31, 26], ["loom", 35, 26], ["spinning_wheel", 38, 26], ["range", 40, 26], ["tanning_rack", 18, 32], ["well", 40, 32]]: p.obj(a[0], a[1], a[2])
	for a: Array in [["bookshelf", 26, 4], ["bookshelf", 30, 4], ["barrel_group", 37, 5], ["crate_stack", 19, 16], ["lumber_pile", 34, 33], ["lumber_pile", 28, 34], ["workbench", 24, 33], ["weapon_rack", 53, 5], ["archery_target", 53, 14], ["haybale", 42, 15], ["barrel", 15, 23], ["crate", 43, 35], ["crate_stack", 14, 35]]: p.put(a[0], a[1] + 0.5, a[2] + 0.5, 0, 1, 0, true)
	for a: Array in [[19, 4], [37, 16], [19, 10], [37, 11], [2, 3], [2, 18], [15, 3], [15, 18], [6, 3], [11, 3], [2, 8], [2, 13], [15, 14], [6, 18], [11, 18], [41, 4], [53, 10], [14, 29], [43, 29], [22, 35], [36, 35]]: p.put("torch", a[0] + 0.5, a[1] + 0.5, 0, 1, 0, true)
	for a: Array in [["rug", 28.5, 10.5], ["table", 24.5, 10.5], ["table", 33.0, 12.5]]: p.put(a[0], a[1], a[2], 0, 1, 0, a[0] != "rug")
	p.cave_walls("cavewall", 1.0, 1.2)

func build_late(m: MapData) -> void:
	Hazel.plant(m)
	var clear: Callable = preload("res://scripts/content/vale/rows.gd").clear
	var c: Array = m.plots[CELLAR]
	var d: Vector2i = clear.call(m, 57, 60)
	m.obj("tr_door", d.x, d.y, 0, {"to": [c[0] + 35, c[1] + 14]})
	for o: Dictionary in m.objects: if o.id == "ladder_up" and o.x == int(c[0]) + 36 and o.z == int(c[1]) + 14: o.to = [d.x, d.y + 1]
	m.icons.append(["shop", d.x, d.y])
	var put := func(what: String, x: int, z: int, data: Dictionary, wide := false) -> void:
		var at: Vector2i = clear.call(m, x, z)
		# Things two tiles wide need their other half to be free as well.
		for i in 30:
			if not wide or _room(m, at): break
			at = clear.call(m, x + [3, -3, 0, 0, 5, -5, 3, -3][i % 8] + i / 8 * 2, z + [0, 0, 3, -3, 2, -2, 5, -5][i % 8] + i / 8 * 2)
		m.obj(what, at.x, at.y, 0, data)
		if wide: for j in 2: for i in 2: m.taken[m.idx(at.x + i, at.y + j)] = 1
	for i in R.BOARDS.size(): put.call("tr_board", R.BOARDS[i][1], R.BOARDS[i][2], {"k": i}, true)
	for i in R.PLOTS.size(): put.call("tr_plot_" + R.PLOTS[i][0], R.PLOTS[i][1], R.PLOTS[i][2], {"k": i}, true)
	for i in R.PERCHES.size(): put.call("tr_perch", R.PERCHES[i][0], R.PERCHES[i][1], {"k": i})
	for i in R.SHRINES.size(): put.call("tr_shrine", R.SHRINES[i][0], R.SHRINES[i][1], {"k": i})
	for i in R.CLAMPS.size(): put.call("tr_clamp", R.CLAMPS[i][0], R.CLAMPS[i][1], {"k": i}, true)
	for i in R.TOWNS.size(): for k in 3: put.call("tr_mend", R.TOWNS[i][1][k][0], R.TOWNS[i][1][k][1], {"town": i, "k": k})
	for q: Array in R.SEAMS:
		for k in 4: put.call("rock_paydirt", q[0] + (k % 2) * 3, q[1] + k / 2 * 3, {})
		put.call("tr_trough", q[0] - 3, q[1] + 1, {})
	put.call("tr_anglers", 73, 105, {})

func _room(m: MapData, at: Vector2i) -> bool:
	for j in range(-1, 3): for i in range(-1, 3):
		var u := m.idx(at.x + i, at.y + j)
		if m.taken[u] or m.blocked[u] or m.walls[u] or m.g(at.x + i, at.y + j) in MapData.NO_WALK: return false
	return true

func started() -> void:
	Yard.stop()
	_clamp.clear()
	# Logs that were still burning when the game was closed are put back in the bank.
	for k in R.CLAMPS.size():
		var was: Array = Game.flags.get("tr_clamp_%d" % k, [])
		if was.size() == 2: Game.bank_add(was[0], int(was[1]))
		Game.flags.erase("tr_clamp_%d" % k)
	_fresh = true
	for o in Game.world.objects: _look(o)

## Shows an object as it should be: grown, tended, broken or full.
func _look(o: WorldObject) -> void:
	match o.id:
		"tr_plot_timber", "tr_plot_fruit": Grow.refresh(o)
		"tr_perch": Grow.refresh_perch(o)
		"tr_shrine": Grow.refresh_shrine(o)
		"tr_mend": Yard.refresh(o)
		"tr_clamp": o.set_model({"": "tr_clamp", "burning": "tr_clamp_lit", "done": "tr_clamp_done"}[_clamp.get(int(o.data.k), {}).get("st", "")])

var _fresh := true
var _mine: Array = []
func tick() -> void:
	if _fresh:
		_fresh = false
		_mine = Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id in ["tr_plot_timber", "tr_plot_fruit", "tr_perch", "tr_shrine"])
	Yard.tick(Yard.playing() and Game.world.map.zone_at(Game.player.tile).get("name", "") == CELLAR)
	_smoulder()
	if Game.ticks % 10 == 0: for o: WorldObject in _mine: if is_instance_valid(o): _look(o)

# ---------------------------------------------------------------- what is clicked
func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"campfire", "fire":
			if opt != "Stoke": return false
			_stoke(o)
		"rune_altar":
			if opt != "Combine": return false
			_combine(o)
		"tr_board": match_board(opt)
		"tr_plot_timber", "tr_plot_fruit": Grow.act(o, opt)
		"tr_perch": Grow.act_perch(o, opt)
		"tr_shrine":
			if opt == "Tend": Grow.tend(o)
			else: Game.say("It's for whoever goes past. %s" % ("The candle is lit." if Grow.tended(int(o.data.k)) else "It could do with a candle, or honey, or fruit."))
		"tr_mend":
			if opt == "Mend": Yard.mend(o)
			else: Game.say("It'll do for now. Hob, in the Trades Cellar, knows what needs mending.")
		"tr_clamp": _burn(o, opt)
		"tr_trough": _wash(o)
		"tr_bench": _bench(o)
		"tr_post": Yard.touch(o) if opt == "Touch" else Game.say("Your best is %d in a row." % int(Game.flags.get("tr_best_rungs", 0)))
		"tr_anglers": fish_window()
		_:
			if not o.id.begins_with("tr_drill_"): return false
			Yard.touch(o)
	return true

func match_board(opt: String) -> void:
	match opt:
		"Orders": Orders.open()
		"Trade": Orders.shop()
		_: Game.say("%d orders finished, %d chits. %s" % [Orders.done(), Orders.chits(), "You have one on: %s, %d to go." % [Orders.words(Orders.now()), Orders.now().left] if not Orders.now().is_empty() else "You have nothing on."])

func npc_act(n: Npc, opt: String) -> bool:
	match [n.id, opt]:
		["tr_bettany", "Orders"]: Orders.open()
		["tr_bettany", "Trade"]: Orders.shop()
		["tr_hob", "Job"]: _job()
		["tr_serjeant", "Drill"]: Yard.start("drill")
		_: return false
	return true

func _job() -> void:
	var j := Yard.job()
	if j.is_empty(): Yard.new_job(); return
	Game.hud.choose("Three things in %s, %d still to mend. Each wants %s and 4 nails." % [R.TOWNS[int(j.town)][0], j.left.size(), Count.items(j.wood, int(j.n))], ["I'm on my way.", "Give me a different one."], func(i: int) -> void: if i == 1: Yard.new_job())

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if not e is WorldObject: return false
	var o := e as WorldObject
	match o.id:
		"campfire", "fire":
			if not DB.LOGS.has(item): return false
			_stoke(o, item)
		"tr_plot_timber", "tr_plot_fruit":
			if not Grow.kinds(o).has(item): Game.say("That won't grow here."); return true
			Grow.plant(o, item)
		"tr_perch": if R.HOUSES.has(item): Grow.hang(o, item)
		"tr_shrine": Grow.tend(o)
		"tr_mend": Yard.mend(o)
		"tr_clamp": _burn(o, "Load")
		"tr_trough": _wash(o)
		"tr_bench": _bench(o)
		"rune_altar":
			if not item in ["air_rune", "water_rune", "earth_rune", "fire_rune"]: return false
			_combine(o)
		_: return false
	return true

# ---------------------------------------------------------------- fire
## Feeding a fire that is already lit. It earns a little less than lighting each log, and you can sit down.
func _stoke(o: WorldObject, item := "") -> void:
	var pick := func() -> String:
		if item != "" and Game.has(item) and Game.lvl("firemaking") >= int(DB.LOGS[item][0]): return item
		for s: Variant in Game.inv: if s != null and DB.LOGS.has(s.id) and Game.lvl("firemaking") >= int(DB.LOGS[s.id][0]): return s.id
		return ""
	if pick.call() == "": Game.say("You need some logs you know how to burn."); return
	var p: Player = Game.player
	p.face_target = o
	Game.say("You settle down and feed the fire.")
	p.start("bend", 5, func() -> bool:
		var l: String = pick.call()
		if l == "" or not is_instance_valid(o) or o.is_queued_for_deletion(): Game.say("That was the last of it." if l == "" else "The fire has gone out."); return false
		Game.remove_item(l)
		if o.id == "fire": o.life += 30
		Game.add_xp("firemaking", float(DB.LOGS[l][1]) * 0.9)
		Game.energy = minf(100.0, Game.energy + 2.0)
		Game.note("light", l)
		Game.event("light")
		Sfx.play("fire", 0.5)
		return true)

## Charcoal: load the clamp, light it, and damp it down when it flares. {k: {st, end, logs, kind, flare}}
var _clamp: Dictionary = {}
func _burn(o: WorldObject, opt: String) -> void:
	var k := int(o.data.k)
	var c: Dictionary = _clamp.get(k, {})
	match opt:
		"Load":
			var l: Array = DB.LOGS.keys().filter(func(q: String) -> bool: return Game.has(q) and Game.lvl("firemaking") >= maxi(10, int(DB.LOGS[q][0])))
			if not Actions.need("firemaking", 10, "burn charcoal"): return
			if l.is_empty(): Game.say("You need some logs you know how to burn."); return
			if not Game.has("tinderbox"): Game.say("You need a tinderbox."); return
			Game.hud.pick("Burn which logs? (up to %d)" % R.CLAMP_HOLDS, l.map(func(q: String) -> String: return "%s (%d)" % [DB.item_name(q), Game.count(q)]), func(i: int) -> void: load_clamp(o, l[i]))
		"Damp-down":
			if c.get("flare", 0) == 0: Game.say("It's behaving itself. Leave it."); return
			c.flare = 0
			Game.add_xp("firemaking", 5.0 + Game.lvl("firemaking") * 0.6)
			Game.player.play("bend", 0.5)
			Sfx.play("rake", 0.5)
			Game.say("You throw wet earth on it. It sulks.")
			_opts(o, ["Look-at"])
		"Rake-out":
			var n := int(c.logs)
			var each := float(DB.LOGS[c.kind][1])
			var got := maxi(1, roundi(n * (0.7 + int(DB.LOGS[c.kind][0]) / 75.0)))
			Game.give("tr_charcoal", got)
			Game.add_xp("firemaking", n * each * 1.05)
			Game.say("You rake out %d charcoal." % got)
			Sfx.play("rake")
			Game.note("charcoal", c.kind, got)
			_clamp.erase(k)
			Game.flags.erase("tr_clamp_%d" % k)
			_opts(o, ["Load", "Look-at"])
			_look(o)
		_: Game.say("It wants up to %d logs, and somebody to sit with it." % R.CLAMP_HOLDS if c.is_empty() else ("%d logs in it. It needs about %d more seconds." % [c.logs, maxi(0, roundi((int(c.end) - Game.ticks) * DB.TICK))] if c.st == "burning" else "It's ready to rake out."))

func load_clamp(o: WorldObject, kind: String) -> void:
	if _clamp.has(int(o.data.k)): return
	var n := mini(R.CLAMP_HOLDS, Game.count(kind))
	if n <= 0: return
	Game.remove_item(kind, n)
	_clamp[int(o.data.k)] = {"st": "burning", "end": Game.ticks + 30 + n * 4, "logs": n, "kind": kind, "flare": 0, "next": Game.ticks + randi_range(18, 30), "o": o}
	Game.flags["tr_clamp_%d" % int(o.data.k)] = [kind, n]
	for i in n: Game.note("light", kind)
	Game.say("You stack %d logs, cover them and light the middle. Stay close: it'll flare, and need damping down." % n)
	Sfx.play("fire")
	_opts(o, ["Look-at"])
	_look(o)

func _opts(o: WorldObject, l: Array) -> void: o.def.options = l

func _smoulder() -> void:
	for k: int in _clamp:
		var c: Dictionary = _clamp[k]
		var o: WorldObject = c.o
		if c.st != "burning": continue
		if Game.ticks >= int(c.end):
			c.st = "done"
			_opts(o, ["Rake-out"])
			_look(o)
			Game.say("The clamp has gone cold. It's ready to rake out.")
		elif c.flare > 0:
			if Game.ticks < int(c.flare): continue
			var lost := maxi(1, int(c.logs) / 6)
			c.logs = maxi(1, int(c.logs) - lost)
			c.flare = 0
			_opts(o, ["Look-at"])
			Game.say("The clamp flares up, and %d logs are gone." % lost)
		elif Game.ticks >= int(c.next) and int(c.end) - Game.ticks > 12:
			c.flare = Game.ticks + 14
			c.next = Game.ticks + randi_range(24, 36)
			_opts(o, ["Damp-down", "Look-at"])
			if Game.player.tile.distance_to(o.tile) < 20: Game.say("The clamp is flaring! Damp it down.", Color("#c04010")); Game.world.burst(o.position + Vector3(0, 1.4, 0), Color("#ff8030"), 14)

# ---------------------------------------------------------------- runes, mud and tins
func _combine(o: WorldObject) -> void:
	var here: String = String(o.data.rune) + "_rune"
	var l: Array = Charms.PAIRS.keys().filter(func(q: String) -> bool: return here in Charms.PAIRS[q])
	if l.is_empty(): Game.say("Only air, water, earth and fire will share a stone."); return
	Game.hud.pick("Join it to what? You need the other mote, and motestone.", l.map(func(q: String) -> String: return "%s (level %d)" % [DB.item_name(q), _pair_level(q)]), func(i: int) -> void: join(here, l[i]))

static func _pair_level(q: String) -> int: return 6 + Charms.PAIRS.keys().find(q) * 4
func join(here: String, q: String) -> int:
	if not Actions.need("runecraft", _pair_level(q), "make those"): return 0
	var other: String = Charms.PAIRS[q][0] if Charms.PAIRS[q][1] == here else Charms.PAIRS[q][1]
	var n := mini(Game.count("rune_essence"), Game.count(other))
	if n == 0: Game.say("You need raw motestone, and as many %ss." % Count.thing(other)); return 0
	Game.remove_item("rune_essence", n)
	Game.remove_item(other, n)
	var made := int(n * (1 + Game.lvl("runecraft") / 45) * Knacks.more("runecraft"))
	Game.give(q, made)
	Game.add_xp("runecraft", n * (8.0 + Charms.PAIRS.keys().find(q) * 0.7))
	Game.note("rune", q, made)
	Game.player.play("pray", 1.0)
	Sfx.play("magic")
	Game.say("%d %ss. Each will do the work of either, or of both at once." % [made, Count.thing(q)])
	return made

func _bench(o: WorldObject) -> void:
	var l: Array[Dictionary] = []
	for r in DB.recipes_for_station("runebench"): l.append(r)
	Game.hud.open_make(l, o)

func _wash(o: WorldObject) -> void:
	if not Game.has("paydirt") and Charms.inside("tr_barrow").get("paydirt", 0) == 0: Game.say("You have no lucky dirt to wash. The seam is over there."); return
	Game.player.face_target = o
	Game.player.start("bend", 2, func() -> bool:
		var d := Charms.inside("tr_barrow")
		if int(d.get("paydirt", 0)) > 0:
			d.paydirt = int(d.paydirt) - 1
			if d.paydirt <= 0: d.erase("paydirt")
		elif not Game.remove_item("paydirt"): Game.say("That's all of it."); return false
		wash_one()
		Sfx.play("splash", 0.4)
		return true)

func wash_one() -> String:
	var lv := Game.lvl("mining")
	var l: Array = R.WASH.filter(func(q: Array) -> bool: return lv >= int(q[0]))
	# The better you are, the more the good ones count.
	var sum := 0.0
	for q: Array in l: sum += float(q[2]) * (1.0 + maxf(0.0, lv - int(q[0])) / 60.0)
	var k := randf() * sum
	var ore: String = l[0][1]
	for q: Array in l:
		k -= float(q[2]) * (1.0 + maxf(0.0, lv - int(q[0])) / 60.0)
		if k <= 0.0: ore = q[1]; break
	Game.give(ore)
	Game.add_xp("mining", 6.0 + lv * 0.12)
	Game.say("Out of the mud: %s." % Count.thing(ore))
	return ore

func item_options(item: String) -> Array:
	if R.BOXES.has(item): return ["Pick-lock"]
	if R.FIREWORKS.has(item): return ["Launch"]
	if item == "grave_dust": return ["Scatter"]
	if item == "tr_ring_guild": return ["Rub"]
	if Charms.CARRIERS.has(item): return ["Look-in", "Empty-into-bag"]
	return []

func item_act(item: String, slot: int, opt: String) -> bool:
	var p: Player = Game.player
	match opt:
		"Pick-lock":
			if not R.BOXES.has(item): return false
			_pick(item)
		"Launch":
			if not R.FIREWORKS.has(item): return false
			var f: Array = R.FIREWORKS[item]
			if p.busy > 0 or not Actions.need("firemaking", f[0], "light that and stand back"): return true
			Game.remove_at(slot)
			p.stop()
			p.busy = 3
			p.play("bend", 0.8)
			Game.add_xp("firemaking", float(f[1]))
			Game.note("launch", item)
			Sfx.play("fire")
			for i in (f[2] as Array).size() * 2: Game.world.later(3 + i, func() -> void:
				Sfx.play("arrow", 0.6)
				Game.world.burst(p.position + Vector3(randf_range(-2, 2), 4.5 + randf(), randf_range(-3, 0)), Color(f[2][i % (f[2] as Array).size()]), 30))
			Game.say("It goes up, and everybody within a mile says ooh.")
		"Scatter":
			if p.busy > 0: return true
			Game.remove_at(slot)
			p.stop()
			p.busy = 1
			p.play("use", 0.6)
			Game.add_xp("prayer", 14.0)
			Game.note("bury", "grave_dust")
			Game.say("You let the wind have it.")
		"Rub": _rub()
		"Look-in":
			var d := Charms.inside(item)
			var l: Array = d.keys().map(func(i: String) -> String: return Count.items(i, int(d[i])))
			Game.say("It's empty. It takes %s, as you gather them." % Charms.CARRIERS[item] if l.is_empty() else "%d of %d: %s." % [Charms.full(item), Charms.HOLDS, ", ".join(l)])
		"Empty-into-bag": Charms.empty(item)
		_: return false
	return true

func _pick(item: String) -> void:
	var b: Array = R.BOXES[item]
	if not Actions.need("thieving", b[0], "pick this lock"): return
	Game.player.stop()
	Game.say("You put your ear to it, and start.")
	Game.player.start("craft", 3, func() -> bool:
		if not Game.has(item): return false
		if randf() > clampf(0.3 + (Game.cur("thieving") - int(b[0])) * 0.01, 0.1, 0.9): return true
		Game.remove_item(item)
		open_box(item)
		return Game.has(item))

func open_box(item: String) -> void:
	var b: Array = R.BOXES[item]
	Game.add_xp("thieving", float(b[1]))
	Game.give("coins", randi_range(int(b[2]) / 3, int(b[2])))
	var sum := 0
	for q: Array in b[3]: sum += int(q[3])
	for i in 2:
		var k := randi_range(1, sum)
		for q: Array in b[3]:
			k -= int(q[3])
			if k <= 0: Game.give(q[0], randi_range(q[1], q[2])); break
	Game.say("Click. You're in.", Color("#7f0000"))
	Sfx.play("coins")
	Game.note("box", item)

func _rub() -> void:
	var p: Player = Game.player
	if Charms.left("tr_ring_guild") <= 0 or p.busy > 0: return
	if p.under_attack_by != null: Game.say("Not while somebody is hitting you."); return
	var l: Array = range(R.BOARDS.size()).filter(func(i: int) -> bool: return i == 0 or Yard.visited(R.BOARDS[i][0]))
	Game.hud.pick("Which orders board? (%d left in the ring)" % Charms.left("tr_ring_guild"), l.map(func(i: int) -> String: return R.BOARDS[i][0]), func(i: int) -> void:
		var o: WorldObject = null
		for q: WorldObject in Game.world.of("tr_board"): if int(q.data.get("k", -1)) == l[i]: o = q
		if o == null: return
		var worn := Charms.worn("tr_ring_guild")
		if worn: Charms.use("tr_ring_guild")
		else:
			var n := Charms.left("tr_ring_guild") - 1
			if n > 0: Game.flags["charm_tr_ring_guild"] = n
			else: Game.flags.erase("charm_tr_ring_guild"); Game.remove_item("tr_ring_guild"); Game.say("The ring crumbles.")
		Sfx.play("teleport")
		Actions.travel_fade(o.tile + Vector2i(0, 1), "You're standing in front of the board."))

# ---------------------------------------------------------------- things that turn up while you work
const FINDERS := {"chop": 170, "mine": 170, "fish": 130, "steal": 90, "hunt": 40}
func noted(kind: String, what: String, n: int) -> void:
	Orders.noted(kind, what, n)
	if kind == "make" and Charms.LASTS.has(what): Game.note("charm", what)
	if not FINDERS.has(kind) or (kind == "fish" and not DB.items.has(what)): return
	if kind == "fish": _weigh(what)
	var skill: String = {"chop": "woodcutting", "mine": "mining", "fish": "fishing", "steal": "thieving", "hunt": "hunter"}[kind]
	if randi_range(1, FINDERS[kind]) == 1:
		var lv := Game.lvl(skill)
		var box := "tr_box_%d" % (0 if lv < 25 else (1 if lv < 50 else (2 if lv < 75 else 3)))
		Game.give(box)
		Game.say("You find %s. Somebody hid it well, and then forgot." % Count.thing(box), Color("#7f0000"))
	if kind != "steal" and Charms.worn("tr_ring_magpie") and randf() < 0.05 and Charms.use("tr_ring_magpie"):
		Game.give("uncut_" + String(["sapphire", "sapphire", "emerald", "emerald", "ruby", "diamond"].pick_random()))
		Game.say("Your ring tugs at your finger. Something shiny.")

func _weigh(what: String) -> void:
	if randi_range(1, 30) != 1: return
	var usual := float(R.WEIGHTS.get(what, 40 + int(DB.items[what].value) * 2))
	var lb := roundi(usual * randf_range(1.1, 1.6) * (1.6 if randf() < 0.1 else 1.0))
	var best: Dictionary = Game.flags.get("tr_fish", {})
	var name := DB.item_name(what).replace("Raw ", "").to_lower()
	var xp := 0.0
	for f: String in DB.FISHING: for c: Array in DB.FISHING[f]["catch"]: if c[0] == what: xp = float(c[2])
	Game.add_xp("fishing", xp * 3.0)
	if lb > int(best.get(what, 0)):
		var first := not best.has(what)
		best[what] = lb
		Game.flags["tr_fish"] = best
		Orders.pay(2 if first else 1)
		Game.say("A whopper! This %s weighs %s, your heaviest yet. The anglers' board sends %s." % [name, pounds(lb), "two chits" if first else "a chit"], Color("#7f0000"))
		Game.note("whopper", what)
	else: Game.say("A big one: a %s of %s. Your best is %s." % [name, pounds(lb), pounds(int(best[what]))])

static func pounds(t: int) -> String: return "%d.%d lb" % [t / 10, t % 10] if t < 1000 else "%s lb" % Ui.commas(t / 10)

func fish_window() -> void:
	Game.hud.close_windows()
	var win: Panel = Game.hud.windows.open("anglers", "Whoppers", Vector2(420, 440), "parchment")
	Ui.label(win, "About one catch in thirty is worth weighing.", Vector2(0, 42), Color("#000080"), 17, 420, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(win, Rect2(14, 70, 392, 356))
	v.add_theme_constant_override("separation", 0)
	var best: Dictionary = Game.flags.get("tr_fish", {})
	for f: String in Charms._fish():
		var row := Control.new()
		row.custom_minimum_size.y = 34
		v.add_child(row)
		Ui.icon(row, DB.icon(f), Vector2(8, 0), 34).modulate = Color.WHITE if best.has(f) else Color(0.25, 0.25, 0.25)
		Ui.label(row, DB.item_name(f).replace("Raw ", "").capitalize(), Vector2(54, 7), Color.BLACK if best.has(f) else Color("#6a5a40"), 18)
		Ui.label(row, pounds(int(best[f])) if best.has(f) else "-", Vector2(270, 7), Color("#005f00"), 18)

## What Martha says to somebody who's new to the Cellar.
func greet(t: Talk) -> void:
	if Game.flags.has("tr_met"): return
	Game.flags["tr_met"] = true
	await t.npc("Welcome to the Cellar. Every trade in town meets down here, because it's the only room that none of them could agree to leave.")
	await t.npc("The board has orders. Do what it says, anywhere you like, and you're paid on the spot in experience, coins and chits. I swap chits for things. Every fifth order pays three times.")

# ---------------------------------------------------------------- people
func talk(t: Talk, who: String, _opt: String) -> bool:
	match who:
		"tr_bettany":
			await greet(t)
			match await t.ask(["What have you got for me to do?", "What do you swap chits for?", "What should I be training?", "Who else is down here?", "Goodbye."]):
				0: t.leave(); Orders.open()
				1: t.leave(); Orders.shop()
				2: await _advise(t)
				3:
					await t.npc("Hob mends things all over the place, and pays people to do it for him. The Serjeant runs the drill floor.")
					await t.npc("The posts on the left are the Rungs: touch the one that lights. The bench is for putting motes into jewellery. The rest is workshop.")
		"tr_hob":
			await t.npc("Everything's broken, everywhere, all the time. It's wonderful. There's three things wants doing in every town, if you've planks and nails.")
			if await t.ask(["Give me a job.", "Another time."]) == 0: t.leave(); _job()
		"tr_serjeant":
			await t.npc("YOU! YES, YOU! FIVE THINGS TO HIT! I SHOUT, YOU HIT! EACH ONE'S GOOD FOR SOMETHING DIFFERENT!")
			if await t.ask(["Yes, Serjeant!", "I've left something in the oven."]) == 0: t.leave(); Yard.start("drill")
		_: return false
	return true

## Martha looks at your lowest skills and says what to do about one of them.
func _advise(t: Talk) -> void:
	var l: Array = DB.SKILLS.duplicate()
	l.sort_custom(func(a: String, b: String) -> bool: return float(Game.xp[a]) < float(Game.xp[b]))
	for s: String in l.slice(0, 2):
		var ways: Array = R.WAYS[s].filter(func(q: Array) -> bool: return int(q[0]) <= Game.lvl(s))
		ways.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
		var q: Array = ways[0] if not ways.is_empty() else R.WAYS[s][0]
		await t.npc("Your %s is only %d. You could try this: %s (%s)." % [DB.skill_name(s), Game.lvl(s), String(q[1]).to_lower(), q[2]])
	await t.npc("It's all written down, mind. Click any skill on the page of what you know, then press Where to train.")

func shots(t: Node) -> void: await load("res://scripts/content/trades/shots.gd").run(t, self)
func test(t: Node) -> void: await load("res://scripts/content/trades/checks.gd").run(t, self)
