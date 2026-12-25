extends RefCounted
## The Forfeit: land that was repossessed, the inn at its edge, and the Counting House, where everything was taken.
const T := MapData.T
const AT := Vector2i(232, 252)
## The seven boundary stones, north to south: z, and x when it has been moved in, when it is right, and when it is a little further out.
const STONES := [[14, 24, 24, 24], [24, 18, 25, 30], [33, 24, 24, 24], [42, 17, 24, 30], [52, 23, 23, 23], [62, 24, 24, 24], [76, 18, 25, 30]]
const MOVED := [1, 3, 6]
## Safe ground, once Bettany has been paid in area tasks.
const REFUGES := [Vector2i(47, 38), Vector2i(82, 66)]
const HOUSE := Vector2i(78, 9)
const DOOR := Vector2i(85, 20)
## Where the coach waits in Tallowgate.
const COACH := Vector2i(71, 187)
## The bench by the river in Hearthmoor, and the statue in the square.
const BENCH := Vector2i(83, 56)
const STATUE := Vector2i(60, 57)
const BARRICADES := {"north": Vector2i(62, 38), "farm": Vector2i(63, 87), "docks": Vector2i(69, 103)}

static func build(m: MapData) -> void:
	var p := m.plot("The Forfeit", AT.x, AT.y, 128, 112)
	_ground(p)
	_inn(p)
	_stacks(p)
	_yard(p)
	_row(p)
	_river(p)
	_orchard(p)
	_pond(p)
	_auction(p)
	_quarry(p)
	_house(p)
	_monsters(p)
	_dress(p)
	_inside(m, p)
	m.icons.append(["quest", AT.x + DOOR.x, AT.y + DOOR.y + 1, "settle"])
	p.label("The Last Straw", 10, 44)
	p.label("The Counting House", 86, 14)
	p.label("Lot Row", 82, 51)
	p.label("The Stacks", 46, 20)
	p.label("The Black Orchard", 38, 84)
	p.area("The Forfeit", 0, 0, 128, 112, "forfeit", "forfeit")
	p.area("The Last Straw", 0, 0, 22, 112, "town", "mild")
	p.area("The Counting House Yard", 70, 4, 32, 26, "counting", "forfeit")

static func _ground(p: Plot) -> void:
	p.blob(58, 56, 63, 55, T.SCORCHED, 0.05, -1, 8.0)
	p.rect(0, 26, 6, 50, T.GRASS)
	for b: Array in [[52, 24, 22, 14], [92, 58, 22, 14], [40, 84, 20, 15], [90, 90, 20, 12], [106, 34, 14, 18]]: p.blob(b[0], b[1], b[2], b[3], T.ASH, 0.2, T.SCORCHED)
	for b: Array in [[36, 46, 9, 12], [66, 70, 10, 6], [34, 12, 9, 7], [72, 100, 12, 6], [104, 66, 8, 6]]: p.blob(b[0], b[1], b[2], b[3], T.HEATH, 0.25, T.SCORCHED)
	# The inn's side of the line is still green.
	p.blob(6, 50, 20, 56, T.GRASS, 0.08, T.SCORCHED, 6.0)
	p.rect(0, 0, 24, 8, T.GRASS)
	p.blob(8, 0, 20, 5, T.GRASS, 0.1, -1, 4.0)
	for b: Array in [[24, 20, 5, 12], [25, 48, 5, 12], [24, 80, 6, 14]]: p.blob(b[0], b[1], b[2], b[3], T.DRYGRASS, 0.3)
	p.hill(58, 50, 34, 58, 1.0)
	p.hill(56, 14, 17, 12, 3.4)
	p.hill(110, 48, 17, 20, 5.5)
	p.hill(32, 98, 14, 11, 3.0)
	p.hill(12, 84, 11, 13, 2.2)
	p.hill(4, 16, 9, 10, 1.6)
	p.hill(108, 98, 13, 10, 2.8)

static func _inn(p: Plot) -> void:
	# roads: from the west, from the north, and over the line
	p.path([[0, 42], [1, 46], [10, 47], [18, 46], [30, 45], [44, 44], [58, 42]], 3, T.GRAVEL)
	p.path([[58, 42], [70, 39], [82, 34], [86, 28]], 3, T.GRAVEL)
	p.path([[20, 0], [18, 12], [17, 28], [18, 38], [18, 46]], 3, T.PATH)
	p.path([[60, 42], [66, 50], [72, 54], [100, 54]], 3, T.COBBLE)
	p.path([[46, 45], [44, 56], [40, 70], [42, 82]], 2, T.GRAVEL)
	p.path([[72, 55], [72, 66], [84, 78], [94, 82]], 2, T.GRAVEL)
	p.path([[100, 54], [106, 52]], 2, T.GRAVEL)
	var inn := p.building(4, 36, 12, 9, [[15, 40, MapData.E], [9, 44, MapData.S]], "wall", T.WOOD, "#7a4a2a")
	inn.roof["look"] = {"tint": "#8a5a34", "floors": 1, "roof": "thatch", "trim": "#7a2f2a", "plaster": "#e8d8b0", "sign": "wheat"}
	p.obj("bank_chest", 4, 38, 1)
	p.obj("range", 5, 36)
	for x in range(7, 11): p.put("counter", x + 0.5, 38.5, 0, 1, 0, true)
	for a: Array in [["barrel", 7.5, 36.5, 0], ["barrel", 8.5, 36.5, 40], ["sacks", 4.5, 43.4, 0], ["table", 12.5, 42.5, 0], ["chair", 11.5, 42.5, -90], ["chair", 13.5, 42.5, 90], ["table", 6.5, 42.5, 0], ["chair", 6.5, 41.5, 180], ["candle_stand", 11.5, 36.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	for a: Array in [["rug", 13.0, 40.5, 90], ["wall_shelf", 9.5, 36.12, 0], ["painting", 13.5, 36.12, 0], ["tapestry", 15.88, 42.6, 90]]: p.put(a[0], a[1], a[2], a[3])
	var rooms := inn.up(T.DARKWOOD)
	inn.stairs(10, 1)
	for a: Array in [["bed", 1.5, 1.8, 0], ["bed", 4.5, 1.8, 0], ["bed", 1.5, 6.5, 0], ["table", 3.5, 0.6, 0], ["f_wardrobe_1", 7.5, 0.6, 180], ["candle_stand", 6.5, 7.5, 0], ["chair", 9.5, 7.4, 30], ["bookshelf", 4.5, 8.6, 0]]: rooms.put(a[0], a[1], a[2], a[3], 1, 0, true)
	rooms.put("rug", 5.0, 4.5, 0)
	rooms.npc("straw_guest", 7, 4, 2)
	p.npc("bettany", 8, 37, 0)
	p.npc("straw_guest", 12, 39, 1)
	# the coach yard
	p.level(3, 49, 16, 10)
	p.blob(10, 54, 8, 5, T.GRAVEL, 0.1)
	p.obj("coach_stop", 12, 53, 0, {"travel": ["coach", "straw"]})
	p.npc("crispin", 11, 56, 1)
	p.obj("campfire", 7, 55)
	p.obj("well", 4, 53)
	for a: Array in [["bench", 7.5, 57.5, 180], ["bench", 5.2, 55.5, 90], ["trough", 15.5, 56.5, 90], ["haybale", 16.5, 51.5, 20], ["haybale", 17.4, 52.6, 70], ["barrel_group", 4.5, 50.0, 0], ["woodpile", 5.5, 45.4, 0], ["signpost", 17.5, 48.5, 0], ["lamp_post", 17.5, 43.5, 0], ["lamp_post", 6.5, 46.5, 0], ["planter", 14.4, 45.6, 0], ["planter", 11.5, 45.6, 0], ["wheelbarrow", 3.5, 58.5, 60]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.obj("lot_sign", 21, 48, 0, {"lot": "line"})
	# the line
	for i in STONES.size():
		if not i in MOVED: p.obj("bound_%d" % i, STONES[i][1], STONES[i][0], 1)
		else: for k in 3: p.obj("bound_%d_%d" % [i, k], STONES[i][k + 1], STONES[i][0], 1)
	# the garden, for when there is room
	p.reserve(18, 34, 11, 9)
	p.level(19, 35, 8, 7)
	p.obj("patch", 20, 36, 0, {"pid": "straw_bed_1", "kind": "herb"})
	p.obj("patch", 23, 36, 0, {"pid": "straw_bed_2", "kind": "herb"})
	for a: Array in [[19, 35], [22, 35], [25, 35], [19, 39], [26, 37], [26, 39], [22, 40]]: p.obj("garden_flowers", a[0], a[1])
	p.obj("garden_bench", 25, 41)
	for a: Array in [["oak", 2, 30], ["oak", 6, 24], ["willow", 3, 64], ["oak", 9, 68], ["maple", 14, 72], ["willow", 5, 76], ["oak", 12, 20], ["maple", 3, 10], ["oak", 12, 8], ["yew", 10, 92], ["yew", 6, 98]]: p.obj(a[0], a[1], a[2], (a[1] + a[2]) % 4)

## Large things that have been brought here because nobody knew where else to put them.
static func _stacks(p: Plot) -> void:
	p.put("lighthouse", 56.5, 12.5, 160, 1.5); p.block(55, 11, 3, 3)
	p.put("boat_brig", 40.0, 12.0, 65, 1.9, 0.5); p.block(36, 10, 8, 4)
	p.put("tower_top", 50.5, 25.5, 20, 1.3); p.block(49, 24, 3, 3)
	p.put("fountain", 63.5, 24.5, 0, 1); p.block(62, 23, 3, 3)
	p.put("throne", 44.5, 24.5, 200, 1.3, 0, true)
	p.put("great_candle", 66.5, 12.5, 0, 0.42); p.block(66, 12, 1, 1)
	for a: Array in [["shut_door", 34.5, 20.5, 10], ["old_door", 36.5, 21.5, -8], ["shut_door", 38.5, 20.5, 4], ["f_globe_1", 58.5, 26.5, 0], ["well", 46.5, 30.5, 0], ["standing_stone", 60.5, 7.5, 0], ["standing_stone", 62.5, 8.5, 40], ["crane", 49.5, 9.5, 200], ["millstone", 53.5, 29.5, 0], ["big_scales", 59.5, 18.5, 20], ["cart", 41.5, 28.5, 40], ["crate_stack", 33.5, 27.5, 0], ["crate_stack", 52.5, 17.5, 60], ["barrel_group", 47.5, 16.5, 0], ["stall_silk", 67.5, 19.5, 30], ["f_stove_2", 56.5, 21.5, 170]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.block(67, 19, 2, 1)
	for a: Array in [["lighthouse", 57, 15], ["ship", 41, 15], ["tower", 51, 28], ["doors", 37, 23]]: p.obj("lot_sign", a[1], a[2], 0, {"lot": a[0]})
	p.obj("sold_door", 31, 9)

static func _yard(p: Plot) -> void:
	p.level(30, 51, 17, 15)
	p.fence(31, 52, 14, 12, [[44, 57], [44, 58], [37, 52], [38, 52]], "railing")
	p.blob(38, 58, 6, 5, T.GRAVEL, 0.1)
	p.obj("lot_lockers", 33, 53); p.obj("lot_lockers", 40, 53); p.obj("lot_lockers", 33, 62, 2)
	for a: Array in [["crate_stack", 36.5, 60.5, 0], ["crate_stack", 38.5, 61.0, 40], ["bed", 41.5, 60.5, 0], ["f_wardrobe_1", 42.5, 62.5, 0], ["table", 34.5, 57.5, 20], ["chair", 36.5, 56.5, 120], ["chair", 41.5, 56.5, 200], ["spinning_wheel", 32.5, 59.5, 0], ["f_bookcase_2", 39.5, 57.5, 170], ["barrel_group", 43.5, 54.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	for a: Array in [[36.5, 60.5], [41.5, 60.4], [34.5, 57.4], [39.5, 57.3]]: p.put("finale_ticket", a[0], a[1] - 0.05, 10, 1, 0.5)
	p.obj("lot_sign", 46, 56, 0, {"lot": "yard"})

## Six houses that were taken with everything in them. In one case, with somebody in it.
static func _row(p: Plot) -> void:
	var n := 0
	for h: Array in [[70, 46, MapData.S], [80, 46, MapData.S], [90, 46, MapData.S], [74, 58, MapData.N], [84, 58, MapData.N], [94, 58, MapData.N]]:
		var b := p.building(h[0], h[1], 7, 6, [[h[0] + 3, h[1] + (5 if h[2] == MapData.S else 0), h[2]]], "wall", T.WOOD, "#4a4a50")
		b.roof["look"] = {"tint": "#55545c", "floors": 1, "roof": "slate", "trim": "#3a3a44", "plaster": "#a8a49c" if n != 4 else "#e8d0a0"}
		var rows: Array = [["bed", 1.5, 1.8, 0], ["table", 5.4, 1.5, 0], ["chair", 5.4, 2.6, 0], ["f_wardrobe_1", 3.5, 0.6, 180]] if n % 2 == 0 else [["bookshelf", 1.5, 0.7, 180], ["table", 1.5, 3.5, 0], ["chair", 2.6, 3.5, 90], ["bed", 5.5, 1.8, 0]]
		if h[2] == MapData.N: rows = [["bed", 1.5, 4.2, 180], ["table", 5.4, 4.4, 0], ["chair", 5.4, 3.3, 180], ["bookshelf", 3.5, 5.4, 0]] if n != 4 else [["bed", 1.5, 4.2, 180], ["f_stove_2", 5.5, 5.3, 0], ["table", 5.4, 2.5, 0], ["f_chair_3", 3.4, 4.4, 180], ["planter", 0.6, 0.6, 0]]
		for a: Array in rows:
			p.put(a[0], h[0] + a[1], h[1] + a[2], a[3], 1, 0, true)
			if n != 4: p.put("finale_ticket", h[0] + a[1] + 0.1, h[1] + a[2] - 0.1, 12, 1, 0.45)
		p.put("rug", h[0] + 3.4, h[1] + 3.0, 0)
		n += 1
	for x in [72, 81, 91, 99]: p.put("lamp_unlit", x + 0.5, 52.5 if x != 81 else 56.5, 0, 1, 0, true)
	p.put("lamp_post", 88.5, 56.5, 0, 1, 0, true)
	p.put("planter", 85.5, 57.4, 0, 1, 0, true); p.put("planter", 89.4, 57.4, 0, 1, 0, true)
	p.npc("dot", 86, 61, 1)
	p.obj("lot_sign", 69, 52, 0, {"lot": "row"})
	p.obj("lot_sign", 83, 57, 0, {"lot": "dot"})

## The river was collected separately. What is left is a dry bed with things in it.
static func _river(p: Plot) -> void:
	p.path([[60, 0], [63, 14], [62, 30], [56, 42], [55, 58], [59, 72], [55, 88], [52, 112]], 5, T.CLAY)
	for q: Array in [[62, 30], [58, 38], [55.5, 47], [55, 56], [58, 68], [57, 80]]: p.hill(q[0], q[1], 5.5, 7, -0.55)
	p.put("bridge_stump", 60.6, 45.5, -90, 1.1); p.block(59, 44, 2, 4)
	p.put("bridge_stump", 51.0, 46.5, 90, 1.1); p.block(50, 45, 2, 4)
	p.path([[50, 42], [58, 41], [62, 41]], 3, T.CLAY)
	p.obj("lot_sign", 62, 44, 0, {"lot": "bridge"})
	p.put("boat", 58.5, 66.0, 40, 1.2, 0.05); p.block(57, 65, 3, 2)
	p.put("wreck_small", 55.0, 78.0, 20, 1.0, -0.1); p.block(54, 77, 2, 2)
	p.dress(["pebbles", "shells", "driftwood", "bone_bits", "pebbles"], 48, 2, 18, 108, 70, [T.CLAY])

static func _orchard(p: Plot) -> void:
	for z in range(75, 97, 5): for x in range(27, 48, 5):
		if (x == 42 and z > 80) or (x == 37 and z == 85): continue
		p.obj("black_tree", x, z, (x + z) % 4)
	p.obj("patch", 42, 84, 0, {"pid": "orchard_bed_1", "kind": "orchard"})
	p.obj("patch", 42, 88, 0, {"pid": "orchard_bed_2", "kind": "orchard"})
	for a: Array in [[24, 88], [25, 94], [30, 101], [36, 102], [48, 78], [50, 92]]: p.obj("elder", a[0], a[1], a[0] % 4)
	p.put("wheelbarrow", 40.5, 92.5, 0, 1, 0, true); p.put("basket", 39.4, 82.6, 0, 1, 0, true); p.put("scarecrow", 45.5, 91.5, 200, 1, 0, true)
	p.obj("lot_sign", 41, 72, 0, {"lot": "orchard"})

static func _pond(p: Plot) -> void:
	p.blob(72, 88, 7.5, 6, T.WATER, 0.12)
	p.tint_water(72, 88, 11, "#1d1a2c")
	# Spots at the edge, where somebody on the bank can reach them.
	for q: Array in [[72, 80], [63, 88], [80, 92]]:
		var best := Vector2i.ZERO
		for z in range(80, 97): for x in range(62, 82):
			if p.g(x, z) != T.WATER or not [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].any(func(d: Vector2i) -> bool: return p.g(x + d.x, z + d.y) != T.WATER): continue
			if best == Vector2i.ZERO or Vector2(x - q[0], z - q[1]).length() < Vector2(best.x - q[0], best.y - q[1]).length(): best = Vector2i(x, z)
		p.obj("fish_carp", best.x, best.y)
	p.put("reeds", 65.6, 84.4); p.put("reeds", 79.0, 90.0); p.put("reeds", 78.6, 85.4)
	p.put("bench", 71.5, 79.6, 0, 1, 0, true)
	p.obj("lot_sign", 74, 80, 0, {"lot": "pond"})

static func _auction(p: Plot) -> void:
	p.level(85, 74, 24, 17)
	p.blob(97, 82, 11, 7.5, T.GRAVEL, 0.06)
	p.put("podium", 97.0, 77.0, 0); p.block(95, 76, 4, 2)
	p.npc("gideon", 97, 78, 0)
	for z in [82, 84, 86]: for x in range(91, 104, 2):
		if x == 97 or (x + z * 3) % 5 == 0: continue
		p.put("chair", x + 0.5, z + 0.5, 0, 1, 0, true)
	for a: Array in [[91, 82], [99, 82], [93, 84], [103, 84], [95, 86], [101, 86], [89, 80], [105, 79]]: p.npc("sitting_tenant", a[0], a[1], 2)
	for a: Array in [["crate_stack", 93.5, 75.5, 0], ["f_trophy_2", 100.5, 75.6, 180], ["painting", 101.8, 75.6, 0], ["cart", 104.5, 76.5, 20], ["banner", 94.5, 76.5, 0], ["banner", 99.5, 76.5, 0], ["f_bed_3", 91.5, 77.5, 30]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.obj("lot_sign", 90, 87, 0, {"lot": "auction"})

static func _quarry(p: Plot) -> void:
	p.blob(111, 48, 8, 11, T.ROCKY, 0.15)
	for a: Array in [["sunsteel", 113, 42], ["sunsteel", 115, 46], ["sunsteel", 110, 40], ["verdite", 107, 44], ["verdite", 108, 57], ["verdite", 114, 54], ["starstone", 112, 50], ["starstone", 116, 50], ["starstone", 109, 48]]: p.obj("rock_" + a[0], a[1], a[2], (a[1] + a[2]) % 4)
	for a: Array in [["boulder", 105.5, 40.5, 0], ["boulder", 117.0, 43.0, 60], ["wheelbarrow", 106.5, 49.5, 30], ["boulder", 112.5, 59.5, 20], ["crate", 105.5, 51.0, 0], ["boulder", 118.0, 53.5, 90]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.obj("lot_sign", 105, 54, 0, {"lot": "hill"})

static func _house(p: Plot) -> void:
	p.level(71, 5, 31, 24)
	p.blob(86, 23, 14, 7, T.GRAVEL, 0.04, -1, 5.0)
	p.rect(84, 19, 5, 11, T.COBBLE)
	p.put("counting_house", HOUSE.x + 8.0, HOUSE.y + 5.0, 0)
	p.block(HOUSE.x, HOUSE.y, 16, 11)
	p.fence(72, 6, 29, 23, [[84, 28], [85, 28], [86, 28], [87, 28], [88, 28]], "railing")
	for x in [83.4, 89.6]: p.put("gate_post", x, 29.0, 0, 1, 0, true)
	for a: Array in [["lamp_post", 82.5, 21.5], ["lamp_post", 90.5, 21.5], ["lamp_post", 82.5, 26.5], ["lamp_post", 90.5, 26.5], ["planter", 83.5, 20.6], ["planter", 88.6, 20.6]]: p.put(a[0], a[1], a[2], 0, 1, 0, true)
	for a: Array in [["bench", 79.5, 24.5, 90], ["bench", 93.5, 24.5, -90], ["crate_stack", 75.5, 22.5, 0], ["cart", 76.5, 26.0, 60], ["ledger_stack", 74.5, 24.5, 0], ["ledger_stack", 73.6, 23.6, 40], ["barrel_group", 98.5, 26.5, 0], ["tombstone", 74.5, 9.5, 0], ["tombstone", 75.5, 11.5, 0], ["tombstone", 73.6, 13.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.obj("rune_altar", 96, 9, 0, {"rune": "bond"})
	p.fence(95, 7, 6, 8, [[97, 14], [98, 14]], "railing")
	p.obj("altar_gate", 97, 14)
	p.obj("lot_sign", 90, 30, 0, {"lot": "house"})
	for r: Vector2i in REFUGES: p.obj("refuge", r.x, r.y)

static func _monsters(p: Plot) -> void:
	for a: Array in [["bailiff", 34, 44, 4], ["bailiff", 40, 47, 4], ["bailiff", 38, 58, 3], ["bailiff", 35, 55, 2], ["bailiff", 48, 53, 4], ["bailiff", 66, 45, 3], ["bailiff", 80, 27, 2], ["bailiff", 92, 27, 2],
		["arrears_hound", 40, 32, 5], ["arrears_hound", 48, 21, 5], ["arrears_hound", 46, 7, 5], ["arrears_hound", 54, 32, 5], ["arrears_hound", 35, 16, 5], ["arrears_hound", 30, 28, 5], ["arrears_hound", 66, 30, 5],
		["final_reminder", 64, 60, 5], ["final_reminder", 68, 64, 5], ["final_reminder", 50, 66, 5], ["final_reminder", 62, 76, 5], ["final_reminder", 84, 72, 5], ["final_reminder", 78, 40, 5],
		["debt_wraith", 78, 54, 3], ["debt_wraith", 88, 54, 3], ["debt_wraith", 98, 52, 3], ["debt_wraith", 73, 49, 1], ["debt_wraith", 97, 61, 1], ["debt_wraith", 92, 66, 4],
		["repossessor", 102, 44, 3], ["repossessor", 104, 60, 3], ["repossessor", 110, 53, 3], ["repossessor", 90, 38, 4], ["repossessor", 48, 86, 4], ["repossessor", 112, 72, 4],
		["iron_auditor", 77, 23, 2], ["iron_auditor", 95, 22, 2], ["iron_auditor", 100, 32, 4]]: p.npc(a[0], a[1], a[2], a[3])

static func _dress(p: Plot) -> void:
	var dead := [T.SCORCHED, T.ASH, T.HEATH]
	p.reserve(24, 42, 40, 6)
	p.scatter("dead_tree", 26, 4, 90, 102, 46, 5, dead)
	p.dress(["finale_ticket", "chair", "crate", "barrel", "table", "f_bookcase_1", "sacks", "bed", "candle_stand"], 30, 4, 84, 100, 46, dead, true, 0.9, 1.05)
	p.dress(["pebbles", "twig", "bone_bits", "pebbles", "leaf_litter"], 24, 2, 96, 106, 330, dead)
	p.dress(["boulder"], 28, 4, 90, 102, 22, dead, true, 0.6, 1.2)
	p.dress(["grass_tuft", "flowers", "grass_tuft", "fern", "grass_tuft"], 0, 0, 24, 110, 210, [T.GRASS, T.DRYGRASS])
	p.dress(["bush"], 0, 2, 22, 106, 16, [T.GRASS], true, 0.8, 1.2)
	# Grass, for afterwards. It is only there once somebody has gone. It comes up in patches, as it does.
	for k in 96:
		var c := Vector2i(p.rng.randi_range(28, 114), p.rng.randi_range(6, 104))
		if k % 6 == 0 and p.g(c.x, c.y) in dead and not p.m.used(p.x0 + c.x, p.z0 + c.y, 3) and _off_road(p, c): p.obj("new_tree", c.x, c.y, k % 4)
		for i in 7:
			var q := c + Vector2i(p.rng.randi_range(-3, 3), p.rng.randi_range(-2, 2))
			if p.g(q.x, q.y) in dead and not p.m.used(p.x0 + q.x, p.z0 + q.y, 1): p.obj("new_flowers" if i == 0 else "new_grass", q.x, q.y, i % 4)

static func _off_road(p: Plot, c: Vector2i) -> bool:
	for j in range(-2, 3): for i in range(-2, 3): if not p.g(c.x + i, c.y + j) in [T.SCORCHED, T.ASH, T.HEATH]: return false
	return true

# ---------------------------------------------------------------- the Counting House
## A room with panelled walls. They are low on the south side, so that you can see in. gaps: x of the tiles left open, for the north and the south wall.
static func _room(p: Plot, x: int, z: int, w: int, h: int, floor_t: int, north: Array, south: Array) -> void:
	p.rect(x, z, w, h, floor_t)
	for i in w:
		if not x + i in north: p.wall_piece("hall_wall", x + i, z, MapData.N)
		if not x + i in south: p.wall_piece("hall_wall_low", x + i, z + h - 1, MapData.S)
	for j in h:
		p.wall_piece("hall_wall", x, z + j, MapData.WW)
		p.wall_piece("hall_wall", x + w - 1, z + j, MapData.E)
	for c: Array in [[x, z], [x + w, z]]: p.put("hall_post", c[0], c[1])

static func _passage(p: Plot, x: int, z: int, w: int, h: int) -> void:
	p.rect(x, z, w, h, T.CARPET)
	for j in h:
		p.wall_piece("hall_wall_low", x, z + j, MapData.WW)
		p.wall_piece("hall_wall_low", x + w - 1, z + j, MapData.E)

static func _inside(m: MapData, p: Plot) -> void:
	var h := m.cave("The Counting House", 30, 56, "counting", "hall")
	_room(h, 4, 41, 22, 12, T.TILES, [14, 15], [14, 15])
	_passage(h, 14, 38, 2, 3)
	_room(h, 4, 23, 22, 15, T.DARKWOOD, [14, 15], [14, 15])
	_passage(h, 14, 20, 2, 3)
	_room(h, 4, 5, 22, 15, T.SLATE, [14, 15], [14, 15])
	_passage(h, 14, 2, 2, 3)
	h.rect(14, 53, 2, 1, T.CARPET)
	h.rect(14, 41, 2, 12, T.CARPET)
	# the waiting room
	h.obj("number_post", 12, 50)
	h.obj("clerk_window", 9, 42)
	h.npc("quill_desk", 10, 41, 0)
	h.npc("waiting_39", 19, 47, 0); h.put("bench", 19.5, 47.55, 0)
	for a: Array in [["bench", 18.5, 50.5, 0], ["bench", 22.0, 50.5, 0], ["bench", 6.5, 47.5, 0], ["bench", 6.5, 50.5, 0], ["hat_stand", 24.5, 42.5, 0], ["planter", 4.6, 41.6, 0], ["candle_stand", 12.5, 41.7, 0], ["candle_stand", 17.5, 41.7, 0], ["ledger_stack", 5.5, 43.5, 20]]: h.put(a[0], a[1], a[2], a[3], 1, 0, true)
	for a: Array in [["painting", 20.5, 41.12, 0], ["painting", 22.5, 41.12, 0], ["tapestry", 7.0, 41.12, 180]]: h.put(a[0], a[1], a[2], a[3])
	h.obj("hall_gate_a", 14, 39)
	# the hall of halves
	h.rect(8, 27, 14, 8, T.CARPET)
	for x in [5, 7, 9, 18, 20, 22]: h.put("tally_rack", x + 1.0, 23.5, 0); h.block(x, 23, 2, 1)
	for z in [26, 29, 32]:
		h.put("tally_rack", 4.5, z + 1.0, 90); h.block(4, z, 1, 2)
	h.obj("great_grate", 25, 28, 3)
	h.obj("halves_table", 13, 30)
	for a: Array in [["candle_stand", 8.5, 26.5, 0], ["candle_stand", 21.5, 26.5, 0], ["candle_stand", 8.5, 35.5, 0], ["candle_stand", 21.5, 35.5, 0], ["ledger_stack", 6.5, 36.5, 0], ["ledger_stack", 24.5, 36.5, 30]]: h.put(a[0], a[1], a[2], a[3], 1, 0, true)
	for a: Array in [["clerk_desk", 9.5, 28.5, 90], ["clerk_desk", 9.5, 32.5, 90], ["clerk_desk", 20.5, 28.5, -90], ["clerk_desk", 20.5, 32.5, -90], ["f_globe_1", 18.0, 36.5, 0], ["f_chair_2", 23.5, 26.5, 215], ["f_chair_2", 23.5, 31.5, -35], ["hat_stand", 24.5, 24.5, 0],
		["ledger_stack", 11.5, 24.5, 15], ["ledger_stack", 17.4, 24.4, 60], ["ledger_stack", 5.4, 35.0, 100], ["ledger_stack", 10.4, 36.4, 40]]: h.put(a[0], a[1], a[2], a[3], 1, 0, true)
	for a: Array in [["painting", 12.4, 23.12, 0], ["painting", 17.6, 23.12, 0]]: h.put(a[0], a[1], a[2], a[3])
	h.obj("hall_gate_b", 14, 21)
	# the hall of sums
	for z in [9, 12, 15]: for x in [7, 10, 18, 21]: h.put("clerk_desk", x + 0.5, z + 0.5, 0, 1, 0, true)
	for a: Array in [["ledger_stack", 5.5, 6.5, 0], ["ledger_stack", 6.6, 6.0, 30], ["ledger_stack", 24.0, 6.4, 10], ["big_scales", 9.5, 6.5, 0], ["big_scales", 20.5, 6.5, 0], ["candle_stand", 12.5, 6.5, 0], ["candle_stand", 17.5, 6.5, 0], ["candle_stand", 5.5, 18.5, 0], ["candle_stand", 24.5, 18.5, 0], ["bookshelf", 4.6, 10.5, 90], ["bookshelf", 25.4, 10.5, -90]]: h.put(a[0], a[1], a[2], a[3], 1, 0, true)
	h.obj("page_desk", 14, 11, 0)
	for a: Array in [["iron_auditor", 6, 16, 2], ["iron_auditor", 22, 16, 2], ["iron_auditor", 12, 16, 2]]: h.npc(a[0], a[1], a[2], a[3])
	# the office, with the one window that is lit
	var o := m.cave("The Tallyman's Office", 24, 22, "counting", "hall")
	_room(o, 2, 3, 20, 16, T.TILES, [], [11, 12])
	for j in 3: for i in 4: o.rect(2 + i * 5, 7 + j * 4, 5, 4, T.SLATE if (i + j) % 2 == 0 else T.DARKWOOD)
	o.rect(11, 19, 2, 1, T.CARPET)
	o.obj("tally_desk", 10, 5)
	o.npc("tallyman_seat", 11, 3, 0)
	o.npc("tally_paper", 11, 3, 0)
	o.put("f_chair_4", 11.5, 3.35, 0, 1.2)
	o.obj("office_grate", 2, 11, 1); o.obj("office_grate", 21, 11, 3)
	for a: Array in [["bookshelf", 4.5, 3.6, 180], ["bookshelf", 6.0, 3.6, 180], ["bookshelf", 18.0, 3.6, 180], ["bookshelf", 19.5, 3.6, 180], ["hat_stand", 2.7, 3.8, 0], ["ledger_stack", 20.8, 4.6, 0], ["candle_stand", 8.5, 4.5, 0], ["candle_stand", 15.5, 4.5, 0]]: o.put(a[0], a[1], a[2], a[3], 1, 0, true)
	o.put("painting", 8.0, 3.12, 0); o.put("painting", 16.4, 3.12, 0); o.put("lit_window", 12.0, 3.1, 0)
	# Everything else goes against the walls. The middle is wanted.
	o.furnish([["file_shelf", 2.6, 8.4, 90], ["file_shelf", 2.6, 15.6, 90], ["file_shelf", 21.4, 8.4, -90], ["file_shelf", 21.4, 15.6, -90], ["ledger_stack", 2.8, 18.2, 15], ["ledger_stack", 3.8, 18.5, 70], ["ledger_stack", 21.2, 18.3, 40], ["ledger_stack", 2.7, 6.0, 0],
		["bench", 6.8, 18.4, 180], ["bench", 17.2, 18.4, 180], ["f_clock_1", 9.4, 18.5, 180], ["umbrella_stand", 14.6, 18.4, 0], ["big_scales", 19.4, 18.2, 160]])
	# where the long table stands
	var d := m.cave("The Long Table", 28, 24, "counting", "hall")
	_room(d, 2, 3, 24, 18, T.TILES, [], [13, 14])
	d.rect(5, 9, 18, 10, T.DARKWOOD)
	d.rect(13, 21, 2, 1, T.CARPET)
	d.put("long_table", 14.0, 5.5, 0); d.block(9, 5, 10, 1)
	for i in 7: d.put("chair", 9.8 + 1.4 * i, 4.4, 0)
	d.block(9, 4, 10, 1)
	d.obj("host_bell", 20, 6)
	d.obj("your_chair", 7, 5, 0)
	for a: Array in [["candle_stand", 4.5, 4.5, 0], ["candle_stand", 23.5, 4.5, 0], ["candle_stand", 3.5, 19.5, 0], ["candle_stand", 24.5, 19.5, 0], ["f_larder_2", 3.5, 8.5, 90], ["f_sink_1", 3.5, 10.5, 90]]: d.put(a[0], a[1], a[2], a[3], 1, 0, true)
	for a: Array in [["tapestry", 6.0, 3.12, 180], ["tapestry", 22.0, 3.12, 180], ["painting", 11.0, 3.12, 0], ["painting", 17.0, 3.12, 0]]: d.put(a[0], a[1], a[2], a[3])
	d.furnish([["fc_dresser", 2.7, 6.5, 90], ["f_fireplace_1", 2.7, 13.0, 90], ["la_armchair", 3.0, 15.4, 70], ["la_armchair", 3.0, 17.2, 90], ["f_clock_1", 25.3, 8.6, -90], ["piano", 25.2, 12.6, -90], ["hat_stand", 25.3, 15.8, 0], ["umbrella_stand", 25.3, 16.8, 0],
		["bench", 8.4, 20.4, 180], ["bench", 19.6, 20.4, 180], ["planter", 5.4, 20.3, 0], ["planter", 22.6, 20.3, 0], ["f_larder_1", 25.3, 6.4, -90]])
	for k in 8: d.put("chair", 9.5 + 1.28 * k, 6.75, 180)
	d.block(9, 6, 10, 1)
	# the ways in and out
	p.link("counting_door", DOOR.x, DOOR.y, 0, h, "counting_out", 14, 53, 2, [0, 1], [0, -1])
	h.link("office_door", 14, 2, 0, o, "office_out", 11, 19, 2, [0, 1], [0, -1])
	h.link("table_door", 25, 46, 3, d, "table_out", 13, 21, 2, [-1, 0], [0, -1])

static func build_late(m: MapData) -> void:
	# The coach's other stop, on the west side of the square in Tallowgate.
	m.obj("coach_stop", COACH.x, COACH.y, 0, {"travel": ["coach", "tallowgate"]})
	m.npc("norris", COACH.x + 2, COACH.y + 2, 1)
	# Hearthmoor, afterwards.
	m.obj("statue_plinth", STATUE.x, STATUE.y)
	m.obj("change_stall", 91, 184)
	m.npc("tally_stall", 92, 183, 0)
	m.objects = m.objects.filter(func(o: Dictionary) -> bool: return not (Rect2i(BENCH.x - 2, BENCH.y - 2, 5, 5).has_point(Vector2i(o.x, o.z)) and Ground.TREES.has(o.id)))
	m.obj("quill_seat", BENCH.x, BENCH.y, 1)
	m.obj("bench_slice", BENCH.x, BENCH.y + 1)
	m.npc("quill_bench", BENCH.x, BENCH.y - 1, 0)
	m.npc("reeve_out", 83, 92, 1)
	m.npc("reeve_shop", 78, 57, 0)
	m.areas.append({"rect": Rect2i(BENCH.x - 3, BENCH.y - 3, 6, 7), "name": "The bench by the river", "track": "", "climate": ""})
	for k: String in BARRICADES: m.obj("barricade", BARRICADES[k].x, BARRICADES[k].y); m.obj("barricade", BARRICADES[k].x + 2, BARRICADES[k].y)
