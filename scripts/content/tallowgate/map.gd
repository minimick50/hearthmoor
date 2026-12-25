extends RefCounted
## The land of the Low Road and Tallowgate. Places here are counted from the corner of each plot.
const T := MapData.T
const ROAD_AT := Vector2i(14, 114)
const CITY_AT := Vector2i(40, 156)
const WAY := [[14, 0], [10, 13], [20, 23], [31, 29], [38, 43]]
const ROCK := Vector2i(20, 23)
## The lamps of Chandlers' Row, and the 24 lamps of the evening round.
const ROW := {"A": [31, 68], "B": [42, 68], "C": [50, 68], "D": [31, 77], "E": [42, 77], "F": [50, 77]}
const LAMPS := [[18, 47], [18, 53], [28, 46], [28, 52], [36, 45], [36, 51], [46, 44], [46, 51], [61, 44], [61, 50], [76, 43], [76, 49], [82, 49], [91, 43], [92, 49], [50, 55], [50, 61], [55, 59], [55, 68], [55, 78], [30, 24], [55, 24], [30, 41], [55, 41]]
const RING := Rect2i(74, 58, 18, 16)

## Every tile of the causeway, with how far along it is.
static func road() -> Dictionary:
	var out := {}
	for i in WAY.size() - 1:
		for k in 41:
			var c := Vector2(WAY[i][0], WAY[i][1]).lerp(Vector2(WAY[i + 1][0], WAY[i + 1][1]), k / 40.0)
			for z in range(-2, 3): for x in range(-2, 3):
				var t := Vector2i(int(c.x) + x, int(c.y) + z)
				if not out.has(t): out[t] = i + k / 40.0
	return out

static func build(m: MapData) -> void:
	_road(m)
	_city(m)

static func _road(m: MapData) -> void:
	var p := m.plot("The Low Road", ROAD_AT.x, ROAD_AT.y, 62, 42)
	for t: Vector2i in road(): p.rect(t.x, t.y, 1, 1, T.SAND)
	p.blob(20, 23, 6, 5, T.ROCKY, 0.1)
	p.hill(20.5, 23.5, 10, 9, 2.2)
	p.path([[14, 0], [10, 13], [20, 23], [31, 29], [38, 43]], 1, T.GRAVEL)
	p.put("chair", 21.5, 21.5, 150, 1, 0, true)
	p.put("boulder", 16.5, 25.5, 20, 1, 0, true)
	p.put("boulder", 24.5, 24.5, 80, 0.7, 0, true)
	p.npc("hale", 21, 23, 0)
	p.obj("tide_bell", 13, 3, 0)
	p.obj("tide_bell", 18, 21, 0)
	p.obj("tide_bell", 40, 41, 0)
	p.dress(["shells", "driftwood", "pebbles"], 6, 0, 36, 42, 40, [T.SAND])
	p.label("The Low Road", 22, 18)
	p.area("The Low Road", 0, 0, 62, 42, "wilds", "sea")

static func _city(m: MapData) -> void:
	var p := m.plot("Tallowgate", CITY_AT.x, CITY_AT.y, 112, 96)
	p.blob(56, 50, 57, 49, T.SAND, 0.04, -1, 7.0)
	p.blob(56, 51, 55, 47, T.GRASS, 0.04, -1, 7.0)
	p.rect(6, 0, 12, 6, T.SAND)
	p.hill(6, 34, 9, 12, 3.0)
	p.hill(104, 78, 10, 14, 4.0)
	p.path([[12, 0], [20, 7], [36, 10], [40, 16], [42, 26]], 3, T.COBBLE)
	p.rect(30, 24, 26, 18, T.COBBLE)
	p.path([[3, 52], [14, 51], [30, 48], [52, 47], [94, 46], [108, 46]], 3, T.COBBLE)
	p.path([[52, 40], [53, 80], [52, 92]], 3, T.COBBLE)
	p.path([[56, 32], [76, 24]], 2, T.COBBLE)
	p.path([[88, 46], [88, 34], [84, 31]], 2, T.COBBLE)
	for r: Array in [[30, 67, 22, 2], [30, 76, 22, 2], [30, 67, 2, 11], [41, 67, 2, 11], [50, 67, 2, 11]]: p.rect(r[0], r[1], r[2], r[3], T.COBBLE)
	p.path([[71, 0], [71, 16], [70, 40], [65, 58], [66, 95]], 4, T.WATER)
	for b: Array in [[66, 45, 8, 3], [66, 26, 8, 2], [62, 68, 8, 2]]:
		for z in range(b[1], b[1] + b[3]): for x in range(b[0], b[0] + b[2]): if p.g(x, z) == T.WATER: p.dock(x, z)
	p.rect(RING.position.x, RING.position.y, RING.size.x, RING.size.y, T.SAND)
	p.level(RING.position.x, RING.position.y, RING.size.x, RING.size.y)
	p.fence(14, 14, 81, 67, [[38, 14], [39, 14], [40, 14], [41, 14], [94, 44], [94, 45], [94, 46], [94, 47], [51, 80], [52, 80], [53, 80], [54, 80], [14, 49], [14, 50], [14, 51], [14, 52], [69, 14], [70, 14], [71, 14], [72, 14], [64, 80], [65, 80], [66, 80], [67, 80]], "stonewall")
	p.obj("candle_gate", 38, 14, 0)
	p.obj("candle_gate", 51, 80, 2)
	p.obj("candle_gate", 14, 49, 1)
	p.obj("candle_gate", 94, 44, 3)
	# Around the square
	p.building(18, 20, 9, 8, [[26, 24, MapData.E]], "stonewall", T.STONE, "#5a6a7a").roof["look"] = {"tint": "#5c6673", "floors": 2, "sign": "coins", "roof": "slate", "trim": "#2f4f6a"}
	p.obj("bank_chest", 19, 21)
	p.obj("bank_chest", 19, 24)
	p.building(18, 30, 9, 7, [[26, 33, MapData.E]], "stonewall", T.STONE, "#6a4a3a").roof["look"] = {"tint": "#6d5a4e", "floors": 2, "sign": "gold_bar", "roof": "slate", "trim": "#7a5a2a"}
	p.obj("exchange", 21, 32)
	p.put("great_candle", 43.0, 33.0)
	p.block(41, 31, 4, 4)
	p.obj("fountain", 49, 35)
	p.obj("stall_bakery", 32, 26)
	p.obj("stall_gem", 50, 26)
	p.obj("stall_silk", 32, 38)
	p.obj("stall_fruit", 50, 39)
	p.npc("fruit_seller", 49, 38, 1)
	# The museum
	var museum := p.building(78, 18, 14, 12, [[78, 24, MapData.WW]], "stonewall", T.MARBLE, "#6a6f86")
	museum.roof["look"] = {"tint": "#6a6f86", "sign": "notched_stick", "roof": "slate", "trim": "#5a3a6a"}
	var top := museum.up(T.MARBLE)
	museum.stairs(12, 2)
	p.npc("thackle", 82, 24, 1)
	p.npc("quill", 81, 27, 0)
	p.obj("museum_drawers", 86, 28, 2)
	p.put("standing_stone", 84.5, 20.5, 0, 0.7, 0, true)
	p.put("coffin", 88.5, 23.5, 90, 1, 0, true)
	p.put("candle_stand", 80.5, 19.5, 0, 1, 0, true)
	for a: Array in [["tapestry", 82.5, 18.3, 0], ["painting", 85.5, 18.3, 0], ["tapestry", 88.0, 18.3, 0], ["weapon_rack", 91.3, 25.5, 90], ["f_globe_1", 84.5, 23.5, 0], ["rug", 81.5, 24.5, 90]]: p.put(a[0], a[1], a[2], a[3])
	for a: Array in [["f_trophy_2", 90.5, 28.6, 180], ["millstone", 81.5, 21.5, 20], ["tombstone", 88.5, 26.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	top.furnish([["bookshelf", 4.5, 0.7, 180], ["painting", 2.6, 0.12, 180, true], ["tapestry", 6.8, 0.12, 180, true], ["painting", 13.88, 9.2, -90, true], ["tapestry", 13.88, 4.4, -90, true], ["glass_statue_man", 0.8, 0.8, 135], ["bench", 4.4, 11.3, 0], ["tapestry", 9.6, 11.88, 0, true], ["painting", 0.12, 7.4, 90, true]])
	top.put("ruin_head", 13.0, 11.0, -135, 0.30, 0.08, true)
	preload("heist.gd").build(p, top, m)
	# The Moot, where the city is run
	var moot := p.building(34, 56, 14, 11, [[41, 56, MapData.N]], "stonewall", T.DARKWOOD, "#4a3a5a")
	moot.roof["look"] = {"tint": "#54465f", "sign": "rat_letter", "roof": "slate", "trim": "#6a2a4a"}
	p.rect(37, 59, 7, 5, T.CARPET)
	p.put("rm_council", 40.5, 61.5, 0)
	p.block(38, 60, 5, 3)
	for a: Array in [[35.2, 58.0], [35.2, 65.4], [46.6, 58.0]]: p.put("candle_stand", a[0], a[1], 0, 1, 0, true)
	for x in [36.5, 44.5]: p.put("tapestry", x, 56.12, 180)
	p.put("bookshelf", 34.5, 61.5, 90, 1, 0, true); p.put("rm_desk", 35.4, 63.7, 90, 1, 0, true)
	var office := moot.up(T.DARKWOOD)
	moot.stairs(12, 8)
	p.npc("crisp", 40, 64, 1)
	p.put("bookshelf", 35.5, 65.6, 0, 1, 0, true)
	# The whole city is on the big table, and everything anybody ever asked it for is round the walls.
	office.rect(4, 3, 6, 5, T.CARPET)
	office.block(6, 5, 2, 1)
	office.furnish([["map_table", 7.0, 5.5, 0, true], ["named_chair", 7.0, 4.0, 180], ["named_chair", 5.0, 5.5, 90], ["named_chair", 9.0, 5.5, -90], ["bookshelf", 1.5, 0.7, 180], ["file_shelf", 3.5, 0.6, 180], ["file_shelf", 5.5, 0.6, 180], ["drawers", 8.5, 0.6, 180], ["file_shelf", 10.5, 0.6, 180],
		["painting", 7.0, 0.12, 180, true], ["ledger_stack", 12.5, 0.8, 20], ["ledger_stack", 11.7, 1.6, 75], ["clerk_desk", 0.8, 3.5, 90], ["ledger_stack", 0.8, 5.2, 10], ["lockers", 0.6, 7.5, 90], ["f_globe_1", 12.6, 3.5, 0], ["fc_sofa", 4.0, 10.2, 0], ["coffee_pot", 6.5, 10.4, 0], ["hat_stand", 1.0, 10.2, 0], ["umbrella_stand", 8.5, 10.5, 0], ["candle_stand", 13.3, 6.4, 0], ["tapestry", 9.8, 10.88, 0, true]])
	p.obj("odd_board", 37, 54)
	# Crumb's
	p.building(18, 55, 11, 9, [[23, 55, MapData.N]], "wall", T.TILES, "#8a3b2e").roof["look"] = {"tint": "#a8543e", "floors": 1, "sign": "cake", "roof": "tile", "trim": "#a83a30", "plaster": "#f0e2c0"}
	p.obj("range", 19, 62, 2)
	p.obj("range", 22, 62, 2)
	p.npc("crumb", 24, 60, 1)
	p.put("table", 20.5, 57.5, 0, 1, 0, true)
	p.put("table", 26.5, 57.5, 0, 1, 0, true)
	for c: Array in [[20.5, 58.5, 0], [26.5, 58.5, 0], [19.4, 60.5, 0], [27.5, 61.5, 0]]: p.put("chair", c[0], c[1], c[2], 1, 0, true)
	p.put("rug", 23.5, 58.5)
	p.put("wall_shelf", 24.5, 63.9, 180)
	p.put("barrel", 27.5, 63.0, 0, 1, 0, true)
	# Shops and houses
	p.building(58, 17, 7, 6, [[61, 22, MapData.S]], "wall", T.BLUECARPET, "#3a5a9a").roof["look"] = {"tint": "#4a62a0", "floors": 1, "sign": "staff_fire", "roof": "slate", "trim": "#3a5a9a"}
	p.npc("loam", 61, 19, 1)
	p.building(59, 34, 7, 6, [[59, 37, MapData.WW]], "wall", T.WOOD, "#c8a03a").roof["look"] = {"tint": "#c0a050", "floors": 2, "sign": "candle", "roof": "thatch", "trim": "#a87a2a", "plaster": "#f2e6c4"}
	p.npc("wick", 62, 37, 1)
	p.building(34, 17, 6, 5, [[36, 21, MapData.S]], "wall", T.WOOD, "#7a5a3a").roof["look"] = {"tint": "#8a6a4a", "floors": 1, "sign": "tinderbox", "roof": "thatch", "trim": "#7a5a30"}
	p.npc("jory", 37, 23, 2)
	p.building(18, 40, 8, 6, [[25, 43, MapData.E]], "wall", T.WOOD, "#5a5a62")
	var snuff := p.building(84, 50, 8, 7, [[86, 50, MapData.N]], "wall", T.DARKWOOD, "#2a2a33")
	p.furnish([["counter", 85.5, 54.5, 0], ["counter", 86.5, 54.5, 0], ["barrel_group", 84.9, 56.2, 0], ["jar_shelf", 86.9, 56.5, 0], ["card_table", 85.3, 52.2, 0], ["fc_chair", 84.6, 51.4, 200], ["hat_stand", 91.4, 50.7, 0], ["bench", 89.5, 50.6, 180], ["cobweb", 91.8, 56.0, 0, true]])
	# Nobody has ever asked where it all comes from.
	snuff.up(T.CARPET).furnish([["luggage", 1.0, 0.8, 160], ["luggage", 0.8, 2.0, 80], ["f_globe_1", 2.6, 0.8, 0], ["fc_dresser", 4.5, 0.6, 180], ["la_armchair", 6.6, 0.9, 200], ["painting", 0.35, 3.9, 78, true], ["sands_jar", 0.8, 5.0, 0], ["sands_jar", 1.5, 6.3, 60], ["hat_pile", 2.9, 6.3, 0], ["rug", 3.6, 3.4, 90, true], ["card_table", 3.6, 3.4, 0], ["fc_chair", 3.6, 2.4, 180], ["f_clock_1", 4.6, 6.5, 0]])
	snuff.floors[0].put("ruin_head", 7.2, 2.8, -100, 0.24, 0.05, true)
	snuff.stairs(6, 5)
	for h: Array in [[34, 70, 7, 6, 37, 70, MapData.N, "#7a4a3a"], [43, 70, 6, 6, 46, 70, MapData.N, "#5f7a4a"], [18, 69, 8, 7, 21, 69, MapData.N, "#8a6a3a"], [56, 52, 7, 6, 56, 55, MapData.WW, "#6a4a5a"], [57, 61, 5, 6, 57, 63, MapData.WW, "#4a6a7a"], [57, 71, 5, 6, 57, 74, MapData.WW, "#7a5a2a"], [76, 34, 7, 6, 79, 34, MapData.N, "#7a3a3a"], [47, 16, 7, 6, 50, 21, MapData.S, "#6a7a3a"]]:
		p.building(h[0], h[1], h[2], h[3], [[h[4], h[5], h[6]]], "wall", T.WOOD, h[7]).roof["look"] = {"tint": h[7], "floors": 2 if int(h[0]) % 2 == 1 else 1, "roof": ["tile", "slate", "thatch"][int(h[1]) % 3]}
		p.put("bed", h[0] + 1.5, h[1] + 2.0, 0, 1, 0, true)
		p.put("rug", h[0] + 3.5, h[1] + 3.5)
	for b: Array in [["planter", 40.5, 29.5], ["planter", 45.5, 29.5], ["bench", 38.5, 34.5], ["bench", 47.5, 31.5], ["barrel_group", 29.5, 38.5], ["crate_stack", 77.5, 45.5], ["notice_board", 45.5, 23.5], ["barrel", 57.5, 41.5], ["woodpile", 33.5, 53.5]]: p.put(b[0], b[1], b[2], 0, 1, 0, true)
	for h: Array in [[31.5, 43.5], [34.5, 43.5], [44.5, 43.0], [49.5, 43.5], [35.5, 53.8], [45.5, 53.8], [57.5, 58.5], [64.5, 40.8], [84.5, 47.8], [90.5, 48.5], [77.5, 32.5], [29.5, 63.5]]: p.put("planter", h[0], h[1], 0, 1, 0, true)
	for a: Array in [["oak", 28, 28], ["oak", 63, 29], ["maple", 47, 53], ["willow", 63, 56], ["oak", 75, 53], ["maple", 87, 78], ["oak", 80, 77], ["tree", 72, 76], ["tree", 17, 66], ["maple", 28, 78], ["oak", 80, 15], ["tree", 16, 37], ["willow", 74, 39]]: if not m.used(p.x0 + a[1], p.z0 + a[2], 2): p.obj(a[0], a[1], a[2])
	p.dress(["grass_tuft", "flowers", "flowers", "fern", "leaf_litter"], 15, 15, 79, 65, 260, [T.GRASS])
	for i in LAMPS.size(): p.obj("city_lamp", LAMPS[i][0], LAMPS[i][1], 0, {"lamp": i})
	for k: String in ROW: p.obj("row_lamp", ROW[k][0], ROW[k][1], 0, {"corner": k})
	p.npc("evening_staff", 44, 78, 0)
	# The Pit
	p.fence(RING.position.x, RING.position.y, RING.size.x, RING.size.y, [[74, 66], [74, 65]], "fence")
	p.npc("holt", 71, 63, 1)
	p.obj("dummy", 77, 60)
	p.obj("dummy", 89, 71)
	p.put("pit_ring", 83.0, 66.0)
	# Somewhere for people to sit and be wrong about who is going to win.
	for x: float in [77.2, 81.4]: p.put("pit_stand", x, 56.4, 180, 1, 0, true); p.block(int(x) - 2, 55, 4, 2)
	# There's no room for a third behind the Snuff, so its regulars bring their own seats.
	for x: float in [85.4, 87.6, 89.8]: p.put("bench", x, 57.45, 180, 1, 0, true)
	for x: float in [79.0, 87.0]: p.put("pit_stand", x, 75.8, 0, 1, 0, true); p.block(int(x) - 2, 75, 4, 2)
	p.put("pit_rack", 83.0, 75.4, 180, 1, 0, true); p.block(82, 75, 2, 1)
	for a: Array in [[73.5, 57.5], [92.5, 57.5], [73.5, 74.5], [92.5, 74.5]]: p.put("brazier", a[0], a[1], 0, 1, 0, true)
	for z: float in [61.5, 70.5]: p.put("banner", 92.6, z, -90)
	p.put("weapon_rack", 72.5, 60.5, 90, 1, 0, true)
	for x: float in [76.5, 82.5, 88.5]: p.put("banner", x, 57.3, 0, 1, 0, true)
	# Outside the walls
	p.put("crane", 82.5, 8.5)
	p.block(82, 8)
	p.obj("fish_net", 67, 53)
	p.obj("fish_net", 69, 33)
	p.obj("fish_net", 67, 76)
	p.npc("candle_boy", 36, 11, 1)
	p.obj("cart_stop", 31, 6, 0, {"travel": ["cart", "tallowgate"]})
	p.rect(22, 83, 11, 8, T.FARM)
	p.obj("patch", 24, 85, 0, {"pid": "tallow_allotment", "kind": "allotment"})
	p.obj("patch", 29, 85, 0, {"pid": "tallow_herb", "kind": "herb"})
	p.blob(6, 32, 5, 7, T.CLAY, 0.2, T.GRASS)
	for r: Array in [["rock_iron", 5, 30], ["rock_coal", 7, 33], ["rock_coal", 4, 35], ["rock_iron", 8, 29], ["rock_cobalt", 3, 32]]: p.obj(r[0], r[1], r[2])
	p.scatter("oak", 60, 82, 34, 12, 7, 4)
	p.scatter("tree", 2, 60, 10, 28, 12, 3)
	p.scatter("willow", 98, 4, 10, 30, 6, 4)
	p.scatter("maple", 98, 66, 12, 24, 5, 4)
	p.dress(["grass_tuft", "grass_tuft", "flowers", "bush", "fern"], 2, 4, 108, 90, 420, [T.GRASS])
	for a: Array in [["watchman", 44, 12, 2], ["watchman", 97, 46, 2], ["watchman", 52, 84, 2], ["watchman", 11, 48, 2], ["watchman", 45, 44, 1], ["wick_thief", 79, 42, 3], ["wick_thief", 85, 42, 3], ["wick_thief", 90, 39, 3], ["wick_thief", 90, 34, 3], ["moll", 57, 46, 1],
		["villager", 38, 30, 5], ["villager", 52, 30, 5], ["villager", 44, 40, 5], ["villager", 31, 50, 5], ["villager", 60, 47, 5], ["villager", 54, 65, 5], ["villager", 80, 47, 5], ["villager", 25, 48, 5],
		["tg_clerk", 41, 53, 3], ["tg_clerk", 47, 50, 4], ["tg_clerk", 36, 46, 4], ["tg_clerk", 52, 45, 4], ["tg_clerk", 56, 58, 3], ["tg_clerk", 43, 33, 4], ["cow", 100, 34, 4], ["cow", 104, 38, 4], ["cow", 98, 30, 4]]: p.npc(a[0], a[1], a[2], a[3])
	p.label("Tallowgate", 44, 34)
	p.label("The Pit", 82, 65)
	p.label("Chandlers' Row", 40, 74)
	p.area("Tallowgate", 0, 0, 112, 96, "tallow", "mild")
	# Under the streets
	var u := m.cave("The Underwick", 58, 40)
	for r: Array in [[4, 4, 50, 3], [4, 18, 50, 3], [4, 32, 50, 3], [4, 4, 3, 31], [28, 4, 3, 31], [51, 4, 3, 31], [21, 13, 16, 13]]: u.rect(r[0], r[1], r[2], r[3], T.SLATE)
	u.rect(23, 15, 12, 9, T.CARPET)
	u.path([[8, 19], [19, 19]], 1, T.WATER)
	u.path([[38, 5], [49, 5]], 1, T.WATER)
	u.cave_walls()
	u.dress(["pebbles", "bone_bits", "cave_mushrooms", "pebbles", "twig"], 4, 4, 50, 31, 70, [T.SLATE])
	for a: Array in [["barrel", 8.5, 6.5], ["crate", 26.5, 32.5], ["barrel_group", 52.5, 10.5], ["sacks", 33.5, 34.5], ["bookshelf", 22.5, 13.6], ["bookshelf", 34.5, 13.6], ["table", 24.5, 23.5]]: u.put(a[0], a[1], a[2], 0, 1, 0, true)
	for t: Array in [[20.5, 13.5], [36.5, 13.5], [20.5, 25.5], [36.5, 25.5], [5.5, 17.5], [52.5, 17.5], [28.5, 31.5]]: u.put("torch", t[0], t[1], 0, 1, 0, true)
	u.put("throne", 29.5, 14.5, 180, 0.7, 0, true)
	for a: Array in [["sewer_rat", 10, 5, 3], ["sewer_rat", 18, 5, 3], ["sewer_rat", 24, 5, 3], ["sewer_rat", 52, 14, 3], ["sewer_rat", 10, 33, 3], ["sewer_rat", 20, 33, 3], ["gutter_slime", 5, 12, 3], ["gutter_slime", 5, 26, 3], ["gutter_slime", 40, 33, 3], ["gutter_slime", 46, 33, 3], ["gutter_slime", 52, 26, 3], ["tallow_golem", 42, 18, 3], ["tallow_golem", 47, 18, 3], ["candle_wraith", 29, 29, 3], ["candle_wraith", 35, 33, 3], ["excellency_court", 28, 18, 0]]: u.npc(a[0], a[1], a[2], a[3])
	p.link("manhole_down", 58, 48, 0, u, "ladder_up", 6, 4)
	p.link("manhole_shut", 60, 90, 0, u, "ladder_shut", 40, 32)
	p.link("manhole_shut", 86, 10, 0, u, "ladder_shut", 52, 4)
	# The carrier's other stop, on the road south of Hearthmoor
	m.obj("cart_stop", 66, 101, 0, {"travel": ["cart", "hearthmoor"]})
