extends RefCounted
## The Long Dry: a desert in the east. The harbour and the walled city of Tamarisk in the west, a canyon in the north, the Walking Dunes in the
## middle, a salt flat in the south-east, and a buried city in the east. Places are counted from the corner of the plot.
const T := MapData.T
const N := MapData.N
const E := MapData.E
const S := MapData.S
const WW := MapData.WW
const AT := Vector2i(300, 16)
## Where the ship puts you down: Saltwhistle, Tallowgate and Tamarisk, as map tiles.
const SHIP_AT := [[70, 109], [118, 159], [320, 88]]
const CITY := Rect2i(34, 40, 64, 64)
const ROOFS := "res://scripts/content/sands/roofs.gd"
## The cairns across the dunes, in order.
const CAIRNS := [[124, 72], [132, 64], [127, 53], [136, 45], [145, 53]]
## The court in front of the tomb: the sunstone, the mirrors as [x, z], and the tile in front of the door that the light has to reach.
const SUN := Vector2i(157, 50)
const MIRRORS := [[162, 50], [162, 46], [168, 46], [168, 53], [174, 53], [162, 53]]
const PILLARS := [[165, 53]]
const LIT := Vector2i(174, 44)
## The race track, and the lanes on it.
const TRACK := Rect2i(29, 107, 33, 20)

static func build(m: MapData) -> void:
	var p := m.plot("The Long Dry", AT.x, AT.y, 190, 140)
	_land(p)
	_harbour(p)
	_city(p)
	_canyon(m, p)
	_dunes(p)
	_camp(p)
	_salt(p)
	_ruins(p)
	_south(p)
	_ridge(p, [[150, 0], [150, 20], [149, 38], [150, 56]])
	_ridge(p, [[150, 61], [151, 74], [150, 88], [164, 89], [178, 88], [189, 89]], 0.62)
	p.obj("haze_gate", 150, 57, 1)
	p.block(150, 60)
	_wild(p)
	_names(p)
	_below(m, p)

# ---------------------------------------------------------------- the ground
static func _land(p: Plot) -> void:
	p.blob(95, 69, 91, 66, T.SAND, 0.03, -1, 5.0)
	p.blob(95, 69, 87, 62, T.DESERT, 0.04, -1, 5.0)
	p.blob(130, 134, 22, 16, T.DRYGRASS, 0.2, T.DESERT)
	p.blob(130, 137, 16, 8, T.DRYGRASS, 0.1, T.SAND)
	p.rect(125, 128, 11, 12, T.DRYGRASS)
	p.blob(86, 122, 30, 12, T.DRYGRASS, 0.25, T.DESERT)
	p.blob(8, 71, 12, 12, T.WATER, 0.05)
	p.blob(21, 71, 4, 13, T.SAND, 0.1, T.DESERT)
	for b: Array in [[58, 116, 6, 4], [112, 118, 8, 5], [140, 122, 6, 5], [20, 100, 6, 5]]: p.blob(b[0], b[1], b[2], b[3], T.CLAY, 0.3, T.DESERT)
	# hills
	p.hill(22, 34, 15, 15, 3.0)
	p.hill(14, 104, 12, 14, 2.2)
	for d: Array in [[129, 60, 19, 15, 3.0], [138, 38, 17, 16, 3.4], [120, 46, 15, 13, 2.6], [142, 68, 13, 14, 2.6], [132, 80, 13, 9, 1.8], [118, 62, 12, 10, 2.0], [140, 24, 14, 13, 2.6]]: p.hill(d[0], d[1], d[2], d[3], d[4])
	p.hill(172, 78, 12, 10, 2.0)
	p.hill(112, 128, 14, 9, 1.6)
	p.hill(18, 122, 12, 10, 1.8)

static func _paths(p: Plot) -> void:
	p.path([[20, 72], [34, 72]], 4, T.TILES)
	p.path([[97, 72], [104, 74], [112, 82]], 3, T.GRAVEL)
	p.path([[66, 103], [66, 108], [78, 114], [94, 112], [112, 122], [130, 128], [130, 140]], 3, T.GRAVEL)
	p.path([[66, 40], [66, 36]], 4, T.GRAVEL)
	p.path([[118, 90], [128, 98], [141, 104]], 2, T.GRAVEL)
	p.path([[152, 58], [158, 62], [168, 56], [171, 49]], 3, T.GRAVEL)
	p.path([[66, 108], [62, 112]], 3, T.GRAVEL)
	p.path([[24, 70], [24, 56], [22, 44]], 2, T.GRAVEL)
	p.path([[116, 80], [122, 74]], 2, T.GRAVEL)
	p.path([[158, 62], [162, 74], [172, 80]], 2, T.GRAVEL)

# ---------------------------------------------------------------- the harbour and the great sundial
static func _harbour(p: Plot) -> void:
	_paths(p)
	for x in range(9, 21): for z in range(71, 74): if p.g(x, z) == T.WATER or p.g(x, z) == T.SAND: p.dock(x, z, 90)
	p.put("sands_ship", 6.4, 72.0, 0, 1, -0.35)
	p.m.sea_rocks.append([p.x0 + 6, p.z0 + 72, 5])
	_house(p, 22, 60, 8, 7, [[26, 66, S]], T.DARKWOOD, {"tint": "#2f8a84", "sign": "boat_skiff", "canopy": "#2f8a84"}, "wall")
	p.put("table", 24.5, 62.5, 0, 1, 0, true); p.put("sands_ledgers", 26.5, 60.6, 0, 0.8, 0); p.block(25, 60, 3, 1); p.put("sands_rug_b", 26, 64.2, 90); p.put("chair", 24.5, 63.5, 180, 1, 0, true)
	_house(p, 22, 79, 9, 7, [[26, 79, N]], T.DARKWOOD, {"tint": "#b5403a", "sign": "merchant_salvage"}, "wall")
	for a: Array in [["crate_stack", 23.5, 84.5], ["barrel_group", 29.5, 84.5], ["sacks", 24.5, 80.6], ["sands_rugs", 28.5, 81.5], ["sands_packs", 25.5, 84.5], ["crate", 30.4, 82.5]]: p.put(a[0], a[1], a[2], 0, 1, 0, true)
	p.npc("harbourmaster", 23, 69, 1)
	p.npc("marl", 21, 74, 0)
	p.obj("ship_sign", 20, 70, 0, {"travel": ["ship", "tamarisk"]})
	for a: Array in [["crate_stack", 21.5, 67.5], ["barrel_group", 21.5, 76.5], ["sands_pots", 26.5, 76.5], ["sacks", 29.5, 69.0], ["sands_lantern", 24.5, 69.0], ["sands_lantern", 30.5, 75.5], ["sands_packs", 28.5, 77.5], ["crane", 18.5, 66.5]]: p.put(a[0], a[1], a[2], 0, 1, 0, true)
	for a: Array in [["sands_palm_tall", 20.5, 62.5], ["sands_palm_tall", 31.5, 68.5], ["sands_palm_small", 32.5, 76.8], ["sands_datepalm_bare", 19.8, 82.5], ["sands_palm_tall", 32.5, 58.5], ["sands_palm_small", 20.6, 86.5]]: p.put(a[0], a[1], a[2], (a[1] as float) * 40.0, 1, 0, true)
	p.obj("fish_net", 17, 66); p.obj("fish_net", 16, 79)
	# the Gnomon and its hours
	p.level(17, 32, 10, 10)
	p.put("sands_gnomon", 22, 37, 0, 1.0)
	p.block(18, 33, 8, 8)
	p.obj("gnomon_plate", 22, 42)
	for i in 12:
		var a := TAU * i / 12.0
		var x := 22.0 + cos(a) * 9.4
		var z := 37.0 + sin(a) * 9.4
		p.put("sands_hourstone", floorf(x) + 0.5, floorf(z) + 0.5, 90.0 - rad_to_deg(a), 1.1, 0, true)

# ---------------------------------------------------------------- the city
static func _house(p: Plot, x: int, z: int, w: int, h: int, doors: Array, floor_t: int, look: Dictionary, style := "wall", up := -1) -> Array:
	var b := p.building(x, z, w, h, doors, style, floor_t, look.get("tint", "#b5403a"))
	var k := {"roof_by": ROOFS, "chimney": 0.0, "stone": "#dcbf90", "timber": "#d4ae7c", "plaster": ["#ecd3a8", "#e6c898", "#f0dcb8", "#dfb98a"][(x * 3 + z) % 4], "trim": look.get("tint", "#b5403a"), "floors": 1}
	k.merge(look, true)
	b.roof["look"] = k
	return [b, b.up(up) if up >= 0 else null]

static func _city(p: Plot) -> void:
	var c := CITY
	p.level(c.position.x - 1, c.position.y - 1, c.size.x + 2, c.size.y + 2)
	var gates: Array = []
	for i in 4: gates.append_array([[34, 70 + i], [97, 70 + i], [64 + i, 40], [64 + i, 103]])
	p.fence(c.position.x, c.position.y, c.size.x, c.size.y, gates, "sands_wall")
	for t: Array in [[34, 40], [98, 40], [34, 104], [98, 104], [34, 55], [98, 55], [34, 88], [98, 88], [50, 40], [82, 40], [50, 104], [82, 104]]: p.put("sands_tower", t[0], t[1]); p.block(t[0] - 1, t[1] - 1, 2, 2)
	for g: Array in [[34.0, 72.0, 90], [98.0, 72.0, 90], [66.0, 40.0, 0], [66.0, 104.0, 0]]: p.put("sands_gate", g[0], g[1], g[2])
	# streets
	p.rect(36, 53, 60, 3, T.TILES)
	p.rect(35, 70, 20, 4, T.TILES); p.rect(78, 70, 20, 4, T.TILES)
	p.rect(36, 86, 60, 3, T.TILES)
	p.rect(64, 82, 4, 22, T.TILES); p.rect(64, 41, 4, 3, T.TILES)
	p.rect(53, 60, 27, 25, T.TILES); p.rect(58, 56, 16, 5, T.TILES)
	p.rect(45, 53, 2, 35, T.TILES); p.rect(87, 53, 2, 35, T.TILES)
	p.rect(53, 41, 3, 13, T.TILES); p.rect(76, 41, 1, 13, T.DESERT); p.rect(64, 40, 4, 1, T.TILES)
	p.path([[55, 42], [64, 42]], 2, T.TILES)
	# the oasis
	p.blob(66.5, 73, 11.5, 9, T.GRASS, 0.05, -1, 2.6)
	p.blob(66.5, 73, 8.4, 6.2, T.WATER, 0.06, -1, 2.4)
	for a: Array in [[56.6, 66.5], [60.4, 65.0], [72.8, 65.2], [76.4, 67.4], [56.4, 78.6], [60.6, 81.0], [73.4, 80.8], [77.0, 77.6], [55.8, 73.0]]: p.put(["sands_palm_tall", "sands_datepalm_bare", "sands_palm_small"][int(a[0]) % 3], a[0], a[1], a[0] * 77.0, 1, 0, true)
	for a: Array in [[57, 70], [77, 72], [66, 65], [68, 81]]: p.obj("date_palm", a[0], a[1], a[0] % 4)
	for a: Array in [[58, 71], [75, 75], [64, 66], [69, 80]]: _bank(p, a[0], a[1])
	p.dress(["sands_rushes", "flowers", "grass_tuft", "fern", "flowers", "grass_tuft"], 54, 63, 26, 20, 80, [T.GRASS])
	for a: Array in [[62.5, 75.5], [70.0, 70.6], [66.4, 77.4], [64.0, 69.4]]: p.put("sands_lily", a[0], a[1], a[0] * 50.0, 1.2, -0.40)
	_palace(p)
	# banks and books
	_house(p, 37, 43, 8, 9, [[41, 51, S]], T.MARBLE, {"tint": "#37508f", "sign": "coins", "stone": "#e4c898"}, "stonewall")
	for i in 4: p.obj("bank_booth", 39 + i, 46, 0); p.wall(39 + i, 46, N)
	p.put("counter", 37.5, 46.5, 0, 1, 0, true); p.put("counter", 38.5, 46.5, 0, 1, 0, true); p.put("counter", 43.5, 46.5, 0, 1, 0, true)
	p.npc("banker", 40, 45, 0); p.npc("banker", 42, 45, 0)
	p.obj("exchange", 38, 49, 1); p.npc("clerk", 37, 49, 0)
	p.put("sands_rug_a", 41.5, 49.4); p.put("sands_jar", 44.4, 50.4, 0, 1, 0, true); p.put("sands_jar", 44.4, 48.4, 0, 0.8, 0, true)
	var hours := _house(p, 47, 43, 7, 9, [[50, 51, S]], T.BLUECARPET, {"tint": "#37508f", "sign": "night_page", "dome": "#37508f", "stone": "#e4c898"}, "stonewall", T.DARKWOOD)
	(hours[0] as Building).stairs(5, 2)
	p.npc("quarter", 49, 47, 1)
	p.put("sands_ledgers", 48.4, 43.5, 0, 0.9); p.block(47, 43, 3, 1); p.put("table", 48.5, 49.5, 0, 1, 0, true); p.put("chair", 49.5, 49.5, 90, 1, 0, true); p.put("sands_brazier", 53.4, 50.4, 0, 0.7, 0, true)
	var books: Plot = hours[1]
	for a: Array in [[1, 0], [1, 7]]: books.put("sands_ledgers", a[0] + 0.5, a[1] + (0.5 if a[1] == 0 else 1.0), 0 if a[1] == 0 else 180, 0.95); books.block(a[0] - 1, a[1] if a[1] == 0 else 8, 3, 1)
	books.obj("night_shelf", 4, 7, 2)
	books.put("sands_rug_b", 3.5, 4.2); books.put("candle_stand", 0.5, 4.5, 0, 1, 0, true); books.put("table", 2.5, 5.0, 0, 1, 0, true)
	# baths
	_house(p, 77, 43, 10, 9, [[81, 51, S]], T.MARBLE, {"tint": "#3fb8b0", "sign": "bucket_water", "dome": "#3fb8b0", "stone": "#ecd6ac"}, "stonewall")
	for z in 3: for x in 6: p.put("sands_bath", 79.5 + x, 45.5 + z); p.block(79, 45, 6, 3)
	for a: Array in [["sands_column", 78.5, 44.5], ["sands_column", 85.5, 44.5], ["sands_column", 78.5, 48.5], ["sands_column", 85.5, 48.5], ["sands_screen", 84.5, 50.4], ["bench", 79.0, 50.4]]: p.put(a[0], a[1], a[2], 0, 0.7, 0, true)
	p.npc("halfpenny", 82, 49, 1)
	# the temple of Noon
	var temple := _house(p, 88, 43, 8, 10, [[91, 52, S]], T.MARBLE, {"tint": "#e0a236", "sign": "holy_symbol", "dome": "#e0a236", "stone": "#f0dcb0"}, "stonewall", T.TILES)
	(temple[0] as Building).stairs(6, 7)
	p.obj("altar", 91, 44); p.npc("noon", 92, 48, 2)
	for a: Array in [["sands_brazier", 89.5, 44.5], ["sands_brazier", 94.5, 44.5]]: p.put(a[0], a[1], a[2], 0, 1, 0, true)
	p.put("sands_rug_a", 92, 47.6)
	for a: Array in [["bench", 90.0, 49.5], ["bench", 90.0, 51.0]]: p.put(a[0], a[1], a[2], 180, 1, 0, true)
	var lens: Plot = temple[1]
	lens.put("sands_sunstone", 3.5, 3.5, 0, 1, 0, true); lens.put("sands_divan", 1.5, 7.5, 90, 1, 0, true); lens.put("sands_rug_c", 3.6, 6.4); lens.put("bookshelf", 1.5, 0.7, 180, 1, 0, true); lens.npc("sands_folk", 5, 5, 2)
	_shops(p)
	_houses(p)
	_bazaar(p)

static func _palace(p: Plot) -> void:
	var b := p.building(57, 44, 18, 12, [[65, 55, S], [66, 55, S]], "stonewall", T.MARBLE, "#7a2f5a")
	b.roof["look"] = {"roof_by": ROOFS, "chimney": 0.0, "stone": "#f0dcb2", "timber": "#c09a68", "plaster": "#f0dcb8", "trim": "#7a2f5a", "tint": "#7a2f5a", "dome": "#2f8a84", "tall": 0.4, "sign": "hollow_crown"}
	var top := b.up(T.CARPET)
	b.stairs(16, 3)
	p.rect(64, 48, 4, 8, T.CARPET)
	p.put("sands_throne", 66.0, 46.0, 0, 0.8); p.block(65, 45, 2, 2)
	p.npc("regent", 66, 49, 1); p.npc("dosh", 63, 50, 1)
	for x: float in [62.5, 69.5]: for z: float in [48.5, 52.5]: p.put("sands_column", x, z, 0, 0.72, 0, true)
	for a: Array in [["sands_brazier", 63.5, 45.5], ["sands_brazier", 68.5, 45.5], ["sands_kingstatue", 58.8, 54.0]]: p.put(a[0], a[1], a[2], 0, 0.8, 0, true)
	p.put("tapestry", 61.5, 44.2, 180); p.put("tapestry", 70.5, 44.2, 180)
	# the kitchen, behind a wall on the west side
	for z in range(44, 53): p.wall(60, z, E); p.wall_piece("sands_innerwall", 60, z, E)
	p.rect(57, 44, 4, 9, T.STONE)
	p.obj("range", 57, 44, 0); p.obj("kitchen_chest", 57, 50, 1)
	for a: Array in [["sands_potshelf", 59.4, 44.5], ["table", 57.5, 47.5], ["sands_jar", 60.4, 50.5], ["sacks", 57.5, 52.0]]: p.put(a[0], a[1], a[2], 0, 0.8, 0, true)
	p.block(60, 44)
	# upstairs: the King's dining room
	top.obj("supper_table", 8, 4)
	top.npc("king_ghost", 9, 3, 0)
	top.put("chair", 9.5, 3.4, 180)
	top.put("sands_rug_a", 9.5, 7.6, 90); top.put("sands_rug_b", 4.0, 5.0)
	for a: Array in [["sands_divan", 3.5, 1.0, 180], ["sands_divan", 13.0, 10.6, 0], ["sands_screen", 13.0, 1.0, 0], ["bed", 1.5, 9.0, 0], ["sands_jar", 0.6, 4.5, 0], ["candle_stand", 6.5, 2.5, 0], ["candle_stand", 12.5, 5.5, 0], ["sands_lowtable", 4.5, 3.4, 0], ["bookshelf", 6.5, 11.5, 0], ["sands_kingstatue", 1.6, 1.4, 0]]: top.put(a[0], a[1], a[2], a[3], 1, 0, true)
	top.block(3, 0); top.block(12, 10); top.block(0, 1)
	top.put("tapestry", 5.5, 0.2, 180); top.put("tapestry", 10.5, 0.2, 180); top.put("painting", 8.5, 0.2, 0)
	top.npc("sands_noble", 12, 8, 2)
	p.npc("sands_noble", 71, 52, 2); p.npc("sands_noble", 63, 57, 3)
	# the square in front
	p.obj("sands_fountain", 65, 58)
	for x: float in [60.5, 72.5]: p.put("sands_kingstatue", x, 57.8, 0, 1.1, 0, true); p.block(int(x), 57)
	for a: Array in [[58.5, 60.5], [74.5, 60.5], [62.5, 61.5], [70.5, 61.5]]: p.put("sands_lantern", a[0], a[1], 0, 1, 0, true)
	for a: Array in [[58.5, 57.5], [74.5, 57.5]]: p.put("planter", a[0], a[1], 0, 1.1, 0, true)

static func _shops(p: Plot) -> void:
	# the smithy
	_house(p, 37, 58, 8, 8, [[44, 61, E]], T.STONE, {"tint": "#54565a", "sign": "caravan_sabre", "stone": "#d0ae80"}, "stonewall")
	p.obj("furnace", 38, 58); p.obj("anvil", 40, 62); p.obj("anvil", 42, 62); p.npc("hamm", 42, 60, 1)
	for a: Array in [["weapon_rack", 41.5, 65.4, 0], ["barrel", 37.5, 64.5, 0], ["crate", 38.5, 65.4, 0], ["weapon_rack", 43.5, 58.6, 180]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	# the jeweller
	_house(p, 47, 58, 6, 6, [[52, 60, E]], T.CARPET, {"tint": "#3fb8b0", "sign": "turquoise_amulet"})
	p.npc("dray", 49, 60, 1); p.put("counter", 50.5, 58.6, 0, 1, 0, true); p.put("counter", 49.5, 58.6, 0, 1, 0, true); p.put("table", 48.5, 62.5, 0, 1, 0, true); p.put("sands_rug_c", 50.4, 61.6); p.put("sands_jar", 47.5, 58.6, 0, 0.8, 0, true)
	# spices, under their own cloth
	_house(p, 81, 58, 6, 6, [[81, 60, WW]], T.WOOD, {"tint": "#e08a2a", "sign": "cardamom", "canopy": "#e0a236"})
	p.npc("zaffer", 83, 60, 1)
	for a: Array in [["sands_potshelf", 84.4, 58.5, 0], ["sacks", 82.5, 58.6, 0], ["sands_pots", 85.5, 62.4, 0], ["sacks", 83.5, 63.0, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.block(85, 58)
	# cloth
	_house(p, 89, 57, 7, 8, [[89, 60, WW]], T.WOOD, {"tint": "#5a3f86", "sign": "duskweave", "canopy": "#5a3f86"})
	p.npc("oum", 91, 60, 1); p.obj("loom", 93, 58); p.obj("spinning_wheel", 95, 61)
	for a: Array in [["sands_rugs", 94.5, 63.4, 90], ["sands_rugs", 91.0, 63.6, 90], ["chair", 91.5, 58.6, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.put("sands_rug_a", 92.4, 61.0); p.put("tapestry", 91.5, 57.2, 180)
	# the inn
	var inn := _house(p, 36, 75, 9, 10, [[44, 79, E]], T.DARKWOOD, {"tint": "#b5643a", "sign": "cardamom_coffee", "canopy": "#b5403a"}, "wall", T.WOOD)
	(inn[0] as Building).stairs(1, 1)
	p.npc("bassa", 40, 77, 1); p.obj("range", 39, 75, 0); p.put("counter", 41.5, 75.6, 0, 1, 0, true); p.put("counter", 42.5, 75.6, 0, 1, 0, true); p.put("barrel_group", 44.2, 75.8, 0, 0.8, 0, true)
	for a: Array in [["sands_lowtable", 38.5, 80.5, 0], ["sands_lowtable", 41.5, 82.5, 0], ["sands_divan", 37.0, 83.6, 90], ["sands_divan", 41.5, 84.4, 0], ["sands_divan", 36.6, 80.5, 90]]: p.put(a[0], a[1], a[2], a[3], 0.9, 0, true)
	p.put("sands_rug_a", 40.0, 81.0, 90); p.npc("sands_folk", 39, 82, 1); p.npc("sands_folk", 42, 80, 2)
	var beds: Plot = inn[1]
	for a: Array in [["bed", 6.5, 1.5, 0], ["bed", 4.5, 1.5, 0], ["bed", 6.5, 8.5, 180], ["bed", 3.5, 8.5, 180], ["table", 7.5, 5.0, 0], ["sands_screen", 5.5, 5.2, 90], ["sands_jar", 0.6, 9.4, 0]]: beds.put(a[0], a[1], a[2], a[3], 1, 0, true)
	beds.put("sands_rug_b", 3.0, 5.0); beds.npc("sands_folk", 3, 5, 2)
	# general goods
	_house(p, 47, 76, 6, 6, [[52, 78, E]], T.WOOD, {"tint": "#2f8a84", "sign": "waterskin"})
	p.npc("wadi", 49, 78, 1)
	for a: Array in [["crate_stack", 47.6, 80.5, 0], ["sands_packs", 49.5, 80.9, 0], ["bookshelf", 49.5, 76.4, 180], ["barrel", 47.5, 76.6, 0], ["counter", 50.5, 76.6, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	# the potter
	_house(p, 81, 76, 6, 8, [[81, 79, WW]], T.CLAY, {"tint": "#a8623c", "sign": "clay_jar"})
	p.npc("tibb", 84, 81, 1); p.obj("potters_wheel", 83, 77); p.obj("clay_kiln", 85, 77)
	for a: Array in [["sands_potshelf", 83.0, 83.5, 180], ["sands_pots", 86.4, 81.5, 0], ["sands_jar", 85.4, 83.4, 0]]: p.put(a[0], a[1], a[2], a[3], 0.9, 0, true)
	p.block(82, 83, 2, 1)
	# Kesh, who sells old things
	_house(p, 89, 76, 7, 8, [[89, 79, WW]], T.WOOD, {"tint": "#6a8a5a", "sign": "teaspoon"})
	p.npc("kesh", 91, 79, 1)
	for a: Array in [["sands_kingstatue", 94.4, 77.8, 0], ["sands_sarcophagus", 94.0, 81.8, 0], ["sands_potshelf", 91.5, 76.6, 0], ["tombstone", 92.5, 82.8, 0], ["f_globe_1", 90.5, 82.5, 0]]: p.put(a[0], a[1], a[2], a[3], 0.8, 0, true)
	p.block(94, 80, 1, 3); p.block(92, 76)

static func _houses(p: Plot) -> void:
	# [x, z, w, h, door, colour, upstairs, beds...]
	for h: Array in [[36, 91, 8, 7, [40, 91, N], "#b5403a", false], [46, 91, 7, 7, [49, 91, N], "#37508f", true], [55, 91, 8, 6, [59, 91, N], "#e0a236", false], [70, 91, 8, 7, [73, 91, N], "#2f8a84", true], [80, 91, 7, 7, [83, 91, N], "#7a2f5a", false], [89, 91, 7, 8, [92, 91, N], "#b5643a", false], [47, 65, 6, 5, [49, 69, S], "#5a3f86", false], [81, 65, 6, 5, [84, 69, S], "#a8623c", false], [89, 66, 7, 4, [92, 69, S], "#2f8a84", false]]:
		var x: int = h[0]
		var z: int = h[1]
		var made := _house(p, x, z, h[2], h[3], [h[4]], [T.WOOD, T.TILES, T.CARPET][(x + z) % 3], {"tint": h[5]}, "wall", T.WOOD if h[6] else -1)
		var back := z + (h[3] as int) - 1.0
		p.put("sands_rug_%s" % ["a", "b", "c"][x % 3], x + h[2] / 2.0, z + h[3] / 2.0, 90 * (x % 2))
		if h[3] > 5:
			p.put("sands_lowtable", x + 1.6, back - 1.0, 0, 0.9, 0, true)
			if not h[6]: p.put("bed", x + h[2] - 1.5, back - 0.5, 180, 1, 0, true)
			else:
				p.put("sands_divan", x + h[2] - 2.0, back + 0.4, 0, 0.9, 0, true)
				(made[0] as Building).stairs(h[2] - 2, 1)
				var u: Plot = made[1]
				u.put("bed", 1.5, 1.5, 0, 1, 0, true); u.put("bed", 3.5, 1.5, 0, 1, 0, true); u.put("sands_rug_c", 3.0, 4.2, 90); u.put("sands_screen", 1.5, 5.4, 0, 0.9, 0, true); u.put("sands_jar", h[2] - 0.6, h[3] - 0.6, 0, 0.9, 0, true); u.npc("sands_folk", 4, 4, 1)
			p.put("sands_jar", x + 0.6, z + 1.6 if h[4][0] != x else back, 0, 0.8, 0, true)
		else: p.put("sands_divan", x + 1.6, z + 0.6, 180, 0.9, 0, true); p.put("sands_jar", x + h[2] - 0.6, z + 0.6, 0, 0.8, 0, true)

static func _bazaar(p: Plot) -> void:
	p.obj("stall_dates", 55, 62); p.npc("fig", 57, 63, 0)
	p.obj("stall_spice", 76, 62); p.obj("stall_lamps", 60, 83, 2)
	for a: Array in [["sands_stall_rugs", 80.0, 67.5, -90], ["sands_stall_pots", 79.8, 82.5, -90], ["sands_stall_rugs", 53.4, 66.6, 90], ["sands_stall_pots", 72.0, 84.4, 180], ["sands_stall_spice", 53.4, 75.0, 90], ["sands_stall_dates", 79.9, 75.4, -90], ["sands_stall_lamps", 53.2, 83.0, 90]]:
		p.put(a[0], a[1], a[2], a[3])
		if int(a[3]) in [90, -90]: p.block(int(a[1]) if a[3] == 90 else int(a[1] - 0.1), int(a[2] - 1), 1, 2)
		else: p.block(int(a[1] - 1), int(a[2]), 2, 1)
	p.obj("sands_well", 47, 84)
	for a: Array in [[36.5, 69.5], [36.5, 74.5], [95.5, 69.5], [95.5, 74.5], [63.4, 101.5], [68.6, 101.5], [54.5, 57.0], [78.5, 57.0], [46.0, 56.5], [88.0, 56.5], [57.5, 89.5], [79.0, 89.5], [44.5, 89.5], [88.0, 89.5]]: p.put("sands_lantern", a[0], a[1], 0, 1, 0, true)
	for a: Array in [["sands_pots", 55.5, 59.5], ["sands_rugs", 78.4, 59.4], ["crate_stack", 45.5, 57.4], ["basket", 54.5, 64.4], ["basket", 79.4, 64.8], ["sands_jar", 44.5, 67.5], ["sands_pots", 88.5, 68.5], ["sacks", 80.5, 85.4], ["barrel_group", 54.4, 85.4], ["bench", 58.5, 85.4], ["bench", 74.5, 85.4], ["sands_packs", 44.5, 74.6], ["planter", 45.5, 50.5], ["planter", 55.6, 52.4], ["planter", 76.5, 52.4], ["planter", 87.5, 51.4], ["planter", 54.4, 91.5], ["planter", 79.0, 92.5], ["planter", 69.0, 92.5], ["planter", 63.4, 92.5], ["sands_jar", 45.0, 92.5], ["sands_pots", 88.0, 92.6], ["trough", 91.0, 74.8]]: p.put(a[0], a[1], a[2], 0, 1, 0, true)
	for a: Array in [["sands_palm_small", 35.6, 66.5], ["sands_palm_tall", 96.0, 66.0], ["sands_palm_small", 35.6, 89.6], ["sands_palm_tall", 62.8, 99.6], ["sands_palm_tall", 69.4, 99.6], ["sands_palm_tall", 46.0, 100.6], ["sands_palm_small", 54.0, 100.4], ["sands_palm_tall", 78.6, 100.6], ["sands_palm_small", 88.4, 101.0], ["sands_palm_tall", 57.4, 42.2], ["sands_palm_small", 69.8, 42.0], ["sands_palm_tall", 74.6, 42.0], ["sands_palm_small", 87.4, 42.4], ["sands_palm_small", 46.0, 42.2], ["sands_palm_tall", 56.6, 99.4], ["sands_palm_small", 73.0, 100.6]]: p.put(a[0], a[1], a[2], a[1] * 60.0, 1, 0, true)
	p.dress(["sands_scrub", "sands_pebbles", "sands_scrub", "flowers"], 35, 41, 62, 62, 120, [T.DESERT])
	for a: Array in [["gate_guard", 36, 68, 1], ["gate_guard", 95, 68, 1], ["gate_guard", 62, 101, 1], ["sands_merchant", 56, 65, 2], ["sands_merchant", 78, 65, 2], ["sands_merchant", 55, 81, 2], ["sands_merchant", 77, 82, 2], ["sands_merchant", 50, 71, 3], ["sands_merchant", 84, 72, 3], ["sands_folk", 41, 54, 5], ["sands_folk", 58, 54, 5], ["sands_folk", 80, 54, 5], ["sands_folk", 40, 72, 5], ["sands_folk", 92, 72, 5], ["sands_folk", 66, 87, 5], ["sands_folk", 48, 87, 5], ["sands_folk", 86, 87, 5], ["sands_folk", 66, 96, 3], ["sands_folk", 73, 63, 4], ["sands_folk", 60, 62, 4], ["camel", 91, 88, 1]]: p.npc(a[0], a[1], a[2], a[3])
	# outside the gates
	p.obj("gate_rule", 32, 69, 3)
	p.obj("caravan_post", 101, 70, 0, {"travel": ["caravan", "city"]})
	p.npc("camel", 102, 67, 1); p.npc("camel", 105, 69, 1)
	for a: Array in [["sands_trough", 100.5, 67.5], ["sands_haystack", 103.5, 65.5], ["sands_packs", 100.5, 75.5], ["sands_cactus", 32.5, 78.5], ["sands_datepalm_bare", 100.6, 78.4], ["sands_palm_small", 32.4, 65.6], ["sands_palm_tall", 101.4, 63.4], ["sands_palm_tall", 62.0, 36.5], ["sands_palm_small", 69.5, 37.5], ["sands_palm_tall", 62.4, 106.0], ["sands_palm_small", 70.5, 105.6]]: p.put(a[0], a[1], a[2], a[1] * 33.0, 1, 0, true)

# ---------------------------------------------------------------- the canyon
const GORGE := [[66, 34], [72, 31], [82, 28], [90, 21], [102, 18], [112, 23], [116, 31], [114, 38]]
const SPUR := [[82, 28], [76, 20], [64, 15], [54, 17]]

static func _canyon(m: MapData, p: Plot) -> void:
	var gap := func(x: float, z: float) -> float:
		var best := 99.0
		for line: Array in [GORGE, SPUR]: for i in line.size() - 1:
			var a := Vector2(line[i][0], line[i][1])
			var b := Vector2(line[i + 1][0], line[i + 1][1])
			best = minf(best, Vector2(x, z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, b)))
		return best
	for z in range(6, 37): for x in range(44, 124):
		if p.g(x, z) != T.DESERT or z > 35 and x < 100: continue
		var d: float = gap.call(x + 0.5, z + 0.5)
		if d < 3.6: p.rect(x, z, 1, 1, T.CLAY)
		elif d < 9.5: p.rect(x, z, 1, 1, T.ROCKY)
	for line: Array in [GORGE, SPUR]: p.path(line, 2, T.GRAVEL)
	# Rock on both sides, wherever it does not lie in the way.
	var done: Array[Vector2] = []
	for r: float in [6.3, 10.6]:
		for z in range(7, 36): for x in range(44, 122):
			var at := Vector2(x + 0.5, z + 0.5)
			var d: float = gap.call(at.x, at.y)
			if absf(d - r) > 0.8 or p.g(x, z) == T.WATER or p.g(x, z) == T.SAND or (z > 33 and x < 100) or z > 35: continue
			if done.any(func(q: Vector2) -> bool: return q.distance_to(at) < 3.7): continue
			done.append(at)
			var kind: String = ["sands_mesa_a", "sands_mesa_b", "sands_mesa_c"][p.rng.randi() % 3] if r > 7 or p.rng.randf() < 0.5 else ["sands_mesa_a", "sands_mesa_b"][p.rng.randi() % 2]
			_rock(p, kind, at.x, at.y)
	p.put("sands_arch", 98.5, 18.6, 100, 1.25)
	for a: Array in [["rock_fine_clay", 70, 34], ["rock_fine_clay", 75, 33], ["rock_fine_clay", 77, 27], ["rock_fine_clay", 69, 30], ["rock_turquoise", 57, 14], ["rock_turquoise", 60, 18], ["rock_turquoise", 66, 13], ["rock_cobalt", 108, 17], ["rock_cobalt", 110, 24], ["rock_gold", 93, 23], ["rock_gold", 87, 21], ["rock_coal", 112, 28], ["rock_coal", 118, 34]]: _free(p, a[0], a[1], a[2])
	for a: Array in [["sands_raider", 80, 26, 3], ["sands_raider", 88, 23, 3], ["sands_raider", 96, 19, 3], ["sands_raider", 104, 19, 3], ["sands_raider", 72, 18, 3], ["raider_slinger", 92, 20, 3], ["raider_slinger", 108, 21, 3], ["raider_slinger", 68, 16, 3], ["sands_raider", 114, 28, 3], ["raider_slinger", 115, 33, 3]]: p.npc(a[0], a[1], a[2], a[3])
	for a: Array in [["sands_leanto", 61.0, 16.4, 0], ["sands_packs", 63.5, 13.4, 0], ["crate_stack", 58.5, 18.5, 0], ["sands_rugs", 66.5, 17.4, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.obj("campfire", 62, 14); p.obj("caravan_post", 71, 32, 0, {"travel": ["caravan", "canyon"]})
	p.dress(["sands_pebbles", "sands_scrub", "sands_pebbles", "sands_thorn", "bone_bits"], 48, 8, 74, 30, 150, [T.CLAY, T.ROCKY])
	p.dress(["sands_rocks"], 48, 8, 74, 28, 26, [T.ROCKY], true, 0.7, 1.2)
	# what the raiders keep
	var u := m.cave("The Lost Property", 38, 26, "depths", "waiting")
	for b: Array in [[8, 8, 6, 5], [20, 7, 7, 4.5], [30, 10, 6, 6], [27, 20, 7, 4], [13, 19, 8, 4.5]]: u.blob(b[0], b[1], b[2], b[3], T.CAVE, 0.12)
	for a: Array in [[[8, 8], [20, 7]], [[20, 7], [30, 10]], [[30, 10], [27, 20]], [[27, 20], [13, 19]]]: u.path(a, 3, T.CAVE)
	u.cave_walls()
	for a: Array in [["sands_raider", 18, 8, 3], ["sands_raider", 23, 6, 3], ["raider_slinger", 30, 9, 3], ["sands_raider", 31, 12, 3], ["raider_slinger", 27, 20, 3], ["sands_raider", 24, 21, 3], ["raider_slinger", 14, 19, 3], ["sands_raider", 10, 20, 3]]: u.npc(a[0], a[1], a[2], a[3])
	for a: Array in [["torch", 14.5, 7.5], ["torch", 25.5, 9.5], ["torch", 29.5, 16.5], ["torch", 19.5, 20.5], ["sands_rugs", 32.5, 7.5], ["crate_stack", 20.5, 4.5], ["sands_packs", 33.5, 12.5], ["barrel_group", 9.5, 17.5], ["sacks", 7.5, 19.5], ["sands_pots", 28.5, 22.5], ["bed", 24.5, 18.5], ["table", 15.5, 21.5], ["crate", 16.5, 17.0]]: u.put(a[0], a[1], a[2], 0, 1, 0, true)
	u.put("sands_rug_a", 13, 19.4, 90)
	u.obj("rock_turquoise", 34, 9); u.obj("rock_turquoise", 7, 21); u.obj("rock_gold", 21, 3 + 7); u.obj("bank_chest", 5, 6)
	p.link("raider_hole", 55, 15, 0, u, "ladder_out", 7, 6)

static func _rock(p: Plot, kind: String, x: float, z: float, s := 1.0) -> void:
	p.put(kind, x, z, p.rng.randf_range(0, 360), s * p.rng.randf_range(0.92, 1.1))
	for j in range(-2, 3): for i in range(-2, 3):
		if Vector2(i, j).length() < 2.15 * s and p.m.inside(p.x0 + int(x) + i, p.z0 + int(z) + j) and Rect2i(0, 0, p.w, p.h).has_point(Vector2i(int(x) + i, int(z) + j)) and not p.m.taken[p.m.idx(p.x0 + int(x) + i, p.z0 + int(z) + j)]: p.block(int(x) + i, int(z) + j)

## A line of rocks that nobody can walk through.
static func _ridge(p: Plot, pts: Array, s := 1.0) -> void:
	for i in pts.size() - 1:
		var a := Vector2(pts[i][0], pts[i][1])
		var b := Vector2(pts[i + 1][0], pts[i + 1][1])
		var n := int(a.distance_to(b) * 2)
		for k in n + 1:
			var c := a.lerp(b, float(k) / n)
			for j in 2: for q in 2: if Rect2i(0, 0, p.w, p.h).has_point(Vector2i(int(c.x) + q, int(c.y) + j)) and p.g(int(c.x) + q, int(c.y) + j) != T.WATER: p.block(int(c.x) + q, int(c.y) + j)
			if k % (6 if s > 0.8 else 4) == 3 and p.g(int(c.x), int(c.y)) != T.WATER: _rock(p, ["sands_mesa_a", "sands_mesa_b", "sands_mesa_c"][p.rng.randi() % 3], c.x + p.rng.randf_range(-0.5, 0.9), c.y + p.rng.randf_range(-0.5, 0.9), s)

## An object at a place, or on the nearest free tile.
static func _free(p: Plot, id: String, x: int, z: int, extra := {}) -> void:
	for r in 7: for j in range(-r, r + 1): for i in range(-r, r + 1):
		if maxi(absi(i), absi(j)) != r: continue
		var g := p.g(x + i, z + j)
		var k := p.m.idx(p.x0 + x + i, p.z0 + z + j)
		if g in MapData.NO_WALK or g == T.GRAVEL or p.m.blocked[k] or p.m.taken[k]: continue
		p.obj(id, x + i, z + j, (x + z) % 4, extra)
		return

## A fishing spot in the nearest water with a bank beside it.
static func _bank(p: Plot, x: int, z: int) -> void:
	for r in 12: for j in range(-r, r + 1): for i in range(-r, r + 1):
		if maxi(absi(i), absi(j)) != r or p.g(x + i, z + j) != T.WATER: continue
		for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
			var g := p.g(x + i + d.x, z + j + d.y)
			if not g in MapData.NO_WALK and g != T.DOCK and not p.m.blocked[p.m.idx(p.x0 + x + i + d.x, p.z0 + z + j + d.y)]: p.obj("fish_noon", x + i, z + j); return

# ---------------------------------------------------------------- dunes, camp and salt
static func _dunes(p: Plot) -> void:
	for i in CAIRNS.size(): p.obj("dune_cairn", CAIRNS[i][0], CAIRNS[i][1], 0, {"n": i})
	p.level(112, 97, 8, 7)
	p.blob(116, 100, 5, 4, T.SAND, 0.1, T.DESERT)
	for a: Array in [[114, 99], [117, 98], [115, 102], [118, 101]]: p.obj("fish_dune", a[0], a[1])
	for a: Array in [["dune_scorpion", 118, 52, 3], ["dune_scorpion", 126, 46, 3], ["dune_scorpion", 134, 54, 3], ["dune_scorpion", 140, 60, 3], ["dune_scorpion", 130, 32, 3], ["dune_scorpion", 142, 44, 3], ["dune_scorpion", 112, 56, 3], ["dust_devil", 138, 30, 4], ["dust_devil", 144, 36, 4], ["dust_devil", 128, 38, 4], ["dust_devil", 134, 20, 4], ["dust_devil", 144, 76, 4], ["dust_devil", 138, 72, 4]]: p.npc(a[0], a[1], a[2], a[3])
	p.put("sands_ribs", 122.5, 36.5, 30, 1.0); p.block(120, 34, 4, 5)
	p.put("sands_hand", 141.5, 30.5, 200, 1.0, 0, true); p.block(141, 30, 2, 1)
	p.dress(["sands_pebbles", "sands_scrub"], 102, 16, 47, 74, 110, [T.DESERT])
	p.dress(["sands_scrub", "sands_thorn", "sands_bones"], 102, 16, 47, 74, 60, [T.DESERT])

static func _camp(p: Plot) -> void:
	p.level(106, 78, 19, 15)
	p.blob(115, 85, 9, 6.5, T.CLAY, 0.15, T.DESERT)
	for a: Array in [["sands_tent_a", 109.5, 81.0, 0], ["sands_tent_b", 115.5, 79.8, 0], ["sands_tent_c", 121.5, 82.0, 0], ["sands_tent_b", 108.5, 88.5, 60]]: p.put(a[0], a[1], a[2], a[3]); p.block(int(a[1]) - 1, int(a[2]) - 1, 3, 2)
	p.npc("sool", 114, 84, 1); p.npc("regret", 117, 84, 0)
	p.npc("camel", 121, 87, 2); p.npc("camel", 110, 91, 2); p.npc("sands_folk", 113, 86, 3); p.npc("sands_merchant", 118, 88, 2)
	p.obj("campfire", 114, 87); p.obj("bank_chest", 112, 84); p.obj("sands_well", 119, 90)
	p.obj("caravan_post", 115, 90, 0, {"travel": ["caravan", "camp"]})
	for a: Array in [["sands_packs", 112.5, 82.0], ["sands_packs", 118.5, 81.6], ["sands_trough", 123.5, 86.5], ["sands_haystack", 123.4, 89.0], ["sands_divan", 115.6, 88.6], ["sands_lowtable", 112.5, 88.5], ["sands_rugs", 107.9, 85.4], ["sands_pots", 109.5, 86.0], ["sands_brazier", 117.5, 86.5], ["sands_palm_tall", 106.5, 79.5], ["sands_palm_small", 124.4, 79.8], ["sands_datepalm_bare", 106.4, 91.5], ["sands_palm_tall", 124.0, 92.0]]: p.put(a[0], a[1], a[2], a[1] * 45.0 if "palm" in a[0] else 0.0, 1, 0, true)
	p.put("sands_shade_cloth", 109.0, 85.4, 0, 0.9); p.block(107, 84, 4, 3)
	p.put("sands_rug_a", 115.4, 83.0, 90)
	p.obj("date_palm", 113, 92); p.obj("date_palm", 125, 84)
	for a: Array in [[104, 84, 4], [101, 88, 4], [106, 72, 4], [99, 92, 4], [110, 74, 4], [104, 95, 4], [128, 94, 4], [131, 90, 4]]: p.npc("dust_jackal", a[0], a[1], a[2])

static func _salt(p: Plot) -> void:
	p.blob(160, 108, 24, 15, T.SNOW, 0.05, -1, 2.8)
	p.blob(141, 104, 7, 6, T.CLAY, 0.2, T.DESERT)
	p.level(136, 99, 11, 9)
	p.put("sands_tent_c", 138.5, 100.5, 0); p.block(137, 99, 3, 2)
	p.npc("brine", 142, 101, 2); p.obj("caravan_post", 140, 105, 0, {"travel": ["caravan", "salt"]})
	for a: Array in [["sands_saltheap", 144.5, 99.5], ["sands_saltheap", 146.0, 101.4], ["wheelbarrow", 143.5, 105.5], ["sacks", 137.5, 103.5], ["sands_packs", 145.5, 105.5], ["cart", 147.5, 107.5]]: p.put(a[0], a[1], a[2], 20, 1, 0, true)
	p.block(147, 106, 2, 2)
	p.npc("camel", 137, 106, 1); p.obj("campfire", 142, 104)
	for a: Array in [[150, 98], [154, 101], [151, 106], [157, 97], [160, 103], [149, 113], [156, 111], [164, 99], [168, 106]]: _free(p, "rock_desert_salt", a[0], a[1])
	for a: Array in [[162, 108], [167, 111], [172, 104], [158, 116], [165, 117], [173, 112], [176, 107], [153, 118]]: p.npc("salt_lurker", a[0], a[1], 2)
	p.dress(["sands_saltcrust"], 137, 93, 46, 30, 220, [T.SNOW], false, 0.8, 1.7)
	p.dress(["sands_crystals", "sands_saltheap"], 146, 94, 36, 28, 26, [T.SNOW], true, 0.7, 1.4)
	# a ship, because this used to be the sea
	p.put("wreck_merchant", 171.0, 99.5, 40, 1.3, 0.35); p.block(169, 98, 4, 3)
	p.dress(["shells", "sands_bones"], 148, 96, 34, 24, 20, [T.SNOW])

# ---------------------------------------------------------------- the ruins
static func _ruins(p: Plot) -> void:
	p.level(155, 38, 25, 20)
	p.put("sands_facade", 174.0, 42.4, 0, 1.15); p.block(170, 38, 8, 5)
	for a: Array in [["sands_mesa_c", 169.0, 38.2], ["sands_mesa_a", 179.6, 38.6], ["sands_mesa_c", 174.6, 36.6], ["sands_mesa_b", 180.2, 42.4]]: _rock(p, a[0], a[1], a[2])
	p.obj("tomb_door", 173, 43)
	p.rect(156, 44, 23, 11, T.TILES)
	for i in 34: p.rect(156 + p.rng.randi_range(0, 22), 44 + p.rng.randi_range(0, 10), 1, 1, T.DESERT)
	p.obj("sunstone", SUN.x, SUN.y)
	for i in MIRRORS.size(): p.obj("sun_mirror", MIRRORS[i][0], MIRRORS[i][1], 0, {"n": i})
	for q: Array in PILLARS: p.put("sands_column", q[0] + 0.5, q[1] + 0.5, 0, 1, 0, true)
	for a: Array in [["sands_column_broken", 157.5, 45.5], ["sands_column", 160.5, 44.5], ["sands_column_broken", 157.5, 54.5], ["sands_column", 160.5, 54.5], ["sands_column", 165.5, 44.5], ["sands_column", 178.5, 50.5], ["sands_column_broken", 178.5, 54.5], ["sands_kingstatue", 170.5, 44.0], ["sands_kingstatue", 177.5, 44.0], ["sands_drum", 171.5, 49.5], ["sands_rubble", 159.5, 47.5], ["sands_rubble", 177.0, 47.5], ["sands_column_broken", 171.5, 55.5]]: p.put(a[0], a[1], a[2], 0, 1, 0, true)
	# the dig
	p.level(154, 59, 13, 11)
	for a: Array in [["sands_tent_a", 157.0, 68.0, 0], ["sands_tent_c", 163.0, 68.6, 0]]: p.put(a[0], a[1], a[2], a[3]); p.block(int(a[1]) - 1, int(a[2]) - 1, 3, 2)
	p.npc("sprake", 161, 64, 1); p.npc("digger", 166, 62, 2); p.npc("digger", 169, 64, 2); p.npc("digger", 163, 60, 2)
	p.obj("caravan_post", 156, 64, 0, {"travel": ["caravan", "dig"]}); p.obj("campfire", 160, 66); p.obj("bank_chest", 159, 61)
	for a: Array in [["table", 162.5, 62.5], ["sands_potshelf", 164.0, 66.0], ["crate_stack", 155.5, 61.5], ["wheelbarrow", 167.5, 60.5], ["sands_packs", 165.5, 69.0], ["sands_lantern", 158.5, 63.5], ["sands_drum", 170.5, 61.5]]: p.put(a[0], a[1], a[2], 0, 1, 0, true)
	for a: Array in [[168, 66], [171, 66], [174, 65], [170, 69], [173, 69], [176, 68], [178, 64], [175, 62]]: p.obj("dig_spot", a[0], a[1])
	# old walls in the sand
	for w: Array in [[156, 72, 6, 0], [156, 72, 5, 1], [162, 74, 4, 1], [166, 71, 5, 0], [178, 58, 4, 1], [181, 48, 6, 1], [168, 34, 6, 0], [160, 32, 5, 1], [154, 36, 4, 0], [160, 36, 4, 0]]:
		for i in w[2]:
			if (i + w[0]) % 4 == 3: continue
			var x: int = w[0] + (i if w[3] == 0 else 0)
			var z: int = w[1] + (i if w[3] == 1 else 0)
			if p.g(x, z) in MapData.NO_WALK: continue
			p.put("sands_ruinwall", x + 0.5, z + 0.5, 90 * w[3], 1, 0, true)
	p.put("sands_colossus", 180.0, 73.5, -70, 1.2, -0.3); p.block(177, 71, 6, 5)
	p.put("sands_hand", 158.5, 78.5, 150, 1.1, 0, true); p.block(158, 78, 2, 1)
	# a small pool
	p.blob(172, 82, 5, 3.4, T.GRASS, 0.1, -1, 2.4); p.blob(172, 82, 3.2, 2.0, T.WATER, 0.08)
	_bank(p, 172, 79); p.obj("date_palm", 168, 81); p.obj("date_palm", 176, 84)
	for a: Array in [["sands_palm_tall", 169.5, 84.5], ["sands_palm_small", 175.5, 79.8], ["sands_palm_small", 167.4, 83.8]]: p.put(a[0], a[1], a[2], a[1] * 50.0, 1, 0, true)
	p.dress(["sands_rushes", "grass_tuft", "flowers"], 166, 77, 12, 10, 26, [T.GRASS])
	# the Sinks, where the maws are
	p.blob(168, 20, 13, 9, T.SAND, 0.2, T.DESERT)
	for a: Array in [[160, 18], [168, 14], [175, 19], [167, 24], [160, 27]]: p.npc("sand_maw", a[0], a[1], 0)
	p.put("sands_ribs", 172.5, 27.5, 110, 1.1); p.block(169, 26, 7, 4)
	p.put("sands_ribs", 158.0, 12.0, 20, 0.8); p.block(157, 9, 3, 5)
	p.dress(["sands_bones", "bone_bits"], 154, 8, 28, 26, 90, [T.SAND, T.DESERT])
	p.dress(["sands_rubble", "sands_drum"], 153, 32, 30, 48, 26, [T.DESERT], true, 0.6, 1.0)
	p.dress(["sands_scrub", "sands_pebbles", "sands_scrub", "sands_thorn"], 152, 30, 33, 58, 160, [T.DESERT, T.TILES])

# ---------------------------------------------------------------- the south: races, melons and the road to the jungle
static func _south(p: Plot) -> void:
	var q := TRACK
	p.level(q.position.x - 1, q.position.y - 1, q.size.x + 2, q.size.y + 2)
	p.rect(q.position.x, q.position.y, q.size.x, q.size.y, T.SAND)
	p.rect(q.position.x + 6, q.position.y + 6, q.size.x - 12, q.size.y - 12, T.DRYGRASS)
	p.fence(q.position.x, q.position.y, q.size.x, q.size.y, [[61, 110], [61, 111], [61, 112]], "sands_rail")
	p.fence(q.position.x + 6, q.position.y + 6, q.size.x - 12, q.size.y - 12, [], "sands_rail")
	p.block(q.position.x + 6, q.position.y + 6, q.size.x - 12, q.size.y - 12)
	p.put("sands_finish", 45.5, 110.0, 90, 1.12)
	for a: Array in [["sands_palm_tall", 39.0, 116.0], ["sands_palm_small", 44.0, 118.5], ["sands_palm_tall", 50.0, 115.5], ["sands_haystack", 41.5, 114.5], ["sands_haystack", 53.0, 119.0], ["sands_trough", 47.0, 116.5], ["sands_datepalm_bare", 37.0, 119.0], ["sands_flag", 36.0, 114.0], ["sands_flag", 54.0, 114.0], ["sands_flag", 36.0, 119.6], ["sands_flag", 54.4, 119.8]]: p.put(a[0], a[1], a[2], a[1] * 70.0)
	for a: Array in [[36.0, 105.0], [41.0, 105.0], [50.5, 105.0]]: p.put("sands_stand", a[0], a[1], 0, 1); p.block(int(a[0] - 1.5), int(a[1] - 1), 3, 2)
	p.npc("pock", 64, 112, 1)
	for a: Array in [["sands_flag", 63.5, 109.5], ["sands_packs", 63.5, 115.5], ["sands_haystack", 66.5, 116.5], ["sands_trough", 64.5, 118.5], ["notice_board", 65.5, 109.4]]: p.put(a[0], a[1], a[2], 0, 1, 0, true)
	p.npc("camel", 67, 119, 2); p.npc("camel", 63, 121, 2); p.npc("sands_folk", 45, 105, 1); p.npc("sands_folk", 54, 105, 2)
	# melons, and somebody else's idea of a canal
	p.path([[84, 128], [84, 116]], 2, T.WATER)
	p.rect(76, 119, 7, 8, T.FARM)
	p.obj("patch", 77, 120, 0, {"pid": "sands_melon_1", "kind": "allotment"}); p.obj("patch", 80, 120, 0, {"pid": "sands_melon_2", "kind": "allotment"}); p.obj("patch", 78, 124, 0, {"pid": "sands_herb", "kind": "herb"})
	p.put("scarecrow", 82.5, 118.5, 0, 1, 0, true)
	for a: Array in [[90, 116], [93, 119], [88, 121], [96, 116], [97, 121], [91, 124], [101, 118]]: p.obj("date_palm", a[0], a[1], a[0] % 4)
	for a: Array in [[104, 112], [108, 108], [116, 112], [121, 116], [118, 106], [100, 126], [106, 124], [138, 126], [144, 122], [124, 110], [52, 131], [24, 118], [18, 112]]: _free(p, "tamarisk", a[0], a[1])
	for a: Array in [[72, 124], [70, 129], [104, 118], [58, 131]]: _free(p, "trap_net", a[0], a[1])
	for a: Array in [[71, 122], [73, 127], [68, 131], [106, 119], [103, 121], [60, 130]]: p.npc("basking_skink", a[0], a[1], 4)
	for a: Array in [[90, 109], [95, 107], [86, 106], [100, 108]]: _free(p, "trap_log", a[0], a[1])
	for a: Array in [[88, 107], [92, 105], [97, 109], [84, 109], [101, 105]]: p.npc("jerboa", a[0], a[1], 5)
	for a: Array in [["dune_skink", 110, 114], ["dune_skink", 114, 120], ["dune_skink", 122, 122], ["dune_skink", 106, 128], ["dune_skink", 118, 126], ["dune_skink", 136, 118], ["dune_skink", 140, 126], ["dune_skink", 98, 128]]: p.npc(a[0], a[1], a[2], 4)
	p.put("signpost", 128.5, 130.5, 0, 1, 0, true)
	for a: Array in [["palm_bare", 126.5, 135.5], ["fern", 133.5, 134.5], ["palm_bare", 134.5, 137.5], ["fern", 126.5, 138.0], ["fern", 134.0, 130.0]]: p.put(a[0], a[1], a[2], a[1] * 20.0)
	p.dress(["grass_tuft", "fern", "bush", "sands_scrub"], 114, 126, 34, 14, 70, [T.DRYGRASS])
	p.dress(["sands_scrub", "grass_tuft", "sands_scrub", "sands_prickly"], 60, 106, 60, 28, 150, [T.DRYGRASS])

static func _wild(p: Plot) -> void:
	for a: Array in [["giant_scarab", 12, 48], ["giant_scarab", 16, 54], ["giant_scarab", 30, 48], ["giant_scarab", 14, 26], ["giant_scarab", 24, 22], ["giant_scarab", 34, 28], ["giant_scarab", 40, 34], ["giant_scarab", 46, 30], ["giant_scarab", 38, 22], ["giant_scarab", 16, 94], ["giant_scarab", 24, 96], ["giant_scarab", 14, 116]]: p.npc(a[0], a[1], a[2], 4)
	p.dress(["sands_cactus", "sands_prickly", "sands_rocks"], 6, 8, 42, 124, 60, [T.DESERT], true, 0.7, 1.2)
	p.dress(["sands_cactus", "sands_prickly", "sands_rocks"], 60, 104, 90, 32, 40, [T.DESERT, T.DRYGRASS], true, 0.7, 1.2)
	p.dress(["sands_cactus", "sands_rocks"], 98, 40, 14, 40, 12, [T.DESERT], true, 0.7, 1.2)
	p.dress(["sands_scrub", "sands_pebbles", "sands_scrub", "sands_thorn"], 4, 6, 100, 130, 620, [T.DESERT])
	p.dress(["sands_scrub", "sands_pebbles"], 98, 88, 60, 48, 200, [T.DESERT])
	p.dress(["shells", "driftwood", "pebbles", "shells"], 2, 2, 186, 136, 260, [T.SAND])

static func _names(p: Plot) -> void:
	p.label("Tamarisk", 66, 58)
	p.label("Tamarisk Harbour", 24, 74)
	p.label("The Gnomon", 22, 43)
	p.label("The Dry Throat", 90, 24)
	p.label("The Walking Dunes", 130, 56)
	p.label("The Long Halt", 115, 86)
	p.label("The White Acre", 158, 108)
	p.label("The Dig", 162, 62)
	p.label("The Sinks", 168, 20)
	p.label("The Dust Ring", 46, 110)
	p.area("The Long Dry", 0, 0, 190, 140, "longdry", "longdry")
	p.area("Tamarisk", 33, 39, 66, 66, "tamarisk", "tamarisk")
	p.area("Tamarisk Harbour", 4, 56, 29, 34, "tamarisk")
	p.area("The Gnomon", 11, 26, 22, 22)
	p.area("The Dry Throat", 48, 6, 74, 31)
	p.area("The Walking Dunes", 104, 16, 45, 60)
	p.area("The Long Halt", 105, 77, 20, 16)
	p.area("The White Acre", 134, 91, 50, 34, "", "saltflat")
	p.area("The Dig", 152, 32, 33, 56)
	p.area("The Sinks", 152, 6, 32, 26)
	p.area("The Dust Ring", 28, 102, 40, 27, "tamarisk")

# ---------------------------------------------------------------- under the ground
## Blocks of cut stone round everything that has been dug out.
static func _stone_walls(u: Plot) -> void:
	for z in range(-1, u.h + 1): for x in range(-1, u.w + 1):
		if u.g(x, z) != T.VOID: continue
		for d: Vector2i in Paths.STEPS:
			if x + d.x < 0 or z + d.y < 0 or x + d.x >= u.w or z + d.y >= u.h: continue
			if not u.g(x + d.x, z + d.y) in [T.VOID, T.WATER]: u.put("sands_tombwall", x + 0.5, z + 0.5, 90 * u.rng.randi_range(0, 3)); break

static func _below(m: MapData, p: Plot) -> void:
	# under the palace kitchen
	var w := m.cave("Under the Kitchen", 24, 14, "depths", "waiting")
	w.rect(3, 4, 6, 6, T.SLATE); w.rect(9, 6, 7, 2, T.SLATE); w.rect(15, 3, 6, 7, T.SLATE)
	_stone_walls(w)
	w.obj("supper_slot", 17, 3); w.npc("sands_nine", 17, 6, 1)
	for a: Array in [["torch", 8.4, 4.5], ["torch", 20.4, 4.5], ["sands_jar", 3.5, 9.4], ["sands_pots", 15.6, 9.0], ["sands_divan", 20.0, 9.2]]: w.put(a[0], a[1], a[2], 0, 0.9, 0, true)
	w.obj("ladder_out", 5, 4, 0, {"to": p.to(59, 48)})
	p.obj("palace_well", 59, 47, 0, {"to": w.to(5, 5)})
	# the Waiting City
	var u := m.cave("The Waiting City", 76, 52, "depths", "waiting")
	u.rect(27, 2, 22, 14, T.TILES); u.rect(36, 16, 4, 2, T.TILES)
	u.rect(17, 18, 42, 12, T.SLATE); u.rect(35, 30, 6, 2, T.MARBLE); u.rect(28, 32, 20, 15, T.MARBLE)
	u.rect(3, 13, 12, 23, T.CLAY); u.rect(15, 23, 2, 3, T.SLATE)
	u.rect(61, 13, 12, 23, T.CARPET); u.rect(59, 23, 2, 3, T.SLATE)
	u.rect(3, 40, 20, 9, T.CAVE); u.rect(7, 36, 3, 4, T.CAVE)
	u.rect(53, 40, 20, 9, T.CAVE); u.rect(66, 36, 3, 4, T.CAVE)
	u.blob(63, 45, 6, 2.6, T.WATER, 0.1, T.CAVE)
	u.rect(36, 18, 4, 12, T.TILES); u.rect(17, 23, 42, 3, T.TILES)
	# The floor in front of the King's chair is a clock.
	for z in range(3, 15): for x in range(28, 48):
		var d := Vector2(x - 37.5, (z - 8.5) * 1.15).length()
		if d < 6.4 and d > 5.2 or d < 1.3: u.rect(x, z, 1, 1, T.MARBLE)
	for i in 12: u.rect(int(38.0 + cos(TAU * i / 12.0) * 8.2), int(9.0 + sin(TAU * i / 12.0) * 5.4), 1, 1, T.CARPET if i % 3 else T.BLUECARPET)
	_stone_walls(u)
	# the queue
	u.obj("tomb_steps", 38, 46, 2, {"to": p.to(173, 45)})
	for z: int in [44, 41, 38]: for x in range(29, 47): if (x < 43 if (z / 3) % 2 == 0 else x > 32): u.put("sands_queuerope", x + 0.5, z + 0.5); u.block(x, z)
	for a: Array in [["clerk_names", 31, 34], ["clerk_hours", 37, 34], ["clerk_reasons", 43, 34]]: u.npc(a[0], a[1], a[2] - 1, 0); u.put("sands_desk", a[1] + 0.9, a[2] + 0.5); u.block(a[1], a[2], 2, 1)
	u.obj("queue_rules", 46, 36, 0); u.obj("temper_gate", 37, 16, 0); u.obj("temper_gate", 38, 16, 0); u.obj("temper_gate", 36, 16, 0); u.obj("temper_gate", 39, 16, 0)
	for a: Array in [["sands_brazier", 28.5, 32.5], ["sands_brazier", 47.5, 32.5], ["sands_brazier", 28.5, 46.4], ["sands_brazier", 47.5, 46.4], ["sands_kingstatue", 34.0, 46.0], ["sands_kingstatue", 42.6, 46.0], ["bench", 29.5, 43.0]]: u.put(a[0], a[1], a[2], 0, 1, 0, true)
	# the square, with houses that were never lived in
	for a: Array in [["sands_column", 22.5, 20.5], ["sands_column", 28.5, 20.5], ["sands_column", 33.5, 20.5], ["sands_column", 42.5, 20.5], ["sands_column", 47.5, 20.5], ["sands_column", 53.5, 20.5], ["sands_column_broken", 22.5, 28.5], ["sands_column", 28.5, 28.5], ["sands_column", 47.5, 28.5], ["sands_column_broken", 53.5, 28.5], ["sands_brazier", 34.5, 28.4], ["sands_brazier", 41.5, 28.4], ["sands_brazier", 18.5, 19.5], ["sands_brazier", 57.5, 19.5], ["sands_kingstatue", 25.5, 18.8], ["sands_kingstatue", 50.5, 18.8], ["sands_pots", 18.5, 28.5], ["sands_pots", 57.5, 28.5], ["sands_jar", 31.5, 28.8], ["sands_jar", 44.5, 28.8], ["planter", 31.5, 18.6], ["planter", 44.5, 18.6]]: u.put(a[0], a[1], a[2], 0, 1, 0, true)
	for a: Array in [["clay_servant", 20, 22, 3], ["clay_servant", 26, 24, 3], ["clay_servant", 31, 22, 3], ["clay_servant", 45, 22, 3], ["clay_servant", 50, 25, 3], ["clay_servant", 56, 22, 3], ["clay_servant", 5, 18, 3], ["clay_servant", 11, 16, 3], ["clay_servant", 6, 26, 3], ["clay_servant", 12, 31, 3], ["waiting_courtier", 63, 16, 3], ["waiting_courtier", 70, 17, 3], ["waiting_courtier", 66, 22, 3], ["waiting_courtier", 63, 28, 3], ["waiting_courtier", 70, 29, 3], ["waiting_courtier", 66, 33, 3], ["waiting_courtier", 58, 42, 3], ["clay_captain", 5, 33, 2], ["clay_captain", 11, 22, 2], ["clay_captain", 71, 23, 2], ["clay_captain", 38, 21, 2], ["giant_scarab", 6, 43, 3], ["giant_scarab", 12, 46, 3], ["giant_scarab", 18, 43, 3], ["giant_scarab", 19, 47, 3], ["dune_scorpion", 14, 42, 3]]: u.npc(a[0], a[1], a[2], a[3])
	# the potters' hall and the galleries
	for a: Array in [["sands_potshelf", 5.0, 13.5], ["sands_potshelf", 8.0, 13.5], ["sands_potshelf", 11.0, 13.5], ["sands_brazier", 3.5, 24.5], ["sands_brazier", 14.4, 18.5], ["sands_brazier", 3.5, 35.4], ["sands_pots", 14.4, 14.5], ["sands_jar", 3.5, 17.5], ["sands_jar", 3.5, 20.5], ["sands_jar", 14.4, 29.5], ["sands_jar", 14.4, 32.5], ["sands_pots", 13.5, 35.0]]: u.put(a[0], a[1], a[2], 0, 1, 0, true)
	for x in [4, 7, 10]: u.block(x, 13, 2, 1)
	u.obj("clay_kiln", 7, 19); u.obj("potters_wheel", 10, 27)
	for a: Array in [["sands_sarcophagus", 62.5, 19.5], ["sands_sarcophagus", 72.0, 20.0], ["sands_sarcophagus", 62.5, 31.0], ["sands_sarcophagus", 72.0, 32.0]]: u.put(a[0], a[1], a[2]); u.block(int(a[1]), int(a[2]) - 1, 1, 2)
	for a: Array in [["sands_brazier", 61.5, 13.5], ["sands_brazier", 72.4, 13.5], ["sands_brazier", 61.5, 35.4], ["sands_brazier", 72.4, 26.5], ["sands_divan", 66.5, 13.6], ["sands_kingstatue", 70.0, 14.0], ["sands_screen", 67.0, 26.6], ["sands_jar", 72.4, 35.4]]: u.put(a[0], a[1], a[2], 180 if a[0] == "sands_divan" else 0, 1, 0, true)
	u.put("sands_rug_a", 67, 19, 0); u.put("sands_rug_b", 66, 30, 90)
	# the nest, and the spring that fills the oasis
	for a: Array in [["torch", 3.5, 40.5], ["torch", 22.4, 40.5], ["torch", 53.5, 40.5], ["torch", 72.4, 40.5], ["sands_rubble", 10.5, 48.0], ["sands_rubble", 21.5, 45.0], ["sands_drum", 5.5, 47.5], ["stalagmite", 54.5, 47.5], ["stalagmite", 71.5, 47.8]]: u.put(a[0], a[1], a[2], 0, 1, 0, true)
	u.dress(["cave_mushrooms", "pebbles", "sands_bones", "sands_pebbles"], 3, 40, 70, 9, 60, [T.CAVE])
	u.dress(["sands_pebbles", "bone_bits"], 3, 13, 70, 34, 50, [T.CLAY, T.SLATE])
	u.obj("rock_desert_salt", 17, 40); u.obj("rock_turquoise", 9, 40 + 8); u.obj("rock_verdite", 21, 48); u.obj("rock_verdite", 55, 40)
	_bank(u, 63, 42)
	u.obj("spring_way", 70, 41, 0, {"to": w.to(18, 5)})
	# the front of the queue
	u.obj("temper_seat", 37, 3)
	u.npc("old_king", 40, 6, 0)
	for a: Array in [["sands_brazier", 27.5, 2.5], ["sands_brazier", 48.4, 2.5], ["sands_brazier", 27.5, 15.4], ["sands_brazier", 48.4, 15.4], ["sands_column", 32.5, 3.0], ["sands_column", 43.5, 3.0], ["sands_kingstatue", 29.8, 2.8], ["sands_kingstatue", 46.4, 2.8]]: u.put(a[0], a[1], a[2], 0, 1, 0, true)
	u.obj("sands_well", 47, 12)

static func build_late(m: MapData) -> void:
	# the ship's two other harbours
	m.obj("ship_sign", 72, 109, 0, {"travel": ["ship", "saltwhistle"]})
	m.npc("marl", 71, 107, 0)
	m.put("sands_ship", 59.4, 118.6, 0, 1, -0.35)
	m.sea_rocks.append([59, 118, 3])
	for z in range(153, 161): for x in range(117, 120): if m.g(x, z) == T.WATER: m.dock(x, z, 0)
	m.obj("ship_sign", 120, 158, 0, {"travel": ["ship", "tallowgate"]})
	m.npc("marl", 116, 159, 0)
	m.put("sands_ship", 125.6, 153.4, 90, 1, -0.35)
	m.sea_rocks.append([125, 153, 4])
