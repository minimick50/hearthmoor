class_name Ground
extends RefCounted
## Draws the land, one chunk at a time. Soft ground (grass, sand, ash...) blends its colours over several tiles. Paths and floors
## keep a crisp edge, and where a path runs diagonally its steps are filled in, so it looks laid and not pixelated.
## Everything that stands on the ground darkens the corners around it, which is what stops things from looking pasted on.

const T := MapData.T
## paint, second paint for large patches, texture layer, tiles covered by one repeat of the texture
const PAINT := {
	T.GRASS: ["#667c38", "#7d893f", 16, 2.0], T.DARKGRASS: ["#516a2e", "#617433", 16, 2.0], T.DIRT: ["#80673f", "#8d744a", 17, 2.0], T.PATH: ["#a3977f", "#978b74", 18, 2.0], T.SAND: ["#d0bc82", "#c5ae74", 19, 2.0],
	T.WOOD: ["#8a6238", "#7f5932", 21, 1.0], T.STONE: ["#928d84", "#858078", 22, 2.0], T.ASH: ["#67605a", "#57504a", 17, 2.0], T.CAVE: ["#5c524d", "#4e4542", 17, 2.0], T.ROCKY: ["#8f8371", "#7d7263", 17, 2.0], T.FARM: ["#70502f", "#654629", 17, 1.5],
	T.SNOW: ["#dfe9ef", "#cfdde8", 20, 2.0], T.WATER: ["#8f8258", "#7c7350", 19, 2.0], T.DOCK: ["#8f8258", "#7c7350", 19, 2.0], T.VOID: ["#0a090a", "#0a090a", 0, 1.0],
	T.COBBLE: ["#978f82", "#8a8276", 18, 2.0], T.MARBLE: ["#d6d1c6", "#c8c2b6", 22, 2.0], T.TILES: ["#ac7050", "#9c6448", 22, 1.0], T.CARPET: ["#8a2636", "#7c2230", 13, 1.0], T.BLUECARPET: ["#33488a", "#2c3f73", 13, 1.0],
	T.MUD: ["#5c4c34", "#4e402b", 17, 2.0], T.BOG: ["#525b36", "#454e2c", 16, 2.0], T.DESERT: ["#dcbd7e", "#cfae6e", 19, 2.0], T.DRYGRASS: ["#a8964a", "#988640", 16, 2.0], T.MOSS: ["#56733f", "#4a6536", 16, 2.0], T.GRAVEL: ["#857e72", "#787166", 17, 1.5],
	T.HEATH: ["#7b6a68", "#73586a", 16, 2.0], T.ICE: ["#c2dfeb", "#aed0e0", 20, 3.0], T.LAVA: ["#f07a2a", "#d8481a", 0, 1.0], T.SCORCHED: ["#443834", "#372d2a", 17, 2.0], T.DARKWOOD: ["#5a3f28", "#4f3622", 21, 1.0], T.SLATE: ["#626772", "#565b66", 22, 2.0],
	T.JUNGLE: ["#4a8636", "#3d742c", 16, 2.0], T.CLAY: ["#b67c50", "#a56e45", 17, 2.0]}
const TRACK := ["#93805a", "#87744f", 26, 2.0]    # the same path outside a town
const BLUR := 3
const AROUND: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]
const SIDE := MapData.CHUNK
const POOL := -0.4    # how far down the sides of a pool in a cave can be seen
const HEM := [0.07, 0.17, 0.25]    # where a carpet's hem stops, and where its thread starts and stops
const THREAD := Color("#d8a850")
const TREES := {"tree": 0.13, "hazel": 0.12, "oak": 0.17, "willow": 0.17, "maple": 0.13, "yew": 0.17, "elder": 0.13, "pine": 0.13, "palm": 0.05, "dead_tree": 0.05}

var map: MapData
var vw := MapData.W + 1
var indoors := PackedByteArray()
var _hard := PackedByteArray()
var _trees: Dictionary = {}
var _colour: Array = []
var _big := FastNoiseLite.new()
var _small := FastNoiseLite.new()

func _init(m: MapData) -> void:
	map = m
	_big.seed = 3; _big.frequency = 0.055
	_small.seed = 8; _small.frequency = 0.28
	_hard.resize(64)
	for t: int in MapData.HARD: _hard[t] = 1
	_colour.resize(64)
	for t: int in PAINT: _colour[t] = [Color(PAINT[t][0]), Color(PAINT[t][1])]
	_colour[63] = [Color(TRACK[0]), Color(TRACK[1])]
	indoors.resize(MapData.W * MapData.H)
	for r in map.roofs: for z in range(r.z, r.z + r.h): for x in range(r.x, r.x + r.w): indoors[map.idx(x, z)] = 1
	for q in map.zones: if q.kind == "up": for z in range(q.rect.position.y, q.rect.end.y): for x in range(q.rect.position.x, q.rect.end.x): indoors[map.idx(x, z)] = 1
	for o in map.objects: if TREES.has(o.id): _trees[Vector2i(o.x, o.z)] = TREES[o.id]

func _look(t: int, x: int, z: int) -> Array: return TRACK if t == T.PATH and not map.paved(x, z) else PAINT[t]

## Colour of one tile: big soft patches, plus a little variation from tile to tile.
func _paint(x: int, z: int, t: int) -> Color:
	var p: Array = _colour[63 if t == T.PATH and not map.paved(x, z) else t]
	var c := (p[0] as Color).lerp(p[1], clampf(_big.get_noise_2d(x, z) * 1.5 + 0.5, 0.0, 1.0))
	var s := _small.get_noise_2d(x, z) * 0.07
	return c.lightened(s) if s > 0.0 else c.darkened(-s)

## A picture of how high every corner of the surface is, for whatever grows on it.
func lie() -> ImageTexture:
	var wide := MapData.W + 1
	var deep := MapData.SURFACE_H + 1
	var im := Image.create_from_data(wide, deep, false, Image.FORMAT_RF, map.heights.slice(0, wide * deep).to_byte_array())
	im.convert(Image.FORMAT_RH)
	return ImageTexture.create_from_image(im)

## Water with no land close by. The sea bed is not drawn there.
func _deep(x: int, z: int) -> bool:
	for j in range(-2, 3): for i in range(-2, 3):
		if not map.inside(x + i, z + j): continue
		var t := map.g(x + i, z + j)
		if t != T.WATER and (z + j < MapData.SURFACE_H or not (t == T.VOID or _hard[t])): return false
	return true

## The land in a box, in coordinates that start at its corner. zone leaves out tiles that belong to another cave or floor.
func piece(box: Rect2i, zone := 0) -> ArrayMesh:
	var p := Piece.new(self, box, zone)
	for s in p.steps(): s.call()
	return p.mesh

## The same thing a little at a time, so that nothing stops for it while somebody is walking.
class Piece:
	var g: Ground
	var map: MapData
	var zone: int
	var mesh: ArrayMesh
	var bw: int; var bh: int; var ox: int; var oz: int; var tw: int; var th: int; var kw: int
	var paint := PackedColorArray(); var soft_t := PackedByteArray(); var any_soft := false
	var row := PackedColorArray(); var soft := PackedColorArray(); var dark := PackedFloat32Array(); var norm := PackedVector3Array()
	var v := PackedVector3Array(); var c := PackedColorArray(); var nm := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array()

	func _init(ground: Ground, box: Rect2i, z := 0) -> void:
		g = ground; map = g.map; zone = z
		bw = box.size.x; bh = box.size.y; ox = box.position.x; oz = box.position.y
		tw = bw + BLUR * 2; th = bh + BLUR * 2; kw = bw + 1

	func steps() -> Array[Callable]:
		var out: Array[Callable] = []
		if oz >= MapData.SURFACE_H: for d: Array in map.discs: if d[4] == zone and Rect2i(ox, oz, bw, bh).has_point(Vector2i(int(d[0]), int(d[1]))): out.append(_rim.bind(d))
		for k in range(0, th, 8): out.append(_paints.bind(k, mini(th, k + 8)))
		for k in range(0, th, 8): out.append(_along.bind(k, mini(th, k + 8)))
		for k in range(0, bh + 1, 6): out.append(_down.bind(k, mini(bh + 1, k + 6)))
		out.append(_corners)
		for k in range(0, bh, 6): out.append(_lay.bind(k, mini(bh, k + 6)))
		out.append(_finish)
		return out

	## Paint of every tile in the box and a margin round it.
	func _paints(from: int, to: int) -> void:
		if from == 0: paint.resize(tw * th); soft_t.resize(tw * th)
		for j in range(from, to):
			var z := oz + j - BLUR
			if z < 0 or z >= MapData.H: continue
			for i in tw:
				var x := ox + i - BLUR
				if x < 0 or x >= MapData.W: continue
				var t := map.ground[z * MapData.W + x]
				paint[j * tw + i] = g._paint(x, z, t)
				if not g._hard[t]: soft_t[j * tw + i] = 1; any_soft = true

	## Blended colours at the corners, in two passes: along the rows, then down the columns.
	func _along(from: int, to: int) -> void:
		if not any_soft: return
		if from == 0: row.resize(kw * th)
		for j in range(from, to): for i in kw:
			var r := 0.0; var gr := 0.0; var b := 0.0; var a := 0.0
			var k := j * tw + i
			for d in BLUR * 2:
				if soft_t[k + d]:
					var w := 1.0 - absf(d - BLUR + 0.5) / (BLUR + 0.5)
					var col := paint[k + d]
					r += col.r * w; gr += col.g * w; b += col.b * w; a += w
			row[j * kw + i] = Color(r, gr, b, a)

	func _down(from: int, to: int) -> void:
		if from == 0: soft.resize(kw * (bh + 1))
		if not any_soft: return
		for j in range(from, to): for i in kw:
			var sum := Color(0, 0, 0, 0)
			for d in BLUR * 2: sum += row[(j + d) * kw + i] * (1.0 - absf(d - BLUR + 0.5) / (BLUR + 0.5))
			soft[j * kw + i] = Color(sum.r / sum.a, sum.g / sum.a, sum.b / sum.a) if sum.a > 0.001 else Color("#6f8439")

	## Darkness round walls, trees and other solid things, and which way each corner faces.
	func _corners() -> void:
		dark.resize(kw * (bh + 1))
		for j in range(-1, bh + 1): for i in range(-1, bw + 1):
			var x := ox + i
			var z := oz + j
			if not map.inside(x, z): continue
			var n := z * MapData.W + x
			var w := map.walls[n]
			var solid := 0.03 if g.indoors[n] else (0.10 if map.blocked[n] and map.ground[n] != T.WATER else 0.0)
			if w == 0 and solid == 0.0: continue
			var nw := solid + (0.16 if w & (MapData.N | MapData.WW) else 0.0) + (0.05 if w & (MapData.S | MapData.E) else 0.0)
			var ne := solid + (0.16 if w & (MapData.N | MapData.E) else 0.0) + (0.05 if w & (MapData.S | MapData.WW) else 0.0)
			var sw := solid + (0.16 if w & (MapData.S | MapData.WW) else 0.0) + (0.05 if w & (MapData.N | MapData.E) else 0.0)
			var se := solid + (0.16 if w & (MapData.S | MapData.E) else 0.0) + (0.05 if w & (MapData.N | MapData.WW) else 0.0)
			for q: Array in [[i, j, nw], [i + 1, j, ne], [i, j + 1, sw], [i + 1, j + 1, se]]:
				if q[0] >= 0 and q[1] >= 0 and q[0] <= bw and q[1] <= bh: dark[q[1] * kw + q[0]] += q[2]
		if oz < MapData.SURFACE_H:
			for j in range(-2, bh + 2): for i in range(-2, bw + 2):
				var k: float = g._trees.get(Vector2i(ox + i, oz + j), 0.0)
				if k == 0.0: continue
				for b in range(-1, 3): for a in range(-1, 3):
					if i + a >= 0 and j + b >= 0 and i + a <= bw and j + b <= bh: dark[(j + b) * kw + i + a] += k * (1.0 if a in [0, 1] and b in [0, 1] else 0.5)
		norm.resize(kw * (bh + 1))
		var vw := g.vw
		for j in bh + 1: for i in kw:
			var x := ox + i
			var z := oz + j
			norm[j * kw + i] = Vector3(map.heights[z * vw + maxi(x - 1, 0)] - map.heights[z * vw + mini(x + 1, vw - 1)], 2.0, map.heights[maxi(z - 1, 0) * vw + x] - map.heights[mini(z + 1, MapData.H) * vw + x]).normalized()

	## Adds the corners of a tile (0 north-west, 1 north-east, 2 south-east, 3 south-west) and the triangles between them.
	func _tile(i: int, j: int, t: int, paint_of: int, list: Array) -> void:
		var x := ox + i
		var z := oz + j
		var p := g._look(t, x, z)
		var a := float(p[2]) * 8.0 / 255.0
		var wide := float(p[3])
		var from := v.size()
		for q: Vector2i in AROUND:
			var k: int = (j + q.y) * kw + i + q.x
			var col := paint[paint_of] if paint_of >= 0 else soft[k]
			var s := 1.0 - minf(0.55, dark[k])
			var y := map.heights[(z + q.y) * g.vw + x + q.x]
			v.append(Vector3(i + q.x, y, j + q.y)); nm.append(norm[k]); uv.append(Vector2(x + q.x, z + q.y) / wide); c.append(Color(col.r * s, col.g * s, col.b * s, a))
		for n: int in list: ix.append(from + n)

	## Whether the edge of the water runs through this tile. Those are drawn finer, so that a shore is a curve and not a row of points.
	func _shelves(x: int, z: int) -> bool:
		if x < 1 or z < 1 or x >= MapData.W - 1 or z >= MapData.H - 1: return false
		var t := map.g(x, z)
		if t == T.VOID or g._hard[t] or g.indoors[z * MapData.W + x] or (zone > 0 and map.zone_ids[z * MapData.W + x] != zone): return false
		var n := z * g.vw + x
		var h := map.heights
		var a := h[n]; var b := h[n + 1]; var d := h[n + g.vw]; var e := h[n + g.vw + 1]
		return minf(minf(a, b), minf(d, e)) < -0.12 and maxf(maxf(a, b), maxf(d, e)) > -0.50

	## How much each of four heights in a row counts for a point a third of the way, or two thirds, between the middle two.
	const THIRDS := [[0.0, 1.0, 0.0, 0.0], [-0.0740741, 0.7777778, 0.3333333, -0.0370370], [-0.0370370, 0.3333333, 0.7777778, -0.0740741], [0.0, 0.0, 1.0, 0.0]]
	func _shoal(i: int, j: int, t: int) -> bool:
		var x := ox + i
		var z := oz + j
		if not _shelves(x, z): return false
		var vw := g.vw
		var h := map.heights
		var y := PackedFloat32Array(); y.resize(16)
		var row := PackedFloat32Array(); row.resize(16)
		for b in 4:
			var n := (z - 1 + b) * vw + x - 1
			for q in 4: var w: Array = THIRDS[q]; row[b * 4 + q] = h[n] * w[0] + h[n + 1] * w[1] + h[n + 2] * w[2] + h[n + 3] * w[3]
		for b in 4:
			var w: Array = THIRDS[b]
			for q in 4: y[b * 4 + q] = row[q] * w[0] + row[4 + q] * w[1] + row[8 + q] * w[2] + row[12 + q] * w[3]
		# Next to a tile that's drawn plain, the side is straight, or there would be a crack.
		var c0 := z * vw + x
		if not _shelves(x, z - 1): y[1] = lerpf(h[c0], h[c0 + 1], 1.0 / 3.0); y[2] = lerpf(h[c0], h[c0 + 1], 2.0 / 3.0)
		if not _shelves(x, z + 1): y[13] = lerpf(h[c0 + vw], h[c0 + vw + 1], 1.0 / 3.0); y[14] = lerpf(h[c0 + vw], h[c0 + vw + 1], 2.0 / 3.0)
		if not _shelves(x - 1, z): y[4] = lerpf(h[c0], h[c0 + vw], 1.0 / 3.0); y[8] = lerpf(h[c0], h[c0 + vw], 2.0 / 3.0)
		if not _shelves(x + 1, z): y[7] = lerpf(h[c0 + 1], h[c0 + vw + 1], 1.0 / 3.0); y[11] = lerpf(h[c0 + 1], h[c0 + vw + 1], 2.0 / 3.0)
		var p := g._look(t, x, z)
		var a := float(p[2]) * 8.0 / 255.0
		var wide := float(p[3])
		var k := j * kw + i
		var cols: Array[Color] = []
		for m: int in [k, k + 1, k + kw, k + kw + 1]: var s := 1.0 - minf(0.55, dark[m]); cols.append(Color(soft[m].r * s, soft[m].g * s, soft[m].b * s))
		var from := v.size()
		for b in 4: for q in 4:
			var u := q / 3.0
			var o := b / 3.0
			var col := cols[0].lerp(cols[1], u).lerp(cols[2].lerp(cols[3], u), o)
			v.append(Vector3(i + u, y[b * 4 + q], j + o)); uv.append(Vector2(x + u, z + o) / wide); c.append(Color(col.r, col.g, col.b, a))
			nm.append(norm[k].lerp(norm[k + 1], u).lerp(norm[k + kw].lerp(norm[k + kw + 1], u), o).normalized())
		for b in 3: for q in 3:
			var n := b * 4 + q
			# Along the flatter diagonal, as with whole tiles.
			for m: int in ([0, 1, 5, 0, 5, 4] if absf(y[n] - y[n + 5]) <= absf(y[n + 1] - y[n + 4]) else [0, 1, 4, 1, 5, 4]): ix.append(from + n + m)
		return true

	## Four corners, clockwise as seen from the side that shows. shade is how dark the first two and the last two are.
	func _quad(at: Array, way: Vector3, col: Color, look: Array, shade := Vector2.ONE) -> void:
		var from := v.size()
		var a := float(look[2]) * 8.0 / 255.0
		for k in 4:
			var q: Vector3 = at[k]
			var s := shade.x if k < 2 else shade.y
			v.append(q); nm.append(way); c.append(Color(col.r * s, col.g * s, col.b * s, a))
			uv.append((Vector2(q.x + ox, q.z + oz) if way.y > 0.5 else Vector2(q.x + ox + q.z + oz, -q.y)) / float(look[3]))
		for n: int in [0, 1, 2, 0, 2, 3]: ix.append(from + n)

	## A carpet has a dark hem, and a line of thread a little way in from it. The tile is cut up where the thread runs.
	func _carpet(i: int, j: int, t: int, me: int) -> bool:
		var x := ox + i
		var z := oz + j
		var out := {}
		for d in Paths.STEPS: if _ends(x, z, d, t): out[d] = true
		if out.is_empty(): return false
		var xs := _cuts(out.keys().any(func(d: Vector2i) -> bool: return d.x < 0), out.keys().any(func(d: Vector2i) -> bool: return d.x > 0))
		var zs := _cuts(out.keys().any(func(d: Vector2i) -> bool: return d.y < 0), out.keys().any(func(d: Vector2i) -> bool: return d.y > 0))
		var look := g._look(t, x, z)
		var plain := paint[me]
		var y := map.heights[z * g.vw + x]
		for b in zs.size() - 1: for a in xs.size() - 1:
			var mid := Vector2(xs[a] + xs[a + 1], zs[b] + zs[b + 1]) / 2.0
			var near := 1.0
			for d: Vector2i in out: near = minf(near, maxf(0.0 if d.x == 0 else (mid.x if d.x < 0 else 1.0 - mid.x), 0.0 if d.y == 0 else (mid.y if d.y < 0 else 1.0 - mid.y)))
			var col := plain.darkened(0.42) if near < HEM[0] else (THREAD if near > HEM[1] and near < HEM[2] else plain)
			var s := 1.0 - minf(0.55, dark[j * kw + i])
			_quad([Vector3(i + xs[a], y, j + zs[b]), Vector3(i + xs[a + 1], y, j + zs[b]), Vector3(i + xs[a + 1], y, j + zs[b + 1]), Vector3(i + xs[a], y, j + zs[b + 1])], Vector3.UP, col, look, Vector2(s, s))
		return true

	func _cuts(low: bool, high: bool) -> Array:
		var l: Array = [0.0]
		if low: l.append_array(HEM)
		if high: l.append_array([1.0 - HEM[2], 1.0 - HEM[1], 1.0 - HEM[0]])
		return l + [1.0]

	## Whether a carpet stops on this side. One that goes right up to a wall has its hem under the skirting board.
	func _ends(x: int, z: int, d: Vector2i, t: int) -> bool:
		if not map.inside(x + d.x, z + d.y): return false
		var o := map.g(x + d.x, z + d.y)
		if o == t or o == T.VOID: return false
		if d.x != 0 and d.y != 0: return map.g(x + d.x, z) == t and map.g(x, z + d.y) == t
		return not map.walls[map.idx(x, z)] & {Vector2i(0, -1): MapData.N, Vector2i(0, 1): MapData.S, Vector2i(1, 0): MapData.E, Vector2i(-1, 0): MapData.WW}[d]

	## A pool in a laid floor has sides, and a kerb of the same stone. A wooden floor just ends in a beam.
	func _kerb(i: int, j: int, d: Vector2i) -> void:
		var x := ox + i + d.x
		var z := oz + j + d.y
		var t := map.g(x, z)
		var wood := t in [T.WOOD, T.DARKWOOD]
		var wide := 0.12 if wood else 0.24
		var top := 0.04 if wood else 0.09
		var along := Vector2i(absi(d.y), absi(d.x))
		var look := g._look(t, x, z)
		var col := g._paint(x, z, t)
		col = col.darkened(0.25) if wood else col.lightened(0.10)
		# From one end to the other. A corner of the pool belongs to the kerbs on the north and south.
		var a := Vector2(maxi(d.x, 0), maxi(d.y, 0))
		var b := a + Vector2(along)
		if d.x == 0:
			if _laid(ox + i - 1, oz + j) and _laid(x - 1, z): a.x -= wide
			if _laid(ox + i + 1, oz + j) and _laid(x + 1, z): b.x += wide
		var o := Vector2(i, j)
		a += o; b += o
		var back := Vector2(d) * wide
		var way := Vector3(-d.x, 0, -d.y)
		var up := func(p: Vector2, y: float) -> Vector3: return Vector3(p.x, y, p.y)
		var turn := d in [Vector2i(0, -1), Vector2i(1, 0)]
		var l := b if turn else a
		var r := a if turn else b
		# The top, the side over the floor, and the side that goes down into the water.
		_quad([up.call(l + back, top), up.call(l, top), up.call(r, top), up.call(r + back, top)], Vector3.UP, col, look)
		_quad([up.call(l + back, top), up.call(r + back, top), up.call(r + back, 0.0), up.call(l + back, 0.0)], -way, col, look, Vector2(0.9, 0.7))
		_quad([up.call(r, top), up.call(l, top), up.call(l, POOL), up.call(r, POOL)], way, col, look, Vector2(0.8, 0.3))

	func _paving(t: int, x: int, z: int) -> bool: return t == T.PATH or t == T.COBBLE or (t in [T.STONE, T.SLATE, T.MARBLE, T.TILES] and map.inside(x, z) and not g.indoors[map.idx(x, z)])

	## A track that stops, or turns, has no square corners: the outermost bit of the tile is left to the grass.
	func _round_off(i: int, j: int, x: int, z: int, me: int) -> bool:
		if map.paved(x, z): return false
		for d: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)]:
			var a := map.g(x + d.x, z)
			var b := map.g(x, z + d.y)
			if not map.inside(x + d.x, z + d.y) or g._hard[a] or g._hard[b] or a == T.WATER or b == T.WATER or g._hard[map.g(x + d.x, z + d.y)]: continue
			# On a slant the steps are filled in already.
			if map.g(x - d.x, z + d.y) in [T.PATH, T.COBBLE] or map.g(x + d.x, z - d.y) in [T.PATH, T.COBBLE] or g.indoors[map.idx(x + d.x, z)] or g.indoors[map.idx(x, z + d.y)]: continue
			var cut: Array = {Vector2i(-1, -1): [0, 1, 3, 1, 2, 3], Vector2i(1, -1): [0, 1, 2, 0, 2, 3], Vector2i(1, 1): [1, 2, 3, 0, 1, 3], Vector2i(-1, 1): [0, 2, 3, 0, 1, 2]}[d]
			_tile(i, j, a, -1, cut.slice(0, 3))
			_tile(i, j, T.PATH, me, cut.slice(3))
			return true
		return false

	func _laid(x: int, z: int) -> bool: return map.inside(x, z) and g._hard[map.g(x, z)] == 1 and map.g(x, z) != T.VOID

	## The edge of a round floor, which goes on under the wall instead of stopping at the last whole square.
	func _rim(d: Array) -> void:
		var look := g._look(d[3], int(d[0]), int(d[1]))
		var col := g._paint(int(d[0]), int(d[1]), d[3])
		for k in 48:
			var a := Vector2.from_angle(k * TAU / 48.0)
			var b := Vector2.from_angle((k + 1) * TAU / 48.0)
			if minf(absf(a.y), absf(b.y)) * d[2] < d[5]: continue
			var o := Vector2(d[0] - ox, d[1] - oz)
			var q := [o + a * d[2], o + b * d[2], o + b * (d[2] - 1.8), o + a * (d[2] - 1.8)]
			_quad(q.map(func(p: Vector2) -> Vector3: return Vector3(p.x, -0.03, p.y)), Vector3.UP, col, look, Vector2(0.62, 0.95))

	func _lay(top: int, bottom: int) -> void:
		var vw := g.vw
		for j in range(top, bottom): for i in bw:
			var x := ox + i
			var z := oz + j
			if not map.inside(x, z): continue
			var t := map.g(x, z)
			if zone > 0 and map.zone_ids[z * MapData.W + x] != zone: continue
			if t == T.WATER and z >= MapData.SURFACE_H: for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: if _laid(x + d.x, z + d.y): _kerb(i, j, d)
			if t == T.VOID or (t == T.WATER and g._deep(x, z)): continue
			var hard := g._hard[t] == 1
			var me := (j + BLUR) * tw + i + BLUR
			if (t == T.CARPET or t == T.BLUECARPET) and _carpet(i, j, t, me): continue
			if not hard and not g.indoors[map.idx(x, z)]:
				# Paving on two sides that meet: the corner between them is paved as well.
				var n := map.g(x, z - 1); var s := map.g(x, z + 1); var w := map.g(x - 1, z); var e := map.g(x + 1, z)
				var pn := _paving(n, x, z - 1); var ps := _paving(s, x, z + 1); var pw := _paving(w, x - 1, z); var pe := _paving(e, x + 1, z)
				if pn != ps and pw != pe:
					var from := me - tw if pn else me + tw
					var cut: Array = ([0, 1, 3, 1, 2, 3] if pw else [0, 1, 2, 0, 2, 3]) if pn else ([0, 2, 3, 0, 1, 2] if pw else [1, 2, 3, 0, 1, 3])
					_tile(i, j, n if pn else s, from, cut.slice(0, 3))
					_tile(i, j, t, -1, cut.slice(3))
					continue
			if t == T.PATH and _round_off(i, j, x, z, me): continue
			if not hard and _shoal(i, j, t): continue
			# Split along the flatter diagonal, so slopes do not look like saw teeth.
			var flat := absf(map.heights[z * vw + x] - map.heights[(z + 1) * vw + x + 1]) <= absf(map.heights[z * vw + x + 1] - map.heights[(z + 1) * vw + x])
			_tile(i, j, t, me if hard else -1, [0, 1, 2, 0, 2, 3] if flat else [0, 1, 3, 1, 2, 3])

	func _finish() -> void:
		if v.is_empty(): return
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_COLOR] = c; arr[Mesh.ARRAY_NORMAL] = nm; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = ix
		mesh = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mesh.surface_set_material(0, Models.base_material())

## Water that has a colour of its own, as a small picture: a quarter of the size of the map, and see-through wherever the water is only water.
func tints(caves := false) -> ImageTexture:
	const K := 4
	var top := MapData.SURFACE_H if caves else 0
	var tall := MapData.H - MapData.SURFACE_H if caves else MapData.SURFACE_H
	var im := Image.create_empty(MapData.W / K, tall / K, false, Image.FORMAT_RGBA8)
	for t: Array in map.water_tints:
		var at := Vector2(t[0], t[1] - top) / K
		var r: float = t[2] / K
		var col := Color(t[3])
		for z in range(maxi(0, int(at.y - r)), mini(tall / K, int(at.y + r) + 2)): for x in range(maxi(0, int(at.x - r)), mini(MapData.W / K, int(at.x + r) + 2)):
			var a := smoothstep(1.0, 0.72, Vector2(x + 0.5, z + 0.5).distance_to(at) / r)
			var was := im.get_pixel(x, z)
			if a > was.a: im.set_pixel(x, z, Color(col.r * a, col.g * a, col.b * a, a))
	return ImageTexture.create_from_image(im)

## Two small pictures for the water shader: how much land there is close to each point, and further round it.
## The same for the caves, which are on the southern half of the map.
func shore(caves := false) -> Array[ImageTexture]:
	var tall := MapData.H - MapData.SURFACE_H if caves else MapData.SURFACE_H
	var kept: Array = map.shores[1 if caves else 0]
	return [ImageTexture.create_from_image(Image.create_from_data(MapData.W * 2, tall * 2, false, Image.FORMAT_L8, kept[0])), ImageTexture.create_from_image(Image.create_from_data(MapData.W, tall, false, Image.FORMAT_L8, kept[1]))]

## What those pictures are made from. It takes a while, so it's done with the rest of the map and kept with it.
static func coast(map: MapData, caves: bool) -> Array:
	var tall := MapData.H - MapData.SURFACE_H if caves else MapData.SURFACE_H
	var bytes := map.dry.slice(MapData.W * MapData.SURFACE_H) if caves else map.dry.slice(0, MapData.W * MapData.SURFACE_H)
	var im := Image.create_from_data(MapData.W, tall, false, Image.FORMAT_L8, bytes)
	var wide: Image = im.duplicate()
	wide.resize(MapData.W / 4, tall / 4, Image.INTERPOLATE_BILINEAR)
	wide.resize(MapData.W, tall, Image.INTERPOLATE_CUBIC)
	im.resize(MapData.W * 2, tall * 2, Image.INTERPOLATE_CUBIC)
	return [im.get_data(), wide.get_data()]
