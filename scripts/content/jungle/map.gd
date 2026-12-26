extends RefCounted
## The Verge: a jungle on a new continent. A harbour, a camp, a village in the treetops, a river with falls, and a great temple.
const T := MapData.T
const AT := Vector2i(372, 166)
## The treetop village is one large upper floor: its corner on the ground, its size, and how high it hangs.
const TOP := Rect2i(12, 6, 66, 46)
const HIGH := 6.0
const TEMPLE := Rect2i(90, 66, 20, 20)
## Where the vine lines stop: id, name, tile. You land one tile south.
const VINES := [["harbour", "Damp Landing", 22, 79], ["ladder", "The foot of the ladder", 43, 34], ["temple", "The Great Temple", 86, 92], ["falls", "The Long Drop", 88, 31], ["glade", "The Whispering Glade", 92, 112]]
## Floor stones in the tiled hall, row by row from the south. r rain, o root, l leaf, f flower, s seed, x sun.
const PLATES := ["lssolsr", "orlrxsl", "sfsssfx", "orfrxlf", "xrxrolo", "olorfsx", "orsoxxr"]
## The one way across: [column, row].
const WAY := [[2, 0], [3, 1], [3, 0], [2, 1], [1, 2], [2, 2], [3, 3], [4, 4], [5, 4], [4, 5], [5, 5], [6, 6]]
const PLATE := {"s": "plate_seed", "r": "plate_rain", "o": "plate_root", "l": "plate_leaf", "f": "plate_flower", "x": "plate_sun"}
const TAPS := [[6, 9, 3], [24, 9, 1], [15, 26, 2]]
const GREEN := [T.JUNGLE, T.MOSS, T.DARKGRASS]

static func build(m: MapData) -> void:
	var p := m.plot("The Verge", AT.x, AT.y, 128, 128)
	_ground(p)
	_river(p)
	_roads(p)
	_harbour(m, p)
	_camp(p)
	_ruins(p)
	_top(m, p)
	_under(m, p)
	_life(m, p)
	_plants(m, p)
	_names(p)

# ---------------------------------------------------------------- the land
static func _ground(p: Plot) -> void:
	p.blob(64, 64, 61, 62, T.SAND, 0.05, -1, 3.2)
	for b: Array in [[24, 17, 17, 14], [30, 110, 19, 14], [103, 104, 20, 19], [104, 24, 19, 19], [8, 66, 7, 9], [119, 66, 8, 13]]: p.blob(b[0], b[1], b[2], b[3], T.SAND, 0.06)
	p.rect(52, 0, 13, 8, T.SAND)
	p.rect(52, 118, 13, 10, T.SAND)
	for b: Array in [[126, 45, 7, 8], [125, 88, 6, 5], [78, 127, 10, 5], [44, 127, 7, 6], [2, 48, 7, 9], [78, 0, 11, 4], [38, 0, 9, 5], [8, 28, 5, 4]]: p.blob(b[0], b[1], b[2], b[3], T.WATER, 0.08)
	p.blob(65, 63, 57, 59, T.JUNGLE, 0.08, T.SAND, 4.0)
	_beach(p)
	p.rect(54, 0, 9, 10, T.JUNGLE)
	p.rect(54, 114, 9, 14, T.JUNGLE)
	for b: Array in [[34, 24, 22, 12], [60, 40, 16, 9], [84, 58, 12, 8], [104, 104, 16, 12], [72, 104, 12, 9], [112, 40, 10, 14]]: p.blob(b[0], b[1], b[2], b[3], T.MOSS, 0.25, T.JUNGLE)
	for b: Array in [[20, 34, 9, 12], [66, 16, 9, 8], [44, 96, 12, 10], [88, 112, 12, 7], [114, 74, 7, 14]]: p.blob(b[0], b[1], b[2], b[3], T.DARKGRASS, 0.25, T.JUNGLE)
	p.blob(28, 110, 18, 11, T.MUD, 0.15, T.JUNGLE)
	p.blob(28, 110, 14, 7, T.BOG, 0.2, T.MUD)
	for b: Array in [[22, 108, 5, 3], [35, 113, 4, 2.5], [28, 104, 3, 2]]: p.blob(b[0], b[1], b[2], b[3], T.WATER, 0.1)
	p.hill(97, 7, 17, 11, 6.0)
	p.hill(118, 96, 10, 16, 4.0)
	p.hill(76, 92, 11, 9, 3.0)
	p.hill(20, 18, 11, 12, 3.0)
	p.hill(46, 88, 12, 10, 3.2)
	p.hill(116, 56, 9, 12, 3.6)

## Sand all along the water.
static func _beach(p: Plot) -> void:
	var near: Array[Vector2i] = []
	for z in p.h: for x in p.w:
		if p.g(x, z) != T.JUNGLE: continue
		var wide := 3 + (x * 5 + z * 3) / 23 % 2
		var wet := false
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]: if p.g(x + d.x * wide, z + d.y * wide) == T.WATER: wet = true
		if wet: near.append(Vector2i(x, z))
	for t in near: p.rect(t.x, t.y, 1, 1, T.SAND)

static func _river(p: Plot) -> void:
	p.path([[96, 27], [90, 38], [82, 52], [70, 61], [56, 65], [45, 71], [35, 82], [24, 91], [6, 99]], 9, T.MUD)
	p.blob(96, 27, 9.5, 7, T.MUD, 0.05)
	p.blob(96, 27, 7.6, 5.2, T.WATER, 0.04)
	p.rect(92, 22, 9, 4, T.WATER)
	p.path([[96, 28], [90, 38], [82, 52], [70, 61], [56, 65], [45, 71], [35, 82], [24, 91], [3, 100]], 5, T.WATER)
	p.blob(72, 58, 6, 4.5, T.WATER, 0.08)
	p.blob(12, 97, 8, 5, T.WATER, 0.1)
	p.tint_water(96, 27, 9, "#4aa89a")
	p.tint_water(72, 58, 8, "#3f8f78")
	p.put("j_falls", 96.5, 21.5, 0, 1, 0.75)
	p.block(88, 17, 17, 7)
	for a: Array in [[90.5, 30.5, 0], [101.5, 30.0, 40], [71.0, 57.5, 10], [74.5, 59.5, 80], [69.5, 60.0, 130], [57.5, 65.5, 20], [36.0, 82.0, 60], [12.0, 96.0, 0], [16.5, 98.5, 90], [22.5, 108.5, 30], [35.5, 113.5, 80]]: p.put("j_lily", a[0], a[1], a[2], 1.0, -0.30)

static func _roads(p: Plot) -> void:
	p.path([[58, 0], [60, 4], [80, 8], [81, 26], [80, 44], [66, 54], [60, 56]], 3, T.CLAY)
	p.path([[60, 56], [48, 58], [34, 64], [24, 72], [20, 80]], 3, T.CLAY)
	p.path([[48, 58], [44, 48], [41, 36]], 2, T.CLAY)
	p.path([[81, 30], [88, 32]], 2, T.CLAY)
	p.path([[60, 71], [60, 80], [58, 96], [58, 127]], 3, T.CLAY)
	p.path([[60, 80], [76, 88], [90, 91]], 3, T.CLAY)
	p.path([[60, 98], [76, 106], [92, 112]], 2, T.CLAY)
	p.path([[58, 104], [44, 106], [36, 106]], 2, T.CLAY)
	p.path([[99, 92], [104, 100], [98, 110]], 2, T.CLAY)
	p.path([[96, 50], [100, 60]], 2, T.CLAY)
	bridge(p, 60, 57, 72, true)
	bridge(p, 80, 46, 0, false)
	# The way over at the temple's side of the river, and along it.
	p.path([[93, 47], [99, 56], [112, 64], [113, 84], [106, 91]], 2, T.CLAY)

## A rope bridge two tiles wide over every tile of water on its way. down: it runs north to south from z to z2, otherwise east from x.
static func bridge(p: Plot, x: int, z: int, z2: int, down: bool) -> void:
	var line: Array = []
	if down: for k in range(z, z2 + 1): if p.g(x, k) == T.WATER or p.g(x + 1, k) == T.WATER: line.append(k)
	if not down: for k in range(x, x + 18): if p.g(k, z) == T.WATER or p.g(k, z + 1) == T.WATER: line.append(k)
	if line.is_empty(): return
	for k in range(line[0], line[-1] + 1):
		for w in 2:
			if down: p.rect(x + w, k, 1, 1, T.DOCK)
			else: p.rect(k, z + w, 1, 1, T.DOCK)
		if down: p.put("rope_bridge", x + 1.0, k + 0.5, 90, 1, 0.0)
		else: p.put("rope_bridge", k + 0.5, z + 1.0, 0, 1, 0.0)
	for k: float in [line[0] - 0.1, line[-1] + 1.1]:
		if down: p.put("rope_post", x + 1.0, k, 90)
		else: p.put("rope_post", k, z + 1.0)
	# The ground at both ends.
	if down:
		p.rect(x, int(line[0]) - 3, 2, 3, T.CLAY)
		p.rect(x, int(line[-1]) + 1, 2, 3, T.CLAY)
	else:
		p.rect(int(line[0]) - 3, z, 3, 2, T.CLAY)
		p.rect(int(line[-1]) + 1, z, 3, 2, T.CLAY)

# ---------------------------------------------------------------- the harbour
static func _harbour(m: MapData, p: Plot) -> void:
	p.blob(5, 82, 8, 8, T.WATER, 0.05)
	p.blob(19, 80, 9, 8, T.SAND, 0.12, T.JUNGLE)
	for x in range(2, 15): for z in range(80, 83): p.rect(x, z, 1, 1, T.WATER)
	for x in range(2, 15): for z in range(80, 82): p.dock(x, z, 0)
	p.rect(15, 79, 2, 4, T.SAND)
	p.put("verge_ship", 7.0, 85.2, 90, 1, 0.0)
	p.obj("verge_bell", 5, 80, 0, {"travel": ["ship", "verge"]})
	p.npc("dab", 8, 81, 1)
	for a: Array in [["crate", 3.5, 80.5], ["barrel", 2.5, 81.5]]: p.put(a[0], a[1], a[2], 15, 1, 0, true)
	p.building(18, 71, 8, 6, [[21, 76, MapData.S]], "wall", T.WOOD, "#6a7a4a").roof["look"] = {"tint": "#6a7a4a", "floors": 1, "roof": "thatch", "trim": "#3a6a6a", "plaster": "#d8cca4", "sign": "rope"}
	p.building(18, 84, 7, 6, [[21, 84, MapData.N]], "wall", T.WOOD, "#7a5a3a").roof["look"] = {"tint": "#7a5a3a", "floors": 1, "roof": "thatch", "trim": "#8a4a3a", "plaster": "#d0c49a", "sign": "raw_whiskerfish"}
	# The store
	for a: Array in [["counter", 20.5, 73.5, 0], ["counter", 21.5, 73.5, 0], ["barrel_group", 24.5, 72.5, 0], ["crate_stack", 25.0, 75.0, 90], ["sacks", 18.6, 75.4, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.put("wall_shelf", 20.5, 71.2, 0)
	p.put("wall_shelf", 23.5, 71.2, 0)
	p.npc("tansley", 21, 72, 0)
	# The bunkhouse
	p.obj("range", 23, 88, 2)
	for a: Array in [["bed", 19.0, 88.0, 0], ["table", 22.5, 86.5, 0], ["chair", 23.5, 86.5, 90], ["barrel", 24.4, 84.6, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.put("rug", 21.0, 87.0)
	p.npc("deckhand", 21, 86, 1)
	p.npc("deckhand", 17, 78, 3)
	p.obj("bank_chest", 24, 81)
	p.obj("vine_line", 22, 79, 0, {"travel": ["vine", "harbour"]})
	for a: Array in [["crate_stack", 17.5, 82.5, 20], ["barrel_group", 16.5, 78.5, 0], ["umbrella_stand", 23.5, 77.5, 0], ["cart", 27.0, 78.5, 60], ["bollard", 14.5, 79.5, 0], ["bollard", 14.5, 82.4, 0], ["lamp_post", 17.5, 80.5, 0], ["signpost", 25.5, 77.5, 30]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	for a: Array in [[13, 73], [15, 69], [12, 88], [15, 91], [12, 65], [10, 60], [27, 87], [9, 108], [11, 114], [20, 121], [40, 122], [76, 121], [92, 122], [121, 70], [122, 84], [120, 30], [110, 14]]: _near(p, "palm", a[0], a[1], [T.SAND])
	p.put("driftwood", 12.0, 92.5, 40)
	_shore(m, p, "fish_deep", 2, 76)
	_shore(m, p, "fish_net", 10, 91)

# ---------------------------------------------------------------- Camp Nearly
static func _camp(p: Plot) -> void:
	p.blob(30, 59, 11, 7.5, T.CLAY, 0.12, T.JUNGLE)
	p.blob(30, 59, 11, 7.5, T.CLAY, 0.12, T.MOSS)
	p.reserve(18, 50, 24, 18)
	p.level(20, 52, 20, 14)
	for a: Array in [[23, 54, 20], [28, 52, 0], [34, 53, -20]]:
		p.put("tent", a[0] + 0.5, a[1] + 0.5, a[2])
		p.block(a[0] - 1, a[1] - 1, 3, 3)
	p.npc("blunt", 29, 57, 1)
	p.npc("pym", 24, 60, 1)
	p.npc("orme", 35, 58, 1)
	p.npc("stew", 31, 62, 1)
	p.npc("explorer", 26, 63, 3)
	p.npc("explorer", 36, 61, 3)
	p.obj("campfire", 30, 60)
	p.obj("bank_chest", 21, 58, 1)
	p.obj("society_board", 33, 63, 2)
	p.obj("verge_can", 38, 60, 0)
	for a: Array in [["map_table", 24.5, 57.5, 0], ["j_piano", 37.5, 55.5, -40], ["bathtub", 20.5, 62.0, 80], ["umbrella_stand", 31.5, 54.5, 0], ["camp_easel", 37.5, 58.5, -30], ["crate_stack", 26.5, 55.5, 10], ["bench", 28.5, 61.5, 90], ["bench", 31.5, 58.5, 0], ["barrel_group", 22.5, 64.5, 0], ["cauldron", 32.5, 61.5, 0], ["woodpile", 28.5, 64.5, 0], ["washing", 39.5, 63.5, 60], ["hang_lamp", 27.5, 58.5, 0], ["hang_lamp", 34.5, 60.5, 180], ["bookshelf", 39.4, 57.5, 90], ["chair", 36.5, 57.0, 200], ["chair", 23.4, 58.6, 30], ["trough", 20.5, 65.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.put("banner", 27.5, 62.5, 0, 1, 0, true)

# ---------------------------------------------------------------- ruins and the temple
static func _ruins(p: Plot) -> void:
	p.rect(88, 87, 24, 7, T.STONE)
	p.blob(100, 90, 13, 4.4, T.MOSS, 0.3, T.STONE)
	p.rect(97, 86, 7, 10, T.STONE)
	p.level(86, 62, 28, 33)
	p.reserve(86, 62, 28, 33)
	p.rect(TEMPLE.position.x, TEMPLE.position.y, TEMPLE.size.x, TEMPLE.size.y, T.SLATE)
	p.obj("verge_temple", TEMPLE.position.x, TEMPLE.position.y)
	p.obj("temple_steps", 98, 86)
	p.obj("boot_scraper", 103, 89)
	p.obj("temple_words", 94, 90)
	for a: Array in [["ruin_column", 89.5, 88.5, 0], ["ruin_stump", 89.5, 92.5, 20], ["ruin_column", 111.0, 88.5, 0], ["ruin_stump", 110.5, 92.5, 200], ["ruin_lantern", 93.5, 92.5, 0], ["ruin_lantern", 105.5, 92.5, 0], ["big_pot", 93.5, 89.5, 0], ["big_pot_broken", 107.5, 89.5, 30], ["big_pot", 87.5, 86.5, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	p.obj("vine_line", 86, 92, 0, {"travel": ["vine", "temple"]})
	p.put("ruin_arch", 100.5, 96.5)
	p.block(98, 96, 2, 1)
	p.block(101, 96, 2, 1)
	# The face that Mr. Pym measures from, and the four places that he might mean.
	p.put("ruin_head", 31.0, 22.0)
	p.block(29, 20, 4, 4)
	for a: Array in [[40, 36, 0], [22, 8, 1], [22, 36, 2], [40, 8, 3]]: p.obj("verge_slab", a[0], a[1], a[2] % 4, {"n": a[2]})
	p.put("ruin_trowel", 74.5, 98.5, 20)
	p.block(73, 97, 3, 3)
	p.put("ruin_trowel", 115.5, 46.5, 100, 0.8)
	p.block(115, 46, 2, 2)
	for a: Array in [["ruin_wall", 66.5, 76.5, 20], ["ruin_low", 69.5, 78.5, 60], ["ruin_column", 64.5, 74.0, 0], ["ruin_wall", 80.5, 82.5, -20], ["ruin_low", 83.5, 84.5, 80], ["ruin_low", 52.5, 84.5, 10], ["ruin_stump", 55.5, 87.5, 0], ["ruin_wall", 104.5, 58.5, 90], ["ruin_low", 107.5, 60.5, 30], ["ruin_column", 101.5, 54.5, 0], ["ruin_low", 26.5, 26.5, 30], ["ruin_stump", 35.5, 26.5, 90], ["ruin_wall", 70.5, 116.5, 0], ["ruin_low", 73.5, 117.5, 40], ["ruin_column", 88.5, 104.5, 0], ["ruin_stump", 96.5, 105.5, 0], ["ruin_low", 110.5, 110.5, 70], ["ruin_wall", 52.5, 110.5, 80], ["ruin_low", 63.5, 112.5, 0], ["big_pot_broken", 67.5, 80.5, 0], ["big_pot", 113.5, 62.0, 0], ["ruin_low", 72.5, 12.5, 0], ["ruin_column", 85.5, 12.5, 0]]:
		p.put(a[0], a[1], a[2], a[3], 1, 0, true)
	for a: Array in [[77, 85], [81, 88], [95, 95], [106, 96], [61, 83], [57, 93], [104, 62], [34, 28]]: p.put("ruin_floor", a[0] + 0.5, a[1] + 0.5, a[0] * 7 % 40)
	# The expedition's dam: a gate in the river bank, and a wooden pipe that goes off towards the temple.
	p.obj("verge_sluice", 93, 36, 1)
	for k in 5: p.put("wood_pipe", 96.0 + k * 1.3, 38.5 + k * 1.55, -50, 1, 0, true)
	p.put("crate", 97.5, 35.5, 20, 1, 0, true)
	p.obj("vine_line", 88, 31, 0, {"travel": ["vine", "falls"]})
	p.put("bench", 85.5, 33.5, 90, 1, 0, true)

# ---------------------------------------------------------------- Upstairs
static func _top(m: MapData, p: Plot) -> void:
	var r := m.allot(TOP.size.x, TOP.size.y)
	var c := m.plot("Upstairs", r.position.x, r.position.y, TOP.size.x, TOP.size.y)
	var base := Rect2i(p.x0 + TOP.position.x, p.z0 + TOP.position.y, TOP.size.x, TOP.size.y)
	c.zone = m._add_zone({"rect": r, "off": Vector3(base.position.x - r.position.x, HIGH, base.position.y - r.position.y), "kind": "up", "base": base, "level": 1, "name": "", "track": "", "climate": ""})
	m.roofs.append({"x": base.position.x, "z": base.position.y, "w": base.size.x, "h": base.size.y, "color": "#000000", "kind": "gable", "storeys": 2, "floors": [c.zone], "style": "wall", "doors": [], "open": true})
	for d: Array in [[20, 16, 16, 13], [4, 17, 11, 11], [22, 3, 12, 8], [42, 15, 11, 11], [16, 34, 12, 9], [58, 15, 5, 5], [57, 5, 6, 5], [48, 4, 6, 5], [42, 4, 4, 5]]: c.rect(d[0], d[1], d[2], d[3], T.WOOD)
	for b: Array in [[15, 21, 5, 2], [27, 11, 2, 5], [36, 20, 6, 2], [22, 29, 2, 5]]: c.rect(b[0], b[1], b[2], b[3], T.DARKWOOD)
	for q: Array in [[20, 16], [35, 16], [20, 28], [35, 28], [4, 17], [14, 17], [4, 27], [14, 27], [22, 3], [33, 3], [22, 10], [33, 10], [42, 15], [52, 15], [42, 25], [52, 25], [16, 34], [27, 34], [16, 42], [27, 42]]: c.rect(q[0], q[1], 1, 1, T.VOID)
	c.rect(51, 4, 1, 2, T.VOID)
	c.rect(51, 7, 1, 2, T.VOID)
	_rails(c)
	# Trunks: some stop under the floor, and some come up through it.
	for a: Array in [[22, 26], [33, 18], [6, 19], [12, 26], [24, 5], [44, 23], [50, 17], [25, 40]]: c.put("deck_tree", a[0] + 0.5, a[1] + 0.5, a[0] * 31, 1, 0, true)
	for a: Array in [[27.5, 22], [33, 26], [9, 22], [28, 6.5], [47, 20], [21.5, 37.5], [60.5, 17.5], [60, 7.5], [49.5, 6.5], [53, 6.5], [44, 6.5]]: c.put("deck_leg", a[0], a[1], a[0] * 47)
	c.obj("top_hole", 28, 27, 2, {"to": p.to(40, 34)})
	p.obj("verge_ladder", 40, 33, 0, {"to": c.to(28, 26)})
	# The middle: the bank, the elder and somewhere to sit.
	c.obj("bank_chest", 22, 18)
	c.obj("campfire", 28, 21)
	for a: Array in [["bench", 26.5, 20.5, 90], ["bench", 30.5, 21.5, 90], ["hang_lamp", 25.5, 17.5, 0], ["hang_lamp", 34.4, 24.5, 180], ["hang_lamp", 21.5, 23.5, 0], ["basket", 24.5, 18.5, 0], ["washing", 31.5, 27.5, 0], ["sacks", 34.5, 20.5, 0]]: c.put(a[0], a[1], a[2], a[3], 1, 0, true)
	c.put("rug", 28.5, 23.5)
	c.obj("verge_sign_1", 26, 26)
	c.npc("upstairs_folk", 24, 22, 3)
	c.npc("upstairs_folk", 31, 24, 3)
	c.npc("wren_kid", 32, 19, 3)
	# West: shops
	_hut(c, "tree_hut", 7, 18, 4, 3)
	_hut(c, "tree_hut", 5, 22, 4, 3)
	c.npc("twill", 9, 22, 1)
	c.npc("bramble", 7, 26, 1)
	c.obj("verge_sign_3", 12, 19)
	for a: Array in [["barrel_group", 12.5, 18.5, 0], ["big_pot", 5.5, 26.5, 0], ["hang_lamp", 13.5, 24.5, 180], ["hoist", 10.5, 26.6, 0], ["cauldron", 10.5, 24.5, 0]]: c.put(a[0], a[1], a[2], a[3], 1, 0, true)
	# North: the elder's house and two more
	_hut(c, "tree_hut_round", 26, 3, 3, 3)
	_hut(c, "tree_hut_round", 30, 4, 3, 3)
	c.npc("perch", 26, 8, 1)
	c.npc("upstairs_folk", 31, 8, 2)
	c.obj("verge_sign_0", 25, 7)
	c.obj("verge_sign_2", 29, 7)
	c.obj("winnie_pot", 23, 8)
	c.put("washing", 31.0, 9.6, 0, 1, 0, true)
	c.put("hang_lamp", 26.5, 9.5, 0, 1, 0, true)
	# East: Lofty and the start of the course
	_hut(c, "tree_hut_round", 43, 17, 3, 3)
	c.npc("lofty", 47, 19, 1)
	c.obj("verge_sign_4", 46, 24)
	for a: Array in [["bench", 45.5, 24.5, 0], ["barrel", 49.5, 24.5, 0], ["hang_lamp", 47.5, 16.0, 0]]: c.put(a[0], a[1], a[2], a[3], 1, 0, true)
	c.npc("upstairs_folk", 49, 22, 2)
	# South: the hanging garden
	c.obj("patch", 18, 37, 0, {"pid": "verge_herb_1", "kind": "herb"})
	c.obj("patch", 21, 37, 0, {"pid": "verge_herb_2", "kind": "herb"})
	c.obj("patch", 18, 40, 0, {"pid": "verge_plot_1", "kind": "allotment"})
	c.obj("compost_bin", 22, 41)
	c.npc("thimble", 23, 38, 2)
	for a: Array in [["big_pot", 26.5, 36.5, 0], ["big_pot", 17.5, 35.5, 0], ["j_pitchers", 20.5, 35.5, 0], ["hang_lamp", 24.5, 34.5, 0], ["basket", 23.5, 40.5, 0]]: c.put(a[0], a[1], a[2], a[3], 1, 0, true)
	# The Long Way Round
	for a: Array in [["tree_rope", 52, 18, 1, 58, 17, 0], ["tree_swing", 60, 15, 2, 60, 9, 1], ["tree_branch", 57, 7, 3, 53, 7, 2], ["tree_net", 51, 6, 1, 50, 6, 3], ["tree_leap", 48, 7, 3, 45, 7, 4], ["tree_slide", 44, 8, 0, 45, 15, 5]]: c.obj(a[0], a[1], a[2], a[3], {"step": a[6], "to": c.to(a[4], a[5])})
	p.label("Upstairs", 40, 26)
	for a: Array in [["bank", 22, 18], ["shop", 9, 22], ["shop", 7, 26], ["farming", 19, 38], ["agility", 52, 18]]: m.icons.append([a[0], base.position.x + a[1], base.position.y + a[2]])
	m.icons.append(["quest", base.position.x + 26, base.position.y + 8, "verge_winifred"])
	# What the village stands on. Nobody walks through these.
	for a: Array in [[22, 26], [33, 18], [6, 19], [12, 26], [24, 5], [44, 23], [50, 17], [25, 40], [27, 21], [32, 26], [9, 21], [27, 6], [46, 19], [21, 37], [60, 17], [60, 7], [49, 6], [44, 6]]: p.block(TOP.position.x + a[0], TOP.position.y + a[1])

static func _hut(c: Plot, model: String, x: int, z: int, w: int, d: int) -> void:
	c.put(model, x + w / 2.0, z + d / 2.0)
	c.block(x, z, w, d)

## A rope along every edge of the platforms, and beams under it.
static func _rails(c: Plot) -> void:
	for z in c.h: for x in c.w:
		if c.g(x, z) == T.VOID: continue
		for d: Array in [[0, -1, 0.5, 0.06, 0, MapData.N], [0, 1, 0.5, 0.94, 180, MapData.S], [-1, 0, 0.06, 0.5, 90, MapData.WW], [1, 0, 0.94, 0.5, -90, MapData.E]]:
			if c.g(x + d[0], z + d[1]) != T.VOID or not Rect2i(0, 0, c.w, c.h).has_point(Vector2i(x, z)): continue
			c.put("deck_rail", x + d[2], z + d[3], d[4])
			c.put("deck_edge", x + d[2], z + d[3], d[4] + 180)

# ---------------------------------------------------------------- under the temple
static func _under(m: MapData, p: Plot) -> void:
	var u := m.cave("The Under-temple", 72, 62, "jungle_deep", "undergrowth")
	u.rect(30, 48, 13, 10, T.STONE)
	u.rect(35, 38, 3, 10, T.STONE)
	u.rect(23, 25, 27, 13, T.SLATE)
	u.blob(36, 31, 14, 6, T.MOSS, 0.35, T.SLATE)
	u.rect(26, 28, 3, 7, T.WATER)
	u.rect(44, 28, 3, 7, T.WATER)
	u.rect(17, 32, 6, 3, T.STONE)
	u.blob(10, 34, 8.4, 7.4, T.CAVE, 0.12)
	u.rect(50, 32, 5, 3, T.STONE)
	u.blob(61, 33, 9, 8, T.CAVE, 0.12)
	u.blob(61, 33, 4, 3, T.MOSS, 0.2, T.CAVE)
	u.rect(9, 12, 4, 16, T.STONE)
	u.blob(12, 8, 9.5, 5.4, T.CAVE, 0.1)
	u.blob(12, 8, 6, 3, T.MOSS, 0.2, T.CAVE)
	u.rect(35, 21, 3, 4, T.STONE)
	u.rect(33, 13, 7, 8, T.STONE)
	u.rect(35, 11, 3, 2, T.STONE)
	u.rect(28, 2, 17, 9, T.SLATE)
	u.blob(36, 6, 8, 3, T.DIRT, 0.25, T.SLATE)
	u.rect(60, 41, 3, 6, T.STONE)
	u.blob(61, 51, 7.5, 5.6, T.CAVE, 0.1)
	for z in PLATES.size(): for x in 7: u.obj(PLATE[PLATES[PLATES.size() - 1 - z][x]], 33 + x, 13 + z + 1, 0, {"row": PLATES.size() - 1 - z, "col": x})
	u.cave_walls("cavewall", 1.0, 1.3)
	for a: Array in [["torch", 30.5, 48.5], ["torch", 42.5, 48.5], ["torch", 23.5, 25.5], ["torch", 49.5, 25.5], ["torch", 23.5, 37.5], ["torch", 49.5, 37.5], ["torch", 33.5, 38.5], ["torch", 28.5, 2.5], ["torch", 44.5, 2.5], ["torch", 28.5, 10.5], ["torch", 44.5, 10.5], ["torch", 4.5, 10.5], ["torch", 19.5, 7.5], ["torch", 9.5, 27.5], ["ruin_lantern", 5.5, 30.5], ["ruin_lantern", 15.5, 38.5], ["ruin_lantern", 56.5, 28.5], ["ruin_lantern", 66.5, 38.5], ["ruin_lantern", 57.5, 50.5], ["ruin_lantern", 65.5, 53.5]]: if a[0] != "torch" or u.g(int(a[1]), int(a[2])) != T.VOID: u.put(a[0], a[1], a[2], 0, 1, 0, true)
	for a: Array in [["big_pot", 31.5, 50.5], ["big_pot", 41.5, 50.5], ["big_pot_broken", 31.5, 56.5], ["ruin_column", 30.5, 27.5], ["ruin_column", 47.5, 28.5], ["ruin_stump", 30.5, 35.5], ["ruin_column", 42.5, 35.5], ["big_pot", 24.5, 30.5], ["big_pot_broken", 24.5, 36.5], ["big_pot", 48.5, 26.5], ["big_pot", 48.5, 36.5], ["big_pot_broken", 35.5, 26.5], ["big_pot", 29.5, 6.5], ["big_pot", 29.5, 8.5], ["big_pot_broken", 43.5, 8.5], ["hung_roots", 6.5, 32.5], ["hung_roots", 13.5, 37.5], ["hung_roots", 60.5, 27.5], ["hung_roots", 68.5, 33.5], ["hung_roots", 8.5, 5.5], ["hung_roots", 17.5, 9.5], ["hung_roots", 31.5, 3.5], ["hung_roots", 42.5, 3.5]]: u.put(a[0], a[1], a[2], a[1] * 13, 1, 0, true)
	u.put("giant_can", 32.0, 4.5, 30)
	u.block(31, 3, 3, 3)
	u.put("ruin_trowel", 41.5, 5.5, -30, 0.9)
	u.block(40, 5, 3, 1)
	u.obj("plant_label", 36, 4)
	u.obj("rain_barrel", 39, 8)
	u.obj("mural_words", 40, 25, 0)
	u.put("temple_door", 36.5, 58.0, 180)
	u.block(35, 57, 1, 1)
	u.block(37, 57, 1, 1)
	u.obj("temple_out", 36, 57, 2, {"to": p.to(100, 91)})
	p.m.objects.filter(func(o: Dictionary) -> bool: return o.id == "temple_steps")[0]["to"] = u.to(36, 54)
	# The Pot
	var q := m.cave("The Pot", 30, 30, "jungle_deep", "undergrowth")
	q.blob(15.5, 15.5, 13.2, 13.2, T.DIRT, 0.02)
	q.blob(15.5, 15.5, 8, 8, T.MOSS, 0.4, T.DIRT)
	q.cave_walls("cavewall", 1.05, 1.35)
	for k in 10: if k != 5: q.put("hung_roots", 15.5 + sin(k * TAU / 10) * 12.0, 15.5 - cos(k * TAU / 10) * 12.0, k * 36, 1.2, 0, true)
	for a: Array in [[5.5, 15.5], [25.5, 15.5], [15.5, 4.5], [9.5, 24.5], [21.5, 24.5]]: q.put("ruin_lantern", a[0], a[1], 0, 1, 0, true)
	q.dress(["fern", "grass_tuft", "grass_tuft", "cave_mushrooms", "flowers", "pebbles"], 3, 3, 25, 25, 70, [T.DIRT, T.MOSS], false, 0.7, 1.2)
	for i in TAPS.size(): q.obj("pot_tap", TAPS[i][0], TAPS[i][1], TAPS[i][2], {"n": i})
	u.obj("pot_crack", 44, 6, 3, {"to": q.to(15, 24)})
	q.obj("pot_way_out", 17, 26, 2, {"to": u.to(43, 6)})
	# Who lives here
	for a: Array in [["pot_gardener", 30, 30, 3], ["pot_gardener", 41, 33, 3], ["pot_gardener", 36, 34, 3], ["pot_gardener", 33, 27, 2], ["pot_gardener", 40, 28, 3], ["rootling", 8, 32, 3], ["rootling", 12, 35, 3], ["rootling", 7, 37, 3], ["rootling", 14, 31, 3], ["rootling", 11, 39, 2], ["sporecap", 58, 31, 3], ["sporecap", 64, 35, 3], ["sporecap", 62, 29, 3], ["sporecap", 57, 37, 3], ["strangler", 8, 8, 3], ["strangler", 15, 7, 3], ["strangler", 12, 10, 3], ["snapper", 59, 51, 0], ["snapper", 64, 50, 0], ["snapper", 61, 54, 0]]: u.npc(a[0], a[1], a[2], a[3])

# ---------------------------------------------------------------- animals, trees and plants
static func _life(m: MapData, p: Plot) -> void:
	for a: Array in [["parade_ant", 30, 42, 3], ["parade_ant", 34, 44, 3], ["parade_ant", 26, 40, 3], ["parade_ant", 38, 46, 3], ["parade_ant", 29, 46, 3], ["parade_ant", 56, 46, 3], ["parade_ant", 60, 44, 3], ["parade_ant", 52, 44, 3],
		["howler", 22, 22, 4], ["howler", 26, 16, 4], ["howler", 38, 16, 4], ["howler", 46, 26, 4], ["howler", 52, 20, 4], ["howler", 66, 28, 4], ["howler", 72, 78, 3], ["howler", 70, 84, 3],
		["mudskulker", 24, 112, 3], ["mudskulker", 34, 109, 3], ["mudskulker", 28, 116, 3], ["mudskulker", 18, 112, 3], ["mudskulker", 40, 112, 3],
		["night_cat", 84, 72, 4], ["night_cat", 80, 78, 4], ["night_cat", 84, 98, 4], ["night_cat", 68, 92, 4], ["night_cat", 112, 72, 3],
		["bark_beetle", 100, 44, 3], ["bark_beetle", 106, 48, 3], ["bark_beetle", 110, 36, 3], ["bark_beetle", 104, 38, 3],
		["snapper", 80, 114, 0], ["snapper", 84, 116, 0], ["snapper", 76, 113, 0], ["snapper", 46, 100, 0], ["snapper", 42, 96, 0],
		["parrot", 88, 107, 5], ["parrot", 94, 106, 5], ["parrot", 100, 114, 5], ["parrot", 68, 20, 5], ["parrot", 72, 26, 5], ["dapplecat", 106, 104, 5], ["dapplecat", 110, 106, 5], ["dapplecat", 104, 108, 5], ["dapplecat", 114, 102, 5],
		["paint_newt", 104, 30, 4], ["paint_newt", 106, 26, 4], ["paint_newt", 108, 32, 4], ["glider", 96, 116, 5], ["glider", 88, 115, 5], ["glider", 101, 118, 5], ["glider", 94, 112, 5], ["lanternwing", 86, 26, 5], ["lanternwing", 88, 36, 5], ["lanternwing", 98, 104, 5], ["lanternwing", 48, 78, 5], ["lanternwing", 52, 78, 5]]: p.npc(a[0], a[1], a[2], a[3])
	for a: Array in [[107, 106], [110, 103], [105, 111], [113, 105]]: _near(p, "trap_log", a[0], a[1], GREEN)
	for a: Array in [[105, 32], [108, 28], [103, 33]]: _near(p, "trap_net", a[0], a[1], GREEN)
	for a: Array in [[36, 78], [46, 76], [74, 64], [90, 44], [100, 33]]: _shore(m, p, "fish_whisker", a[0], a[1])
	p.obj("vine_line", 43, 34, 0, {"travel": ["vine", "ladder"]})
	p.obj("vine_line", 92, 112, 0, {"travel": ["vine", "glade"]})
	for a: Array in [[88, 56, 0], [96, 60, 0]]: p.obj("verge_short", a[0], a[1], 1, {"level": 58, "to": p.to(95 if a[0] == 88 else 87, 60 if a[0] == 88 else 56)})

static func _plants(m: MapData, p: Plot) -> void:
	for a: Array in [[50, 80], [54, 76], [46, 84], [66, 96], [70, 100], [50, 92], [20, 46], [24, 48], [68, 40]]: _near(p, "drumwood", a[0], a[1], GREEN)
	for a: Array in [[116, 60], [118, 66], [116, 78], [114, 88], [106, 54], [118, 54]]: _near(p, "heartvine", a[0], a[1], GREEN)
	for a: Array in [[44, 62], [66, 72], [40, 50], [84, 30], [62, 90], [78, 102], [28, 74], [96, 100], [72, 44], [54, 60]]: _near(p, "knuckle", a[0], a[1], GREEN)
	_canopy(m, p)
	_lush(m, p)
	p.dress(["reeds", "j_bush", "reeds"], 4, 20, 110, 100, 420, [T.MUD, T.BOG])
	p.dress(["shells", "driftwood", "pebbles", "twig"], 0, 0, 128, 128, 90, [T.SAND])
	p.dress(["boulder"], 4, 4, 120, 120, 26, [T.SAND, T.JUNGLE, T.MUD], true, 0.4, 0.9)
	p.dress(["twig", "leaf_litter", "pebbles"], 4, 0, 120, 128, 120, [T.CLAY])

## Everything between the trees, in thick and thin patches. Big leaves stand in the way, small ones do not.
static func _lush(m: MapData, p: Plot) -> void:
	var patch := FastNoiseLite.new()
	patch.seed = 11
	patch.frequency = 0.09
	var big := ["j_banana", "j_treefern", "j_fan", "j_banana", "j_treefern", "j_flower_tall", "j_pitchers", "j_flower_red", "j_banana", "j_treefern"]
	var small := ["j_bush", "fern", "j_bush", "grass_tuft", "leaf_litter", "fern", "bush", "flowers", "mushrooms", "twig"]
	for z in range(3, 125): for x in range(3, 125):
		if not p.g(x, z) in GREEN: continue
		var i := m.idx(p.x0 + x, p.z0 + z)
		if m.blocked[i] or m.taken[i] or m.flat[i]: continue
		var thick := clampf(patch.get_noise_2d(x, z) * 1.3 + 0.42, 0.05, 1.0)
		var r := p.rng.randf()
		if r < thick * 0.17 and not m.used(p.x0 + x, p.z0 + z, 2) and not _path_near(p, x, z): p.put(big[p.rng.randi() % big.size()], x + 0.5, z + 0.5, p.rng.randf_range(0, 360), p.rng.randf_range(0.85, 1.3), 0, true)
		elif r > 1.0 - thick * 0.42: p.put(small[p.rng.randi() % small.size()], x + p.rng.randf_range(0.2, 0.8), z + p.rng.randf_range(0.2, 0.8), p.rng.randf_range(0, 360), p.rng.randf_range(0.7, 1.25))

static func _path_near(p: Plot, x: int, z: int) -> bool:
	for d: Vector2i in Paths.STEPS: if p.g(x + d.x, z + d.y) in [T.CLAY, T.STONE, T.DOCK]: return true
	return false

## The tall trees. Under the village they only grow where there is sky over them.
static func _canopy(m: MapData, p: Plot) -> void:
	var c: Array = m.plots["Upstairs"]
	var left := 158
	for k in 5200:
		if left == 0: return
		var x := p.rng.randi_range(7, 120)
		var z := p.rng.randi_range(5, 122)
		if not p.g(x, z) in GREEN or m.used(p.x0 + x, p.z0 + z, 3): continue
		if TOP.grow(3).has_point(Vector2i(x, z)):
			var roofed := false
			for j in range(-3, 4): for i in range(-3, 4): if TOP.has_point(Vector2i(x + i, z + j)) and m.g(c[0] + x + i - TOP.position.x, c[1] + z + j - TOP.position.y) != T.VOID: roofed = true
			if roofed: continue
		p.obj("tall_tree" if k % 5 < 3 else "lean_tree", x, z, p.rng.randi_range(0, 3))
		left -= 1

static func _names(p: Plot) -> void:
	for a: Array in [["Damp Landing", 20, 82], ["Camp Nearly", 30, 59], ["The Verge", 62, 88], ["The Great Temple", 100, 90], ["The Long Drop", 96, 24], ["The Wallow", 28, 110], ["The Whispering Glade", 98, 108]]: p.label(a[0], a[1], a[2])
	p.area("The Verge", 0, 0, 128, 128, "jungle", "jungle")
	p.area("Damp Landing", 0, 68, 28, 26)
	p.area("Camp Nearly", 18, 50, 24, 17)
	p.area("Upstairs", TOP.position.x, TOP.position.y, TOP.size.x, TOP.size.y)
	p.area("The Great Temple", 86, 62, 28, 36)
	p.area("The Long Drop", 84, 14, 24, 24)
	p.area("The Wallow", 10, 100, 34, 20)
	p.area("The Whispering Glade", 82, 100, 36, 22)

# ---------------------------------------------------------------- helpers
static func _near(p: Plot, id: String, x: int, z: int, on: Array) -> void:
	for r in 9:
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			if maxi(absi(i), absi(j)) == r and p.g(x + i, z + j) in on and not p.m.used(p.x0 + x + i, p.z0 + z + j, 2): p.obj(id, x + i, z + j, (x + z) % 4); return

## A fishing spot in the nearest water that somebody on the bank can reach.
static func _shore(_m: MapData, p: Plot, id: String, x: int, z: int) -> void:
	for r in 14:
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			if maxi(absi(i), absi(j)) != r or p.g(x + i, z + j) != T.WATER: continue
			for d: Vector2i in Paths.STEPS.slice(0, 4):
				if p.g(x + i + d.x, z + j + d.y) in [T.SAND, T.MUD, T.MOSS, T.JUNGLE, T.CLAY]: p.obj(id, x + i, z + j); return

## The road from the north, if somebody has built land there, and the ship's stop at Saltwhistle.
static func build_late(m: MapData) -> void:
	if m.g(430, 154) != T.WATER:
		for z in range(154, 170): for x in range(427, 434): if m.g(x, z) == T.WATER: m.rect(x, z, 1, 1, T.SAND)
		m.path([[430, 152], [430, 170]], 3, T.CLAY)
	for o in m.objects: if o.has("travel") and o.travel[0] == "ship" and o.travel[1] == "saltwhistle": return
	m.obj("verge_bell", DOCKS.x, DOCKS.y, 0, {"travel": ["ship", "saltwhistle"]})
const DOCKS := Vector2i(72, 107)
