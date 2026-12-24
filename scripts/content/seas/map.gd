extends RefCounted
## New land: the north shore of the Ashfields, larger islands, and three outer islands that are reached from below or by a bridge.
const T := MapData.T
const Caves := preload("caves.gd")

## True if land here keeps well clear of every berth, chart spot, wreck, buoy, race and fishing spot.
static func _sea_ok(m: MapData, x: int, z: int) -> bool:
	var p := Vector2(x, z)
	for q: String in Sea.PORTS:
		if p.distance_to(Vector2(Sea.PORTS[q].berth[0], Sea.PORTS[q].berth[1])) < 7.5: return false
		if p.distance_to(Vector2(Sea.PORTS[q].moor[0], Sea.PORTS[q].moor[1])) < 4.0: return false
	for c: Array in Sea.CHARTS: if p.distance_to(Vector2(c[1], c[2])) < 5.8: return false
	for w: String in Sea.WRECKS: for s: Array in Sea.WRECKS[w].spots: if p.distance_to(Vector2(s[0], s[1])) < 7.0: return false
	for r: String in Sea.RACES:
		var l: Array = [Sea.RACES[r].start] + Sea.RACES[r].buoys
		for i in l.size():
			var a := Vector2(l[i][0], l[i][1])
			if p.distance_to(a) < 4.8: return false
			if i > 0 and p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(l[i - 1][0], l[i - 1][1]), a)) < 3.9: return false
	for k: Array in m.sea_rocks: if p.distance_to(Vector2(k[0], k[1])) < 4.0: return false
	return true

## Raises land out of the water, only where boats have no business. The edge is a little ragged.
static func grow(m: MapData, p: Plot, cx: float, cz: float, rx: float, rz: float, t: int, power := 2.4, over := [T.WATER]) -> void:
	var fish: Array = m.objects.filter(func(o: Dictionary) -> bool: return o.id.begins_with("fish_"))
	for z in range(int(cz - rz - 1), int(cz + rz + 2)): for x in range(int(cx - rx - 1), int(cx + rx + 2)):
		var d := pow(absf(x + 0.5 - cx) / rx, power) + pow(absf(z + 0.5 - cz) / rz, power)
		if d > 1.0 + 0.10 * sin(x * 0.9 + z * 0.4) + p.rng.randf_range(-0.05, 0.05) or not m.g(x, z) in over or not _sea_ok(m, x, z): continue
		if fish.any(func(o: Dictionary) -> bool: return absi(o.x - x) <= 1 and absi(o.z - z) <= 1): continue
		m.rect(x, z, 1, 1, t)

static func build(m: MapData) -> void:
	_ground(m)
	var p := m.plot("The Ashfields and the seas", 0, 0, 310, 150)
	Caves.build(m)
	_ashfields(m, p)
	_gull(m, p)
	_shoal(p)
	_coconut(m, p)
	_far_key(m, p)
	_floe(m, p)
	_frost(m, p)
	_clinker(m, p)
	_cinder(m, p)
	Caves.link(m)

static func _ground(m: MapData) -> void:
	var p := m.plot("The Four Seas", 128, 0, 180, 150)
	# Gull Rock and the Long Shoal
	grow(m, p, 150, 104, 17, 14, T.SAND, 3.4)
	grow(m, p, 150, 104, 13.5, 10.5, T.GRASS, 3.0, [T.SAND])
	grow(m, p, 150, 137, 19, 8.5, T.SAND)
	# Coconut Key and Far Key
	grow(m, p, 203, 106, 20, 13, T.SAND, 2.8)
	grow(m, p, 204, 106, 15, 8, T.GRASS, 2.6, [T.SAND])
	grow(m, p, 241, 104, 10, 9, T.SAND)
	# Frostholm and the Long Floe
	grow(m, p, 222, 37, 20, 20, T.SNOW, 4.0)
	grow(m, p, 262, 26, 9.5, 24, T.SNOW, 3.4)
	grow(m, p, 282, 9, 18, 8, T.SNOW, 3.0)
	# Cinder Isle and the Clinker
	grow(m, p, 166, 26, 18, 19, T.ASH, 3.0)
	grow(m, p, 148, 56, 11, 8, T.ASH)
	# The north shore of the Ashfields
	m.blob(43, 6, 14, 4.4, T.SAND, 0.1, T.WATER); m.blob(43, 6.5, 13, 3.8, T.ASH, 0.1, T.SAND)
	m.blob(75, 6, 8, 3.6, T.SAND, 0.1, T.WATER); m.blob(75, 6.5, 7, 3.2, T.ASH, 0.1, T.SAND)


# ---------------------------------------------------------------- helpers
const SOLID := [T.WATER, T.DOCK, T.WOOD, T.STONE, T.MARBLE, T.FARM, T.DARKWOOD, T.SLATE, T.LAVA, T.VOID]

## The nearest clear spot to a tile, with room to walk all round it.
static func clear(m: MapData, x: int, z: int, w := 1, h := 1) -> Vector2i:
	for r in 14:
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			if maxi(absi(i), absi(j)) != r: continue
			var ok := true
			for b in range(-1, h + 2): for a in range(-1, w + 1):
				var u := Vector2i(x + i + a, z + j + b)
				if not m.inside(u.x, u.y) or m.taken[m.idx(u.x, u.y)] or m.blocked[m.idx(u.x, u.y)] or m.walls[m.idx(u.x, u.y)] or m.g(u.x, u.y) in SOLID: ok = false
			if ok: return Vector2i(x + i, z + j)
	push_error("no room near %d,%d" % [x, z])
	return Vector2i(x, z)

static func near(m: MapData, id: String, x: int, z: int, rot := 0, extra := {}) -> Vector2i:
	var s: Array = {"patch": [2, 2]}.get(id, [1, 1])
	var c := clear(m, x, z, s[0] if rot % 2 == 0 else s[1], s[1] if rot % 2 == 0 else s[0])
	m.obj(id, c.x, c.y, rot, extra)
	return c

## Says so if something stands where a building should go.
static func room(m: MapData, x: int, z: int, w: int, h: int) -> void:
	for b in h: for a in w:
		var i := m.idx(x + a, z + b)
		if m.taken[i] or m.blocked[i] or m.walls[i] or m.g(x + a, z + b) in SOLID: print("ROOM %d,%d %dx%d: taken at %d,%d ground %d" % [x, z, w, h, x + a, z + b, m.g(x + a, z + b)])
	for n in m.npcs: if n.x >= x and n.x < x + w and n.z >= z and n.z < z + h: print("ROOM %d,%d: %s stands there" % [x, z, n.id])

static func house(m: MapData, x: int, z: int, w: int, h: int, door: Array, look: Dictionary, style := "wall", floor_t := T.WOOD) -> Building:
	room(m, x, z, w, h)
	m.clip = Rect2i(0, 0, MapData.W, MapData.H)
	var b := m.building(x, z, w, h, [door], style, floor_t, look.tint)
	b.roof["look"] = look
	return b

## A fishing spot in the nearest open water that somebody on the bank can reach, away from the boats.
static func water_spot(m: MapData, id: String, x: int, z: int) -> void:
	for r in 14: for j in range(-r, r + 1): for i in range(-r, r + 1):
		if maxi(absi(i), absi(j)) != r or m.g(x + i, z + j) != T.WATER or m.taken[m.idx(x + i, z + j)]: continue
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if not m.g(x + i + d.x, z + j + d.y) in SOLID: m.obj(id, x + i, z + j); return

static func people(p: Plot, list: Array) -> void: for a: Array in list: p.npc(a[0], a[1], a[2], a[3] if a.size() > 3 else 3)
## Things that block the way, each on its own tile: [model, x, z, turn].
static func stand(m: MapData, list: Array) -> void:
	for a: Array in list:
		var i := m.idx(int(a[1]), int(a[2]))
		if m.taken[i] or m.blocked[i]: continue
		m.put(a[0], a[1], a[2], a[3] if a.size() > 3 else 0, a[4] if a.size() > 4 else 1.0, 0, true)

# ---------------------------------------------------------------- the Ashfields
static func _ashfields(m: MapData, p: Plot) -> void:
	p.path([[61, 24], [51, 22], [51, 12], [44, 9]], 2, T.DIRT)
	m.put("bone_gate", 60.5, 28.5)
	m.block(57, 28, 1, 1); m.block(63, 28, 1, 1)
	# Mabry's lodge
	house(m, 63, 23, 6, 4, [63, 25, MapData.WW], {"tint": "#5a5148", "floors": 1, "roof": "thatch", "trim": "#4a4a42", "plaster": "#c8c0ac", "sign": "bones"})
	m.obj("bank_chest", 64, 23); m.obj("mabry_kettle", 66, 23); m.obj("name_shelf", 67, 26, 2)
	stand(m, [["bed", 68.5, 24.6, 0], ["table", 65.5, 26.5, 0]])
	m.put("rug", 65.8, 25.2, 0); m.put("wall_shelf", 65.5, 23.12, 0)
	m.npc("mabry", 65, 25, 1); m.npc("lorn_home", 60, 26, 1)
	m.npc("lorn", 110, 489, 0)
	stand(m, [["woodpile", 69.5, 25.5, 90], ["bench", 62.5, 27.5, 90], ["barrel", 62.5, 23.5]])
	# The chapel of bones
	house(m, 40, 3, 8, 5, [43, 7, MapData.S], {"tint": "#4a464e", "floors": 1, "roof": "slate", "trim": "#3a3440", "chimney": 0.0, "tall": 0.6}, "stonewall", T.SLATE)
	m.obj("ossuary", 42, 3)
	stand(m, [["candle_stand", 40.5, 3.5], ["candle_stand", 47.5, 3.5], ["coffin", 46.5, 6.2], ["coffin", 41.5, 6.4]])
	m.put("rug", 43.6, 5.6, 0)
	m.obj("votive_rack", 45, 3)
	stand(m, [["torch", 41.5, 8.6], ["torch", 45.5, 8.6], ["standing_stone", 39.5, 9.5, 20, 0.8], ["standing_stone", 48.5, 8.5, 60, 0.7]])
	# Four empty graves in the yard, and one that should be
	for g: Array in [["low", 54, 19], ["tanner", 57, 19], ["finch", 65, 19], ["dray", 68, 19]]: m.obj("open_grave", g[1], g[2], 0, {"grave": g[0]})
	near(m, "fifth_coffin", 70, 19)
	for i in STONES.size(): near(m, "worn_stone", STONES[i][0], STONES[i][1], 0, {"stone": i})
	people(p, [["ghoul", 38, 7], ["ghoul", 36, 10], ["ghoul", 49, 6], ["ghoul", 40, 11], ["ghoul", 47, 11], ["bone_hound", 74, 6], ["bone_hound", 78, 7], ["bone_hound", 71, 6]])
	p.dress(["tombstone", "tombstone", "bone_bits", "standing_stone"], 32, 3, 18, 10, 16, [T.ASH], true, 0.7, 1.0)
	p.dress(["bone_bits", "pebbles", "twig", "bone_bits"], 30, 3, 54, 24, 80, [T.ASH, T.SAND])
	p.scatter("dead_tree", 68, 4, 14, 8, 5, 3, [T.ASH])
	p.label("The Bone Yard", 44, 7)
	p.area("The Bone Yard", 32, 2, 19, 11, "ash", "ash")
	p.area("Mabry's Lodge", 62, 22, 9, 7)
	m.areas.append({"rect": Rect2i(34, 2, 50, 26), "name": "", "track": "ash", "climate": "ash"})

const STONES := [[36, 13], [47, 14], [54, 6], [66, 5], [75, 10], [79, 9], [75, 18], [36, 18]]

# ---------------------------------------------------------------- Gull Rock
static func _gull(m: MapData, p: Plot) -> void:
	house(m, 157, 105, 5, 4, [157, 107, MapData.WW], {"tint": "#7a4a3a", "floors": 1, "roof": "tile", "trim": "#a83a30", "plaster": "#dfe4de", "sign": "vial", "chimney": 1.6}, "stonewall", T.STONE)
	m.obj("furnace", 159, 105)
	stand(m, [["crate", 161.5, 105.5], ["barrel", 161.5, 108.5], ["table", 159.5, 108.5]])
	m.obj("light_door", 158, 102, 0, {"to": Caves.at(m, "The Gull Rock Light", 8, 10)})
	near(m, "undertow", 162, 101, 0, {"to": Caves.at(m, "The Undertow", 6, 30)})
	for a: Array in [["sand_heap", 137, 101], ["sand_heap", 158, 112], ["kelp_heap", 161, 98], ["kelp_heap", 139, 111], ["kelp_heap", 155, 113], ["wild_hive", 154, 103]]: near(m, a[0], a[1], a[2])
	people(p, [["gull", 156, 96, 5], ["gull", 160, 110, 5], ["gull", 145, 112, 5], ["gull", 139, 98, 5], ["gull", 151, 95, 5], ["reef_crab", 160, 95, 3], ["reef_crab", 163, 107, 2], ["reef_crab", 141, 114, 3]])
	water_spot(m, "fish_squid", 165, 99); water_spot(m, "fish_squid", 137, 113)
	p.path([[150, 104], [156, 107]], 2, T.PATH); p.path([[154, 104], [158, 103]], 2, T.PATH)
	stand(m, [["barrel_group", 145.5, 98.5], ["crate_stack", 144.5, 100.5], ["bench", 148.5, 105.5, 180], ["lamp_post", 140.5, 102.5], ["lamp_post", 147.5, 106.5], ["trough", 156.5, 103.6], ["boat", 139.5, 108.5, 60]])
	p.dress(["grass_tuft", "flowers", "grass_tuft", "bush", "fern"], 135, 92, 30, 24, 130, [T.GRASS]); p.dress(["shells", "pebbles", "driftwood"], 134, 91, 32, 27, 60, [T.SAND])
	p.dress(["boulder"], 134, 91, 32, 27, 10, [T.SAND], true, 0.4, 0.8)
	p.area("Gull Rock", 130, 88, 40, 32, "gull")

## The sandbank that the Undertow comes out on. Things wash up here.
static func _shoal(p: Plot) -> void:
	var m := p.m
	for b: Array in [[138, 134, 4, 2.4], [160, 139, 4.4, 2.6], [147, 142, 3, 1.6]]: p.blob(b[0], b[1], b[2], b[3], T.WATER, 0.1)
	for b: Array in [[142, 139, 4, 2.6], [158, 132, 5, 2.4], [133, 137, 2.6, 2]]: p.blob(b[0], b[1], b[2], b[3], T.GRAVEL, 0.15, T.SAND)
	for b: Array in [[165, 134, 3.4, 2.4], [151, 131, 3, 1.8]]: p.blob(b[0], b[1], b[2], b[3], T.DRYGRASS, 0.2, T.SAND)
	m.put("hulk", 150.0, 137.5); m.block(145, 136, 10, 3)
	near(m, "shoal_ladder", 163, 131, 0, {"to": Caves.at(m, "The Undertow", 41, 29)})
	near(m, "campfire", 157, 135)
	m.npc("ebb", 158, 136, 1)
	var c := clear(m, 160, 134, 3, 3)
	m.put("tent", c.x + 1.5, c.y + 1.5, -20); m.block(c.x, c.y, 3, 3)
	for a: Array in [[135, 132], [141, 131], [146, 133], [140, 137], [135, 139], [144, 141], [151, 142], [157, 142], [163, 138], [155, 130], [153, 134], [149, 140]]: near(m, "washed_up", a[0], a[1], (a[0] + a[1]) % 4)
	for a: Array in [[133, 134], [153, 143], [166, 137]]: near(m, "kelp_heap", a[0], a[1])
	people(p, [["reef_crab", 141, 134, 4], ["reef_crab", 137, 137, 4], ["reef_crab", 143, 138, 4], ["reef_crab", 147, 131, 4], ["reef_crab", 155, 140, 4], ["reef_crab", 160, 142, 4], ["reef_crab", 151, 133, 4], ["gull", 149, 130, 6], ["gull", 145, 135, 6], ["gull", 156, 138, 6], ["gull", 138, 141, 6], ["gull", 164, 136, 6]])
	water_spot(m, "fish_squid", 138, 134); water_spot(m, "fish_squid", 160, 139)
	p.dress(["shells", "driftwood", "pebbles", "shells", "driftwood"], 129, 127, 42, 20, 150, [T.SAND, T.GRAVEL]); p.dress(["grass_tuft"], 129, 127, 42, 20, 60, [T.DRYGRASS]); p.dress(["boulder"], 130, 128, 40, 18, 12, [T.SAND, T.GRAVEL], true, 0.4, 0.9)
	stand(m, [["crate", 146.5, 135.0, 20], ["barrel", 154.5, 139.5, 0], ["crate_stack", 156.5, 137.5, 30]])
	p.label("The Long Shoal", 150, 136)
	p.area("The Long Shoal", 127, 126, 44, 21, "gull", "sea")

# ---------------------------------------------------------------- Coconut Key
static func _coconut(m: MapData, p: Plot) -> void:
	p.blob(203, 110, 7, 3.4, T.JUNGLE, 0.2, T.GRASS); p.blob(213, 111, 4, 3, T.JUNGLE, 0.2, T.GRASS)
	# The salt field
	p.rect(209, 96, 11, 8, T.SAND); p.level(209, 96, 11, 8)
	for z: int in [97, 100]: for x: int in [210, 213, 216]: m.obj("salt_pan", x, z)
	house(m, 214, 106, 5, 4, [214, 108, MapData.WW], {"tint": "#b99a5a", "floors": 1, "roof": "thatch", "trim": "#c0502a", "plaster": "#ecdcb8", "sign": "salt"})
	stand(m, [["sacks", 217.5, 106.5], ["table", 216.5, 109.5], ["bed", 218.5, 108.0]])
	m.npc("salt_pearl", 212, 106, 2)
	stand(m, [["sacks", 209.5, 103.5], ["wheelbarrow", 219.5, 104.5, 40], ["barrel_group", 213.5, 106.5]])
	p.path([[196, 108], [208, 106], [221, 107]], 2, T.DIRT)
	for a: Array in [[193, 97], [204, 96], [221, 99], [220, 113], [214, 115], [208, 116], [190, 97], [222, 104]]: near(m, "palm", a[0], a[1], a[0] % 4)
	near(m, "goat_post", 192, 107)
	people(p, [["reef_crab", 200, 95, 4], ["reef_crab", 206, 95, 4], ["reef_crab", 216, 116, 4], ["reef_crab", 222, 110, 3], ["reef_crab", 210, 115, 4], ["grey_hopper", 206, 99, 5], ["grey_hopper", 212, 112, 5]])
	near(m, "kelp_heap", 199, 117); near(m, "kelp_heap", 221, 116)
	p.dress(["fern", "grass_tuft", "bush", "flowers", "fern"], 188, 97, 32, 18, 110, [T.GRASS, T.JUNGLE]); p.dress(["shells", "driftwood", "pebbles"], 184, 92, 40, 27, 80, [T.SAND]); p.dress(["palm_bare"], 206, 93, 18, 25, 8, [T.SAND], true, 0.8, 1.1)
	m.jetty(220, 106, 15, 2)
	p.area("Coconut Key", 178, 90, 47, 31, "gull")

static func _far_key(m: MapData, p: Plot) -> void:
	p.blob(241, 104, 6, 5, T.JUNGLE, 0.2, T.SAND)
	p.path([[232, 106], [239, 105], [243, 103]], 2, T.SAND)
	near(m, "cove_mouth", 243, 101, 0, {"to": Caves.at(m, "The Smugglers' Cove", 6, 24)})
	m.npc("lookout", 242, 104, 1)
	for a: Array in [[236, 100], [246, 99], [248, 105], [237, 109], [244, 109], [240, 98], [233, 102]]: near(m, "palm", a[0], a[1], a[0] % 4)
	people(p, [["smuggler", 237, 104, 3], ["smuggler", 245, 106, 3], ["smuggler", 240, 109, 3], ["reef_crab", 235, 98, 3]])
	stand(m, [["rum_pile", 240.5, 101.5], ["crate_stack", 246.5, 102.5, 20], ["barrel_group", 239.5, 107.5], ["crate", 247.5, 107.5], ["boat", 233.5, 109.5, 30]])
	near(m, "campfire", 243, 107)
	water_spot(m, "fish_deep", 250, 104)
	p.dress(["fern", "grass_tuft", "bush", "fern"], 232, 95, 19, 18, 60, [T.JUNGLE]); p.dress(["shells", "driftwood", "pebbles"], 230, 94, 22, 20, 40, [T.SAND])
	p.label("Far Key", 241, 105)
	p.area("Far Key", 230, 93, 23, 22, "gull")

# ---------------------------------------------------------------- Frostholm
static func _frost(m: MapData, p: Plot) -> void:
	p.path([[220, 48], [212, 52]], 2, T.DIRT); p.path([[222, 46], [224, 53], [230, 54]], 2, T.DIRT); p.path([[221, 38], [224, 30], [226, 24]], 2, T.DIRT)
	# The hall is only a front. The Quiet Hall itself is a place of its own.
	room(m, 226, 46, 9, 7)
	var hall := m.building(226, 46, 9, 7, [], "wall", T.WOOD, "#4a5a6a")
	hall.roof["look"] = {"tint": "#4a5a6a", "floors": 1, "roof": "thatch", "trim": "#2a3f5a", "plaster": "#8a7a66", "tall": 1.0, "chimney": 1.4}
	hall.roof["shut"] = true
	m.block(226, 46, 9, 7)
	m.obj("hall_door", 230, 53, 0, {"to": Caves.at(m, "The Quiet Hall", 12, 18)}); m.obj("hall_chimney", 236, 49, 1, {"to": Caves.at(m, "The Quiet Hall", 5, 18)})
	m.obj("snow_hall", 230, 54)
	var i := 0
	for h: Array in [[207, 46, 5, 5, "#6a4a3a", "smoked_tuna"], [220, 19, 5, 4, "#4a6a6a", ""], [230, 21, 5, 4, "#6a5a7a", ""], [236, 26, 5, 4, "#5a6a7a", ""]]:
		var b := house(m, h[0], h[1], h[2], h[3], [h[0] + 2, h[1] + h[3] - 1, MapData.S], {"tint": h[4], "floors": 1, "roof": "thatch", "trim": "#3a4a5a", "plaster": "#c8ccd0"})
		if h[5] != "": b.roof.look["sign"] = h[5]
		else:
			stand(m, [["bed", h[0] + 0.5, h[1] + 1.0], ["table", h[0] + 3.5, h[1] + 0.6], ["bookshelf", h[0] + 4.5, h[1] + 0.6]])
			m.put("rug", h[0] + 2.4, h[1] + 2.2)
		m.obj("snow_house", h[0] + 2, h[1] + h[3], 0, {"house": i})
		i += 1
	m.obj("smokehouse", 208, 46); stand(m, [["sacks", 207.5, 50.5], ["barrel_group", 211.5, 46.5], ["table", 211.5, 49.0]])
	m.obj("range", 222, 19)
	people(p, [["frost_folk", 213, 53, 2], ["frost_folk", 218, 50, 3], ["frost_folk", 225, 25, 4], ["frost_folk", 233, 27, 3], ["asta", 214, 52, 1]])
	# A pool that is frozen until the village wakes up
	p.blob(207.5, 41.5, 3.2, 2.4, T.WATER, 0.05)
	m.obj("fish_sturgeon", 207, 41); m.obj("pool_ice", 210, 42)
	near(m, "ice_mouth", 238, 35, 0, {"to": Caves.at(m, "Under the Ice", 5, 9)})
	stand(m, [["woodpile", 212.5, 48.5, 90], ["barrel", 218.5, 49.5], ["lamp_post", 222.5, 49.5], ["lamp_post", 219.5, 52.5], ["bench", 224.5, 47.5, 90], ["signpost", 224.5, 50.5]])
	p.scatter("pine", 205, 20, 34, 34, 12, 3, [T.SNOW])
	p.dress(["ice_shard", "boulder_snow", "boulder_snow"], 204, 18, 38, 38, 30, [T.SNOW], true, 0.6, 1.1)
	p.area("Frostholm", 200, 16, 44, 42, "frost")

## The Long Floe: snow, ogres and mammoths. The only way there is under the ice.
static func _floe(m: MapData, p: Plot) -> void:
	p.blob(265, 11, 7, 5, T.ICE, 0.1); p.blob(265, 11, 2.6, 1.8, T.WATER, 0.1)
	p.blob(290, 8, 7, 4, T.ROCKY, 0.2, T.SNOW); p.blob(261, 45, 5, 3, T.ROCKY, 0.2, T.SNOW)
	p.hill(265, 31, 7, 9, 1.4); p.hill(280, 8, 8, 6, 1.2)
	m.put("mammoth_ice", 259.5, 23.5, -60, 1.1); m.block(256, 20, 7, 7)
	near(m, "ice_exit", 257, 31, 0, {"to": Caves.at(m, "Under the Ice", 41, 9)})
	near(m, "campfire", 262, 37)
	water_spot(m, "fish_sturgeon", 265, 11)
	m.npc("tove", 260, 36, 1)
	var c := clear(m, 262, 40, 3, 3)
	m.put("tent", c.x + 1.5, c.y + 1.5, 160); m.block(c.x, c.y, 3, 3)
	stand(m, [["crate", 258.5, 38.5], ["woodpile", 257.5, 36.5, 90], ["trough", 265.5, 36.5]])
	for a: Array in [["rock_silver", 286, 7], ["rock_silver", 289, 5], ["rock_gold", 288, 9], ["rock_gold", 291, 10], ["rock_gem", 293, 6], ["rock_gem", 259, 45], ["rock_cobalt", 262, 46], ["rock_verdite", 294, 10]]: near(m, a[0], a[1], a[2], a[1] % 4)
	people(p, [["mammoth", 273, 7, 3], ["mammoth", 280, 11, 3], ["mammoth", 265, 29, 3], ["mammoth", 266, 41, 2], ["snow_ogre", 277, 5, 3], ["snow_ogre", 285, 11, 3], ["snow_ogre", 292, 8, 3], ["snow_ogre", 261, 44, 3], ["snow_ogre", 281, 6, 3], ["rimeling", 259, 13, 3], ["rimeling", 266, 17, 3], ["rimeling", 262, 6, 3], ["frostwing", 267, 24, 4], ["frostwing", 258, 16, 4], ["frostwing", 276, 11, 4], ["lynx", 267, 20, 4], ["lynx", 258, 41, 4], ["lynx", 284, 6, 4]])
	for a: Array in [[267, 22], [257, 42], [283, 8]]: near(m, "trap_log", a[0], a[1])
	p.scatter("pine", 254, 3, 46, 46, 22, 4, [T.SNOW])
	p.dress(["ice_shard", "boulder_snow", "ice_shard"], 252, 2, 48, 48, 34, [T.SNOW, T.ICE], true, 0.6, 1.3)
	p.label("The Long Floe", 262, 26)
	p.area("The Long Floe", 252, 1, 20, 50, "frost", "snow"); p.area("The Long Floe", 252, 1, 49, 17, "frost", "snow")

# ---------------------------------------------------------------- Cinder Isle
static func _cinder(m: MapData, p: Plot) -> void:
	m.put("cone", 171.5, 11.5)
	for z in range(4, 19): for x in range(164, 179): if Vector2(x + 0.5 - 171.5, z + 0.5 - 11.5).length() < 6.4: m.blocked[m.idx(x, z)] = 1
	for b: Array in [[156, 15, 5, 3], [175, 38, 5, 4]]: p.blob(b[0], b[1], b[2], b[3], T.SCORCHED, 0.2, T.ASH)
	for a: Array in [[189, 36], [144, 9], [171, 63]]: m.obj("fish_moon", a[0], a[1])
	near(m, "tube_mouth", 172, 20, 0, {"to": Caves.at(m, "The Lava Tubes", 28, 43)})
	near(m, "cole_stool", 160, 38)
	for a: Array in [["rock_coal", 154, 15], ["rock_coal", 157, 14], ["rock_verdite", 159, 16], ["rock_gem", 177, 37]]: near(m, a[0], a[1], a[2], a[1] % 4)
	near(m, "campfire", 160, 40)
	near(m, "patch", 154, 37, 0, {"pid": "cinder_herb_1", "kind": "herb"}); near(m, "patch", 154, 41, 0, {"pid": "cinder_herb_2", "kind": "herb"})
	people(p, [["ember_newt", 154, 18, 4], ["ember_newt", 158, 18, 4], ["red_hopper", 175, 35, 5], ["red_hopper", 172, 39, 5], ["red_hopper", 177, 24, 4]])
	near(m, "trap_net", 156, 19); near(m, "trap_net", 152, 20)
	stand(m, [["black_glass", 174.5, 36.5], ["black_glass", 176.5, 40.5], ["black_glass", 153.5, 13.5], ["black_glass", 159.5, 13.5], ["lava_pool", 176.5, 21.5, 0, 1.3], ["lava_pool", 162.5, 17.5, 0, 1.2], ["lava_pool", 173.5, 41.5, 0, 1.1], ["barrel", 158.5, 37.5], ["woodpile", 158.5, 39.5, 90]])
	p.dress(["basalt", "basalt", "boulder"], 149, 8, 34, 36, 40, [T.ASH, T.SCORCHED], true, 0.6, 1.2)
	p.dress(["pebbles", "bone_bits", "pebbles"], 148, 8, 34, 36, 60, [T.ASH, T.SCORCHED])
	p.area("Cinder Isle", 144, 4, 40, 44, "ember")

## The Clinker: black glass and quiet. The lava tubes come up here.
static func _clinker(m: MapData, p: Plot) -> void:
	p.blob(148, 56, 6, 4, T.SCORCHED, 0.2, T.ASH)
	near(m, "clinker_ladder", 152, 53, 0, {"to": Caves.at(m, "The Lava Tubes", 48, 33)})
	for a: Array in [["rock_sunsteel", 146, 52], ["rock_gem", 141, 53], ["rock_gem", 147, 61], ["rock_gold", 154, 58]]: near(m, a[0], a[1], a[2], a[1] % 4)
	people(p, [["ember_newt", 148, 50, 4], ["ember_newt", 154, 55, 4], ["ember_newt", 141, 60, 3]])
	near(m, "trap_net", 149, 51); near(m, "trap_net", 152, 60)
	water_spot(m, "fish_moon", 148, 64)
	near(m, "clinker_bench", 156, 57)
	stand(m, [["lava_pool", 143.5, 58.5, 0, 1.7], ["lava_pool", 146.5, 57.0, 40, 1.2], ["lava_pool", 141.5, 56.5, 90, 1.1], ["black_glass", 145.5, 50.5], ["black_glass", 140.5, 56.5], ["black_glass", 151.5, 62.5], ["black_glass", 147.5, 54.5]])
	p.dress(["basalt", "basalt", "boulder"], 138, 47, 21, 17, 26, [T.ASH, T.SCORCHED], true, 0.6, 1.2)
	p.label("The Clinker", 148, 56)
	p.area("The Clinker", 136, 46, 24, 20, "ember", "cinder")

## The boot in Old Pike's window. It goes in late, because the docks are busy.
static func build_late(m: MapData) -> void: near(m, "boot_case", 72, 104)
