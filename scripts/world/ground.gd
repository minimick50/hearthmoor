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

## Water with no land close by. The sea bed is not drawn there.
func _deep(x: int, z: int) -> bool:
	for j in range(-2, 3): for i in range(-2, 3):
		if map.inside(x + i, z + j) and z + j < MapData.SURFACE_H and map.g(x + i, z + j) != T.WATER: return false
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
			v.append(Vector3(i + q.x, map.heights[(z + q.y) * g.vw + x + q.x], j + q.y)); nm.append(norm[k]); uv.append(Vector2(x + q.x, z + q.y) / wide); c.append(Color(col.r * s, col.g * s, col.b * s, a))
		for n: int in list: ix.append(from + n)

	func _lay(top: int, bottom: int) -> void:
		var vw := g.vw
		for j in range(top, bottom): for i in bw:
			var x := ox + i
			var z := oz + j
			if not map.inside(x, z): continue
			var t := map.g(x, z)
			if t == T.VOID or (t == T.WATER and g._deep(x, z)): continue
			if zone > 0 and map.zone_ids[z * MapData.W + x] != zone: continue
			var hard := g._hard[t] == 1
			var me := (j + BLUR) * tw + i + BLUR
			if not hard and not g.indoors[map.idx(x, z)]:
				# A path on two sides that meet: the corner between them belongs to the path.
				var n := map.g(x, z - 1); var s := map.g(x, z + 1); var w := map.g(x - 1, z); var e := map.g(x + 1, z)
				var pn := n in [T.PATH, T.COBBLE]; var ps := s in [T.PATH, T.COBBLE]; var pw := w in [T.PATH, T.COBBLE]; var pe := e in [T.PATH, T.COBBLE]
				if pn != ps and pw != pe:
					var from := me - tw if pn else me + tw
					var cut: Array = ([0, 1, 3, 1, 2, 3] if pw else [0, 1, 2, 0, 2, 3]) if pn else ([0, 2, 3, 0, 1, 2] if pw else [1, 2, 3, 0, 1, 3])
					_tile(i, j, n if pn else s, from, cut.slice(0, 3))
					_tile(i, j, t, -1, cut.slice(3))
					continue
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
	var bytes := map.dry.slice(MapData.W * MapData.SURFACE_H) if caves else map.dry.slice(0, MapData.W * MapData.SURFACE_H)
	var im := Image.create_from_data(MapData.W, tall, false, Image.FORMAT_L8, bytes)
	var wide: Image = im.duplicate()
	wide.resize(MapData.W / 4, tall / 4, Image.INTERPOLATE_BILINEAR)
	wide.resize(MapData.W, tall, Image.INTERPOLATE_CUBIC)
	im.resize(MapData.W * 2, tall * 2, Image.INTERPOLATE_CUBIC)
	return [ImageTexture.create_from_image(im), ImageTexture.create_from_image(wide)]
