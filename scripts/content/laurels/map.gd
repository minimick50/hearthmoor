extends RefCounted
## The Laurels: an island where it is always about six in the evening, and where heroes go when they have finished.
const T := MapData.T
const AT := Vector2i(286, 176)
const W := 72
const H := 64
const CAVE := "The Trophy Room"
const PARLOUR := "Grizelda's Parlour"
const GREEN := [T.GRASS, T.DARKGRASS, T.DIRT]
## The Constitutional: [where the thing is, where you come down, how, what it is]
const COURSE := [[20, 37, 20, 34, "jump", "Privet hedge", "hedge", "It's been clipped into the shape of a slightly larger hedge."], [23, 21, 23, 18, "climb", "Trellis", "la_trellis", "Roses, thorns and a surprising amount of rust."], [30, 15, 34, 15, "balance", "Washing line", "washing_line", "Somebody's good tights are on it."],
	[45, 19, 48, 19, "jump", "Low wall", "stonewall", "It was built to keep rabbits out. The rabbits have opinions about that."], [52, 27, 52, 30, "jump", "Lily pads", "stepping_stone", "They hold, if you don't stop to think."], [66, 36, 66, 39, "climb", "Potting shed", "la_shed", "Up one side, and down the other, and not through the glass."], [43, 53, 40, 53, "jump", "Occupied bench", "bench", "He's asleep. Over you go."]]
const PLINTHS := [[33, 47], [39, 47], [33, 50], [39, 50], [33, 53], [39, 53]]

static func at(x: int, z: int) -> Vector2i: return AT + Vector2i(x, z)

static func build(m: MapData) -> void:
	var p := m.plot("The Laurels", AT.x, AT.y, W, H)
	p.blob(36, 31, 33, 28, T.SAND, 0.07, -1, 3.0)
	p.blob(36, 30.5, 30.5, 25.5, T.GRASS, 0.06, -1, 3.0)
	p.blob(14, 13, 10, 8, T.ROCKY, 0.15)
	p.blob(56, 15, 12, 10, T.DARKGRASS, 0.12)
	p.hill(12, 9, 11, 9, 4.0)
	p.hill(60, 9, 12, 8, 2.4)
	p.level(16, 24, 46, 32)
	p.blob(59, 31, 5.5, 3.6, T.WATER, 0.1)
	for w: Array in [[[[36, 60], [36, 40], [36, 35]], 3], [[[14, 40], [60, 40]], 3], [[[36, 24], [36, 13]], 2], [[[36, 22], [54, 14]], 2], [[[35, 20], [19, 15]], 2], [[[14, 40], [10, 33]], 2]]: p.path(w[0], w[1], T.COBBLE)
	for z in range(56, 63): for x in range(35, 38): p.dock(x, z, 90)
	p.tint_water(59, 31, 9, "#58a88c")
	for a: Array in [[56.6, 29.8, 40], [61.8, 31.9, 210], [58.4, 32.8, 120]]: p.put("j_lily", a[0], a[1], a[2], 0.9)
	# The clubhouse, and four cottages with better chairs than beds.
	p.building(29, 26, 15, 9, [[36, 34, MapData.S]], "wall", T.DARKWOOD, "#7a4a2a")
	p.obj("bank_chest", 30, 27)
	p.obj("range", 42, 27)
	p.npc("la_steward", 34, 29, 1)
	p.npc("la_matron", 38, 30, 2)
	for a: Array in [["long_table", 36.5, 31.5, 0], ["tapestry", 36.5, 26.2, 0], ["bookshelf", 32.5, 26.6, 0], ["bookshelf", 40.5, 26.6, 0], ["la_armchair", 30.6, 32.4, 90], ["la_armchair", 42.4, 32.4, 270], ["rug", 36.5, 29.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, a[0] != "rug" and a[0] != "tapestry")
	for a: Array in [[14, 18], [24, 28], [42, 46], [52, 56]]:
		p.building(a[0], 43, 8, 7, [[a[1], 43, MapData.N]], "wall", T.WOOD, ["#8a3b2e", "#3f5a7a", "#5a7a3a", "#7a5a2a"][(a[0] - 14) / 10 % 4])
		p.put("bed", a[0] + 1.4, 47.6, 0, 1, 0, true)
		p.put("la_armchair", a[0] + 5.6, 47.4, 200, 1, 0, true)
		p.put("rug", a[0] + 4.0, 46.5, 0)
	p.obj("altar", 22, 29)
	p.obj("la_bed", 45, 37, 0)
	# Gardens
	for a: Array in [[7, 29, "allotment"], [10, 29, "allotment"], [7, 33, "herb"], [10, 35, "herb"]]: p.obj("patch", a[0], a[1], 0, {"pid": "laurels_%s_%d" % [a[2], a[0]], "kind": a[2]})
	p.obj("compost_bin", 14, 31)
	p.npc("la_loam", 13, 36, 2)
	# The mine, the grove, the pond and the harbour
	for a: Array in [[9, 10], [12, 7], [16, 8], [8, 14], [12, 13]]: p.obj("rock_gloam", a[0], a[1])
	for a: Array in [[17, 12], [14, 17]]: p.obj("rock_sunsteel", a[0], a[1])
	p.obj("furnace", 22, 11)
	p.obj("anvil", 25, 12)
	for a: Array in [[49, 9], [54, 7], [59, 9], [51, 14], [62, 13]]: p.obj("kingswood", a[0], a[1])
	for a: Array in [[57, 18], [63, 19], [49, 23], [66, 24]]: p.obj("laurel", a[0], a[1])
	p.obj("rune_altar", 38, 6, 0, {"rune": "dusk"})
	for a: Array in [[55, 28], [63, 34], [56, 34]]: _shore(m, p, "fish_doze", a[0], a[1])
	for a: Array in [[33, 61], [40, 59]]: _shore(m, p, "fish_regal", a[0], a[1])
	for i in COURSE.size(): p.obj("la_step_%d" % i, COURSE[i][0], COURSE[i][1], 1 if COURSE[i][0] != COURSE[i][2] else 0, {"step": i})
	for i in PLINTHS.size(): p.obj("la_plinth", PLINTHS[i][0], PLINTHS[i][1], 0, {"k": i})
	for a: Array in [["trap_log", 63, 41], ["trap_log", 67, 32], ["trap_log", 64, 35], ["trap_log", 67, 38], ["trap_log", 6, 40]]: p.obj(a[0], a[1], a[2])
	for a: Array in [["la_hare", 43, 14, 5], ["la_hare", 46, 25, 4], ["la_hare", 27, 20, 4], ["la_hare", 9, 44, 4], ["la_hare", 46, 17, 4], ["la_hare", 41, 11, 4], ["la_hare", 48, 21, 4],
		["la_badger", 65, 40, 4], ["la_badger", 66, 35, 4], ["la_badger", 63, 37, 4], ["la_badger", 66, 28, 4], ["la_badger", 7, 39, 4], ["la_badger", 9, 42, 4]]: p.npc(a[0], a[1], a[2], a[3])
	# People who have finished
	for a: Array in [["la_barnaby", 41, 38, 1], ["la_hesper", 38, 16, 2], ["la_nock", 58, 24, 2], ["la_mabel", 26, 38, 3], ["la_crabtree", 36, 57, 1], ["la_knight", 30, 38, 4], ["la_knight", 48, 40, 4], ["la_knight", 22, 40, 4], ["la_knight", 36, 21, 4]]: p.npc(a[0], a[1], a[2], a[3])
	for a: Array in [[42, 37, 180], [47, 36, 200], [56, 26, 120], [28, 37, 160], [64, 27, 230], [31, 57, 200], [8, 47, 140]]: p.put("la_deckchair", a[0] + 0.5, a[1] + 0.5, a[2], 1, 0, true)
	for a: Array in [[44, 36], [57, 26], [30, 56]]: p.put("la_parasol", a[0] + 0.5, a[1] + 0.5, 0, 1, 0, true)
	for a: Array in [[43, 38], [27, 37]]: p.put("la_teatable", a[0] + 0.5, a[1] + 0.5, 0, 1, 0, true)
	for a: Array in [[33, 42], [39, 42], [33, 38], [39, 38], [20, 41], [50, 41], [60, 41]]: p.put("lamp_post", a[0] + 0.5, a[1] + 0.5, 0, 1, 0, true)
	for a: Array in [[31, 35], [41, 35], [17, 42], [27, 42], [45, 42], [55, 42]]: p.put("planter", a[0] + 0.5, a[1] + 0.5, 0, 1, 0, true)
	p.dress(["flowers", "flowers", "bush", "la_roses"], 6, 24, 60, 30, 60, GREEN)
	p.dress(["fern", "mushrooms", "leaf_litter"], 44, 5, 26, 20, 26, GREEN)
	p.dress(["shells", "driftwood"], 2, 2, 68, 60, 16, [T.SAND])
	p.area("The Laurels", 0, 0, W, H, "laurels", "laurels")
	p.label("The Laurels", 36, 32)
	# Where the old enemies live. They were invited.
	var c := m.cave(CAVE, 46, 34, "laurels", "vaultdark")
	p.link("la_stairs", 5, 21, 0, c, "ladder_up", 4, 5)
	for r: Array in [[2, 3, 10, 9], [16, 2, 13, 12], [32, 3, 12, 12], [15, 19, 14, 12], [33, 20, 11, 11]]: c.rect(r[0], r[1], r[2], r[3], T.SLATE)
	for w: Array in [[[[10, 7], [17, 7]], 3], [[[27, 8], [33, 8]], 3], [[[22, 12], [22, 20]], 3], [[[38, 13], [38, 21]], 3], [[[27, 25], [34, 25]], 3]]: c.path(w[0], w[1], T.CAVE)
	for r: Array in [[18, 4, 9, 8], [17, 21, 10, 8]]: c.rect(r[0], r[1], r[2], r[3], T.CARPET)
	for a: Array in [["la_ogre", 20, 6], ["la_ogre", 25, 9], ["la_ogre", 20, 10], ["la_lich", 35, 6], ["la_lich", 41, 10], ["la_lich", 40, 5], ["la_drake", 18, 23], ["la_drake", 25, 28], ["la_drake", 19, 28]]: c.npc(a[0], a[1], a[2], 3)
	for a: Array in [[16, 2], [28, 2], [16, 13], [28, 13], [32, 3], [43, 3], [32, 14], [15, 30], [28, 30], [15, 19], [2, 11], [11, 3], [33, 30], [43, 20]]: c.put("torch", a[0] + 0.5, a[1] + 0.5, 0, 1, 0, true)
	for a: Array in [["weapon_rack", 20, 2], ["weapon_rack", 24, 2], ["ruin_head", 41, 13], ["sands_ribs", 27, 20], ["jarl_throne", 2, 8], ["bookshelf", 36, 3], ["bookshelf", 39, 3], ["plinth", 16, 7], ["plinth", 28, 5], ["ossuary", 15, 25]]: c.put(a[0], a[1] + 0.5, a[2] + 0.5, 0, 1, 0, true)
	c.obj("la_bell", 38, 25)
	c.cave_walls()
	var g := m.cave(PARLOUR, 26, 24, "laurels", "dl_hearth")
	c.link("la_door", 38, 22, 0, g, "la_door_back", 12, 21, 0, [0, 1], [0, -1])
	g.blob(13, 11, 12, 10, T.DARKWOOD, 0.05, -1, 3.0)
	g.rect(11, 19, 4, 3, T.DARKWOOD)
	g.blob(13, 10.5, 7.3, 6.3, T.CARPET, 0.0)
	for a: Array in [["ember_hearth", 13, 1], ["la_armchair", 8, 3], ["la_teatable", 10, 3], ["bookshelf", 18, 2], ["big_slippers", 20, 5], ["strongbox", 4, 7], ["strongbox", 5, 5], ["candle_ring", 22, 13]]: g.put(a[0], a[1] + 0.5, a[2] + 0.5, 180 if a[0] == "la_armchair" else 0, 1.6 if a[0] == "la_armchair" else 1.0, 0, a[0] != "candle_ring")
	for a: Array in [[2, 12], [23, 10], [6, 19], [20, 19]]: g.put("torch", a[0] + 0.5, a[1] + 0.5, 0, 1, 0, true)
	g.npc("la_grizelda", 11, 9, 0)
	g.cave_walls()

## Things of ours that stand in other places, and other people's that stood where the island is now.
static func build_late(m: MapData) -> void:
	var here := Rect2i(AT - Vector2i(3, 3), Vector2i(W + 6, H + 6))
	m.sea_rocks.assign(m.sea_rocks.filter(func(q: Array) -> bool: return not here.has_point(Vector2i(q[0], q[1]))))
	for k: String in m.decor: m.decor[k] = m.decor[k].filter(func(d: Array) -> bool: return not (k.begins_with("sea_") and here.has_point(Vector2i(int(d[0]), int(d[1])))))
	m.npc("la_mate", 72, 108, 0)

static func _shore(m: MapData, p: Plot, id: String, x: int, z: int) -> void:
	for r in 7: for j in range(-r, r + 1): for i in range(-r, r + 1):
		if maxi(absi(i), absi(j)) != r or p.g(x + i, z + j) != T.WATER or m.taken[m.idx(p.x0 + x + i, p.z0 + z + j)]: continue
		for d: Vector2i in Paths.STEPS:
			var q := Vector2i(x + i, z + j) + d
			if not p.g(q.x, q.y) in MapData.NO_WALK and not m.blocked[m.idx(p.x0 + q.x, p.z0 + q.y)]: p.obj(id, x + i, z + j); return
	push_error("no water for %s" % id)
