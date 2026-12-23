extends RefCounted
## The Sallowfen: a marsh south of Tallowgate, the stilt village of Stiltwick, and a drowned abbey.
const T := MapData.T
const AT := Vector2i(8, 252)
## Where the punts stop: id, name, tile in the fen.
const LANDINGS := [["village", "Stiltwick", 58, 45], ["boards", "The boards", 81, 16], ["abbey", "The drowned abbey", 21, 74], ["hesper", "Hesper's hut", 77, 62], ["south", "The south pools", 62, 103]]

static func build(m: MapData) -> void:
	var p := m.plot("The Sallowfen", AT.x, AT.y, 96, 112)
	p.blob(48, 58, 47, 53, T.BOG, 0.05, -1, 6.0)
	for b: Array in [[18, 24, 11, 7], [74, 26, 9, 6], [20, 50, 9, 9], [72, 68, 8, 5], [46, 92, 13, 8], [84, 96, 7, 8], [52, 60, 6, 4], [8, 78, 5, 11]]: p.blob(b[0], b[1], b[2], b[3], T.WATER, 0.2)
	for b: Array in [[40, 17, 14, 5], [84, 46, 8, 7], [28, 104, 12, 5], [62, 104, 9, 5], [8, 40, 6, 8], [66, 84, 6, 6]]: p.blob(b[0], b[1], b[2], b[3], T.MOSS, 0.2, T.BOG)
	p.rect(0, 0, 96, 12, T.WATER)
	p.path([[84, 13], [82, 16], [64, 22], [50, 32]], 3, T.DARKWOOD)
	p.rect(83, 0, 3, 14, T.DARKWOOD)
	p.path([[48, 34], [60, 46], [72, 52], [80, 55]], 2, T.MUD)
	p.path([[40, 42], [36, 56], [34, 70], [23, 76]], 2, T.MUD)
	p.path([[34, 70], [48, 78], [60, 80], [62, 104]], 2, T.MUD)
	p.rect(34, 26, 28, 20, T.DARKWOOD)
	p.level(33, 25, 30, 22)
	p.obj("gap_gate", 83, 7)
	p.npc("corwin", 84, 3, 1)
	for h: Array in [[36, 27, 6, 5, 38, 31, MapData.S, "#5a6a4a"], [45, 27, 6, 5, 47, 31, MapData.S, "#4a5a5a"], [54, 27, 6, 5, 56, 31, MapData.S, "#6a5a3a"], [35, 39, 6, 5, 37, 39, MapData.N, "#4a4a3a"], [54, 38, 6, 6, 56, 38, MapData.N, "#5a4a4a"]]:
		p.building(h[0], h[1], h[2], h[3], [[h[4], h[5], h[6]]], "wall", T.WOOD, h[7]).roof["look"] = {"tint": h[7], "floors": 1, "roof": "thatch", "trim": "#4a4a34", "plaster": "#b8b49a"}
		p.put("bed", h[0] + 1.5, h[1] + 2.0, 0, 1, 0, true)
		p.put("table", h[0] + 4.5, h[1] + 1.5, 0, 1, 0, true)
	p.obj("bank_chest", 44, 41)
	p.obj("campfire", 48, 37)
	for a: Array in [["bench", 46.5, 39.0], ["barrel_group", 52.5, 43.5], ["crate", 42.5, 36.5], ["lamp_post", 43.5, 33.5], ["lamp_post", 52.5, 34.5], ["trough", 50.5, 44.5], ["basket", 53.5, 32.5]]: p.put(a[0], a[1], a[2], 0, 1, 0, true)
	p.npc("sedge", 46, 36, 2)
	p.npc("tam", 51, 37, 2)
	for a: Array in [[40, 35], [49, 42], [57, 34]]: p.npc("fen_folk", a[0], a[1], 4)
	# Hesper's hut
	p.building(80, 53, 7, 6, [[80, 56, MapData.WW]], "wall", T.DARKWOOD, "#3a5a3a").roof["look"] = {"tint": "#3a5a3a", "floors": 1, "roof": "thatch", "trim": "#2a4a2a", "plaster": "#a8b090", "sign": "frog_spit"}
	p.obj("hesper_jars", 83, 53)
	p.npc("hesper_frog", 78, 57, 0)
	p.npc("hesper", 83, 56, 1)
	p.put("cauldron", 85.5, 56.5, 0, 1, 0, true)
	p.obj("patch", 78, 60, 0, {"pid": "fen_herb_1", "kind": "herb"})
	p.obj("patch", 82, 61, 0, {"pid": "fen_herb_2", "kind": "herb"})
	# The abbey
	p.blob(22, 88, 13, 12, T.MUD, 0.1)
	var abbey := p.building(14, 78, 16, 18, [[21, 78, MapData.N], [22, 78, MapData.N]], "stonewall", T.SLATE, "#3a4a4a")
	abbey.roof["look"] = {"tint": "#3a4a4a", "roof": "slate", "trim": "#2a3a3a"}
	var loft := abbey.up(T.DARKWOOD)
	abbey.stairs(13, 14)
	p.obj("altar", 21, 93)
	for z: int in [82, 85, 88]: for x: int in [17, 24]: p.put("bench", x + 1.0, z + 0.5, 0, 1, 0, true)
	for a: Array in [["coffin", 16.5, 91.5], ["tombstone", 27.5, 82.5], ["candle_stand", 19.5, 93.5], ["candle_stand", 25.5, 93.5], ["barrel", 28.5, 80.0]]: p.put(a[0], a[1], a[2], 0, 1, 0, true)
	p.obj("diary_1", 16, 81)
	for z: float in [83.5, 87.0, 90.5]: for x: float in [16.6, 27.4]: p.put("ab_column", x, z, 90 if x < 20 else -90, 0.86, 0, true)
	for a: Array in [[22.0, 85.6, 20], [19.4, 90.2, 130], [25.4, 88.4, 250], [22.6, 81.0, 300]]: p.put("ab_pool", a[0], a[1], a[2], 0.9)
	p.put("ab_window", 22.0, 95.72, 180, 0.72)
	loft.obj("diary_2", 3, 4)
	loft.put("bookshelf", 7.5, 0.7, 180, 1, 0, true)
	loft.put("f_wheel_1", 8.5, 9.5, 0, 1, 0, true)
	loft.npc("ringer", 7, 13, 2)
	# Under the abbey
	var pit := m.cave("The Bell Pit", 28, 28, "fen", "cave")
	pit.blob(14, 14, 11.6, 11.6, T.SLATE, 0.03)
	for a: Array in [[6, 14, 2.6], [22, 14, 2.6], [14, 5, 2.4]]: pit.blob(a[0], a[1], a[2], a[2], T.WATER, 0.1)
	pit.cave_walls()
	for t: Array in [[8.5, 8.5], [19.5, 8.5], [8.5, 20.5], [19.5, 20.5]]: pit.put("torch", t[0], t[1], 0, 1, 0, true)
	pit.obj("handbells", 13, 23)
	pit.obj("diary_3", 17, 22)
	p.link("crypt_stairs", 26, 90, 0, pit, "ladder_up", 10, 22)
	# Animals, water and wood
	for a: Array in [["bog_frog", 70, 18, 3], ["bog_frog", 58, 18, 3], ["bog_frog", 76, 40, 3], ["bog_frog", 66, 36, 3], ["bog_frog", 30, 34, 3], ["fen_leech", 12, 34, 3], ["fen_leech", 26, 36, 3], ["fen_leech", 14, 62, 3], ["fen_leech", 30, 62, 3], ["fen_leech", 24, 64, 3],
		["marsh_light", 56, 70, 4], ["marsh_light", 62, 74, 4], ["marsh_light", 44, 68, 4], ["marsh_light", 50, 72, 4], ["drowned", 16, 74, 3], ["drowned", 28, 75, 3], ["drowned", 12, 97, 2], ["drowned", 32, 90, 2], ["drowned", 22, 101, 3], ["drowned", 26, 84, 2], ["fen_hag", 76, 84, 3], ["fen_hag", 80, 82, 3], ["fen_hag", 74, 92, 3], ["reed_stalker", 58, 104, 3], ["reed_stalker", 66, 106, 3], ["reed_stalker", 34, 106, 3], ["ringer", 19, 88, 2], ["ringer", 24, 80, 2]]: p.npc(a[0], a[1], a[2], a[3])
	for l: Array in LANDINGS: p.obj("punt_stop", l[2], l[3], 0, {"travel": ["punt", l[0]]})
	for a: Array in [["fish_eel", 26, 26], ["fish_eel", 66, 26], ["fish_eel", 25, 46], ["fish_eel", 52, 63], ["fish_pike", 66, 70], ["fish_pike", 46, 85], ["fish_pike", 78, 68]]: _water(m, p, a[0], a[1], a[2])
	for a: Array in [[10, 44], [6, 38], [88, 46], [86, 42], [30, 101], [24, 105]]: _near(m, p, "bog_oak", a[0], a[1])
	p.scatter("willow", 4, 14, 88, 94, 26, 4, [T.BOG, T.MOSS])
	p.scatter("dead_tree", 4, 50, 88, 58, 18, 4, [T.BOG, T.MOSS])
	p.dress(["reeds", "grass_tuft", "reeds", "mushrooms", "fern"], 2, 12, 92, 98, 420, [T.BOG, T.MOSS])
	p.label("Stiltwick", 48, 36)
	p.label("The Sallowfen", 40, 64)
	p.label("The Drowned Abbey", 22, 86)
	p.area("The Sallowfen", 0, 0, 96, 112, "fen", "fen")
	p.area("Stiltwick", 32, 24, 32, 24)
	p.area("The Drowned Abbey", 10, 76, 26, 24)

static func build_late(m: MapData) -> void: m.path([[92, 245], [92, 253]], 3, T.DARKWOOD)

## A fishing spot in the nearest water that somebody on the bank can reach.
static func _water(m: MapData, p: Plot, id: String, x: int, z: int) -> void:
	for r in 14:
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			if maxi(absi(i), absi(j)) != r or p.g(x + i, z + j) != T.WATER: continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if p.g(x + i + d.x, z + j + d.y) in [T.BOG, T.MOSS, T.MUD, T.DARKWOOD]: p.obj(id, x + i, z + j); return

static func _near(m: MapData, p: Plot, id: String, x: int, z: int) -> void:
	for r in 10:
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			if maxi(absi(i), absi(j)) == r and p.g(x + i, z + j) in [T.BOG, T.MOSS] and not m.used(p.x0 + x + i, p.z0 + z + j, 2): p.obj(id, x + i, z + j, (x + z) % 4); return
