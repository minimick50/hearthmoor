extends RefCounted
## The Glassmoor: a moor that turned to glass, the camp at Lantern Wells, and a tower that goes down.
const T := MapData.T
const AT := Vector2i(104, 252)
## The middle of the pit, and the middle of the camp.
const PIT := Vector2i(66, 80)
## Where the guide will take people: id, name, tile on the moor.
const WALKS := [["wells", "Lantern Wells", 37, 45], ["dig", "The dig", 65, 57], ["tower", "The Inverted Tower", 66, 92], ["star", "Starfall", 107, 21], ["altar", "The star altar", 104, 97], ["raiders", "Within sight of the raiders. No closer", 101, 51], ["causeway", "The causeway", 5, 50]]
## Places out of the glare.
const SHADE := [Rect2i(18, 22, 36, 30), Rect2i(72, 36, 11, 10), Rect2i(0, 46, 8, 9), Rect2i(56, 70, 21, 22), Rect2i(98, 58, 7, 6), Rect2i(100, 91, 9, 8)]
## Middle and radius of a round floor in the tower.
const MID := 12
const FLOORS := ["first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth"]
static func floor_name(n: int) -> String: return "The Inverted Tower: %s floor" % FLOORS[n - 1]

static func build(m: MapData) -> void:
	var p := m.plot("The Glassmoor", AT.x, AT.y, 128, 112)
	_ground(p)
	_camp(p)
	_dig(p)
	_wild(p)
	_tower(m, p)
	_under(m, p)
	_dressing(p)
	p.label("Lantern Wells", 36, 40)
	p.label("The Glassmoor", 70, 62)
	p.label("The Dig", 65, 48)
	p.label("The Inverted Tower", PIT.x, PIT.y + 12)
	p.label("Starfall", 112, 22)
	p.label("Nobody's Village", 23, 66)
	p.label("The Stone Orchard", 17, 93)
	p.label("The Raiders' Rest", 108, 66)
	p.label("The Looking Pool", 55, 20)
	p.label("The Queue", 48, 74)
	p.label("The Picnic", 88, 72)
	p.area("The Glassmoor", 0, 0, 128, 112, "glass", "glass")
	p.area("Lantern Wells", 18, 22, 36, 30, "glass", "glass_camp")
	p.area("The Dig", 54, 36, 30, 22)
	p.area("Starfall", 98, 8, 28, 28)
	p.area("Nobody's Village", 9, 55, 29, 22)
	p.area("The Stone Orchard", 4, 80, 26, 26)
	p.area("The Raiders' Rest", 94, 54, 28, 26)

# ---------------------------------------------------------------- ground
static func _ground(p: Plot) -> void:
	p.fill(T.DESERT)
	for b: Array in [[42, 13, 22, 7], [100, 50, 17, 8], [30, 101, 22, 7], [18, 58, 15, 12], [88, 104, 16, 7], [92, 14, 12, 9], [10, 34, 9, 10]]: p.blob(b[0], b[1], b[2], b[3], T.DRYGRASS, 0.2)
	for b: Array in [[56, 20, 17, 10], [86, 27, 11, 8], [16, 14, 9, 8], [44, 62, 8, 7], [94, 84, 10, 6], [42, 92, 9, 5], [84, 58, 7, 5], [112, 96, 13, 11]]: p.blob(b[0], b[1], b[2], b[3], T.ICE, 0.12)
	for b: Array in [[17, 93, 13, 12], [112, 21, 12, 11], [24, 66, 13, 9]]: p.blob(b[0], b[1], b[2], b[3], T.HEATH if b[0] == 17 else (T.SCORCHED if b[0] == 112 else T.DIRT), 0.15)
	p.blob(108, 67, 13, 11, T.CLAY, 0.12)
	p.blob(44, 101, 14, 6, T.SAND, 0.15)
	# The sea on two sides, and a pool that shows you yourself.
	for b: Array in [[-4, 20, 7, 30], [-4, 84, 7, 32], [30, 115, 40, 7], [92, 116, 44, 7], [0, 0, 9, 7], [0, 112, 12, 10]]: p.blob(b[0], b[1], b[2], b[3], T.WATER, 0.1)
	# A channel, so that the fields south of Tallowgate do not lead here.
	p.rect(0, 0, 52, 3, T.WATER)
	p.blob(24, 0, 27, 6, T.WATER, 0.15)
	p.blob(55, 20, 9, 5, T.WATER, 0.08)
	p.blob(49, 17, 4, 3, T.WATER, 0.1)
	p.tint_water(55, 20, 12, "#4ccfd8")
	p.rect(0, 47, 6, 7, T.SAND)
	for h: Array in [[15, 16, 13, 12, 5.5], [112, 21, 19, 18, 4.2], [92, 100, 15, 9, 3.0], [16, 95, 15, 13, 4.0], [44, 100, 14, 7, 2.8], [104, 38, 13, 9, 2.6], [76, 12, 12, 9, 3.4], [44, 76, 11, 9, 2.6], [PIT.x, PIT.y, 31, 30, 7.0]]: p.hill(h[0], h[1], h[2], h[3], h[4])
	# Roads. The ends in the north and the east are for the Kettle Hills and the Forfeit.
	p.path([[101, 0], [99, 10], [90, 22], [80, 31], [64, 34], [51, 38]], 3, T.GRAVEL)
	p.path([[127, 42], [114, 45], [100, 44], [82, 36], [78, 32]], 3, T.GRAVEL)
	p.path([[0, 50], [12, 50], [22, 45], [28, 42]], 3, T.GRAVEL)
	p.path([[44, 46], [52, 56], [60, 64], [64, 69]], 2, T.GRAVEL)
	p.path([[65, 34], [66, 40]], 2, T.GRAVEL)
	p.path([[30, 50], [26, 58], [25, 72], [20, 84]], 2, T.DIRT)
	p.path([[52, 56], [40, 74], [38, 88], [46, 98]], 2, T.DIRT)
	p.path([[72, 92], [88, 92], [104, 97]], 2, T.GRAVEL)
	p.path([[101, 45], [104, 56]], 2, T.DIRT)
	p.path([[99, 10], [106, 16]], 2, T.GRAVEL)
	p.path([[104, 80], [102, 90]], 2, T.DIRT)

static func _round(p: Plot, cx: int, cz: int, r: float, what: Callable) -> void:
	for z in range(int(cz - r - 1), int(cz + r + 2)): for x in range(int(cx - r - 1), int(cx + r + 2)): if Vector2(x + 0.5 - cx - 0.5, z + 0.5 - cz - 0.5).length() <= r: what.call(x, z)

## Furniture against a wall or in a room: [[model, x, z, turn], ...]. It all stands in the way, except rugs.
static func _put(p: Plot, list: Array) -> void: for a: Array in list: p.put(a[0], a[1], a[2], a[3] if a.size() > 3 else 0, 1, 0, not a[0] in ["rug", "tapestry", "wall_shelf", "glass_string", "pebbles"])

# ---------------------------------------------------------------- the camp
static func _camp(p: Plot) -> void:
	p.blob(36, 38, 17, 14, T.CLAY, 0.06)
	p.blob(36, 39, 8, 6, T.COBBLE, 0.04)
	p.level(20, 24, 32, 27)
	p.reserve(18, 22, 36, 30)
	p.obj("glass_well", 36, 38)
	# The Dry Cup, with beds upstairs
	var inn := p.building(38, 25, 9, 7, [[42, 31, MapData.S]], "wall", T.TILES, "#a85a3a")
	inn.roof["look"] = {"tint": "#a85a3a", "roof": "tile", "trim": "#2f6a76", "plaster": "#e2c79a", "sign": "vial"}
	var beds := inn.up()
	inn.stairs(7, 3)
	p.obj("range", 39, 25)
	_put(p, [["counter", 41.5, 26.5], ["counter", 42.5, 26.5], ["barrel", 43.5, 25.5], ["barrel", 44.5, 25.5], ["table", 39.5, 29.0], ["chair", 40.5, 29.5, 90], ["table", 44.0, 30.5], ["chair", 43.0, 29.5, 200], ["bookshelf", 45.6, 25.4]])
	for x: float in [0.8, 3.0, 5.2]: _put(beds, [["bed", x + 0.5, 1.5], ["drawers", x + 1.6, 0.5]])
	_put(beds, [["rug", 3.5, 4.4], ["table", 0.8, 5.6], ["chair", 1.8, 5.6, -90], ["f_globe_1", 5.5, 6.2]])
	# Fell's Water
	var shop := p.building(22, 26, 7, 6, [[25, 31, MapData.S]], "wall", T.TILES, "#3f7a86")
	shop.roof["look"] = {"tint": "#3f7a86", "floors": 1, "roof": "tile", "trim": "#a8583a", "plaster": "#e8d2a8", "sign": "bucket_water"}
	_put(p, [["counter", 24.5, 28.5], ["counter", 25.5, 28.5], ["glass_waterbarrel", 22.6, 26.6], ["glass_waterbarrel", 23.6, 26.6], ["glass_waterbarrel", 24.6, 26.6], ["crate_stack", 28.0, 26.8], ["bookshelf", 28.4, 30.4, -90], ["bed", 22.7, 30.2]])
	# The glassworks: a kiln under an awning, and the shop
	var works := p.building(20, 35, 6, 6, [[25, 38, MapData.E]], "wall", T.TILES, "#8a4a34")
	works.roof["look"] = {"tint": "#8a4a34", "floors": 1, "roof": "tile", "trim": "#3a4a5a", "plaster": "#dcc094", "sign": "glass_orb"}
	_put(p, [["table", 21.0, 36.0], ["chair", 22.5, 36.0, -90], ["bed", 20.8, 39.6], ["drawers", 23.0, 35.6], ["wall_shelf", 24.5, 35.1], ["glass_goods", 23.0, 40.4]])
	p.block(22, 40, 2, 1)
	p.obj("glass_kiln", 27, 34)
	p.obj("anvil", 30, 35)
	p.obj("furnace", 32, 26)
	p.obj("bank_chest", 34, 33)
	p.obj("campfire", 38, 34)
	p.obj("glass_bedroll", 47, 44, 0)
	for a: Array in [["glass_tent", 49.5, 36.5], ["glass_tent_red", 49.5, 41.5], ["glass_tent", 30.5, 47.5], ["glass_tent_red", 36.5, 48.5]]:
		p.put(a[0], a[1], a[2], 0 if a[2] < 45 else 180)
		p.block(int(a[1]) - 1, int(a[2]) - 1, 3, 3)
	# Four awnings over the market. Somebody ought to mend them.
	for a: Array in [[44, 34], [29, 37], [40, 46], [24, 43]]: p.obj("glass_awning_torn", a[0], a[1]); p.obj("glass_awning_mended", a[0], a[1])
	for a: Array in [[33, 36], [39, 37], [33, 43], [40, 43], [46, 33], [21, 33], [26, 46], [48, 47], [34, 31], [21, 47], [52, 39]]: p.put("glass_lantern", a[0] + 0.5, a[1] + 0.5, (a[0] * 37) % 360, 1, 0, true)
	for a: Array in [[36.5, 32.6, 0], [37.0, 45.2, 0], [31.6, 38.6, 90]]: p.put("glass_string", a[0], a[1], a[2])
	_put(p, [["bench", 38.6, 40.6, 20], ["bench", 33.6, 40.8, -20], ["glass_goods", 44.5, 38.5, 90], ["barrel_group", 34.6, 26.4], ["cart", 46.5, 48.4, 30], ["glass_waterbarrel", 37.5, 36.6], ["trough", 21.5, 44.5], ["sacks", 27.5, 31.6], ["crate", 30.6, 31.5], ["weapon_rack", 47.4, 39.2, 90]])
	p.block(44, 38, 1, 2)
	p.obj("patch", 38, 22, 0, {"pid": "glass_bed_1", "kind": "allotment"})
	p.obj("patch", 34, 22, 0, {"pid": "glass_bed_2", "kind": "allotment"})
	p.obj("patch", 30, 22, 0, {"pid": "glass_herb", "kind": "herb"})
	p.npc("glass_idris", 35, 36, 1)
	p.npc("glass_eamon", 40, 39, 3)
	p.npc("glass_nettie", 26, 36, 1)
	p.npc("glass_moth", 42, 28, 1)
	for a: Array in [[33, 45], [45, 41], [31, 33], [38, 42]]: p.npc("glass_folk", a[0], a[1], 5)

# ---------------------------------------------------------------- the dig
static func _dig(p: Plot) -> void:
	p.blob(65, 47, 11, 9, T.CLAY, 0.12)
	p.reserve(54, 36, 29, 22)
	p.level(72, 36, 11, 10)
	var hut := p.building(74, 38, 8, 6, [[74, 41, MapData.WW]], "wall", T.WOOD, "#6a7a4a")
	hut.roof["look"] = {"tint": "#6a7a4a", "floors": 1, "roof": "tile", "trim": "#5a3a2a", "plaster": "#e0cca0", "sign": "pot"}
	p.obj("glass_museum", 77, 39)
	_put(p, [["bookshelf", 75.5, 38.4], ["bed", 81.0, 39.4], ["table", 78.5, 42.5], ["chair", 77.4, 42.5, 90], ["crate_stack", 81.2, 42.6], ["painting", 81.9, 41.4, -90]])
	for a: Array in [[59, 42], [67, 43], [71, 48], [62, 48], [58, 53], [68, 53]]: p.obj("glass_dig", a[0], a[1])
	for a: Array in [["glass_tent", 58.5, 38.5], ["glass_tent_red", 72.5, 55.5]]: p.put(a[0], a[1], a[2]); p.block(int(a[1]) - 1, int(a[2]) - 1, 3, 3)
	_put(p, [["wheelbarrow", 64.5, 44.5, 40], ["crate", 69.5, 46.5, 20], ["plank_pile", 63.6, 51.6, 15], ["glass_ruin_a", 57.0, 46.0, 84], ["glass_ruin_b", 73.0, 51.0, 10], ["sacks", 61.5, 39.6], ["lamp_post", 66.5, 41.5], ["signpost", 68.5, 38.5]])
	p.block(57, 44, 1, 4); p.block(72, 50, 3, 2)
	p.npc("glass_stroud", 65, 47, 2)
	p.npc("glass_digger", 60, 45, 2)
	p.npc("glass_digger", 70, 51, 2)

# ---------------------------------------------------------------- out on the moor
static func _wild(p: Plot) -> void:
	# The causeway end
	p.put("glass_shards_big", 9.5, 46.5, 0, 1.1, 0, true); p.put("glass_shards_big", 9.5, 54.5, 70, 0.9, 0, true)
	p.put("signpost", 7.5, 52.5, 0, 1, 0, true)
	p.put("glass_lantern", 6.5, 48.5, 0, 1, 0, true)
	# The hill with the ribs
	p.put("glass_ribs", 15.5, 17.5, 20, 1.25); p.block(12, 11, 7, 3); p.block(13, 14, 1, 7); p.block(17, 14, 1, 7)
	# People and animals that she looked at
	for a: Array in [["glass_statue_man", 72, 33, 200], ["glass_statue_sheep", 90, 33, 40], ["glass_statue_sheep", 92, 35, 80], ["glass_statue_goat", 88, 36, 0], ["glass_statue_man", 20, 52, 90], ["glass_statue_goat", 44, 24 - 12, 30], ["glass_statue_man", 88, 95, 270], ["glass_statue_sheep", 50, 60, 120], ["glass_statue_man", 58, 62, 330], ["glass_statue_man", 112, 42, 160], ["glass_statue_goat", 34, 80, 60]]:
		if a[0] == "glass_statue_man": _person(p, a[1], a[2], (int(a[3]) / 90) % 4)
		else: p.obj(a[0], a[1], a[2], (int(a[3]) / 90) % 4)
	# Nobody's Village
	p.level(14, 60, 6, 6)
	for a: Array in [["glass_ruin_a", 17.5, 60.5, 0], ["glass_ruin_b", 20.5, 66.5, 90], ["glass_ruin_a", 30.5, 63.5, 90], ["glass_ruin_b", 31.5, 70.5, 180], ["glass_ruin_b", 14.5, 71.5, 0], ["glass_ruin_a", 22.5, 73.5, 180]]:
		p.put(a[0], a[1], a[2], a[3])
		if a[0] == "glass_ruin_a": p.block(int(a[1]) - (2 if a[3] != 90 else 0), int(a[2]) - (2 if a[3] == 90 else 0), 4 if a[3] != 90 else 1, 1 if a[3] != 90 else 4)
		else: p.block(int(a[1]) - 1, int(a[2]) - 1, 3, 3)
	_put(p, [["well", 26.5, 66.5], ["cart", 17.6, 66.6, 200], ["bench", 28.6, 69.4, 40], ["tombstone", 12.5, 62.5], ["tombstone", 13.5, 64.5], ["glass_vane", 23.5, 60.5]])
	for a: Array in [[18, 64], [23, 69], [28, 61], [28, 73], [15, 68], [33, 66], [20, 70]]: p.npc("glass_wraith", a[0], a[1], 4)
	# The Stone Orchard
	for a: Array in [[13, 86], [19, 88], [10, 92], [16, 94], [22, 95], [13, 99], [20, 101]]: p.obj("petrified_tree", a[0], a[1], (a[0] * 3 + a[1]) % 4)
	for a: Array in [[25, 90], [7, 87], [25, 99], [9, 103], [17, 105]]: p.put("petrified_tree", a[0] + 0.5, a[1] + 0.5, a[0] * 40, 0.8, 0, true)
	p.put("glass_spire", 27.5, 86.5, 60, 0.8); p.block(26, 85, 3, 3)
	# Vipers in the dunes, with a hole they came out of
	for a: Array in [[36, 95], [42, 98], [49, 101], [54, 97], [33, 101], [47, 94]]: p.npc("glass_viper", a[0], a[1], 4)
	# Beetles on the glass flats, and small ones to catch
	for a: Array in [[82, 22], [88, 27], [93, 30], [80, 27], [96, 22], [86, 19]]: p.npc("glass_beetle", a[0], a[1], 3)
	for a: Array in [[68, 12], [73, 9], [77, 15], [70, 17], [80, 9]]: p.npc("glass_beetle_small", a[0], a[1], 4)
	# The pool
	for a: Array in [[60, 17], [51, 23], [58, 24]]: _water(p, "fish_mirror", a[0], a[1])
	p.put("glass_spire", 41.5, 19.5, 0, 1.0); p.block(40, 18, 3, 3)
	p.put("bench", 61.5, 26.5, 180, 1, 0, true)
	# Starfall
	p.level(109, 16, 7, 6)
	p.put("glass_meteor", 112.5, 18.5, 30, 1.25); p.block(110, 17, 5, 4)
	for a: Array in [[107, 17], [108, 23], [113, 25], [118, 22], [117, 15], [111, 13]]: p.obj("rock_starstone", a[0], a[1], a[0] % 4)
	# Raiders
	p.reserve(94, 54, 28, 26)
	for a: Array in [["glass_tent_raider", 101.5, 61.5, 90], ["glass_tent_raider", 115.5, 61.5, -90], ["glass_tent_raider", 112.5, 74.5, 180]]: p.put(a[0], a[1], a[2], a[3]); p.block(int(a[1]) - 1, int(a[2]) - 1, 3, 3)
	p.obj("campfire", 108, 65)
	_put(p, [["crate_stack", 104.5, 72.5, 20], ["weapon_rack", 110.6, 59.5], ["barrel_group", 118.4, 66.5], ["haybale", 99.5, 68.4, 30], ["cart", 106.6, 76.4, 110], ["sacks", 113.4, 69.4], ["glass_statue_man", 97.5, 61.5, 90], ["glass_shards_big", 120.5, 71.5]])
	for a: Array in [[104, 60], [98, 64], [106, 69], [112, 65], [102, 72], [116, 70], [109, 78]]: p.npc("glass_raider", a[0], a[1], 4)
	for a: Array in [[110, 62], [107, 73]]: p.npc("glass_sunseer", a[0], a[1], 3)
	# The star altar
	p.level(108, 94, 9, 9)
	p.obj("rune_altar", 111, 97, 0, {"rune": "star"})
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		p.put("glass_shards_big", 112.5 + cos(a) * 5.6, 98.5 + sin(a) * 5.0, i * 47, 1.15, 0, true)
	for x in range(107, 119): for z: int in [92, 104]: p.block(x, z)
	for z in range(92, 105): p.block(118, z); if not z in [97, 98]: p.block(106, z)
	for x in range(107, 119): p.put("glass_shards", x + 0.5, 92.5, x * 31, 1.1); p.put("glass_shards", x + 0.5, 104.5, x * 53, 1.1)
	for z in range(93, 104): p.put("glass_shards", 118.5, z + 0.5, z * 41, 1.1); if not z in [97, 98]: p.put("glass_shards", 106.5, z + 0.5, z * 29, 1.1)
	p.obj("glass_altar_gate", 106, 97, 1)
	for a: Array in [[96, 98], [100, 103], [98, 92], [94, 88]]: p.npc("glass_mirrorling", a[0], a[1], 3)
	p.obj("glass_door", 122, 60, 3)
	# People who were waiting for a drink, and a family who only came for the day
	for i in 6:
		if i == 3: p.obj("glass_statue_goat", 44 + i * 2, 71 + (i % 2), 3)
		else: _person(p, 44 + i * 2, 71 + (i % 2), 3)
	p.put("glass_dry_well", 42.5, 71.5, 90, 1, 0, true)
	p.put("rug", 88.5, 69.5, 20, 1.6); p.put("basket", 88.5, 69.5, 0, 1, 0, true)
	for a: Array in [[86, 69, 1], [90, 70, 3], [88, 67, 0]]: _person(p, a[0], a[1], a[2])
	p.obj("glass_statue_sheep", 91, 67, 2)
	# Somebody came by sea, once
	p.put("wreck_small", 88.5, 104.5, 60, 1.0, 0.1); p.block(87, 103, 3, 3)
	_put(p, [["crate_stack", 92.5, 105.5, 20], ["barrel", 85.5, 106.5], ["driftwood", 94.5, 107.5]])
	p.put("glass_spire", 78.5, 104.5, 90, 0.7); p.block(77, 103, 3, 3)
	# Lookouts on the tower hill
	for a: Array in [[48, 80], [84, 76], [55, 96], [80, 96]]: p.npc("glass_sentinel", a[0], a[1], 1)
	for a: Array in [[6, 56], [12, 44], [56, 30], [74, 26], [104, 32], [48, 90], [53, 47], [19, 52]]: p.obj("glass_sandpile", a[0], a[1], a[0] % 4)

## Somebody whom Oriel looked at. There are three of them, and what is said about each goes by the same number: see Glass.used.
static func _person(p: Plot, x: int, z: int, rot: int) -> void:
	var k := (p.x0 + x) % 3
	p.obj("glass_statue_man", x, z, rot, [{"model": "glass_statue_man_2"}, {}, {"model": "glass_statue_man_3", "name": "Glass shopper"}][k])

# ---------------------------------------------------------------- the tower that goes down
static func _tower(m: MapData, p: Plot) -> void:
	_round(p, PIT.x, PIT.y, 10.6, func(x: int, z: int) -> void:
		p.rect(x, z, 1, 1, T.SLATE)
		p.level(x, z, 1, 1))
	_round(p, PIT.x, PIT.y, 7.0, func(x: int, z: int) -> void: p.block(x, z))
	_round(p, PIT.x, PIT.y, 6.0, func(x: int, z: int) -> void: p.rect(x, z, 1, 1, T.VOID))
	p.reserve(PIT.x - 12, PIT.y - 13, 25, 26)
	p.put("glass_pit", PIT.x + 0.5, PIT.y + 0.5)
	p.put("glass_crown", PIT.x + 0.5, PIT.y + 0.5)
	for x in range(-9, 10): for z in range(-9, 0): if absf(Vector2(x, z).length() - 8.2) < 1.3 and (atan2(-z, x) > 0.2 and atan2(-z, x) < PI - 0.2): p.block(PIT.x + x, PIT.y + z)
	p.obj("glass_telescope", PIT.x + 2, PIT.y + 9)
	_put(p, [["glass_lantern", PIT.x - 3.5, PIT.y + 9.5], ["glass_lantern", PIT.x + 9.5, PIT.y + 3.5], ["glass_lantern", PIT.x - 8.5, PIT.y + 3.5, 90]])
	for a: Array in [[-14, -15, 0.9], [15, -8, 1.0], [-12, 12, 0.7], [17, 8, 0.75]]: p.put("glass_spire", PIT.x + a[0] + 0.5, PIT.y + a[1] + 0.5, a[0] * 13, a[2]); p.block(PIT.x + a[0] - 1, PIT.y + a[1] - 1, 3, 3)
	var up := p
	var ux := PIT.x - 1
	var uz := PIT.y + 8
	for n in range(1, 10):
		var f := _floor(m, n)
		if n == 1: up.link("glass_stairs_in", ux, uz, 0, f, "glass_stairs_out", MID, MID + 7, 0, [0, 1], [0, -1])
		else: up.link("glass_stairs_down", ux, uz, 0, f, "glass_stairs_up", MID if n < 9 else 14, MID + 7 if n < 9 else 24, 0, [0, 1], [0, -1])
		up = f
		ux = MID
		uz = MID - 7
	# The dumb waiter goes straight up, or straight down.
	var last := up
	last.obj("glass_lift", 4, 15, 0, {"to": p.to(PIT.x + 5, PIT.y + 9)})
	p.obj("glass_lift_top", PIT.x + 5, PIT.y + 8, 0, {"to": last.to(4, 16)})

## A round floor with a wall of glass bricks. The wall on the near side is low, so that you can see in.
static func _floor(m: MapData, n: int) -> Plot:
	var big := n == 9
	var size := 28 if big else 25
	var c := 14 if big else MID
	var r := 11.4 if big else 8.6
	var f := m.cave(floor_name(n), size, size, "glass_down", "glass_dark" if n == 6 else "glass_tower")
	var kind: int = [T.TILES, T.MARBLE, T.TILES, T.CARPET, T.MARBLE, T.SLATE, T.DARKWOOD, T.BLUECARPET, T.SLATE][n - 1]
	_round(f, c, c, r, func(x: int, z: int) -> void: f.rect(x, z, 1, 1, kind))
	if n == 6:
		# Two ledges, and nine rows of floor that may not be there.
		for z in range(8, 17): for x in size: if x < 8 or x > 16: f.rect(x, z, 1, 1, T.VOID)
	elif n in [2, 5, 8, 9]: _round(f, c, c, 3.4 if not big else 4.7, func(x: int, z: int) -> void: f.rect(x, z, 1, 1, {2: T.BLUECARPET, 5: T.ICE, 8: T.MARBLE, 9: T.BLUECARPET}[n]))
	_walls(f, c, n, r, kind)
	for a: Array in ([[5.5, 9.5], [19.5, 9.5], [7.5, 18.5], [17.5, 18.5]] if not big else [[5.5, 8.5], [22.5, 8.5], [6.5, 21.5], [21.5, 21.5]]): if f.g(int(a[0]), int(a[1])) != T.VOID: f.put("candle_stand", a[0], a[1], 0, 1, 0, true)
	match n:
		1:
			f.obj("glass_plaque", 9, 16)
			for i in 3: f.obj("glass_chain", 4 + absi(i - 1), 9 + i * 3, 1, {"pull": [2, 0, 1][i], "name": "Bell pull: " + ["front door", "kitchen", "cloakroom"][i]})
			_put(f, [["glass_chandelier", 12.5, 12.5], ["rug", 12.5, 17.5], ["bench", 18.5, 14.5, 90], ["drawers", 17.5, 8.0]])
			for a: Array in [[16, 10], [9, 11]]: f.npc("glass_raider", a[0], a[1], 2)
		2, 5, 8:
			f.obj("glass_light_table", 11, 10, 0, {"floor": n})
			for a: Array in {2: [[7, 12], [17, 12], [16, 7]], 5: [[7, 9], [17, 9], [6, 14], [18, 14]], 8: [[6, 10], [18, 10], [7, 15], [17, 15], [16, 6]]}[n]: f.put("glass_mirror", a[0] + 0.5, a[1] + 0.5, a[0] * 77, 1, 0, true)
			for a: Array in [[8, 14], [16, 14]]: f.npc({2: "glass_wraith", 5: "glass_viper", 8: "glass_mirrorling"}[n], a[0], a[1], 2)
			if n == 5: f.put("glass_vane", 9.5, 6.5, 40, 1, 0, true)
			if n == 8: f.obj("glass_musicbox", 8, 7)
		3:
			f.obj("glass_tins", 7, 9)
			f.obj("range", 16, 6)
			_put(f, [["table", 14.0, 12.5], ["chair", 15.5, 12.5, -90], ["barrel_group", 18.5, 11.5], ["cauldron", 18.0, 14.5], ["glass_goods", 9.0, 15.5], ["wall_shelf", 8.0, 6.0]])
			f.block(8, 15, 2, 1)
			for a: Array in [[10, 12], [16, 9]]: f.npc("glass_beetle", a[0], a[1], 2)
		4:
			for z in 3: for x in 3: f.obj("glass_star_lamp", 10 + x * 2, 10 + z * 2, 0, {"lamp": z * 3 + x})
			for a: Array in [[6.5, 8.5, 90], [5.5, 11.5, 90], [5.5, 13.5, 90], [18.5, 8.5, -90], [19.5, 11.5, -90], [19.5, 13.5, -90], [8.5, 5.8, 0], [16.5, 5.8, 0]]: f.put("bookshelf", a[0], a[1], a[2], 1, 0, true)
			f.obj("glass_novel", 17, 16)
			for a: Array in [[8, 9], [16, 9]]: f.npc("glass_wraith", a[0], a[1], 2)
		6:
			f.obj("glass_rod", 9, 18)
			_put(f, [["glass_shards", 7.5, 18.5], ["glass_shards", 17.5, 6.5]])
			f.npc("glass_viper", 15, 6, 1)
		7:
			for i in 4: f.obj("glass_clock", [7, 9, 15, 17][i], [7, 5, 5, 7][i], 0, {"clock": i})
			_put(f, [["glass_chandelier", 12.5, 13.0], ["f_globe_1", 6.5, 14.5], ["table", 18.0, 14.5]])
			f.npc("glass_sentinel", 8, 11, 2)
			f.npc("glass_sentinel", 16, 11, 2)
		9:
			f.obj("glass_lens", 12, 3)
			f.obj("glass_tea", 14, 11)
			for a: Array in [[8, 9], [20, 9], [8, 19], [20, 19]]: f.put("glass_screen", a[0] + 0.5, a[1] + 0.5, 0); f.block(a[0] - 1, a[1], 3, 1)
			_put(f, [["bed", 23.5, 12.5, 90], ["bookshelf", 24.6, 15.5, -90], ["f_globe_1", 5.0, 11.5], ["glass_telescope", 19.5, 5.5, 40], ["drawers", 23.4, 17.6, -90]])
			f.npc("glass_oriel", 13, 12, 0)
	return f

static func _walls(f: Plot, c: int, n: int, r: float, kind: int) -> void:
	var out := r + 0.9
	var mid := Vector2(c + 0.5, c + 0.5)
	var many := roundi(TAU * out / 1.5)
	# The sixth floor is two ledges with a bridge between them, so its wall comes in at the waist.
	var waist := 4.15 if n == 6 else 0.0
	f.disc(mid.x, mid.y, out, kind, waist)
	for k in many:
		var a := k * TAU / many
		var to := Vector2(sin(a), -cos(a)) * out
		if absf(to.y) < waist: continue
		f.put("glass_wall_low" if to.y > 2.5 else ("glass_wall_window" if k % 4 == 0 else "glass_wall"), mid.x + to.x, mid.y + to.y, rad_to_deg(atan2(-to.x, -to.y)))
	if n != 6: return
	for side: int in [-1, 1]:
		for k in 6: f.put("glass_wall_low", mid.x + side * 4.85, mid.y - 3.6 + k * 1.44, 90)
		for up: int in [-1, 1]: for k in 3: f.put("glass_wall_low", mid.x + side * (5.55 + k * 1.3), mid.y + up * waist, 0)

# ---------------------------------------------------------------- under the ground
static func _under(m: MapData, p: Plot) -> void:
	var w := m.cave("The Dry Wells", 40, 28, "glass_down", "cave")
	w.blob(20, 14, 13, 10, T.CAVE, 0.1)
	w.blob(7, 20, 5, 5, T.CAVE, 0.1)
	w.blob(33, 21, 5, 5, T.CAVE, 0.1)
	w.path([[7, 20], [20, 14], [33, 21]], 3, T.CAVE)
	w.blob(24, 8, 6, 3.4, T.WATER, 0.1)
	w.cave_walls()
	p.link("glass_well_dry", 30, 41, 0, w, "ladder_up", 6, 20, 0, [0, -1])
	p.link("glass_well_dry", 42, 42, 0, w, "ladder_up", 34, 21, 0, [0, -1])
	w.obj("glass_nest", 15, 7)
	w.obj("glass_spring", 15, 7)
	for a: Array in [[12, 12], [18, 16], [24, 14], [28, 17], [15, 18], [22, 19]]: w.npc("glass_beetle", a[0], a[1], 3)
	for a: Array in [[8.5, 17.5], [31.5, 18.5], [12.5, 8.5], [28.5, 11.5]]: w.put("torch", a[0], a[1], 0, 1, 0, true)
	_litter(w, 26)
	var s := m.cave("The Cold Store", 32, 26, "glass_down", "cave")
	s.rect(4, 4, 11, 9, T.STONE); s.rect(18, 5, 10, 8, T.STONE); s.rect(6, 16, 20, 7, T.STONE); s.rect(14, 8, 5, 2, T.STONE); s.rect(9, 12, 2, 5, T.STONE); s.rect(22, 12, 2, 5, T.STONE)
	s.cave_walls("cavewall")
	p.link("glass_hatch", 104, 66, 0, s, "ladder_up", 7, 6)
	_put(s, [["barrel_group", 12.5, 5.5], ["crate_stack", 5.5, 11.0], ["sacks", 13.4, 11.4], ["barrel", 19.5, 5.6], ["barrel", 20.5, 5.6], ["crate", 27.4, 11.5], ["haybale", 7.5, 21.6], ["table", 16.0, 21.0], ["bench", 16.0, 19.0], ["torch", 10.5, 4.6], ["torch", 23.5, 5.6], ["torch", 14.5, 16.6], ["torch", 25.4, 19.5]])
	s.obj("glass_loot", 25, 8)
	for a: Array in [[11, 9], [21, 9], [12, 19], [20, 18]]: s.npc("glass_raider", a[0], a[1], 3)
	for a: Array in [[24, 10], [23, 20]]: s.npc("glass_sunseer", a[0], a[1], 2)
	var v := m.cave("The Shed Skin", 38, 28, "glass_down", "cave")
	v.blob(10, 9, 7, 6, T.CAVE, 0.12); v.blob(27, 10, 8, 7, T.CAVE, 0.12); v.blob(18, 20, 11, 6, T.CAVE, 0.12)
	v.path([[10, 9], [27, 10], [18, 20], [10, 9]], 3, T.CAVE)
	v.blob(28, 9, 3, 2.4, T.ICE, 0.1); v.blob(17, 21, 5, 2.6, T.ICE, 0.1)
	v.cave_walls()
	p.link("glass_burrow", 44, 104 - 2, 0, v, "ladder_up", 8, 6)
	for a: Array in [[12, 11], [25, 8], [30, 12], [22, 20], [14, 20], [18, 17]]: v.npc("glass_viper", a[0], a[1], 3)
	for a: Array in [[27, 14], [11, 17]]: v.npc("glass_sentinel", a[0], a[1], 2)
	for a: Array in [[6.5, 11.5], [32.5, 7.5], [25.5, 21.5]]: v.put("torch", a[0], a[1], 0, 1, 0, true)
	v.obj("glass_skin", 29, 6)
	_litter(v, 24)

static func _dressing(p: Plot) -> void:
	p.dress(["glass_shards_big"], 4, 4, 120, 102, 26, [T.DESERT, T.ICE, T.DRYGRASS], true, 0.6, 1.2)
	p.dress(["glass_shards"], 4, 4, 120, 102, 150, [T.DESERT, T.ICE, T.DRYGRASS, T.HEATH, T.SCORCHED, T.SAND], true, 0.7, 1.4)
	p.dress(["glass_tuft"], 3, 3, 122, 104, 520, [T.DRYGRASS, T.ICE], false, 0.8, 1.5)
	p.dress(["glass_ripple"], 3, 3, 122, 104, 70, [T.DESERT, T.ICE, T.SAND], false, 0.6, 1.3)
	p.dress(["pebbles", "twig", "bone_bits"], 3, 3, 122, 104, 170, [T.DESERT, T.CLAY, T.DIRT, T.HEATH, T.SCORCHED, T.SAND])
	p.dress(["grass_tuft"], 3, 3, 122, 104, 90, [T.DRYGRASS])
	p.dress(["boulder"], 4, 4, 120, 102, 26, [T.DESERT, T.HEATH, T.SCORCHED, T.SAND], true, 0.5, 0.9)

static func build_late(m: MapData) -> void:
	# A causeway over the last of the fen, north of Hesper's hut.
	var z := AT.y + 49
	m.objects = m.objects.filter(func(o: Dictionary) -> bool: return not (Rect2i(82, z - 1, 24, 5).has_point(Vector2i(o.x, o.z)) and o.id in ["willow", "dead_tree", "bog_oak"]))
	m.rect(99, z - 18, 5, 46, T.WATER)
	m.path([[81, z], [90, z]], 2, T.MUD)
	m.rect(89, z - 1, 16, 3, T.DARKWOOD)
	for x in range(91, 104, 4): for s: float in [-1.0, 2.0]: m.put("stilts" if s > 0 else "glass_lantern", x + 0.5, z + s + (0.2 if s < 0 else 0.4), 0 if s < 0 else 0)
	m.obj("glass_gate", 101, z - 1, 1)
	m.npc("glass_eamon_gate", 98, z, 1)
	# The square in Hearthmoor, where somebody has been behaving very well.
	m.npc("glass_double", 60, 66, 2)
	m.npc("glass_double_2", 67, 63, 2)
	m.npc("glass_double_3", 58, 58, 2)
	m.npc("glass_helper", 47, 62, 1)

## A fishing spot on the nearest water that somebody can reach from the bank.
static func _water(p: Plot, id: String, x: int, z: int) -> void:
	for r in 12: for j in range(-r, r + 1): for i in range(-r, r + 1):
		if maxi(absi(i), absi(j)) != r or p.g(x + i, z + j) != T.WATER: continue
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if not p.g(x + i + d.x, z + j + d.y) in [T.WATER, T.VOID]: p.obj(id, x + i, z + j); return

## Loose glass on a cave floor.
static func _litter(p: Plot, n: int) -> void: p.dress(["glass_shards", "glass_tuft", "glass_ripple"], 2, 2, p.w - 4, p.h - 4, n, [T.CAVE, T.ICE], false, 0.6, 1.1)
