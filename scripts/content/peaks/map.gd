extends RefCounted
## The Roof: high mountains on the south coast of the new land. A harbour, golden larch woods, the town of Eaveswick on its terrace,
## the Slates with a frozen lake, and the Chimney at the top. Under them, a mine and an attic made of ice.
const T := MapData.T
const AT := Vector2i(372, 298)
const W := 132
const H := 138

## Broad steps of level ground: middle x and z, half width and depth, height.
const SHELVES := [[36, 121, 17, 6, 0.8], [38, 84, 27, 20, 9.0], [93, 66, 23, 17, 16.0], [82, 42, 7, 5, 19.5], [44, 38, 23, 15, 25.0]]
## Ground that is made level: x, z, width, depth.
const LEVELS := [[21, 115, 26, 10], [16, 68, 45, 32], [98, 70, 7, 7], [26, 27, 36, 22]]
## Peaks nobody can climb: x, z, height, how far each metre of height reaches out.
const PEAKS := [[51, 14, 38.0, 0.62], [30, 15, 35.0, 0.85], [48, 11, 39.0, 0.8], [15, 32, 30.0, 0.9], [66, 20, 27.0, 0.8], [97, 37, 25.0, 0.8], [121, 48, 24.0, 0.8], [10, 58, 19.0, 0.9], [86, 28, 19.0, 0.85], [122, 84, 15.0, 0.9]]
## Roads: [x, z, height] at each bend. They run gently whatever the hills do.
const ROADS := [
	[[36, 119, 0.9], [50, 117, 1.8], [70, 113, 2.8], [87, 107, 4.2], [91, 97, 5.6], [80, 94, 7.0], [68, 91, 8.8], [58, 88, 9.0]],
	[[62, 87, 9.0], [71, 86, 10.8], [80, 83, 13.2], [90, 79, 15.8], [92, 74, 16.0]],
	[[80, 57, 16.0], [85, 47, 18.6], [79, 39, 20.0], [68, 38, 23.4], [60, 38, 25.0]],
	[[106, 56, 16.0], [113, 43, 12.8], [110, 29, 9.4], [93, 18, 5.4], [74, 13, 2.6], [60, 7, 1.2], [58, 0, 0.8]]]
## The Long Slide, from the start to the finish.
const SLIDE := [[109, 74, 16.0], [111, 81, 14.6], [116, 91, 11.0], [107, 101, 7.6], [111, 111, 4.4], [100, 119, 2.2], [85, 121, 1.6]]
## Lift stations: id, name, tile of the station.
const LIFTS := [["downpipe", "Downpipe", 43, 117], ["eaveswick", "Eaveswick", 55, 96], ["slates", "The Slates", 75, 61], ["chimney", "The Chimney", 57, 45]]
## Posts that hold the cable up between one station and the next.
const POSTS := [[[50, 107]], [[66, 79]], [[66, 51]]]
## Beacons of the evening round, lowest first. The one on the green is number 0.
const BEACONS := [[39, 85], [66, 83], [80, 76], [110, 55], [84, 41], [58, 34]]
## The polished floor in the attic: where its corner is, its size, and the rocks on it.
const FLOOR := Rect2i(44, 26, 11, 10)
const ROCKS := [[1, 5], [3, 0], [4, 2], [5, 6], [6, 9], [7, 1], [8, 0], [8, 3], [9, 8], [10, 7], [10, 8]]
const STOVES := [[10, 5], [21, 8], [5, 15], [20, 17]]
const SNOW_ROOF := "#eef4f8"

static func build(m: MapData) -> void:
	var p := m.plot("The Roof", AT.x, AT.y, W, H)
	p.blob(66, 71, 62, 62, T.GRASS, 0.05, -1, 5.0)
	p.blob(6, 125, 13, 12, T.WATER, 0.1)
	p.blob(126, 128, 17, 16, T.WATER, 0.1)
	p.blob(68, 135, 22, 8, T.WATER, 0.1)
	p.rect(50, 0, 17, 16, T.GRASS)
	_mountain(m, p)
	_paint(m, p)
	for r: Array in LEVELS: p.level(r[0], r[1], r[2], r[3])
	_harbour(p)
	_town(p)
	_woods(p)
	_slates(p)
	_chimney(p)
	_pass(p)
	_crawlspace(m, p)
	_attic(m, p)
	for l: Array in POSTS: for q: Array in l: p.put("lift_pylon", q[0], q[1], 30); p.block(q[0], q[1])
	_names(p)
	_tidy(m, p)

# ---------------------------------------------------------------- the shape of the land
static var _high := PackedFloat32Array()
static var _road := PackedByteArray()

static func _far(a: Vector2, b: Vector2, q: Vector2) -> Array:
	var d := b - a
	var k := clampf((q - a).dot(d) / d.length_squared(), 0.0, 1.0)
	return [q.distance_to(a + d * k), k]

## The height we would like at a point: shelves and peaks with steep sides, and roads that cut through them.
static func _want(x: float, z: float) -> float:
	var y := 2.4
	for s: Array in SHELVES: y = maxf(y, float(s[4]) - Vector2(maxf(0.0, absf(x - s[0]) - s[2]), maxf(0.0, absf(z - s[1]) - s[3])).length() * 1.1)
	for s: Array in PEAKS: y = maxf(y, float(s[2]) - Vector2(x - s[0], z - s[1]).length() / float(s[3]))
	var q := Vector2(x, z)
	var best := 99.0
	var at := 0.0
	for r: Array in ROADS + [SLIDE]:
		for i in r.size() - 1:
			var f := _far(Vector2(r[i][0], r[i][1]), Vector2(r[i + 1][0], r[i + 1][1]), q)
			if f[0] < best: best = f[0]; at = lerpf(r[i][2], r[i + 1][2], f[1])
	return lerpf(at, y, smoothstep(3.2, 7.5, best)) * smoothstep(-5.0, 11.0, z)

## The engine makes hills out of round bumps. A grid of small ones can make any shape.
static func _mountain(m: MapData, p: Plot) -> void:
	const STEP := 3
	const R := 6.0
	const FULL := 3.77
	var vw := W + 1
	_high.resize(vw * (H + 1))
	_high.fill(0.0)
	for gz in range(0, H, STEP): for gx in range(3, W, STEP):
		var by := _want(gx, gz) / FULL
		if p.g(gx, gz) == T.WATER and _want(gx, gz) < 3.0: by *= 0.25
		m.hill(p.x0 + gx, p.z0 + gz, R, R, by)
		for z in range(maxi(0, gz - int(R)), mini(H, gz + int(R)) + 1): for x in range(maxi(0, gx - int(R)), mini(W, gx + int(R)) + 1):
			var d := Vector2(x - gx, z - gz).length() / R
			if d < 1.0: _high[z * vw + x] += by * smoothstep(0.0, 1.0, 1.0 - d)
	# The same slope down to the sea as the engine makes.
	var wet := PackedInt32Array()
	wet.resize(_high.size())
	wet.fill(14)
	for z in H: for x in W: if p.g(x, z) == T.WATER: for c: int in [0, 1, vw, vw + 1]: wet[z * vw + x + c] = 0
	for k in 14: for z in range(1, H): for x in range(1, W):
		var i := z * vw + x
		if wet[i] > 0: wet[i] = mini(wet[i], mini(mini(wet[i - 1], wet[i + 1]), mini(wet[i - vw], wet[i + vw])) + 1)
	for i in _high.size(): _high[i] *= smoothstep(0.0, 1.0, wet[i] / 14.0)
	_road.resize(W * H)
	_road.fill(0)
	for z in H: for x in W:
		for r: Array in ROADS + [SLIDE]: for i in r.size() - 1:
			if _far(Vector2(r[i][0], r[i][1]), Vector2(r[i + 1][0], r[i + 1][1]), Vector2(x + 0.5, z + 0.5))[0] < 3.0: _road[z * W + x] = 1

static func _by_road(x: int, z: int, r: int) -> bool:
	for j in range(-r, r + 1, 2): for i in range(-r, r + 1, 2):
		if x + i >= 0 and z + j >= 0 and x + i < W and z + j < H and _road[(z + j) * W + x + i]: return true
	return false

## How far a tile is from the middle of the Long Slide.
static func _off_slide(x: float, z: float) -> float:
	var out := 99.0
	for i in SLIDE.size() - 1: out = minf(out, _far(Vector2(SLIDE[i][0], SLIDE[i][1]), Vector2(SLIDE[i + 1][0], SLIDE[i + 1][1]), Vector2(x, z))[0])
	return out

static func _even(x: int, z: int) -> bool:
	for r: Array in LEVELS: if Rect2i(r[0] - 1, r[1] - 1, r[2] + 2, r[3] + 2).has_point(Vector2i(x, z)): return true
	return false

static func high(x: int, z: int) -> float: return _high[clampi(z, 0, H) * (W + 1) + clampi(x, 0, W)]
static func steep(x: int, z: int) -> float: return maxf(maxf(absf(high(x + 1, z) - high(x, z)), absf(high(x + 1, z + 1) - high(x, z + 1))), maxf(absf(high(x, z + 1) - high(x, z)), absf(high(x + 1, z + 1) - high(x + 1, z))))

## Colours the ground by how high and how steep it is, and turns everything too steep to walk on into cliffs.
static func _paint(m: MapData, p: Plot) -> void:
	var n := FastNoiseLite.new()
	n.seed = 12
	n.frequency = 0.08
	for z in H: for x in W:
		if p.g(x, z) == T.WATER: continue
		var y := high(x, z) + n.get_noise_2d(x, z) * 2.6
		var s := steep(x, z)
		var t := T.DARKGRASS if y < 3.4 else (T.MOSS if y < 5.6 else (T.HEATH if y < 7.0 else T.SNOW))
		if s > 0.40 and _road[z * W + x] == 0: t = T.GRAVEL if y < 24.0 or s > 0.8 else T.SNOW
		if y < 1.2 and p.g(x - 1, z) == T.WATER or p.g(x + 1, z) == T.WATER or p.g(x, z + 1) == T.WATER or p.g(x, z - 1) == T.WATER: t = T.GRAVEL
		p.rect(x, z, 1, 1, t)
	for r: Array in ROADS: p.path(r.map(func(q: Array) -> Array: return [q[0], q[1]]), 3, T.COBBLE)
	p.path(SLIDE.map(func(q: Array) -> Array: return [q[0], q[1]]), 5, T.SNOW)
	for z in range(2, H - 2): for x in range(2, W - 2):
		if p.g(x, z) == T.WATER or _road[z * W + x] or _even(x, z) or steep(x, z) < 0.46: continue
		p.block(x, z)
		if p.rng.randf() > 0.19: continue
		var s := steep(x, z)
		var front := Rect2i(20, 47, 48, 14).has_point(Vector2i(x, z)) or Rect2i(14, 97, 50, 12).has_point(Vector2i(x, z)) or Rect2i(76, 78, 44, 10).has_point(Vector2i(x, z))
		if front or _by_road(x, z, 5): p.put("crag_low", x + 0.5, z + 0.5, p.rng.randf_range(0, 360), p.rng.randf_range(0.8, 1.15), -0.7); continue
		var kind: String = "crag_spire" if s > 0.95 and p.rng.randf() < 0.35 else ("crag_tall" if s > 0.7 else "crag_low")
		p.put(kind, x + 0.5, z + 0.5, p.rng.randf_range(0, 360), p.rng.randf_range(0.8, 1.35), -0.5)

## Puts a line of cable posts, rails or slabs along a road, turned the right way.
static func _along(p: Plot, model: String, pts: Array, gap: float, y := 0.0, turn := 0.0) -> void:
	for i in pts.size() - 1:
		var a := Vector2(pts[i][0], pts[i][1])
		var b := Vector2(pts[i + 1][0], pts[i + 1][1])
		var n := int(a.distance_to(b) / gap)
		for k in n:
			var c := a.lerp(b, (k + 0.5) / n)
			p.put(model, c.x, c.y, rad_to_deg(atan2(b.x - a.x, b.y - a.y)) + turn, 1, y)

static func _look(b: Building, sign := "", floors := 1, trim := "#6a4a3a", more := {}) -> Building:
	var d := {"tint": SNOW_ROOF, "roof": "snow", "floors": floors, "trim": trim}
	if sign != "": d["sign"] = sign
	d.merge(more, true)
	b.roof["look"] = d
	return b

## Small things on level ground, where Plot.dress puts nothing.
static func _litter(p: Plot, list: Array, x: int, z: int, w: int, h: int, n: int, on: Array) -> void:
	for i in n:
		var a := p.rng.randi_range(x, x + w - 1)
		var b := p.rng.randi_range(z, z + h - 1)
		var k := p.m.idx(p.x0 + a, p.z0 + b)
		if p.g(a, b) in on and not p.m.blocked[k] and not p.m.taken[k] and p.m.walls[k] == 0: p.put(list[i % list.size()], a + p.rng.randf_range(0.2, 0.8), b + p.rng.randf_range(0.2, 0.8), p.rng.randf_range(0, 360), p.rng.randf_range(0.6, 1.0))

static func _solid(p: Plot, list: Array) -> void: for a: Array in list: p.put(a[0], a[1], a[2], a[3] if a.size() > 3 else 0.0, 1, 0, true)
static func _flat(p: Plot, list: Array) -> void: for a: Array in list: p.put(a[0], a[1], a[2], a[3] if a.size() > 3 else 0.0)

# ---------------------------------------------------------------- Downpipe, the harbour
static func _harbour(p: Plot) -> void:
	p.rect(28, 117, 12, 7, T.COBBLE)
	for z in range(121, 137): for x in range(33, 36): if p.g(x, z) == T.WATER: p.dock(x, z, 90)
	p.path([[34, 120], [34, 134]], 3, T.COBBLE)
	p.obj("roof_ship", 35, 127, 0, {"travel": ["ship", "downpipe"]})
	p.put("boat_cutter", 37.6, 132.0, 0, 1, -0.3)
	_look(p.building(22, 116, 7, 6, [[28, 119, MapData.E]], "wall", T.WOOD, "#8a9aa8"), "rope", 1, "#3a6a8a", {"plaster": "#dfe4de"})
	p.npc("roof_marl", 25, 119, 1)
	_solid(p, [["table", 23.5, 117.5], ["barrel", 27.5, 117.5], ["crate", 23.5, 120.5], ["barrel_group", 31.5, 116.5], ["crate_stack", 38.5, 122.5], ["bollard", 32.5, 124.5], ["lumber_pile", 40.5, 122.5], ["lamp_post", 37.5, 117.5], ["lamp_post", 30.5, 122.5], ["notice_board", 36.5, 116.5], ["snow_drift", 24.5, 123.5]])
	_flat(p, [["wall_shelf", 25.5, 116.1]])
	p.obj("bank_chest", 30, 119)
	p.obj("roof_lift", LIFTS[0][2], LIFTS[0][3], 0, {"travel": ["lift", "downpipe"]})
	p.npc("roof_nettie", 41, 119, 1)
	p.npc("roof_folk", 33, 119, 4)
	_litter(p, ["grass_tuft", "flowers", "pebbles", "grass_tuft", "fern", "driftwood"], 20, 112, 30, 16, 110, [T.DARKGRASS, T.MOSS, T.GRAVEL])

# ---------------------------------------------------------------- Eaveswick, on its terrace
static func _town(p: Plot) -> void:
	p.rect(29, 79, 21, 12, T.COBBLE)
	p.path([[48, 85], [60, 87]], 3, T.COBBLE)
	p.path([[24, 80], [30, 82]], 3, T.COBBLE)
	p.path([[52, 88], [55, 94]], 2, T.COBBLE)
	p.path([[22, 74], [22, 80]], 3, T.GRAVEL)
	# The Long Hall
	_look(p.building(31, 69, 18, 9, [[39, 77, MapData.S], [40, 77, MapData.S]], "stonewall", T.DARKWOOD, SNOW_ROOF), "horn_bow", 1, "#6a3348", {"tall": 1.3})
	p.npc("ottilie", 40, 72, 1)
	p.obj("range", 32, 70)
	p.obj("bank_chest", 47, 70)
	_solid(p, [["throne", 39.5, 70.5, 180], ["bench", 34.5, 73.5], ["bench", 34.5, 75.5], ["bench", 45.0, 73.5], ["bench", 45.0, 75.5], ["table", 34.5, 74.5], ["table", 45.0, 74.5], ["candle_stand", 37.5, 70.5], ["candle_stand", 42.5, 70.5], ["bookshelf", 44.5, 69.7, 180], ["barrel_group", 47.5, 76.5]])
	_flat(p, [["rug", 40.0, 75.6, 90], ["rug", 40.0, 73.4, 90], ["banner", 33.5, 69.4], ["banner", 46.0, 69.4], ["tapestry", 36.5, 69.3], ["tapestry", 43.5, 69.3], ["f_trophy_2", 39.5, 69.4]])
	# The Spare Blanket
	var inn := _look(p.building(17, 82, 10, 9, [[26, 86, MapData.E]], "wall", T.WOOD, SNOW_ROOF), "mountain_stew", 1, "#a8562a", {"plaster": "#ecdcb8"})
	var rooms := inn.up(T.WOOD)
	inn.stairs(1, 1)
	p.npc("barnaby", 23, 84, 1)
	p.obj("range", 21, 82)
	p.obj("spinning_wheel", 18, 89)
	_solid(p, [["counter", 22.5, 85.6], ["counter", 23.5, 85.6], ["table", 20.5, 88.0], ["chair", 20.5, 89.0], ["chair", 19.5, 88.0, 90], ["table", 24.5, 89.0], ["barrel", 25.5, 82.7], ["barrel", 24.5, 82.7]])
	_flat(p, [["rug", 22.5, 87.6], ["wall_shelf", 23.5, 82.1], ["painting", 19.5, 90.9, 180]])
	for x: float in [4.5, 7.5]: rooms.put("bed", x, 2.0, 0, 1, 0, true); rooms.put("bed", x, 7.0, 180, 1, 0, true)
	rooms.put("bookshelf", 6.0, 0.7, 180, 1, 0, true)
	rooms.put("rug", 6.0, 4.5)
	rooms.put("candle_stand", 9.4, 4.5, 0, 1, 0, true)
	rooms.npc("inn_guest", 5, 4, 1)
	# Gwenda Tack, for cold people
	_look(p.building(51, 71, 8, 7, [[54, 77, MapData.S]], "wall", T.WOOD, SNOW_ROOF), "woolly_hat", 2, "#3a5a7a")
	p.npc("gwenda", 54, 74, 1)
	p.obj("tanning_rack", 60, 74)
	_solid(p, [["counter", 53.5, 73.5], ["bookshelf", 56.5, 71.7, 180], ["sacks", 58.5, 76.0], ["table", 52.5, 76.0]])
	# Houses
	for h: Array in [[30, 93, 7, 6, 33, 93, MapData.N, "#7a4a3a", 2], [39, 93, 7, 6, 42, 93, MapData.N, "#4a6a5a", 1], [20, 93, 7, 6, 23, 93, MapData.N, "#6a5a3a", 1], [52, 80, 6, 5, 52, 82, MapData.WW, "#5a4a7a", 2]]:
		_look(p.building(h[0], h[1], h[2], h[3], [[h[4], h[5], h[6]]], "wall", T.WOOD, SNOW_ROOF), "", h[8], h[7])
		_solid(p, [["bed", h[0] + 1.5, h[1] + 3.0], ["table", h[0] + h[2] - 1.5, h[1] + 1.5], ["f_stove_1", h[0] + h[2] - 1.5, h[1] + h[3] - 1.5]])
		p.put("rug", h[0] + 3.5, h[1] + 3.0)
	# The green
	p.obj("roof_beacon", BEACONS[0][0], BEACONS[0][1], 0, {"n": 0})
	p.obj("smoke_book", 41, 85)
	p.obj("well", 46, 88)
	p.obj("stall_cheese", 31, 88)
	p.npc("cheese_seller", 33, 87, 1)
	_solid(p, [["bench", 36.5, 82.5], ["bench", 43.5, 82.5], ["lamp_post", 30.5, 80.5], ["lamp_post", 48.5, 80.5], ["lamp_post", 48.5, 90.0], ["lamp_post", 30.5, 90.5], ["planter", 37.5, 78.6], ["planter", 42.5, 78.6], ["woodpile", 28.5, 84.5], ["snowman", 45.5, 80.5, 30], ["barrel_group", 50.5, 79.5], ["signpost", 58.5, 85.0], ["lamp_post", 58.5, 90.0], ["cairn", 60.5, 83.5]])
	for x in 15: p.put("heat_pipe", 34.5 + x, 91.6)
	_solid(p, [["heat_pipe_bend", 33.8, 91.6], ["heat_pipe_bend", 49.6, 91.6]])
	p.block(34, 91, 16, 1)
	p.put("flag_line", 39.5, 81.0, 0, 1.25)
	p.put("flag_line", 39.5, 89.4, 0, 1.25)
	for a: Array in [[35, 83], [44, 86], [38, 88], [47, 83]]: p.npc("roof_folk", a[0], a[1], 5)
	p.npc("perrin_dad", 28, 92, 2)
	p.obj("roof_lift", LIFTS[1][2], LIFTS[1][3], 0, {"travel": ["lift", "eaveswick"]})
	_litter(p, ["snow_drift", "pebbles", "twig"], 16, 68, 45, 32, 46, [T.SNOW])
	# The mine yard
	p.obj("furnace", 26, 71)
	p.obj("anvil", 27, 75)
	p.npc("hob", 24, 76, 1)
	_solid(p, [["minecart", 20.5, 73.5], ["lumber_pile", 18.5, 76.5], ["wheelbarrow", 26.5, 77.5], ["crate_stack", 18.5, 71.5], ["lamp_post", 24.5, 73.5]])
	for z in range(71, 79): p.put("pit_rail", 22.5, z + 0.5)

# ---------------------------------------------------------------- the Underfelt, the woods
static func _woods(p: Plot) -> void:
	var on := [T.DARKGRASS, T.MOSS, T.HEATH, T.SNOW]
	for x in range(107, 116): p.reserve(x, 72, 1, 8)
	for r: Array in [[46, 98, 46, 30, 34], [92, 88, 30, 34, 26], [62, 92, 20, 12, 6]]: p.scatter("larch", r[0], r[1], r[2], r[3], r[4], 3, on)
	for r: Array in [[48, 98, 44, 28, 26], [88, 84, 34, 38, 26], [62, 74, 22, 24, 12], [70, 50, 14, 24, 6]]: p.scatter("pine", r[0], r[1], r[2], r[3], r[4], 3, on)
	p.dress(["fern", "leaf_litter", "mushrooms", "twig", "fern", "grass_tuft", "pebbles"], 20, 92, 104, 40, 460, [T.DARKGRASS, T.MOSS])
	p.dress(["bush", "grass_tuft", "pebbles", "twig"], 44, 84, 80, 40, 120, [T.HEATH])
	p.dress(["crag_low"], 46, 96, 76, 30, 10, [T.DARKGRASS, T.MOSS, T.HEATH], true, 0.4, 0.7)
	p.dress(["snow_drift", "pebbles", "snow_drift", "twig"], 60, 48, 66, 60, 150, [T.SNOW], false, 0.5, 1.2)
	for a: Array in [["ibex", 74, 103, 5], ["ibex", 80, 101, 5], ["ibex", 72, 98, 4], ["ibex", 84, 99, 4], ["ibex", 64, 105, 5], ["roof_wolf", 60, 110, 5], ["roof_wolf", 56, 106, 4], ["roof_wolf", 64, 118, 5], ["roof_wolf", 54, 122, 4], ["snow_hare", 76, 120, 5], ["snow_hare", 72, 118, 5], ["snow_hare", 90, 114, 5], ["snow_hare", 96, 110, 5]]: p.npc(a[0], a[1], a[2], a[3])
	p.obj("campfire", 77, 108)
	p.npc("woodcutter", 79, 109, 2)
	_solid(p, [["tent", 81.5, 111.5, -30], ["woodpile", 75.5, 109.5, 40], ["signpost", 90.5, 105.0]])
	p.block(80, 111, 3, 2)

# ---------------------------------------------------------------- the Slates and the frozen lake
static func _slates(p: Plot) -> void:
	var lake := Rect2i(76, 54, 32, 21)
	p.blob(92, 65, 13.5, 8.5, T.ICE, 0.12)
	p.blob(83, 68, 6, 4.5, T.ICE, 0.12)
	for z in range(lake.position.y, lake.end.y): for x in range(lake.position.x, lake.end.x): if p.g(x, z) == T.ICE: p.level(x, z, 1, 1)
	for a: Array in [[88, 61], [95, 60], [100, 66], [90, 69], [82, 68]]: p.obj("ice_hole", a[0], a[1])
	p.obj("roof_lift", LIFTS[2][2], LIFTS[2][3], 0, {"travel": ["lift", "slates"]})
	_look(p.building(98, 71, 6, 5, [[103, 73, MapData.E]], "wall", T.WOOD, SNOW_ROOF), "tea_tray", 1, "#c8423a")
	_solid(p, [["f_stove_1", 99.5, 71.5], ["table", 99.5, 74.5], ["bench", 101.5, 71.6]])
	p.npc("perrin", 106, 75, 1)
	p.obj("slide_start", 107, 77)
	p.put("slide_arch", 111.5, 79.5, 10)
	_solid(p, [["snowman", 112.5, 75.5, -20], ["snowman", 96.5, 73.5, 15], ["bench", 88.5, 74.6, 180], ["lamp_post", 105.5, 73.0], ["cairn", 78.5, 59.5], ["signpost", 90.5, 76.5]])
	_flat(p, [["flag_line", 86.0, 75.6, 8], ["frozen_fall", 88.5, 50.2, 0]])
	for a: Array in [["snowling", 82, 60, 4], ["snowling", 86, 56, 4], ["snowling", 94, 55, 4], ["snowling", 100, 57, 4], ["snowling", 104, 62, 4], ["snow_bear", 110, 64, 4], ["snow_bear", 107, 67, 3], ["snow_bear", 112, 68, 3], ["snow_bear", 80, 80, 3], ["ibex", 76, 70, 4], ["ibex", 75, 74, 4], ["ibex", 78, 72, 3]]: p.npc(a[0], a[1], a[2], a[3])
	for i in range(1, 5): p.obj("roof_beacon", BEACONS[i][0], BEACONS[i][1], 0, {"n": i})

# ---------------------------------------------------------------- the Chimney
static func _chimney(p: Plot) -> void:
	p.path([[60, 38], [44, 42]], 3, T.COBBLE)
	p.rect(37, 41, 14, 6, T.COBBLE)
	for x in range(63, 78): p.put("step_slab", x + 0.5, 38.5, 90)
	p.obj("sweeps_gate", 62, 37, 1)
	_solid(p, [["standing_stone", 62.5, 36.0], ["standing_stone", 62.5, 40.8]])
	var hall := _look(p.building(34, 30, 17, 11, [[42, 40, MapData.S], [43, 40, MapData.S]], "stonewall", T.SLATE, SNOW_ROOF), "blessed_ash", 1, "#a8562a", {"tall": 1.6})
	p.put("chimney_tower", 42.5, 27.6)
	p.block(40, 26, 5, 4)
	p.obj("long_fire", 41, 30)
	p.obj("altar", 36, 31)
	p.npc("damper", 45, 33, 1)
	p.npc("sweep", 38, 36, 3)
	_solid(p, [["bench", 38.0, 35.5], ["bench", 47.5, 35.5], ["bench", 38.0, 37.5], ["bench", 47.5, 37.5], ["candle_stand", 39.5, 31.0], ["candle_stand", 46.0, 31.0], ["woodpile", 49.0, 31.0], ["bookshelf", 35.5, 39.6], ["f_tools_1", 49.5, 39.5]])
	_flat(p, [["rug", 43.0, 34.0, 90], ["rug", 43.0, 36.2, 90], ["rug", 43.0, 38.4, 90], ["tapestry", 37.5, 30.3], ["tapestry", 47.5, 30.3]])
	# The sweeps' house, with a loft
	var house := _look(p.building(53, 28, 8, 7, [[53, 31, MapData.WW]], "stonewall", T.WOOD, SNOW_ROOF), "advice_1", 1, "#4a4a52")
	var loft := house.up(T.WOOD)
	house.stairs(6, 1)
	p.npc("ashpan", 56, 32, 1)
	_solid(p, [["table", 55.5, 29.5], ["bed", 59.5, 32.5], ["f_stove_1", 57.5, 28.6]])
	for y in 3: loft.put("bookshelf", 1.5 + y * 1.4, 0.7, 180, 1, 0, true)
	loft.put("f_globe_1", 5.5, 5.4, 0, 1, 0, true)
	loft.put("table", 2.5, 4.5, 0, 1, 0, true)
	loft.obj("sweep_book", 4, 4)
	_look(p.building(26, 41, 8, 6, [[33, 44, MapData.E]], "stonewall", T.WOOD, SNOW_ROOF), "", 1, "#4a4a52")
	_solid(p, [["bed", 27.5, 43.0], ["bed", 29.5, 43.0], ["bed", 31.5, 43.0], ["candle_stand", 28.5, 45.6]])
	p.obj("ash_altar", 38, 45)
	p.obj("anvil", 48, 44)
	p.obj("bank_chest", 47, 42)
	p.obj("patch", 52, 41, 0, {"pid": "roof_frame", "kind": "herb"})
	p.obj("roof_beacon", BEACONS[5][0], BEACONS[5][1], 0, {"n": 5})
	p.obj("roof_lift", LIFTS[3][2], LIFTS[3][3], 0, {"travel": ["lift", "chimney"]})
	p.npc("flue", 60, 40, 0)
	_solid(p, [["lamp_post", 37.5, 41.5], ["lamp_post", 50.5, 46.5], ["cairn", 34.5, 48.0], ["snowman", 35.5, 42.5, 15]])
	for x in 9: p.put("heat_pipe", 51.5, 33.0 + x, 90)
	p.block(51, 33, 1, 9)
	p.put("flag_line", 44.0, 47.6, 0, 1.3)
	# A lit window where nobody could have put one.
	p.put("dormer", 51.5, 17.4, 0, 1.7, 0.6)

# ---------------------------------------------------------------- the road to the north
static func _pass(p: Plot) -> void:
	for a: Array in [["gargoyle", 106, 33, 4], ["gargoyle", 113, 36, 3], ["gargoyle", 108, 26, 4], ["gargoyle", 101, 24, 4], ["snowling", 98, 20, 3], ["ibex", 88, 15, 4], ["ibex", 82, 17, 4], ["ibex", 76, 10, 4]]: p.npc(a[0], a[1], a[2], a[3])
	_solid(p, [["cairn", 110.5, 45.5], ["cairn", 105.5, 27.5], ["cairn", 90.5, 14.5], ["cairn", 70.5, 9.5], ["signpost", 61.5, 9.5], ["lamp_post", 61.5, 2.5], ["bench", 71.5, 15.2]])
	p.put("flag_line", 74.0, 12.6, 20, 1.3)
	p.put("flag_line", 110.5, 31.0, 0, 1.3)
	p.scatter("larch", 66, 6, 30, 14, 12, 3, [T.DARKGRASS, T.MOSS, T.HEATH])
	p.scatter("pine", 86, 10, 34, 34, 16, 3, [T.MOSS, T.HEATH, T.SNOW])
	p.dress(["fern", "grass_tuft", "twig", "pebbles", "mushrooms"], 50, 0, 60, 24, 130, [T.DARKGRASS, T.MOSS, T.HEATH])
	p.dress(["snow_drift", "pebbles"], 24, 24, 94, 26, 90, [T.SNOW], false, 0.5, 1.1)

# ---------------------------------------------------------------- the Crawlspace, a mine
static func _crawlspace(m: MapData, p: Plot) -> void:
	var u := m.cave("The Crawlspace", 62, 44, "depths", "cave")
	for t: Array in [[[31, 40], [31, 30], [20, 26], [12, 18]], [[31, 30], [44, 27], [52, 18], [50, 9]], [[31, 30], [31, 16]], [[20, 26], [15, 34]]]: u.path(t, 3, T.CAVE)
	for b: Array in [[31, 38, 5, 3.5], [12, 15, 9, 6], [31, 19, 8, 5], [51, 25, 7, 6], [48, 9, 9, 5.5], [14, 35, 9, 5]]: u.blob(b[0], b[1], b[2], b[3], T.CAVE, 0.12)
	u.rect(29, 8, 3, 8, T.CAVE)
	u.rect(25, 2, 11, 6, T.WOOD)
	u.obj("rockfall", 29, 11)
	u.obj("roof_strongbox", 27, 3)
	_solid(u, [["table", 31.5, 4.5], ["chair", 31.5, 3.5, 180], ["bookshelf", 33.5, 2.7, 180], ["crate", 35.0, 6.5], ["candle_stand", 25.5, 6.5]])
	_flat(u, [["rug", 30.0, 5.5], ["cobweb", 25.6, 2.6]])
	u.obj("rent_book", 34, 5)
	for a: Array in [["rock_coal", 7, 11], ["rock_coal", 9, 10], ["rock_coal", 12, 10], ["rock_coal", 5, 14], ["rock_coal", 6, 18], ["rock_iron", 16, 12], ["rock_iron", 18, 14], ["rock_cobalt", 9, 20], ["rock_cobalt", 13, 20], ["rock_cobalt", 25, 16], ["rock_hoarstone", 36, 16], ["rock_hoarstone", 38, 19], ["rock_hoarstone", 37, 22], ["rock_hoarstone", 26, 21], ["rock_silver", 8, 33], ["rock_silver", 10, 38], ["rock_gold", 14, 38], ["rock_gold", 18, 38], ["rock_gem", 21, 35], ["rock_gem", 9, 36], ["rock_verdite", 42, 6], ["rock_verdite", 54, 6], ["rock_hoarstone", 48, 5], ["rock_hoarstone", 56, 11]]: if u.g(a[1], a[2]) == T.CAVE: u.obj(a[0], a[1], a[2], (a[1] + a[2]) % 4)
	u.cave_walls()
	for z in range(28, 40): u.put("pit_rail", 31.5, z + 0.5)
	for a: Array in [[31.5, 34.5, 0], [31.5, 24.5, 0], [25.0, 28.5, 70], [39.0, 28.6, 75]]: u.put("pit_prop", a[0], a[1], a[2])
	_solid(u, [["torch", 34.5, 37.5], ["torch", 28.4, 29.0], ["torch", 25.5, 23.0], ["torch", 45.5, 24.5], ["torch", 11.5, 32.0], ["torch", 33.6, 12.5], ["torch", 47.5, 13.0], ["torch", 16.5, 17.5], ["torch", 33.5, 7.4], ["torch", 24.0, 20.5], ["torch", 38.6, 17.5], ["torch", 7.5, 13.0], ["torch", 53.5, 21.0], ["torch", 44.5, 7.0], ["minecart", 34.5, 39.5], ["minecart", 24.5, 19.0, 60], ["barrel_group", 8.5, 16.5], ["crate_stack", 17.5, 32.5], ["wheelbarrow", 35.5, 23.0, 30]])
	for a: Array in [["pit_knocker", 11, 14, 4], ["pit_knocker", 15, 17, 4], ["pit_knocker", 13, 35, 4], ["pit_knocker", 18, 35, 3], ["pit_knocker", 30, 19, 3], ["pit_knocker", 34, 19, 3], ["rafter_bat", 49, 25, 4], ["rafter_bat", 53, 27, 4], ["rafter_bat", 54, 23, 4], ["rafter_bat", 42, 27, 3], ["rafter_bat", 22, 27, 3], ["attic_spider", 46, 9, 3], ["attic_spider", 51, 10, 3], ["attic_spider", 53, 8, 3], ["attic_spider", 44, 11, 3]]: u.npc(a[0], a[1], a[2], a[3])
	p.link("roof_mine", 21, 68, 0, u, "ladder_up", 31, 41, 0, [1, 2], [0, -1])
	u.label("The Crawlspace", 31, 30)

# ---------------------------------------------------------------- the Cold Attic, and the room at the top
static func _attic(m: MapData, p: Plot) -> void:
	var a := m.cave("The Cold Attic", 66, 54, "attic", "attic")
	for b: Array in [[14, 45, 10, 6], [32, 40, 9, 7], [16, 23, 11, 9], [33, 21, 7, 6], [48, 14, 12, 7]]: a.blob(b[0], b[1], b[2], b[3], T.SNOW, 0.1)
	for t: Array in [[[14, 45], [32, 40]], [[28, 36], [18, 28]], [[20, 22], [33, 21]], [[38, 40], [49, 40]]]: a.path(t, 4, T.SNOW)
	for b: Array in [[14, 45, 5, 3], [33, 41, 4, 3], [15, 21, 6, 4]]: a.blob(b[0], b[1], b[2], b[3], T.ICE, 0.1)
	a.rect(46, 38, 7, 5, T.SNOW)
	var f := FLOOR
	a.rect(f.position.x, f.position.y, f.size.x, f.size.y, T.ICE)
	a.rect(f.position.x + 5, f.end.y, 1, 3, T.SNOW)
	a.rect(f.position.x + 7, f.position.y - 7, 1, 7, T.SNOW)
	for r: Array in ROCKS: a.put("slide_rock", f.position.x + r[0] + 0.5, f.position.y + r[1] + 0.5, r[0] * 40, 1, 0, true)
	a.cave_walls("attic_wall")
	a.obj("attic_door", 47, 7)
	a.obj("attic_sign", 46, 39)
	for q: Array in [["luggage", 9.5, 41.5, 20], ["luggage", 24.5, 45.5, -30], ["f_wardrobe_1", 38.5, 35.0], ["bookshelf", 28.5, 34.8, 180], ["chair", 35.5, 45.5, 40], ["f_globe_1", 27.5, 17.0], ["luggage", 38.5, 17.5, 15], ["coffin", 34.5, 16.5, 80], ["luggage", 42.5, 12.5, 40], ["luggage", 56.5, 15.5, -20], ["bed", 37.5, 24.5], ["ice_pillar", 20.5, 46.5], ["ice_pillar", 9.5, 47.5], ["ice_pillar", 30.5, 44.5], ["ice_pillar", 11.5, 27.5], ["ice_pillar", 22.5, 17.5], ["ice_pillar", 9.5, 19.5], ["ice_pillar", 44.5, 17.5], ["ice_pillar", 53.5, 10.5], ["ice_pillar", 31.5, 35.5]]: if a.g(int(q[1]), int(q[2])) in [T.SNOW, T.ICE]: a.put(q[0], q[1], q[2], q[3] if q.size() > 3 else 0.0, 1, 0, true)
	for q: Array in [[17.5, 41.0], [36.5, 38.0], [47.5, 41.0], [24.5, 26.0], [30.5, 18.0], [42.0, 15.5], [52.5, 16.5], [50.5, 8.5]]: a.put("torch", q[0], q[1], 0, 1, 0, true)
	for q: Array in [["snowling", 10, 44, 3], ["snowling", 18, 45, 3], ["snowling", 14, 48, 2], ["dust_sheet", 30, 39, 3], ["dust_sheet", 34, 42, 3], ["dust_sheet", 35, 37, 3], ["dust_sheet", 34, 20, 3], ["dust_sheet", 31, 23, 3], ["slump", 44, 14, 3], ["slump", 52, 14, 3], ["slump", 22, 26, 2], ["ridge_drake", 14, 21, 3]]: a.npc(q[0], q[1], q[2], q[3])
	p.link("attic_mouth", 95, 51, 0, a, "ladder_up", 14, 51, 0, [1, 2], [0, -1])
	a.label("The Cold Attic", 32, 40)
	var r := m.cave("The Top Room", 26, 24, "attic", "attic")
	r.rect(3, 3, 20, 18, T.DARKWOOD)
	r.rect(12, 21, 2, 1, T.DARKWOOD)
	r.cave_walls("attic_wall")
	r.obj("room_out", 12, 21, 0, {"to": a.to(47, 9)})
	r.put("big_rug", 13.0, 12.0)
	r.put("big_bed", 6.0, 6.2)
	r.block(4, 3, 4, 6)
	r.put("big_wardrobe", 16.5, 3.9)
	r.block(15, 3, 3, 1)
	r.put("big_slippers", 9.0, 8.5, 20)
	_solid(r, [["luggage", 21.5, 13.5, 80], ["luggage", 4.5, 19.5, 30], ["candle_stand", 8.5, 3.5], ["candle_stand", 14.4, 3.5], ["candle_stand", 22.4, 20.4], ["candle_stand", 3.6, 12.4]])
	for i in STOVES.size(): r.obj("room_stove", STOVES[i][0], STOVES[i][1], 0, {"n": i})

static func _names(p: Plot) -> void:
	for l: Array in [["Downpipe", 34, 118], ["Eaveswick", 39, 84], ["The Underfelt", 74, 108], ["The Slates", 92, 74], ["The Skylight", 92, 65], ["The Chimney", 44, 41], ["The Long Slide", 111, 92], ["The Skirting", 104, 26]]: p.label(l[0], l[1], l[2])
	p.area("The Roof", 0, 0, W, H, "roof", "peak")
	p.area("The Underfelt", 44, 94, 84, 42, "", "larch")
	p.area("Downpipe", 14, 108, 34, 30, "", "larch")
	p.area("Eaveswick", 14, 66, 48, 34, "eaves", "")
	p.area("The Slates", 70, 48, 52, 34)
	p.area("The Chimney", 22, 22, 42, 27, "eaves", "")

## Takes away trees that nobody can get to, and moves anybody who is standing in one.
static func _tidy(m: MapData, p: Plot) -> void:
	var shut := {}
	for o in m.objects:
		var f := WorldObject.footprint(o)
		if not p.box().has_point(Vector2i(o.x, o.z)) or f[1] or o.id in ["sweeps_gate"]: continue
		for j in f[0].y: for i in f[0].x: shut[Vector2i(o.x + i, o.z + j)] = true
	var open := func(t: Vector2i) -> bool: return p.box().has_point(t) and not m.blocked[m.idx(t.x, t.y)] and not shut.has(t) and not m.g(t.x, t.y) in MapData.NO_WALK
	var seen := {}
	var todo: Array = [p.at(34, 122)]
	seen[todo[0]] = true
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		var w := m.walls[m.idx(c.x, c.y)]
		for d: Array in [[Vector2i(1, 0), MapData.E], [Vector2i(-1, 0), MapData.WW], [Vector2i(0, 1), MapData.S], [Vector2i(0, -1), MapData.N]]:
			var t: Vector2i = c + d[0]
			if w & int(d[1]) or seen.has(t) or not open.call(t): continue
			seen[t] = true
			todo.append(t)
	var near := func(t: Vector2i) -> bool: return seen.has(t + Vector2i(1, 0)) or seen.has(t + Vector2i(-1, 0)) or seen.has(t + Vector2i(0, 1)) or seen.has(t + Vector2i(0, -1))
	for o in m.objects.duplicate(): if o.id in ["larch", "pine"] and p.box().has_point(Vector2i(o.x, o.z)) and (not near.call(Vector2i(o.x, o.z)) or _off_slide(o.x - p.x0 + 0.5, o.z - p.z0 + 0.5) < 5.5): m.objects.erase(o)
	# Nothing lies about on the slide that is not part of it.
	for k: String in ["snow_drift", "pebbles", "twig", "bush"]: if m.decor.has(k): m.decor[k] = m.decor[k].filter(func(d: Array) -> bool: return not p.box().has_point(Vector2i(int(d[0]), int(d[1]))) or _off_slide(d[0] - p.x0, d[1] - p.z0) > 3.4)
	for n in m.npcs:
		var at := Vector2i(n.x, n.z)
		var big := int(DB.NPCS[n.id].get("size", 1))
		if not p.box().has_point(at): continue
		var fits := func(t: Vector2i) -> bool:
			for j in big: for i in big: if not seen.has(t + Vector2i(i, j)): return false
			return true
		if fits.call(at): continue
		for r in range(1, 9):
			var found := false
			for j in range(-r, r + 1): for i in range(-r, r + 1):
				if not found and maxi(absi(i), absi(j)) == r and fits.call(at + Vector2i(i, j)): n.x = at.x + i; n.z = at.y + j; found = true
			if found: break

# ---------------------------------------------------------------- things in other people's land
static func build_late(m: MapData) -> void:
	# The road north, if there is anything to the north.
	var z := AT.y - 1
	while z > AT.y - 10 and not _land(m, z): z -= 1
	if not _land(m, z): return
	for k in range(z + 1, AT.y + 1): for x in range(425, 436):
		if x in [429, 430, 431]: m.ground[m.idx(x, k)] = T.COBBLE
		elif m.g(x, k) == T.WATER: m.ground[m.idx(x, k)] = T.GRASS

static func _land(m: MapData, z: int) -> bool: return m.g(430, z) != T.WATER
