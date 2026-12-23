extends RefCounted
## The Kettle Hills: hot springs, the town of Kettlebeck, the Great Kettle, the Tor, the geyser field and the Old Works.
const T := MapData.T
const AT := Vector2i(152, 150)
## The valves on the old main and the gauge, on the Tallowgate side of the water. These are map tiles.
const MAIN := [["valve_red", 138], ["valve_green", 140], ["valve_brass", 142], ["valve_black", 144], ["valve_blue", 146], ["gauge_post", 148]]
const MAIN_Z := 199
const SPLIT := Vector2i(150, 199)
## The geyser steps: where each jump starts and lands. The first starts on the west shore, and the last ends there.
const STEPS := [[75, 71], [81, 68], [86, 66], [92, 66], [97, 69], [98, 75], [93, 79], [86, 80], [79, 82]]
## Where steam comes up: x, z, height, how much (1 a wisp, 3 a cloud). Places in the plot.
const STEAM := [[58.9, 26.5, 8.8, 3.0], [51.5, 26.5, 10.6, 1.4], [15.5, 59.5, 0.4, 1.6], [67.5, 89.5, 0.4, 1.6], [71.5, 65.5, 0.9, 1.4], [75.5, 61.5, 0.9, 1.4], [86.5, 59.5, 0.9, 1.4], [99.5, 61.5, 0.9, 1.4], [72.5, 86.5, 0.9, 1.4], [89.5, 91.5, 0.9, 1.4], [103.5, 84.5, 0.9, 1.4], [10.5, 45.5, 0.9, 1.2], [22.5, 63.5, 0.9, 1.2],
	[2.5, 40.5, 0.0, 1.3], [2.5, 62.5, 0.0, 1.3], [2.5, 52.5, 0.0, 1.0], [53.0, 42.0, 4.6, 0.8], [42.0, 60.0, 3.0, 0.6], [31.0, 47.5, 0.8, 0.5], [90.0, 74.0, 0.0, 2.2], [84.0, 72.0, 0.0, 1.4], [94.0, 73.0, 0.0, 1.4], [33.5, 57.5, 0.6, 0.9], [39.5, 57.5, 0.6, 0.9], [40.5, 32.5, 6.4, 1.2], [80.0, 9.0, 8.8, 1.6], [55.0, 8.0, 8.8, 1.6]]
const FIRE_CHANNELS := [[4, 2], [9, 2], [14, 2], [19, 2]]

## The geyser under each jump, half way between where it starts and where it lands.
static func vent(i: int) -> Vector2i: return Vector2i(int((STEPS[i][0] + STEPS[i + 1][0] + 1) / 2.0), int((STEPS[i][1] + STEPS[i + 1][1] + 1) / 2.0))

static func build(m: MapData) -> void:
	var p := m.plot("The Kettle Hills", AT.x, AT.y, 112, 102)
	_ground(p)
	_town(p)
	_country(m, p)
	_works(m, p)

static func _ground(p: Plot) -> void:
	p.blob(57.5, 50.5, 52.6, 47, T.ROCKY, 0.05, -1, 8.0)
	p.blob(57.5, 50.5, 50.4, 45, T.HEATH, 0.05, T.ROCKY, 7.0)
	for b: Array in [[20, 40, 12, 6], [66, 78, 9, 8], [32, 88, 16, 8], [74, 56, 10, 5], [40, 12, 10, 6], [60, 92, 12, 4]]: p.blob(b[0], b[1], b[2], b[3], T.DRYGRASS, 0.25, T.HEATH)
	for b: Array in [[17, 20, 12, 13], [44, 88, 14, 8], [30, 14, 8, 6]]: p.blob(b[0], b[1], b[2], b[3], T.GRASS, 0.2, T.HEATH)
	for b: Array in [[14, 24, 7, 6], [24, 30, 5, 5], [50, 92, 7, 4]]: p.blob(b[0], b[1], b[2], b[3], T.MOSS, 0.25, T.GRASS)
	p.blob(69, 11, 13, 7, T.SCORCHED, 0.15, T.HEATH)
	p.blob(50, 26, 12, 11, T.ASH, 0.1, T.HEATH)
	p.blob(92, 20, 15, 14, T.ROCKY, 0.2, T.HEATH)
	for b: Array in [[84, 15, 5, 3], [96, 29, 7, 4], [87, 27, 5, 3], [103, 20, 3, 5], [92, 10, 5, 2]]: p.blob(b[0], b[1], b[2], b[3], T.HEATH, 0.3, T.ROCKY)
	p.blob(16, 81, 10, 9, T.ROCKY, 0.15, T.HEATH)
	p.blob(88, 75, 19, 15, T.CLAY, 0.12, T.HEATH)
	p.blob(90, 74, 16, 12.6, T.SAND, 0.06, T.CLAY)
	p.blob(90, 74, 13, 10, T.WATER, 0.04)
	# No shore here is straight
	for b: Array in [[111, 46, 5, 9], [36, 3, 8, 3.4], [88, 3, 7, 2.8], [112, 97, 7, 7], [111, 4, 8, 8], [4, 3, 7, 6], [111, 66, 3, 6], [74, 98, 9, 2.4]]: p.blob(b[0], b[1], b[2], b[3], T.WATER, 0.12)
	for b: Array in [[5, 34, 4, 7], [4, 68, 4, 6], [6, 90, 5, 4], [4, 14, 3, 5]]: p.blob(b[0], b[1], b[2], b[3], T.WATER, 0.12)
	for q: Array in [[14, 59, 6, 5], [68, 90, 5, 4], [11, 46, 4, 3]]: p.blob(q[0], q[1], q[2], q[3], T.CLAY, 0.2, T.HEATH)
	p.hill(92, 20, 25, 24, 6.0)
	p.hill(16, 21, 17, 17, 3.4)
	p.hill(15, 82, 16, 15, 3.2)
	p.hill(100, 90, 14, 12, 2.2)
	p.hill(34, 12, 12, 9, 1.8)
	p.level(85, 13, 11, 9)
	p.level(28, 19, 47, 53)
	p.level(35, 79, 14, 10)
	# Roads
	p.path([[5, 52], [14, 52], [22, 49], [30, 47]], 3, T.GRAVEL)
	p.path([[22, 48], [20, 36], [16, 26]], 2, T.DIRT)
	p.path([[45, 34], [45, 18], [58, 15], [64, 12]], 2, T.GRAVEL)
	p.path([[72, 47], [90, 47], [91, 38], [89, 28], [90, 17]], 3, T.GRAVEL)
	p.path([[82, 48], [78, 58], [74, 71]], 2, T.GRAVEL)
	p.path([[50, 68], [53, 80], [54, 97]], 3, T.GRAVEL)
	p.path([[53, 84], [70, 94], [88, 95], [100, 97]], 2, T.GRAVEL)
	p.path([[50, 70], [34, 73], [24, 76], [18, 79]], 2, T.GRAVEL)
	p.path([[52, 82], [46, 78]], 2, T.DIRT)
	for z in range(51, 54): for x in 9: if p.g(x, z) == T.WATER: p.dock(x, z, 0)
	for r: Array in [[53, 3], [99, 3]]: for z in range(94, 102): for x in range(r[0], r[0] + r[1]): if p.g(x, z) == T.WATER: p.dock(x, z, 90)

static func _look(b: Building, tint: String, sign := "", roof := "slate", trim := "#a8623a", floors := 1, plaster := "#d8cbb4") -> void:
	b.roof["look"] = {"tint": tint, "roof": roof, "trim": trim, "floors": floors, "plaster": plaster}
	if sign != "": b.roof.look["sign"] = sign

## Copper along the outside of a wall.
static func _pipes(p: Plot, x: int, z: int, n: int, side := MapData.S) -> void:
	for i in n:
		match side:
			MapData.S: p.put("wall_pipes", x + i + 0.5, z + 1.02, 0)
			MapData.N: p.put("wall_pipes", x + i + 0.5, z - 0.02, 180)
			MapData.E: p.put("wall_pipes", x + 1.02, z + i + 0.5, 90)
			MapData.WW: p.put("wall_pipes", x - 0.02, z + i + 0.5, -90)

static func _town(p: Plot) -> void:
	p.rect(28, 45, 47, 5, T.COBBLE)
	p.rect(45, 32, 17, 17, T.COBBLE)
	p.rect(30, 33, 44, 2, T.COBBLE)
	p.rect(44, 20, 2, 13, T.COBBLE)
	p.rect(48, 49, 4, 21, T.COBBLE)
	p.rect(28, 42, 17, 3, T.COBBLE)
	p.rect(52, 54, 3, 3, T.COBBLE); p.rect(52, 64, 3, 3, T.COBBLE); p.rect(48, 65, 1, 3, T.COBBLE)
	p.rect(61, 31, 13, 3, T.COBBLE); p.rect(34, 62, 15, 2, T.COBBLE)
	# The Great Kettle, and the place where it is poured
	p.put("great_kettle", 51.5, 26.5)
	p.block(46, 21, 11, 11)
	p.obj("casting", 50, 33)
	p.obj("kettle_door", 47, 32)
	p.obj("steam_clock", 52, 41)
	# The foundry
	var foundry := p.building(29, 20, 15, 12, [[36, 31, MapData.S], [37, 31, MapData.S]], "stonewall", T.STONE, "#4a3a34")
	_look(foundry, "#5a4a44", "hammer", "slate", "#a8623a", 2)
	foundry.roof.look["tall"] = 1.0
	_pipes(p, 29, 31, 7); _pipes(p, 38, 31, 6); _pipes(p, 29, 20, 11, MapData.WW)
	for a: Array in [["furnace", 30, 21], ["furnace", 33, 21], ["anvil", 31, 27], ["anvil", 34, 27]]: p.obj(a[0], a[1], a[2])
	for i in 4: p.put("conveyor_load" if i % 2 == 0 else "conveyor", 36.5 + i, 24.5, 0, 1, 0, true)
	for a: Array in [["ore_cart", 30.5, 24.6, 90], ["weapon_rack", 43.4, 27.5, -90], ["barrel_group", 42.5, 30.4, 0], ["boiler", 38.0, 22.0, 0], ["crate_stack", 30.0, 30.2, 0], ["big_gears", 36.0, 20.8, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, a[0] != "weapon_rack")
	p.block(37, 21, 2, 2)
	p.npc("gerda", 38, 28, 1)
	p.npc("foundry_hand", 32, 25, 2)
	# The Record Office
	var office := p.building(62, 21, 10, 10, [[66, 30, MapData.S]], "stonewall", T.DARKWOOD, "#5a5a66")
	_look(office, "#5d5f6c", "stolen_ledger", "slate", "#3f6a5a")
	var archive := office.up(T.DARKWOOD)
	office.stairs(8, 7)
	_pipes(p, 62, 30, 4); _pipes(p, 67, 30, 5)
	for a: Array in [["file_shelf", 64.0, 21.5, 0], ["file_shelf", 67.0, 21.5, 0], ["file_shelf", 70.0, 21.5, 0], ["counter", 64.5, 25.5, 0], ["counter", 65.5, 25.5, 0], ["counter", 66.5, 25.5, 0], ["chair", 69.5, 25.5, 60], ["planter", 63.0, 29.4, 0], ["candle_stand", 62.6, 26.5, 0]]:
		p.put(a[0], a[1], a[2], a[3], 1, 0, true)
		if a[0] == "file_shelf": p.block(int(a[1]) - 1, 21, 2, 1)
	p.put("rug", 66.5, 28.0); p.put("painting", 68.5, 21.1, 0)
	p.npc("edda", 65, 24, 0)
	for a: Array in [["births", 1, 0], ["debts", 4, 0], ["weather", 7, 0], ["complaints", 1, 8]]: archive.obj("archive_shelf", a[1], a[2], 2 if a[2] > 0 else 0, {"book": a[0]})
	for a: Array in [["table", 4.5, 4.5, 0], ["chair", 4.5, 3.4, 180], ["chair", 3.4, 4.5, 90], ["candle_stand", 6.6, 4.5, 0], ["f_globe_1", 0.6, 4.5, 0], ["crate_stack", 4.5, 9.2, 0]]: archive.put(a[0], a[1], a[2], a[3], 1, 0, true)
	archive.put("rug", 4.5, 4.6)
	# The bank
	var bank := p.building(63, 35, 9, 7, [[63, 38, MapData.WW]], "stonewall", T.MARBLE, "#5a6a7a")
	_look(bank, "#5c6a78", "coins", "slate", "#c9a040", 2)
	_pipes(p, 63, 41, 9)
	p.obj("bank_chest", 71, 36); p.obj("bank_chest", 71, 39)
	for a: Array in [["counter", 68.5, 36.5, 90], ["counter", 68.5, 39.5, 90], ["bench", 65.5, 35.6, 180], ["planter", 63.6, 41.3, 0], ["planter", 71.4, 41.3, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.put("rug", 66.0, 38.5, 90)
	# The bath-house
	var baths := p.building(29, 51, 15, 11, [[36, 51, MapData.N], [37, 51, MapData.N]], "stonewall", T.TILES, "#5a7a8a")
	_look(baths, "#5a8088", "bucket_water", "slate", "#4a8a92", 2)
	_pipes(p, 29, 51, 7, MapData.N); _pipes(p, 38, 51, 6, MapData.N); _pipes(p, 29, 51, 11, MapData.WW)
	p.obj("bath_pool", 31, 56); p.obj("bath_pool", 37, 56)
	for a: Array in [["towels", 30.5, 52.6, 0], ["towels", 32.5, 52.6, 0], ["bench", 42.4, 53.6, 90], ["counter", 39.5, 53.5, 0], ["counter", 40.5, 53.5, 0], ["boiler", 42.0, 60.0, 0], ["planter", 34.6, 52.5, 0], ["towels", 30.5, 60.5, 0], ["candle_stand", 36.5, 60.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.block(41, 59, 2, 2)
	p.obj("ember_bath", 43, 56)
	p.npc("umber", 40, 52, 0)
	p.npc("bather", 34, 60, 1)
	# The Second Whistle
	var inn := p.building(55, 51, 11, 9, [[55, 55, MapData.WW]], "wall", T.DARKWOOD, "#7a3a2a")
	_look(inn, "#8a4a34", "stout", "tile", "#a8623a", 1, "#e2d2ae")
	var rooms := inn.up(T.WOOD)
	inn.stairs(9, 6)
	_pipes(p, 55, 59, 11)
	p.obj("range", 63, 51)
	for a: Array in [["counter", 60.5, 53.5, 0], ["counter", 61.5, 53.5, 0], ["counter", 62.5, 53.5, 0], ["counter", 63.5, 53.5, 0], ["barrel", 59.5, 51.5, 0], ["barrel", 60.5, 51.5, 0], ["table", 57.5, 57.5, 0], ["chair", 57.5, 58.5, 0], ["chair", 56.4, 57.5, 90], ["table", 61.5, 57.5, 0], ["chair", 62.6, 57.5, -90], ["chair", 61.5, 58.6, 0], ["candle_stand", 55.6, 51.6, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.put("rug", 58.5, 55.4); p.put("tapestry", 57.5, 51.2, 0); p.put("wall_shelf", 62.0, 51.2, 0)
	p.npc("posy", 62, 52, 0)
	p.npc("kettle_folk", 59, 56, 2)
	for x: int in [1, 4, 7]: rooms.put("bed", x + 0.5, 1.4, 0, 1, 0, true); rooms.block(x, 0, 1, 2); rooms.put("rug", x + 0.9, 4.0, 90)
	rooms.put("f_wardrobe_1", 9.6, 0.7, 0, 1, 0, true); rooms.put("table", 1.5, 7.5, 0, 1, 0, true); rooms.put("chair", 2.6, 7.5, -90, 1, 0, true); rooms.put("f_globe_1", 5.5, 7.6, 0, 1, 0, true)
	# Nib's workshop
	var shop := p.building(55, 62, 10, 8, [[55, 65, MapData.WW]], "wall", T.STONE, "#6a7a5a")
	_look(shop, "#6a7a58", "sprocket", "tile", "#c9a040", 1, "#dcd6b8")
	_pipes(p, 55, 69, 10)
	for a: Array in [["workbench", 58.0, 62.7, 0], ["workbench", 62.0, 62.7, 0], ["big_gears", 63.8, 68.2, -90], ["junk_heap", 57.0, 68.4, 0], ["crate", 61.5, 69.0, 20]]: p.put(a[0], a[1], a[2], a[3], 1 if a[0] != "junk_heap" else 0.7, 0, true)
	p.block(57, 62, 2, 1); p.block(61, 62, 2, 1); p.block(63, 67, 1, 2); p.block(56, 68, 2, 1)
	p.npc("nib", 60, 64, 1)
	p.npc("nine_loose", 58, 66, 0)
	p.npc("nine", 58, 66, 0)
	p.obj("letter_boiler", 53, 67)
	# Houses
	for h: Array in [[29, 36, 7, 6, 32, 41, MapData.S, "#7a4a3a", "tile"], [38, 36, 6, 6, 41, 41, MapData.S, "#5a6a5a", "slate"], [31, 64, 7, 6, 34, 64, MapData.N, "#6a5a4a", "slate"], [41, 64, 7, 6, 47, 66, MapData.E, "#8a5a3a", "tile"], [67, 51, 7, 6, 70, 51, MapData.N, "#5a5a72", "slate"], [67, 60, 7, 6, 67, 63, MapData.WW, "#7a3a34", "tile"]]:
		_look(p.building(h[0], h[1], h[2], h[3], [[h[4], h[5], h[6]]], "stonewall" if int(h[0]) % 2 == 1 else "wall", T.WOOD, h[7]), h[7], "", h[8], "#a8623a", 2 if int(h[0]) % 3 == 1 else 1)
		var in_z: float = h[1] + (0.6 if h[6] != MapData.N else h[3] - 0.7)
		p.put("bed", h[0] + 0.7, h[1] + 2.6 if h[6] == MapData.N else h[1] + 1.2, 0, 1, 0, true); p.block(h[0], h[1] + (2 if h[6] == MapData.N else 0), 1, 2)
		p.put("table", h[0] + h[2] - 1.6, h[1] + h[3] / 2.0 + (0.5 if h[6] != MapData.E else -1.5), 0, 1, 0, true)
		p.put("bookshelf", h[0] + 2.7, in_z, 180 if h[6] != MapData.N else 0, 1, 0, true)
		p.put("rug", h[0] + 3.2, h[1] + 3.2)
		_pipes(p, h[0], h[1] + h[3] - 1, 3 if h[6] == MapData.S else h[2])
	for a: Array in [["kettle_folk", 48, 38, 5], ["kettle_folk", 57, 46, 5], ["kettle_folk", 38, 47, 5], ["kettle_folk", 50, 58, 4], ["kettle_folk", 70, 48, 4], ["inspector", 58, 34, 4], ["inspector", 46, 45, 5], ["kettle_child", 55, 44, 5], ["wilf_town", 34, 43, 1]]: p.npc(a[0], a[1], a[2], a[3])
	# Pipes in the streets
	for x in [31, 32, 33, 34, 39, 40, 41, 42]: p.put("copper_pipe", x + 0.5, 50.4, 0, 1, 0, true)
	for z in [35, 36, 37, 38]: p.put("copper_pair", 45.5, z + 0.5, 90, 1, 0, true)
	for x in [58, 59, 60]: p.put("copper_pair", x + 0.5, 30.5, 0, 1, 0, true)
	p.put("pipe_riser", 45.5, 34.5, 180, 1, 0, true); p.put("pipe_riser", 61.4, 32.4, 180, 1, 0, true)
	p.put("pipe_arch", 28.5, 47.5, 90); p.block(28, 45); p.block(28, 49)
	p.put("pipe_arch", 74.5, 47.5, 90); p.block(74, 45); p.block(74, 49)
	p.put("pipe_arch", 50.0, 70.5, 0); p.block(47, 70); p.block(52, 70)
	for l: Array in [[46, 40], [60, 40], [46, 48], [60, 45], [33, 44], [42, 44], [47, 54], [52, 58], [47, 61], [66, 45], [73, 33], [31, 34], [60, 33]]: p.put("gas_lamp", l[0] + 0.5, l[1] + 0.5, 0, 1, 0, true)
	for a: Array in [["bench", 49.5, 41.5, 90], ["bench", 56.5, 42.5, -90], ["planter", 50.5, 39.5, 0], ["planter", 55.5, 39.5, 0], ["planter", 50.5, 44.6, 0], ["planter", 55.5, 44.6, 0], ["crate_stack", 44.5, 43.5, 0], ["barrel_group", 61.5, 43.5, 0], ["notice_board", 47.5, 34.6, 0], ["ore_cart", 58.5, 35.6, 0], ["woodpile", 38.8, 43.4, 0], ["trough", 36.5, 43.4, 0], ["sacks", 53.5, 60.5, 0], ["wheelbarrow", 66.5, 47.0, 30], ["basket", 52.6, 53.4, 0], ["chimney_stack", 27.0, 25.0, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.block(26, 24, 2, 2)
	p.put("towel_cart", 32.0, 46.0, 0, 1, 0, true)
	p.block(31, 45, 3, 1)
	p.obj("boiler_door", 72, 43)
	p.obj("tor_lift", 75, 42, 0, {"end": "low", "to": p.to(90, 15)})
	p.obj("cart_stop", 27, 44, 0, {"travel": ["cart", "kettlebeck"]})
	p.label("Kettlebeck", 50, 47)
	p.label("The Great Kettle", 51, 28)
	p.area("Kettlebeck", 26, 18, 50, 54, "kettle", "springs")

static func _country(m: MapData, p: Plot) -> void:
	# The road in, and the scalding flats
	for x in range(10, 27): if not x in [16, 22]: p.put("copper_pipe", x + 0.5, 47.4 if x > 20 else (49.4 if x > 13 else 49.9), 0, 1, 0, true)
	p.obj("hot_spring", 14, 58)
	p.obj("town_sign", 9, 49)
	for a: Array in [[10, 45], [22, 63]]: p.put("geyser_cone", a[0] + 0.5, a[1] + 0.5, 0, 1, 0, true)
	for a: Array in [[10, 40, 3], [17, 43, 3], [9, 58, 3], [20, 60, 3], [12, 65, 3], [25, 55, 3], [18, 69, 3]]: p.npc("kettle_sprite", a[0], a[1], a[2])
	# The Coldwood
	p.obj("cold_spring", 14, 21)
	p.obj("founder_stone", 18, 23)
	for a: Array in [[10, 16, 4], [20, 15, 4], [12, 29, 4], [24, 26, 4], [18, 32, 4]]: p.npc("cinder_moth", a[0], a[1], a[2])
	for a: Array in [["bench", 12.5, 24.5, 90], ["driftwood", 10.5, 9.5, 0], ["boulder", 21.5, 20.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, a[0] != "driftwood")
	p.scatter("kettle_pine", 7, 6, 24, 34, 34, 3, [T.GRASS, T.MOSS, T.HEATH])
	p.scatter("yew", 8, 8, 34, 14, 4, 4, [T.GRASS, T.HEATH, T.MOSS])
	# Slag heaps
	for a: Array in [[64, 8], [70, 6], [76, 9], [66, 15], [74, 15]]: p.put("slag_heap", a[0] + 0.5, a[1] + 0.5, a[0] * 40, 1, 0, true); p.block(a[0], a[1], 1, 1)
	for a: Array in [[67, 11], [73, 12], [61, 12]]: p.put("lava_pool", a[0] + 0.5, a[1] + 0.5); p.block(a[0], a[1])
	for a: Array in [[80, 9], [55, 8]]: p.put("chimney_stack", a[0], a[1]); p.block(a[0] - 1, a[1] - 1, 2, 2)
	for a: Array in [[62, 9, 3], [68, 13, 3], [71, 9, 3], [77, 12, 3], [70, 17, 3]]: p.npc("slag_hound", a[0], a[1], a[2])
	# The breakers' yard
	p.rect(77, 32, 12, 11, T.GRAVEL)
	p.fence(77, 32, 12, 11, [[82, 42], [83, 42]], "fence")
	for a: Array in [["junk_heap", 78.6, 33.6, 0], ["junk_heap", 87.2, 33.8, 90], ["junk_heap", 78.4, 40.8, 200], ["big_gears", 83.0, 33.0, 0], ["conveyor", 86.5, 40.5, 0], ["conveyor_load", 87.5, 40.5, 0], ["ore_cart", 80.5, 37.0, 70], ["crate_stack", 85.6, 37.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.block(82, 32, 2, 1)
	for a: Array in [[80, 35, 2], [84, 35, 2], [82, 39, 2], [86, 38, 2]]: p.npc("automaton", a[0], a[1], a[2])
	# Rails from the Tor
	for x in range(76, 90): p.put("rail", x + 0.5, 49.6)
	p.put("ore_cart", 78.0, 49.6, 0, 1, 0, true); p.put("ore_cart", 84.5, 49.6, 0, 1, 0, true)
	# The Tor
	p.put("tor_stack", 100.0, 13.0); p.block(98, 11, 4, 4)
	for r: Array in [["coal", 80, 20], ["coal", 79, 24], ["coal", 83, 26], ["coal", 88, 10], ["coal", 85, 22], ["iron", 81, 29], ["iron", 84, 29], ["cobalt", 87, 24], ["cobalt", 94, 24], ["cobalt", 93, 10], ["verdite", 96, 16], ["verdite", 95, 21], ["verdite", 103, 18]]: p.obj("rock_" + r[0], r[1], r[2], int(r[1]) % 4)
	p.obj("tor_lift", 90, 13, 0, {"end": "high", "to": p.to(75, 44)})
	p.obj("tor_view", 87, 14)
	for a: Array in [[98, 26, 3], [102, 24, 3], [94, 30, 3], [99, 33, 3], [104, 30, 3], [96, 37, 3]]: p.npc("tor_giant", a[0], a[1], a[2])
	for a: Array in [["boulder", 86.5, 30.5, 0], ["boulder", 97.5, 40.5, 50], ["standing_stone", 104.0, 37.5, 0], ["boulder", 78.5, 28.5, 90], ["limestone_block", 92.5, 27.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	# Seven stones that nobody put there, and nobody will say so.
	for i in 7: p.put("standing_stone", 92.0 + cos(i * TAU / 7.0) * 3.4, 19.0 + sin(i * TAU / 7.0) * 3.0, i * 51, 0.62 + 0.09 * (i * 3 % 4), 0, true)
	p.put("cairn", 86.5, 18.5, 0, 0.8, 0, true); p.put("cairn", 99.5, 24.5, 70, 0.7, 0, true)
	p.dress(["boulder", "crag_low", "boulder"], 78, 8, 28, 28, 16, [T.ROCKY], true, 0.35, 0.7)
	# The geyser field
	for i in STEPS.size() - 1:
		var a: Array = STEPS[i]
		var b: Array = STEPS[i + 1]
		if i > 0: p.rect(a[0], a[1], 2, 2, T.DOCK); p.put("geyser_pad", a[0] + 1.0, a[1] + 1.0, i * 50, 1, 0.0)
		p.rect(vent(i).x, vent(i).y, 1, 1, T.DOCK)
		p.obj("geyser_step", vent(i).x, vent(i).y, 0, {"step": i, "from": p.to(a[0], a[1]), "to": p.to(b[0], b[1])})
	p.obj("geyser_board", 73, 74)
	for a: Array in [[71, 65], [75, 61], [86, 59], [99, 61], [72, 86], [89, 91], [103, 84]]: p.put("geyser_cone", a[0] + 0.5, a[1] + 0.5, a[0] * 30, 1, 0, true)
	for a: Array in [[70, 61, 3], [68, 70, 3], [70, 80, 3], [80, 88, 3], [95, 90, 3], [102, 88, 3], [92, 60, 3], [107, 75, 3]]: p.npc("geyser_lizard", a[0], a[1], a[2])
	p.obj("hot_spring", 66, 88)
	for a: Array in [[78, 77], [82, 83], [80, 64], [101, 83]]: _water(p, "fish_poach", a[0], a[1])
	# The quarry
	_look(p.building(22, 67, 6, 6, [[24, 72, MapData.S]], "wall", T.WOOD, "#7a6a5a"), "#7a6a5a", "stone_brick", "slate", "#8a8478")
	p.put("bed", 22.7, 68.2, 0, 1, 0, true); p.block(22, 67, 1, 2); p.put("table", 26.5, 68.5, 0, 1, 0, true); p.put("limestone_block", 26.4, 71.4, 0, 0.7, 0, true)
	p.npc("stig", 20, 76, 1)
	for r: Array in [["limestone", 12, 74], ["limestone", 9, 78], ["limestone", 14, 84], ["limestone", 19, 85], ["limestone", 10, 85], ["limestone", 22, 81], ["coal", 8, 82], ["coal", 17, 88], ["iron", 24, 84]]: p.obj("rock_" + r[0], r[1], r[2], int(r[1]) % 4)
	for a: Array in [["limestone_block", 17.5, 74.5, 0], ["limestone_block", 13.5, 79.5, 40], ["limestone_block", 20.5, 82.5, 80], ["ore_cart", 23.5, 78.5, 60], ["crate_stack", 15.5, 72.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	# The south slope
	p.rect(37, 81, 10, 5, T.FARM)
	p.fence(35, 79, 14, 9, [[48, 80], [48, 79], [41, 87], [42, 87]], "fence")
	p.obj("patch", 39, 82, 0, {"pid": "kettle_allotment", "kind": "allotment"})
	p.obj("patch", 44, 82, 0, {"pid": "kettle_herb", "kind": "herb"})
	for a: Array in [["scarecrow", 42.5, 86.5, 0], ["haybale", 36.5, 80.5, 10], ["haybale", 36.5, 86.5, 80], ["wheelbarrow", 47.5, 86.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.obj("compost_bin", 47, 83)
	for a: Array in [["sheep", 30, 90, 4], ["sheep", 26, 91, 4], ["sheep", 34, 92, 4], ["cow", 62, 82, 4], ["cow", 66, 80, 4], ["cow", 60, 88, 4]]: p.npc(a[0], a[1], a[2], a[3])
	p.obj("south_sign", 57, 92)
	p.obj("south_sign", 97, 93, 0, {"name": "Second signpost"})
	p.scatter("oak", 26, 74, 48, 20, 8, 4, [T.GRASS, T.DRYGRASS, T.HEATH])
	p.scatter("yew", 74, 84, 34, 12, 4, 4, [T.HEATH, T.ROCKY])
	p.scatter("dead_tree", 56, 4, 30, 24, 7, 4, [T.HEATH, T.SCORCHED])
	p.scatter("kettle_pine", 76, 50, 32, 14, 7, 4, [T.HEATH, T.DRYGRASS])
	p.dress(["basalt", "boulder"], 78, 4, 30, 40, 16, [T.ROCKY], true, 0.5, 1.0)
	p.dress(["basalt", "pebbles", "boulder"], 6, 88, 100, 9, 26, [T.ROCKY], true, 0.4, 0.8)
	p.dress(["pebbles", "pebbles", "grass_tuft"], 70, 58, 38, 36, 60, [T.CLAY, T.SAND])
	p.dress(["grass_tuft", "bush", "grass_tuft", "fern", "flowers"], 5, 4, 104, 92, 420, [T.HEATH, T.DRYGRASS])
	p.dress(["grass_tuft", "fern", "mushrooms", "flowers", "leaf_litter"], 5, 5, 60, 92, 200, [T.GRASS, T.MOSS])
	p.dress(["pebbles", "bone_bits", "twig"], 56, 4, 30, 16, 40, [T.SCORCHED])
	for l: Array in [["The Tor", 93, 19], ["The Geyser Field", 88, 70], ["The Coldwood", 16, 22], ["The Slag Heaps", 69, 11], ["The Breakers' Yard", 83, 37], ["Hollin's Quarry", 15, 80], ["The Scald", 4, 66]]: p.label(l[0], l[1], l[2])
	p.area("The Kettle Hills", 0, 0, 112, 102, "kettle", "springs")
	p.area("The Tor", 76, 6, 32, 34, "", "mild")
	p.area("The Geyser Field", 66, 58, 42, 36)
	p.area("The Slag Heaps", 56, 4, 24, 15, "clinker", "cinder")
	p.area("The Coldwood", 6, 5, 26, 31, "", "wood")
	p.area("Hollin's Quarry", 6, 72, 21, 19)

## Under the foundry.
static func _works(m: MapData, p: Plot) -> void:
	var u := m.cave("The Old Works", 62, 46, "clinker", "works")
	for r: Array in [[3, 3, 22, 13, T.SLATE], [31, 3, 28, 13, T.SLATE], [3, 23, 18, 12, T.STONE], [24, 8, 8, 3, T.SLATE], [10, 15, 3, 9, T.SLATE], [44, 15, 3, 9, T.SLATE]]: u.rect(r[0], r[1], r[2], r[3], r[4])
	u.blob(42, 32, 16, 10, T.CAVE, 0.08, -1, 3.0)
	u.rect(20, 28, 8, 3, T.CAVE)
	u.blob(35, 33.5, 3.4, 1.4, T.LAVA, 0.1); u.blob(48, 27.5, 3, 1.5, T.LAVA, 0.1); u.blob(54, 36.5, 2, 1.6, T.LAVA, 0.1)
	u.rect(36, 6, 6, 3, T.LAVA); u.rect(48, 9, 6, 3, T.LAVA)
	u.cave_walls()
	for x in range(5, 23): if not x in [11, 12, 17]: u.put("conveyor_load" if x % 3 == 0 else "conveyor", x + 0.5, 8.5, 0, 1, 0, true)
	for a: Array in [["big_gears", 6.0, 3.8, 0], ["big_gears", 18.0, 3.8, 0], ["boiler", 23.0, 5.0, 0], ["junk_heap", 4.6, 14.4, 0], ["crate_stack", 21.5, 14.5, 0], ["slag_heap", 57.0, 4.6, 0], ["slag_heap", 33.0, 14.4, 60], ["ore_cart", 56.5, 14.5, 0], ["file_shelf", 13.0, 23.6, 0], ["workbench", 17.0, 23.7, 0], ["table", 5.5, 32.5, 0], ["chair", 5.5, 33.6, 0], ["chair", 6.6, 32.5, -90], ["boiler", 19.5, 33.5, 0], ["ore_cart", 50.5, 38.5, 40], ["lumber_pile", 30.5, 26.5, 30], ["ore_cart", 45.0, 31.5, 0], ["slag_heap", 44.5, 40.0, 0], ["gas_lamp", 39.5, 29.5, 0], ["gas_lamp", 43.5, 34.5, 0], ["gas_lamp", 50.5, 33.5, 0], ["gas_lamp", 32.5, 30.0, 0], ["gas_lamp", 14.5, 11.5, 0], ["gas_lamp", 42.5, 10.5, 0]]: u.put(a[0], a[1], a[2], a[3], 1, 0, true)
	for b: Array in [[5, 3, 2, 1], [17, 3, 2, 1], [22, 4, 2, 2], [12, 23, 2, 1], [16, 23, 2, 1], [18, 32, 2, 2]]: u.block(b[0], b[1], b[2], b[3])
	for a: Array in [["torch", 3.5, 3.5], ["torch", 24.5, 15.4], ["torch", 14.5, 15.4], ["torch", 31.5, 3.5], ["torch", 45.5, 3.5], ["torch", 58.4, 12.5], ["torch", 3.5, 27.5], ["torch", 14.5, 34.4], ["torch", 28.5, 27.5], ["torch", 42.5, 23.4], ["torch", 54.5, 29.5], ["torch", 36.5, 40.4], ["torch", 9.4, 19.5], ["torch", 47.5, 19.5]]: u.put(a[0], a[1], a[2], 0, 1, 0, true)
	for x in range(29, 54): u.put("rail", x + 0.5, 31.5)
	u.obj("pipe_board", 7, 23)
	u.obj("coffee", 4, 29)
	u.obj("shift_board", 10, 34, 2)
	u.rect(38, 36, 6, 5, T.CAVE)
	u.obj("fire_door", 40, 41, 2, {"to": [0, 0]})
	for a: Array in [["automaton", 7, 6, 3], ["automaton", 15, 5, 3], ["automaton", 8, 12, 3], ["automaton", 17, 12, 3], ["automaton", 21, 11, 2], ["slag_hound", 34, 12, 3], ["slag_hound", 39, 12, 3], ["slag_hound", 45, 6, 3], ["slag_hound", 52, 6, 3], ["slag_hound", 55, 11, 3], ["stoker", 34, 28, 3], ["stoker", 40, 26, 3], ["stoker", 50, 28, 3], ["stoker", 47, 35, 3], ["stoker", 36, 37, 3], ["kettle_sprite", 13, 28, 3]]: u.npc(a[0], a[1], a[2], a[3])
	for a: Array in [["rock_sunsteel", 54, 34], ["rock_sunsteel", 30, 35], ["rock_sunsteel", 46, 24], ["rock_coal", 52, 25], ["rock_coal", 37, 24], ["rock_coal", 29, 30]]: u.obj(a[0], a[1], a[2], 0)
	p.link("works_stairs", 41, 22, 0, u, "ladder_up", 11, 4)
	# The firebox
	var f := m.cave("The Firebox", 26, 26, "clinker", "works")
	f.blob(13, 13, 11, 11, T.SLATE, 0.0, -1, 3.0)
	for c: Array in FIRE_CHANNELS: for z in 26: for x in range(c[0], c[0] + c[1]): if f.g(x, z) == T.SLATE: f.rect(x, z, 1, 1, T.SCORCHED)
	f.rect(9, 2, 7, 2, T.LAVA)
	f.cave_walls()
	for t: Array in [[3.5, 8.5], [22.5, 8.5], [3.5, 17.5], [22.5, 17.5]]: f.put("torch", t[0], t[1], 0, 1, 0, true)
	f.obj("coal_hopper", 7, 22)
	f.obj("cold_tap", 17, 22)
	f.npc("ember_small", 12, 9, 0)
	f.rect(10, 19, 7, 4, T.SLATE)
	f.obj("fire_door_back", 12, 23, 2, {"to": u.to(40, 40)})
	for o: Dictionary in m.objects: if o.id == "fire_door": o["to"] = f.to(12, 22)

## A fishing spot in the nearest water that somebody on the bank can reach.
static func _water(p: Plot, id: String, x: int, z: int) -> void:
	for r in 14:
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			if maxi(absi(i), absi(j)) != r or p.g(x + i, z + j) != T.WATER: continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if p.g(x + i + d.x, z + j + d.y) in [T.CLAY, T.SAND, T.HEATH]: p.obj(id, x + i, z + j); return

## The road out of Tallowgate, the old main beside it, and Wilf with his towels.
static func build_late(m: MapData) -> void:
	m.path([[146, 202], [152, 202]], 3, T.GRAVEL)
	for x in range(136, 152):
		if m.blocked[m.idx(x, MAIN_Z)] or m.taken[m.idx(x, MAIN_Z)]: continue
		if x == SPLIT.x or MAIN.any(func(v: Array) -> bool: return v[1] == x): continue
		m.put("copper_pipe", x + 0.5, MAIN_Z + 0.4, 0, 1, 0, true)
	for v: Array in MAIN: m.obj(v[0], v[1], MAIN_Z)
	m.obj("split_pipe", SPLIT.x, SPLIT.y)
	m.obj("steam_gate", AT.x + 1, AT.y + 51, 1)
	m.put("towel_cart", 143.0, 205.5, 0, 1, 0, true)
	m.block(142, 205, 3, 1)
	m.npc("wilf_road", 145, 204, 1)
	# Model Nine, and somebody warmer, at the house in Hearthmoor
	m.npc("nine_home", 73, 41, 0)
	m.obj("ember_hearth", 72, 41)
