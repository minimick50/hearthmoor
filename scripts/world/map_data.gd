class_name MapData
extends RefCounted
## Describes the world: ground types, heights, walls, buildings, scenery, objects and monsters.
## Change build() to redesign the world. North is towards z = 0.

enum T { WATER, GRASS, DARKGRASS, DIRT, PATH, SAND, WOOD, STONE, ASH, CAVE, VOID, ROCKY, FARM, DOCK, SNOW, COBBLE, MARBLE, TILES, CARPET, BLUECARPET, MUD, BOG, DESERT, DRYGRASS, MOSS, GRAVEL, HEATH, ICE, LAVA, SCORCHED, DARKWOOD, SLATE, JUNGLE, CLAY }
const COLORS := {T.WATER: "#3b6ea5", T.GRASS: "#5c7f32", T.DARKGRASS: "#476a2b", T.DIRT: "#77603c", T.PATH: "#93815c", T.SAND: "#c9b57c", T.WOOD: "#7d5a35",
	T.STONE: "#837f78", T.ASH: "#5c564e", T.CAVE: "#453d3a", T.VOID: "#0a090a", T.ROCKY: "#7a7060", T.FARM: "#6b4b2c", T.DOCK: "#3b6ea5", T.SNOW: "#dbe6ec",
	T.COBBLE: "#8d877c", T.MARBLE: "#c9c5bb", T.TILES: "#a0684a", T.CARPET: "#7c2230", T.BLUECARPET: "#2c3f73", T.MUD: "#54452f", T.BOG: "#4a5230", T.DESERT: "#d9b878", T.DRYGRASS: "#a3913f",
	T.MOSS: "#4f6b3a", T.GRAVEL: "#7d776c", T.HEATH: "#7d6676", T.ICE: "#b8d8e6", T.LAVA: "#e2601c", T.SCORCHED: "#3a302c", T.DARKWOOD: "#4f3622", T.SLATE: "#565b66", T.JUNGLE: "#3f7a2f", T.CLAY: "#b0764a"}
## Ground with crisp edges. Everything else blends into its neighbours.
const HARD := [T.WOOD, T.STONE, T.PATH, T.FARM, T.VOID, T.COBBLE, T.MARBLE, T.TILES, T.CARPET, T.BLUECARPET, T.DARKWOOD, T.SLATE, T.LAVA]
## Floors inside buildings. Paths never cover them.
const FLOORS := [T.WOOD, T.STONE, T.DARKWOOD, T.CARPET, T.BLUECARPET, T.MARBLE, T.TILES, T.SLATE]
## Ground nobody can walk on.
const NO_WALK := [T.WATER, T.VOID, T.LAVA]
## Random trees and bushes stay off these.
const KEEP_CLEAR := [T.PATH, T.WATER, T.FARM, T.COBBLE, T.DOCK, T.LAVA, T.MARBLE, T.TILES, T.VOID]
## Ground that is always level.
const LEVEL := [T.WATER, T.WOOD, T.STONE, T.CAVE, T.VOID, T.FARM, T.COBBLE, T.MARBLE, T.TILES, T.CARPET, T.BLUECARPET, T.DARKWOOD, T.SLATE, T.LAVA]

const W := 512
const H := 896
## Rows from here on hold the caves and the upper floors of buildings. The first cave starts where the old map had row 128.
const SURFACE_H := 448
const N := 1
const E := 2
const S := 4
const WW := 8
## Height of one storey of a building.
const STOREY := 2.4
const CHUNK := 16
const SAVED := "res://data/world.bin"
## The drawn map, four pixels to a tile. It is a PNG picture under another name, so that it is exported as it is.
const PICTURE := "res://data/world_map.bin"

var ground := PackedByteArray()
## 0 where there's water or a jetty over it, 255 everywhere else: what the water shader is told about the land.
var dry := PackedByteArray()
## Pictures of how much land there is close to each point, for the water: see Ground.shore.
var shores: Array = []
var blocked := PackedByteArray()
var walls := PackedByteArray()
var flat := PackedByteArray()
var heights := PackedFloat32Array()
## Tiles that already hold an object.
var taken := PackedByteArray()
var decor: Dictionary = {}
var roofs: Array[Dictionary] = []
var objects: Array[Dictionary] = []
var npcs: Array[Dictionary] = []
var labels: Array[Array] = []
## Symbols for the maps: [kind, x, z]. Worked out from the objects and people. Packs can add more.
var icons: Array[Array] = []
## Named places: {rect, name, track, climate}. The smallest one that fits is used.
var areas: Array[Dictionary] = []
## Caves and upper floors: {rect, off, kind ("cave" or "up"), base, level, name, track, climate, exit}.
var zones: Array[Dictionary] = []
var zone_ids := PackedByteArray()
## Every plot by name: [x, z, width, height].
var plots: Dictionary = {}
## Rocks and icebergs that boats steer round: x, z, radius.
var sea_rocks: Array[Array] = []
## Planks that are not down at the water: how high they are at their west and east ends, by tile.
var decks := {}
## Corners of the ground that stay level however close the water is, for places that are built over it.
var firm := {}
## Hills: x, z, radius x, radius z, height.
var hills: Array[Array] = []
## Coloured water: x, z, radius, colour.
var water_tints: Array[Array] = []
## Round floors: the middle, radius, kind of floor, number of the cave, and how much of the middle has no edge. The squares stop short of a round wall, and this fills in what's left.
var discs: Array[Array] = []
var rng := RandomNumberGenerator.new()
## What lies about on cave floors.
const LITTER := ["pebbles", "pebbles", "bone_bits", "cave_mushrooms", "pebbles", "twig"]
## Places where the paths are paved with stone.
const PAVED: Array[Rect2i] = [Rect2i(44, 44, 39, 38), Rect2i(66, 103, 9, 8), Rect2i(64, 39, 14, 6)]
func paved(x: int, z: int) -> bool:
	for p in PAVED: if p.has_point(Vector2i(x, z)): return true
	return false
## Changes to the ground outside this rectangle are ignored.
var clip := Rect2i(0, 0, W, H)
## Areas kept clear of random trees: x, z, width, height.
var reserved: Array[Rect2i] = [Rect2i(97, 52, 20, 19), Rect2i(94, 84, 18, 18), Rect2i(43, 103, 10, 10), Rect2i(35, 37, 9, 9), Rect2i(77, 97, 9, 9), Rect2i(91, 69, 9, 9), Rect2i(111, 65, 9, 9), Rect2i(73, 19, 9, 9), Rect2i(25, 75, 9, 9), Rect2i(95, 99, 9, 9), Rect2i(41, 20, 9, 9), Rect2i(82, 76, 14, 5), Rect2i(50, 7, 25, 17), Rect2i(48, 33, 12, 10), Rect2i(63, 28, 16, 19), Rect2i(37, 66, 8, 9), Rect2i(56, 104, 14, 8)]
## Worked out by finish(): where you can step from each tile, connected areas, and scenery sorted into chunks.
var steps := PackedByteArray()
var area_ids := PackedInt32Array()
var sea_steps := PackedByteArray()
var sea_areas := PackedInt32Array()
var chunks: Dictionary = {}
var _shelves: Array[Array] = []

## The old map's caves started at row 128. This turns those coordinates into new ones.
static func deep(x: int, z: int) -> Vector2i: return Vector2i(x, z + SURFACE_H - 128)

func idx(x: int, z: int) -> int: return z * W + x
func inside(x: int, z: int) -> bool: return x >= 0 and z >= 0 and x < W and z < H
func g(x: int, z: int) -> int: return ground[z * W + x] if inside(x, z) else T.VOID

func rect(x: int, z: int, w: int, h: int, t: int) -> void:
	for j in range(z, z + h): for i in range(x, x + w): if inside(i, j) and clip.has_point(Vector2i(i, j)): ground[idx(i, j)] = t

func dock(x: int, z: int, rot := -1) -> void:
	ground[idx(x, z)] = T.DOCK
	put("dock", x + 0.5, z + 0.5, rot if rot >= 0 else (90 if z > 105 else 0), 1, 0.0)

func block(x: int, z: int, w: int, h: int) -> void: for j in h: for i in w: blocked[idx(x + i, z + j)] = 1

func blob(cx: float, cz: float, rx: float, rz: float, t: int, rough := 0.15, only := -1, power := 2.0) -> void:
	for j in range(int(cz - rz - 2), int(cz + rz + 3)):
		for i in range(int(cx - rx - 2), int(cx + rx + 3)):
			if not inside(i, j) or not clip.has_point(Vector2i(i, j)): continue
			var d := pow(absf(i + 0.5 - cx) / rx, power) + pow(absf(j + 0.5 - cz) / rz, power)
			if d < 1.0 + rng.randf_range(-rough, rough) and (only < 0 or g(i, j) == only): ground[idx(i, j)] = t

func path(pts: Array, w: int, t: int) -> void:
	for k in range(pts.size() - 1):
		var a := Vector2(pts[k][0], pts[k][1])
		var b := Vector2(pts[k + 1][0], pts[k + 1][1])
		var n := int(a.distance_to(b) * 2.0) + 1
		for s in n + 1:
			var p := a.lerp(b, float(s) / n)
			for j in w: for i in w:
				var x := int(p.x) + i - w / 2
				var z := int(p.y) + j - w / 2
				if inside(x, z) and clip.has_point(Vector2i(x, z)) and (t == T.WATER or g(x, z) != T.WATER) and not g(x, z) in FLOORS: ground[idx(x, z)] = t

func put(model: String, x: float, z: float, rot := 0.0, scale := 1.0, y := 0.0, block := false) -> void:
	if not decor.has(model): decor[model] = []
	decor[model].append([x, z, rot, scale, y])
	if block: blocked[idx(int(x), int(z))] = 1

func obj(id: String, x: int, z: int, rot := 0, extra := {}) -> void:
	var o := {"id": id, "x": x, "z": z, "rot": rot}
	o.merge(extra)
	objects.append(o)
	if inside(x, z): taken[idx(x, z)] = 1

func npc(id: String, x: int, z: int, wander := 4) -> void: npcs.append({"id": id, "x": x, "z": z, "wander": wander})

func wall(x: int, z: int, side: int) -> void:
	var d := {N: [0, -1, S], E: [1, 0, WW], S: [0, 1, N], WW: [-1, 0, E]}[side] as Array
	walls[idx(x, z)] |= side
	if inside(x + d[0], z + d[1]): walls[idx(x + d[0], z + d[1])] |= d[2]

func wall_piece(model: String, x: int, z: int, side: int, y := 0.0) -> void:
	match side:
		S: put(model, x + 0.5, z + 1.0, 0, 1, y)
		N: put(model, x + 0.5, z, 180, 1, y)
		E: put(model, x + 1.0, z + 0.5, 90, 1, y)
		WW: put(model, x, z + 0.5, -90, 1, y)

## A building with walls, windows, doorways and a roof. doors: [[x, z, side], ...]
func building(x: int, z: int, w: int, h: int, doors: Array, style := "wall", floor_t := T.WOOD, roof := "#8a3b2e", roof_kind := "gable") -> Building:
	rect(x, z, w, h, floor_t)
	for j in range(z - 1, z + h + 1): for i in range(x - 1, x + w + 1): flat[idx(i, j)] = 1
	shell(x, z, w, h, doors)
	if roof_kind == "flat": battlements(x, z, w, h, STOREY)
	var b := Building.new()
	b.m = self
	b.rect = Rect2i(x, z, w, h)
	b.style = style
	b.roof = {"x": x, "z": z, "w": w, "h": h, "color": roof, "kind": roof_kind, "storeys": 1, "floors": [], "style": style, "doors": doors}
	roofs.append(b.roof)
	return b

func battlements(x: int, z: int, w: int, h: int, y: float) -> void:
	for i in w:
		wall_piece("battlement", x + i, z, N, y)
		wall_piece("battlement", x + i, z + h - 1, S, y)
	for j in h:
		wall_piece("battlement", x, z + j, WW, y)
		wall_piece("battlement", x + w - 1, z + j, E, y)

## Marks the outer walls of one storey.
func shell(x: int, z: int, w: int, h: int, doors: Array) -> void:
	# houses.gd draws the walls. This only marks where you cannot walk.
	var edge := func(i: int, j: int, side: int) -> void:
		for d: Array in doors: if d[0] == i and d[1] == j and d[2] == side: return
		wall(i, j, side)
	for i in w:
		edge.call(x + i, z, N)
		edge.call(x + i, z + h - 1, S)
	for j in h:
		edge.call(x, z + j, WW)
		edge.call(x + w - 1, z + j, E)

func fence(x: int, z: int, w: int, h: int, gates: Array, model := "fence") -> void:
	for i in w: for e: Array in [[x + i, z, N], [x + i, z + h - 1, S]]:
		if not [e[0], e[1]] in gates:
			wall(e[0], e[1], e[2]); wall_piece(model, e[0], e[1], e[2])
	for j in h: for e: Array in [[x, z + j, WW], [x + w - 1, z + j, E]]:
		if not [e[0], e[1]] in gates:
			wall(e[0], e[1], e[2]); wall_piece(model, e[0], e[1], e[2])

func scatter(id: String, x: int, z: int, w: int, h: int, n: int, gap := 2, on := [T.GRASS, T.DARKGRASS, T.DIRT, T.ASH]) -> void:
	var tries := 0
	while n > 0 and tries < 900:
		tries += 1
		var i := x + rng.randi_range(0, w - 1)
		var j := z + rng.randi_range(0, h - 1)
		if not g(i, j) in on or used(i, j, gap): continue
		obj(id, i, j, rng.randi_range(0, 3))
		n -= 1

func used(x: int, z: int, gap: int) -> bool:
	for r: Rect2i in reserved: if r.has_point(Vector2i(x, z)): return true
	for j in range(z - gap + 1, z + gap): for i in range(x - gap + 1, x + gap): if inside(i, j) and taken[idx(i, j)]: return true
	for j in range(z - 1, z + 2): for i in range(x - 1, x + 2):
		if not inside(i, j) or blocked[idx(i, j)] or flat[idx(i, j)] or g(i, j) in KEEP_CLEAR: return true
	return false

## Builds the whole world. Takes a few seconds, so the result is kept in data/world.bin.
func build() -> void:
	rng.seed = 20260
	for a: PackedByteArray in [ground, blocked, walls, flat, taken, zone_ids]: a.resize(W * H)
	ground.fill(T.WATER)
	rect(0, SURFACE_H, W, H - SURFACE_H, T.VOID)
	_shelves = [[Rect2i(130, SURFACE_H + 1, W - 131, 54), 130, SURFACE_H + 1, 0], [Rect2i(1, SURFACE_H + 56, W - 2, H - SURFACE_H - 57), 1, SURFACE_H + 56, 0]]
	_terrain()
	_town()
	_farm()
	_docks()
	_yard()
	_wilds()
	_forest()
	_goblin_camp()
	_mine()
	_north()
	_east()
	_altars()
	_dress_town()
	_scenery()
	_islands()
	_sea()
	_crabs()
	_dungeon()
	Packs.load_all()
	for p in Packs.all: p.build(self)
	for p in Packs.all: p.build_late(self)
	var luck := rng.state
	for p in Packs.all: p.build_last(self)
	rng.state = luck
	_coast()
	_level_out()
	_heights()
	_finish()
	_settle()
	_sort_decor()

## A piece of the map with its own coordinates.
func plot(name: String, x: int, z: int, w: int, h: int) -> Plot:
	var p := Plot.new()
	p.m = self
	p.x0 = x
	p.z0 = z
	p.w = w
	p.h = h
	p.rng.seed = hash(name)
	plots[name] = [x, z, w, h]
	return p

## Finds room below the surface rows for a cave or an upper floor.
func allot(w: int, h: int) -> Rect2i:
	for s: Array in _shelves:
		var r: Rect2i = s[0]
		if w + 2 > r.size.x or h + 2 > r.size.y: continue
		if int(s[1]) + w + 2 > r.end.x:
			s[1] = r.position.x
			s[2] = int(s[2]) + int(s[3])
			s[3] = 0
		if int(s[2]) + h + 2 > r.end.y: continue
		var out := Rect2i(int(s[1]) + 1, int(s[2]) + 1, w, h)
		s[1] = int(s[1]) + w + 2
		s[3] = maxi(int(s[3]), h + 2)
		return out
	push_error("No room left for a cave or floor of %d by %d. Make MapData.H larger." % [w, h])
	return Rect2i(1, SURFACE_H + 1, w, h)

func _add_zone(z: Dictionary) -> int:
	zones.append(z)
	var id := zones.size()
	var r: Rect2i = z.rect
	for j in range(r.position.y - 1, r.end.y + 1): for i in range(r.position.x - 1, r.end.x + 1): if inside(i, j): zone_ids[idx(i, j)] = id
	return id

## A new cave or other closed place under the ground, filled with solid rock. Dig it out with rect, blob and path.
func cave(name: String, w: int, h: int, track := "depths", climate := "cave") -> Plot:
	var r := allot(w, h)
	var p := plot(name, r.position.x, r.position.y, w, h)
	p.zone = _add_zone({"rect": r, "off": Vector3.ZERO, "kind": "cave", "base": Rect2i(), "level": 0, "name": name, "track": track, "climate": climate})
	return p

func zone_at(t: Vector2i) -> Dictionary:
	if t.y < SURFACE_H or not inside(t.x, t.y): return {}
	var id := zone_ids[idx(t.x, t.y)]
	return zones[id - 1] if id > 0 else {}

## How far a tile's place in the world is from its place on the map. Only upper floors are moved.
func lift(t: Vector2i) -> Vector3:
	if t.y < SURFACE_H: return Vector3.ZERO
	var z := zone_at(t)
	return z.off if not z.is_empty() else Vector3.ZERO

## Where a point on the map is in the 3D world.
func world_pos(x: float, z: float) -> Vector3: return Vector3(x, height(x, z), z) + lift(Vector2i(int(x), int(z)))

## The tile on the surface that is under (or is) this tile.
func below(t: Vector2i) -> Vector2i:
	var l := lift(t)
	return t + Vector2i(int(l.x), int(l.z))

func _terrain() -> void:
	blob(63, 62, 58, 56, T.SAND, 0.10, -1, 5.0)
	blob(63, 62, 55, 53, T.GRASS, 0.08, -1, 5.0)
	blob(71, 121, 21, 13, T.SAND, 0.04)
	blob(71, 121, 18, 11, T.WATER, 0.04)
	blob(24, 62, 26, 34, T.DARKGRASS, 0.2, T.GRASS)
	blob(62, 14, 34, 12, T.ASH, 0.2, T.GRASS)
	blob(105, 26, 16, 18, T.ROCKY, 0.2, T.GRASS)
	path([[84, 122], [100, 122], [128, 122]], 9, T.WATER)
	for z in range(118, SURFACE_H): for x in range(36, 100): if g(x, z) == T.SAND: ground[idx(x, z)] = T.WATER
	path([[84, 0], [83, 14], [88, 26], [86, 40], [88, 52], [86, 66], [90, 82], [87, 98], [90, 118]], 5, T.WATER)
	blob(26, 97, 8, 5.5, T.WATER, 0.1)
	path([[63, 64], [63, 82], [66, 100], [70, 110]], 3, T.PATH)
	path([[63, 62], [80, 62], [100, 62]], 3, T.PATH)
	path([[63, 62], [46, 62], [30, 64], [22, 60]], 3, T.PATH)
	path([[63, 62], [63, 44], [60, 28], [62, 16]], 3, T.PATH)
	path([[60, 34], [44, 30], [28, 26]], 2, T.DIRT)
	path([[80, 62], [80, 36], [86, 33], [96, 30]], 2, T.DIRT)
	path([[100, 62], [104, 78], [104, 92]], 2, T.DIRT)
	path([[63, 82], [52, 86]], 2, T.DIRT)
	path([[40, 62], [34, 76], [30, 88]], 2, T.DIRT)
	for z in range(61, 64): for x in range(80, 94): if g(x, z) == T.WATER: dock(x, z)
	for z in range(33, 35): for x in range(80, 96): if g(x, z) == T.WATER: dock(x, z)
	labels.append_array([["Hearthmoor", 63, 60], ["Greyoak Forest", 22, 58], ["Snib Camp", 24, 22], ["Ironback Mine", 105, 24], ["The Ashfields", 62, 12], ["Saltwhistle Docks", 70, 112], ["Millbrook Farm", 48, 92], ["Fenn's Course", 104, 60], ["Bandit Hollow", 104, 92], ["Willow Pond", 26, 97], ["Timber Yard", 52, 40], ["Your House", 73, 36], ["Sable's Camp", 41, 72]])
	areas.append({"rect": Rect2i(0, 0, 128, 128), "name": "Hearthmoor Isle", "track": "wilds", "climate": "mild"})
	areas.append({"rect": Rect2i(40, 40, 46, 80), "name": "", "track": "town", "climate": "mild"})
	for a: Array in [["Hearthmoor", 44, 44, 38, 38], ["Greyoak Forest", 8, 32, 34, 58, "wood"], ["Snib Camp", 14, 12, 22, 22], ["Ironback Mine", 94, 10, 30, 30], ["The Ashfields", 34, 4, 50, 24, "ash"], ["Saltwhistle Docks", 55, 102, 31, 24], ["Millbrook Farm", 36, 82, 43, 22],
		["Fenn's Course", 96, 52, 22, 20], ["Bandit Hollow", 94, 84, 20, 20], ["Willow Pond", 14, 88, 25, 20], ["Timber Yard", 48, 33, 13, 10], ["Your House", 64, 29, 14, 15], ["Sable's Camp", 33, 66, 11, 18]]: areas.append({"rect": Rect2i(a[1], a[2], a[3], a[4]), "name": a[0], "track": "farm" if a[0] == "Millbrook Farm" else "", "climate": a[5] if a.size() > 5 else ""})
	for a: Array in [[192, 0, 64, 72, "snow"], [138, 0, 54, 60, "cinder"]]: areas.append({"rect": Rect2i(a[0], a[1], a[2], a[3]), "name": "", "track": "", "climate": a[4]})

func _town() -> void:
	rect(56, 55, 15, 15, T.PATH)
	for z in range(44, 82): for x in range(44, 82): flat[idx(x, z)] = 1
	obj("fountain", 61, 67)
	building(46, 52, 8, 7, [[53, 55, E]], "stonewall", T.STONE, "#5a6a7a")
	for i in 4: obj("bank_booth", 48, 53 + i, 1)
	for i in 5:
		wall(48, 53 + i, WW)
	npc("banker", 47, 53, 0); npc("banker", 47, 55, 0)
	put("counter", 48.5, 57.5, 90, 1, 0, true)
	building(74, 53, 7, 7, [[74, 56, WW]], "wall", T.WOOD, "#a0703a")
	obj("range", 78, 53, 0, {"marla": true}); obj("range", 79, 53, 0, {"marla": true}); put("table", 76.5, 58.5, 0, 1, 0, true); put("sacks", 80.4, 58.5, 0, 1, 0, true); put("barrel", 79.5, 58.5, 0, 1, 0, true)
	npc("baker", 77, 56, 1)
	building(46, 66, 8, 7, [[53, 69, E]], "stonewall", T.STONE, "#6a4a3a")
	obj("furnace", 47, 66, 0); obj("anvil", 50, 70, 0); obj("anvil", 48, 70, 0); put("barrel", 52.5, 66.5, 0, 1, 0, true); put("crate", 46.5, 72.5, 0, 1, 0, true)
	npc("smith", 50, 68, 1)
	building(74, 66, 7, 6, [[74, 68, WW]], "wall", T.WOOD, "#5f7a4a")
	for i in 3: put("counter", 78.5, 67.5 + i, 90, 1, 0, true)
	put("rm_goods", 75.5, 66.3, 0, 1, 0, true); put("rm_goods", 80.6, 68.5, -90, 1, 0, true); put("rm_goods", 80.6, 69.5, -90, 1, 0, true); put("sacks", 74.6, 71.5, 0, 1, 0, true)
	put("bookshelf", 79.5, 66.3, 0, 1, 0, true); put("crate", 80.5, 71.5, 0, 1, 0, true); put("barrel", 77.5, 71.5, 0, 1, 0, true)
	npc("trader", 77, 69, 0)
	building(58, 45, 9, 8, [[62, 52, S]], "stonewall", T.STONE, "#6a6f86")
	obj("altar", 61, 46, 0); npc("priest", 63, 48, 2)
	for i in 2: for s in [59, 64]: put("chair", s + 0.5, 49.5 + i, 180, 1, 0, true); put("chair", s + 1.5, 49.5 + i, 180, 1, 0, true)
	building(56, 73, 6, 6, [[60, 73, N]], "wall", T.WOOD, "#4a4a8a")
	put("bookshelf", 56.5, 78.7, 180, 1, 0, true); put("bookshelf", 57.5, 78.7, 180, 1, 0, true); put("rm_desk", 61.2, 76.5, -90, 1, 0, true); put("f_globe_1", 61.4, 78.4, 0, 1, 0, true); npc("wizard", 58, 76, 1)
	building(67, 73, 6, 6, [[68, 73, N]], "wall", T.WOOD, "#8a6a3a")
	obj("spinning_wheel", 71, 74, 0); obj("tanning_rack", 71, 77, 0); obj("loom", 68, 78, 2); put("rm_hides", 67.6, 75.8, 90, 1, 0, true); npc("tanner", 69, 75, 1)
	building(47, 75, 6, 5, [[50, 75, N]], "wall", T.WOOD, "#3a6a5a")
	put("bookshelf", 47.5, 79.7, 180, 1, 0, true); put("table", 51.5, 78.5, 0, 1, 0, true); put("rm_herbs", 48.3, 75.2, 0, 1, 0, true); npc("herbalist", 49, 77, 1)
	building(74, 45, 6, 6, [[76, 50, S]], "wall", T.WOOD, "#6a7a3a")
	put("archery_target", 75.5, 45.6, 0, 1, 0, true); put("archery_target", 77.5, 45.6, 0, 1, 0, true); npc("archer", 78, 48, 1)
	building(47, 45, 6, 5, [[50, 49, S]], "wall", T.WOOD, "#7a3a3a")
	put("bed", 47.5, 46.5, 0, 1, 0, true); put("table", 51.5, 45.6, 0, 1, 0, true); npc("slayer_master", 50, 47, 1)
	obj("dummy", 54, 46, 0); obj("dummy", 56, 46, 0)
	obj("exchange", 67, 57, 0); npc("clerk", 69, 56, 0)
	obj("stall_bakery", 57, 66, 0); obj("stall_silk", 57, 69, 2); obj("stall_gem", 68, 66, 0); put("stall_market", 69.0, 69.5, 180, 1, 0, true); blocked[idx(68, 69)] = 1
	obj("well", 71, 63, 0)
	npc("guide", 64, 67, 1)
	npc("guard", 63, 54, 3); npc("guard", 72, 61, 3); npc("guard", 55, 63, 3)
	for p: Array in [[58, 64], [66, 71], [60, 58], [70, 65]]: npc("villager", p[0], p[1], 7)
	for p: Array in [[56, 55], [70, 55], [56, 70], [70, 70]]: put("lamp_post", p[0] + 0.5, p[1] + 0.5, 0, 1, 0, true)
	put("signpost", 65.5, 72.5, 0, 1, 0, true); put("banner", 61.2, 53.3, 0, 1, 0); put("banner", 64.6, 53.3, 0, 1, 0)

## Street furniture and room contents. Solid pieces stand against walls and stalls, clear of doors and of the way through.
func _dress_town() -> void:
	var solid := func(m: String, x: float, z: float, rot: float) -> void: if not blocked[idx(int(x), int(z))]: put(m, x, z, rot, 1.0, 0.0, true)
	for p: Array in [[55.5, 58.5, 90], [55.5, 65.5, 90], [66.5, 54.6, 0], [62.5, 54.6, 0]]: solid.call("bench", p[0], p[1], p[2])
	for p: Array in [[54.4, 54.4], [54.4, 56.6], [73.4, 55.4], [73.4, 57.6], [73.4, 67.4], [54.4, 68.4], [61.4, 53.6], [64.5, 53.6], [59.4, 72.5], [69.6, 72.5], [59.5, 60.5], [64.5, 60.5], [59.5, 63.5], [64.5, 63.5]]: solid.call("planter", p[0], p[1], 0)
	solid.call("notice_board", 64.0, 56.5, 0); block(63, 56, 2, 1)
	for p: Array in [[45.5, 68.5, 90], [54.5, 71.5, 90]]: solid.call("woodpile", p[0], p[1], p[2])
	for p: Array in [[82.4, 67.5, 90], [73.5, 71.5, 0], [54.5, 72.6, 10], [66.5, 78.5, 0]]: solid.call("crate_stack", p[0], p[1], p[2])
	for p: Array in [[82.4, 69.5, 0], [73.4, 52.6, 0], [55.4, 74.5, 0], [58.4, 53.5, 0], [81.5, 60.5, 180]]: solid.call("barrel_group", p[0], p[1], p[2])
	solid.call("wheelbarrow", 45.5, 74.5, 30); solid.call("trough", 55.5, 48.5, 0); solid.call("basket", 58.5, 67.6, 0); solid.call("basket", 67.4, 68.5, 40)
	for x in range(47, 53): put("hedge", x + 0.5, 60.4, 0)
	for x in range(74, 80): put("hedge", x + 0.5, 61.0 + 3.6, 0)
	for p: Array in [[56.5, 60.5], [56.5, 64.5], [70.5, 60.5], [66.5, 70.5], [61.5, 70.5]]: put("bollard", p[0], p[1])
	# inside: Left Luggage, smithy, chapel, bakery, shop, tower
	put("rug", 51.2, 55.6, 90); put("ll_rack", 50.98, 52.42, 0); put("ll_rack", 52.98, 52.42, 0); block(50, 52, 4, 1); put("ll_trolley", 50.7, 58.45, 0); put("ll_pile", 52.6, 58.5, 0); block(50, 58, 4, 1); solid.call("candle_stand", 53.5, 53.5, 0)
	put("weapon_rack", 52.5, 66.2, 0); put("wall_shelf", 49.5, 72.88, 180)
	put("rug", 62.5, 50.2, 90); put("rug", 62.5, 48.0, 90); solid.call("candle_stand", 59.5, 46.5, 0); solid.call("candle_stand", 65.5, 46.5, 0); put("tapestry", 59.6, 45.12, 180); put("tapestry", 65.4, 45.12, 180)
	put("rug", 77.4, 57.4, 0); put("wall_shelf", 80.88, 55.5, -90); put("painting", 80.88, 57.0, -90); put("wall_shelf", 76.4, 53.12, 0)
	put("rug", 76.8, 69.8, 90); put("painting", 76.4, 66.12, 0); put("tapestry", 58.6, 73.12, 180); put("rug", 58.8, 76.3, 0); put("cauldron", 49.0, 78.6, 0); put("wall_shelf", 52.88, 77.2, -90); put("weapon_rack", 49.5, 45.2, 0)

func _farm() -> void:
	building(42, 82, 6, 6, [[45, 87, S]], "wall", T.WOOD, "#b7964f")
	obj("millstone", 43, 83, 0); put("sacks", 46.5, 82.6, 0, 1, 0, true); put("sacks", 47.4, 83.5, 0, 1, 0, true)
	fence(54, 86, 8, 7, [[54, 89]])
	for i in 6: npc("chicken", 55 + i, 87 + (i * 2) % 5, 3)
	fence(38, 92, 12, 11, [[49, 96]])
	for i in 6: npc("cow", 40 + (i * 3) % 9, 93 + (i * 2) % 8, 4)
	fence(52, 95, 9, 8, [[52, 98]])
	for i in 4: npc("sheep", 54 + i, 96 + i, 3)
	npc("dairy_cow", 59, 101, 1)
	rect(37, 84, 5, 7, T.FARM)
	for j in 6: for i in 4: obj("wheat", 37 + i, 84 + j, i)
	rect(66, 84, 9, 9, T.FARM); fence(66, 84, 9, 9, [[66, 88]])
	obj("patch", 68, 86, 0, {"pid": "allotment_1", "kind": "allotment"}); obj("patch", 71, 86, 0, {"pid": "allotment_2", "kind": "allotment"})
	obj("patch", 68, 90, 0, {"pid": "herb_1", "kind": "herb"}); obj("patch", 71, 90, 0, {"pid": "herb_2", "kind": "herb"})
	npc("gardener", 70, 88, 2); put("scarecrow", 73.5, 88.5, 0, 1, 0, true); obj("compost_bin", 73, 91, 0)
	npc("farmer", 51, 90, 4); npc("farmer", 64, 88, 3); npc("farmer", 49, 101, 4); npc("farmer", 71, 95, 4)
	for p: Array in [[50.5, 84.5], [51.6, 84.6], [36.5, 95.5]]: put("haybale", p[0], p[1], 20, 1, 0, true)
	put("cart", 57.0, 84.5, 10, 1, 0, true); blocked[idx(56, 84)] = 1
	for i in 7: obj("flax", 76 + i % 4, 88 + (i / 4) * 2, 0)

func _docks() -> void:
	for z in range(110, 119): for x in range(69, 72): dock(x, z)
	building(74, 104, 6, 5, [[74, 106, WW]], "wall", T.WOOD, "#4a7a9a")
	obj("bank_chest", 66, 107, 0); obj("range", 78, 104, 0); npc("fisher", 76, 106, 1)
	put("barrel", 72.5, 108.5, 0, 1, 0, true); put("crate", 73.5, 109.5, 0, 1, 0, true); put("boat", 63.0, 115.0, 70, 1.2, 0.3)
	npc("shipwright", 65, 108, 1); put("slipway", 61.0, 108.5); block(60, 106, 2, 5); put("crane", 69.5, 118.5, 0, 1, 0, true)
	put("lumber_pile", 58.5, 107.0, 90); block(58, 106, 1, 2)
	for p: Array in [[68, 113], [72, 112]]: obj("fish_net", p[0], p[1])
	for p: Array in [[68, 116], [72, 116], [70, 119]]: obj("fish_deep", p[0], p[1])
	for p: Array in [[88, 66], [87, 58], [87, 72]]: obj("fish_river", p[0], p[1])
	obj("fish_net", 24, 92); obj("fish_river", 30, 101)

## The timber yard and the plot where the player builds a house.
func _yard() -> void:
	rect(50, 35, 9, 7, T.DIRT)
	for z in range(34, 43): for x in range(49, 60): flat[idx(x, z)] = 1
	obj("sawmill", 53, 37, 0); npc("sawyer", 55, 39, 1)
	put("lumber_pile", 51.0, 35.6, 0); block(50, 35, 2, 1); put("lumber_pile", 54.0, 35.6, 0); block(53, 35, 2, 1); put("lumber_pile", 50.6, 40.0, 90); block(50, 39, 1, 2)
	put("plank_pile", 57.0, 35.6, 0); block(56, 35, 2, 1); put("plank_pile", 57.4, 40.6, 90); block(57, 40, 1, 2); put("signpost", 58.5, 37.5, 0, 1, 0, true)
	path([[56, 38], [61, 38]], 2, T.DIRT)
	building(65, 30, 12, 10, [[70, 39, S]], "wall", T.WOOD, "#7a4a3a")
	for z in range(30, 40):
		for x: int in [68, 72]:
			if z in [32, 37]: wall_piece("wall_door", x, z, E)
			else: wall(x, z, E); wall_piece("wall", x, z, E)
	for x in range(65, 77):
		if x == 70: wall_piece("wall_door", x, 34, S)
		else: wall(x, 34, S); wall_piece("wall", x, 34, S)
	for z in range(40, 44):
		wall(65, z, WW); wall_piece("fence", 65, z, WW); wall(76, z, E); wall_piece("fence", 76, z, E)
	for x in range(65, 77): if x != 70: wall(x, 43, S); wall_piece("fence", x, 43, S)
	for z in range(40, 46): for x in range(64, 78): flat[idx(x, z)] = 1
	rect(70, 40, 1, 5, T.PATH); path([[70, 44], [64, 43]], 1, T.PATH)
	obj("house_plans", 71, 41, 0)
	for d: Array in House.DOORS: obj("house_door", d[1], d[2], d[3], {"room": d[0]})
	for id: String in House.SPOTS:
		var q: Array = House.SPOTS[id]
		obj("house_spot", q[1], q[2], q[3], {"pid": id, "kind": q[0], "room": q[4]})

## Animals to hunt on the main island, and the places set aside for deadfalls and net traps.
func _wilds() -> void:
	put("tent", 40.5, 69.5, 20); block(39, 68, 3, 3); obj("campfire", 42, 72, 0); npc("trapper", 41, 74, 1); put("crate", 38.5, 72.5, 0, 1, 0, true)
	for p: Array in [[38, 76], [42, 78], [36, 79], [40, 80], [44, 77], [38, 81]]: npc("finch", p[0], p[1], 5)
	for p: Array in [[34, 94], [32, 103], [20, 104], [18, 94], [36, 98]]: npc("heron", p[0], p[1], 4)
	for p: Array in [[66, 96], [72, 97], [76, 99], [80, 94], [70, 101]]: npc("emberwing", p[0], p[1], 5)
	for p: Array in [[96, 50], [100, 48], [94, 46], [106, 50], [110, 46]]: npc("azurewing", p[0], p[1], 5)
	for p: Array in [[48, 12], [46, 24], [78, 15], [72, 26]]: npc("duskwing", p[0], p[1], 5)
	for p: Array in [[22, 47], [27, 51], [24, 54]]: obj("trap_log", p[0], p[1], 0)
	for p: Array in [[21, 49], [25, 48], [28, 53], [22, 56], [26, 55]]: npc("stoat", p[0], p[1], 5)
	for p: Array in [[108, 76], [112, 79], [107, 82]]: obj("trap_log", p[0], p[1], 0)
	for p: Array in [[109, 79], [113, 76], [111, 82], [106, 78], [114, 81]]: npc("badger", p[0], p[1], 5)
	for p: Array in [[48, 30], [52, 32], [46, 34], [55, 31], [43, 33]]: npc("ferret", p[0], p[1], 5)
	for p: Array in [[14, 98], [21, 107], [27, 107]]: obj("trap_net", p[0], p[1], 0)
	for p: Array in [[15, 100], [19, 106], [24, 106], [29, 106], [15, 95]]: npc("marsh_newt", p[0], p[1], 4)

func _forest() -> void:
	scatter("oak", 14, 44, 26, 34, 14, 3)
	scatter("tree", 14, 36, 30, 50, 46)
	for p: Array in [[17, 95], [18, 100], [23, 104], [29, 104], [35, 95], [34, 100], [20, 91], [31, 90]]: obj("willow", p[0], p[1])
	for p: Array in [[13, 52], [15, 56], [12, 60], [17, 49]]: obj("maple", p[0], p[1])
	for p: Array in [[13, 72], [16, 77], [54, 43]]: obj("yew", p[0], p[1])
	for p: Array in [[16, 36], [19, 39]]: obj("elder", p[0], p[1])
	scatter("tree", 64, 74, 22, 34, 14, 3); scatter("oak", 74, 74, 10, 12, 3, 3); scatter("tree", 40, 36, 38, 9, 14); scatter("tree", 92, 42, 24, 44, 26, 3); scatter("oak", 92, 66, 24, 20, 5, 3)
	for p: Array in [[26, 44], [30, 50], [20, 66], [33, 58]]: npc("rat", p[0], p[1], 5)
	for p: Array in [[14, 42], [20, 47], [18, 82], [24, 80]]: npc("spider", p[0], p[1], 4)
	obj("bank_chest", 27, 62, 0)

func _goblin_camp() -> void:
	blob(25, 23, 9, 8, T.DIRT, 0.2)
	for p: Array in [[20, 19, 30], [29, 18, -40], [19, 27, 100]]: 
		put("tent", p[0] + 0.5, p[1] + 0.5, p[2], 1)
		for j in range(-1, 2): for i in range(-1, 2): blocked[idx(p[0] + i, p[1] + j)] = 1
	obj("campfire", 25, 23, 0)
	# People come here on their second quest. The ones that they can manage are in front, and the big ones are far enough behind them not to join in.
	for p: Array in [[23, 22], [27, 22], [25, 26], [22, 25], [28, 25], [29, 28]]: npc("goblin", p[0], p[1], 4)
	npc("goblin_brute", 21, 14, 2); npc("goblin_brute", 26, 14, 2)
	put("banner", 28.5, 28.5, 0, 1, 0, true); put("crate", 22.5, 17.5, 0, 1, 0, true)

func _mine() -> void:
	var rocks := [["copper", 98, 24], ["copper", 99, 22], ["copper", 101, 21], ["tin", 97, 27], ["tin", 98, 29], ["tin", 103, 21], ["iron", 106, 22], ["iron", 108, 23], ["iron", 109, 25], ["iron", 106, 20], ["coal", 111, 28], ["coal", 112, 30], ["coal", 110, 32], ["coal", 108, 33],
		["silver", 104, 34], ["silver", 102, 35], ["gold", 113, 25], ["gold", 114, 27], ["gem", 111, 21], ["cobalt", 110, 17], ["cobalt", 107, 16], ["cobalt", 104, 16]]
	for r: Array in rocks: obj("rock_" + r[0], r[1], r[2], r[1] % 4)
	for p: Array in [[98, 34], [100, 36]]: obj("rock_essence", p[0], p[1])
	obj("bank_chest", 96, 32, 0); obj("anvil", 100, 32, 0); obj("furnace", 101, 28, 0)
	for p: Array in [[96, 20], [101, 17], [114, 21], [114, 34], [106, 37]]: put("boulder", p[0] + 0.5, p[1] + 0.5, p[0] * 37, 1.2, 0, true)
	npc("ogre", 112, 40, 4); npc("ogre", 107, 43, 4); npc("ogre", 103, 47, 4)

func _north() -> void:
	fence(52, 8, 21, 14, [[62, 21], [61, 21], [63, 21]], "fence")
	for j in 3: for i in 8:
		if i in [3, 4]: continue
		put("tombstone", 54.5 + i * 2.4, 11.5 + j * 3, rng.randf_range(-8, 8), 1, 0, true)
	for p: Array in [[56, 13], [59, 16], [65, 13], [69, 16], [62, 18], [57, 19], [68, 10]]: npc("skeleton", p[0], p[1], 4)
	obj("crypt_stairs", 62, 9, 0, {"to": [10, 151 + SURFACE_H - 128], "say": "You climb down into the dark."})
	for p: Array in [[38, 14], [42, 11], [49, 13], [44, 17], [80, 16], [77, 12]]: npc("wolf", p[0], p[1], 6)
	scatter("dead_tree", 34, 6, 48, 22, 22, 3)

func _east() -> void:
	# Agility course: obstacles are visited in number order.
	npc("coach", 99, 57, 1)
	obj("ag_log", 102, 57, 1, {"step": 0, "to": [108, 57]})
	rect(103, 55, 5, 5, T.WATER)
	for i in 5: put("fc_table", 103.5 + i, 57.5, 0, 1, 0.62)
	obj("ag_net", 111, 57, 3, {"step": 1, "to": [113, 57]})
	obj("ag_hurdle", 113, 60, 0, {"step": 2, "to": [113, 62]})
	obj("ag_rope", 111, 66, 1, {"step": 3, "to": [106, 66]})
	rect(107, 64, 4, 5, T.WATER)
	obj("ag_pipe", 103, 66, 1, {"step": 4, "to": [100, 66]})
	put("fc_carpet", 102.5, 66.5, 90); put("fc_carpet", 101.5, 66.5, 90); blocked[idx(102, 66)] = 1; blocked[idx(101, 66)] = 1
	obj("ag_hurdle", 99, 63, 0, {"step": 5, "to": [99, 61]})
	# Shortcut over the river
	obj("ag_stones", 84, 78, 1, {"to": [94, 78], "level": 15})
	obj("ag_stones", 93, 78, 1, {"to": [83, 78], "level": 15})
	for i in 3: put("stepping_stone", 86.0 + i * 2, 78.5, 0, 1, 0.62)
	blob(104, 93, 8, 7, T.DIRT, 0.2)
	for p: Array in [[100, 90, 20], [108, 91, -30], [103, 98, 90]]:
		put("tent", p[0] + 0.5, p[1] + 0.5, p[2], 1)
		for j in range(-1, 2): for i in range(-1, 2): blocked[idx(p[0] + i, p[1] + j)] = 1
	obj("campfire", 104, 93, 0)
	for p: Array in [[102, 94], [106, 94], [104, 89], [107, 97]]: npc("bandit", p[0], p[1], 3)

func _altars() -> void:
	for a: Array in [["air", 46, 106], ["mind", 38, 40], ["water", 80, 100], ["earth", 94, 72], ["fire", 114, 68], ["chaos", 76, 22], ["nature", 28, 78], ["law", 98, 102], ["death", 44, 23]]:
		blob(a[1] + 1.5, a[2] + 1.5, 3.4, 3.4, T.STONE, 0.05)
		for j in range(-2, 5): for i in range(-2, 5): flat[idx(a[1] + i, a[2] + j)] = 1
		obj("rune_altar", a[1], a[2], 0, {"rune": a[0]})
		for k in 5:
			var an := k * TAU / 5.0 + 0.6
			put("mote_post", a[1] + 1.5 + cos(an) * 3.2, a[2] + 1.5 + sin(an) * 3.2, 180 - rad_to_deg(an), 0.9, 0, true)

func _scenery() -> void:
	# Ground cover. Each kind of ground has its own mix, and things grow in patches and not evenly.
	var grow := FastNoiseLite.new(); grow.seed = 21; grow.frequency = 0.11
	var mixes := {T.GRASS: ["grass_tuft", "grass_tuft", "grass_tuft", "flowers", "grass_tuft", "pebbles", "bush", "grass_tuft"], T.DARKGRASS: ["fern", "grass_tuft", "fern", "leaf_litter", "mushrooms", "twig", "bush", "leaf_litter", "grass_tuft"],
		T.SAND: ["shells", "pebbles", "driftwood", "pebbles", "shells"], T.ASH: ["pebbles", "bone_bits", "twig", "pebbles"], T.ROCKY: ["pebbles", "pebbles", "grass_tuft", "twig"], T.DIRT: ["pebbles", "twig", "grass_tuft"]}
	for z in range(4, 122): for x in range(4, 124):
		var t := g(x, z)
		if not mixes.has(t) or flat[idx(x, z)] and rng.randf() < 0.55: continue
		var k := grow.get_noise_2d(x, z) * 0.5 + 0.5
		if rng.randf() > (0.10 + 0.55 * k * k) * (1.0 if t in [T.GRASS, T.DARKGRASS] else 0.35) or blocked[idx(x, z)] or walls[idx(x, z)] or used(x, z, 1): continue
		var list: Array = mixes[t]
		put(list[rng.randi() % list.size()], x + rng.randf_range(0.15, 0.85), z + rng.randf_range(0.15, 0.85), rng.randf_range(0, 360), rng.randf_range(0.8, 1.25))
	for i in 420:
		var x := rng.randi_range(8, 118)
		var z := rng.randi_range(8, 116)
		if g(x, z) == T.WATER and not used_water(x, z) and _near(x, z, T.GRASS) and z < 110: put("reeds", x + 0.5, z + 0.5, 0, 1, 0.1)
	for i in 46:
		var x := rng.randi_range(8, 118)
		var z := rng.randi_range(8, 116)
		if g(x, z) in [T.ROCKY, T.ASH, T.SAND] and not used(x, z, 2): put("boulder", x + 0.5, z + 0.5, rng.randf_range(0, 360), rng.randf_range(0.4, 0.8), 0, true)

## Places something in the water, just off the coast in the given direction.
func offshore(id: String, x: int, z: int, dx: int, dz: int) -> void:
	while inside(x, z) and g(x, z) != T.WATER: x += dx; z += dz
	obj(id, x, z)

func jetty(x0: int, z0: int, w: int, h: int) -> void:
	for z in range(z0, z0 + h): for x in range(x0, x0 + w): if g(x, z) in [T.WATER, T.SAND]: dock(x, z, 0 if w > h else 90)

func dress(list: Array, x: int, z: int, w: int, h: int, n: int, on: Array, solid := false, lo := 0.7, hi := 1.15) -> void:
	for i in n:
		var a := rng.randi_range(x, x + w - 1)
		var b := rng.randi_range(z, z + h - 1)
		if g(a, b) in on and not used(a, b, 2 if solid else 1): put(list[i % list.size()], a + 0.5, b + 0.5, rng.randf_range(0, 360), rng.randf_range(lo, hi), 0, solid)

func _islands() -> void:
	# Gull Rock
	blob(150, 104, 14, 11, T.SAND, 0.08); blob(150, 104, 11.5, 8.5, T.GRASS, 0.1); blob(157, 101, 4, 4, T.ROCKY, 0.2, T.GRASS)
	jetty(131, 104, 9, 2); path([[139, 104], [150, 104]], 2, T.PATH)
	building(146, 98, 6, 5, [[148, 102, S]], "wall", T.WOOD, "#4a7a9a")
	obj("range", 147, 98, 0); put("table", 150.5, 99.5, 0, 1, 0, true); put("barrel", 151.5, 98.5, 0, 1, 0, true); npc("keeper", 149, 100, 1)
	put("lighthouse", 158.5, 100.5); block(157, 99, 3, 3); obj("bank_chest", 145, 103, 0)
	for p: Array in [[143, 108], [148, 109], [154, 108], [151, 106], [156, 106]]: npc("wagtail", p[0], p[1], 4)
	for p: Array in [[153, 98], [141, 99], [147, 111]]: obj("willow", p[0], p[1])
	offshore("fish_net", 150, 104, 0, 1); offshore("fish_deep", 150, 104, 1, 0)
	dress(["grass_tuft", "grass_tuft", "flowers", "bush"], 138, 94, 26, 22, 90, [T.GRASS]); dress(["boulder"], 138, 94, 26, 22, 14, [T.SAND, T.ROCKY], true, 0.4, 0.8)
	# Coconut Key
	blob(196, 108, 16, 11, T.SAND, 0.08); blob(197, 108, 11, 6.5, T.GRASS, 0.15)
	jetty(176, 108, 8, 2); path([[184, 108], [196, 108]], 2, T.DIRT)
	obj("bank_chest", 188, 104, 0); npc("islander", 189, 107, 1); put("tent", 191.5, 103.5, 10); block(190, 102, 3, 3)
	for p: Array in [[186, 111], [190, 113], [195, 115], [201, 115], [206, 112], [208, 107], [205, 102], [198, 100], [186, 101]]: obj("palm", p[0], p[1], p[0] % 4)
	for p: Array in [[196, 104], [200, 106], [198, 111], [193, 111], [203, 109]]: npc("grey_hopper", p[0], p[1], 5)
	obj("campfire", 206, 105, 0)
	for p: Array in [[204, 104], [207, 103], [208, 109], [204, 113]]: npc("smuggler", p[0], p[1], 3)
	offshore("fish_deep", 196, 108, 0, 1); offshore("fish_deep", 196, 108, 0, -1); offshore("fish_net", 200, 108, 0, 1)
	dress(["palm_bare"], 180, 96, 32, 24, 26, [T.SAND], true, 0.8, 1.1); dress(["grass_tuft", "flowers", "bush"], 184, 100, 26, 16, 70, [T.GRASS])
	# Frostholm
	blob(222, 36, 18, 15, T.SNOW, 0.08); blob(229, 30, 5, 5, T.ROCKY, 0.2, T.SNOW)
	jetty(221, 49, 2, 7); path([[221, 48], [221, 38]], 2, T.DIRT)
	building(215, 40, 5, 5, [[219, 42, E]], "wall", T.WOOD, "#5a6a7a")
	obj("range", 216, 40, 0); put("bed", 215.5, 43.5, 0, 1, 0, true); npc("furrier", 217, 42, 1); obj("bank_chest", 224, 42, 0)
	for p: Array in [[228, 27], [231, 29], [232, 32]]: obj("rock_cobalt", p[0], p[1], p[0] % 4)
	for p: Array in [[226, 30], [227, 33], [230, 34]]: obj("rock_coal", p[0], p[1], p[0] % 4)
	for p: Array in [[211, 34], [214, 29], [209, 39]]: obj("trap_log", p[0], p[1], 0)
	for p: Array in [[212, 31], [210, 36], [216, 32], [213, 37]]: npc("lynx", p[0], p[1], 5)
	for p: Array in [[218, 35], [225, 37], [221, 28], [216, 25]]: npc("frostwing", p[0], p[1], 5)
	for p: Array in [[233, 38], [235, 34], [230, 42], [222, 25], [227, 23]]: npc("frost_wolf", p[0], p[1], 4)
	scatter("pine", 206, 22, 32, 28, 16, 3, [T.SNOW]); offshore("fish_deep", 222, 36, 1, 0)
	dress(["ice_shard", "boulder_snow"], 206, 22, 32, 28, 34, [T.SNOW], true, 0.6, 1.1)
	# Cinder Isle
	blob(164, 30, 16, 13, T.ASH, 0.08); blob(160, 25, 5, 4, T.ROCKY, 0.2, T.ASH)
	jetty(164, 41, 2, 7); path([[164, 41], [164, 32]], 2, T.DIRT)
	npc("hermit", 162, 38, 1); obj("bank_chest", 162, 36, 0)
	for p: Array in [[158, 23], [161, 25]]: obj("rock_verdite", p[0], p[1], p[0] % 4)
	obj("rock_sunsteel", 159, 27, 0)
	for p: Array in [[155, 31], [153, 27], [158, 34]]: obj("trap_net", p[0], p[1], 0)
	for p: Array in [[156, 29], [154, 33], [152, 30], [157, 32]]: npc("ember_newt", p[0], p[1], 4)
	for p: Array in [[170, 27], [173, 31], [168, 23], [174, 26], [171, 34]]: npc("red_hopper", p[0], p[1], 5)
	for p: Array in [[166, 27], [176, 29], [167, 19], [155, 24]]: put("lava_pool", p[0] + 0.5, p[1] + 0.5, 0, 1.2, 0.02, true)
	scatter("dead_tree", 150, 18, 28, 24, 8, 3); offshore("fish_deep", 164, 30, -1, 0)
	dress(["basalt", "basalt", "boulder"], 149, 17, 30, 26, 40, [T.ASH, T.ROCKY], true, 0.6, 1.2)
	labels.append_array([["Gull Rock", 150, 103], ["Coconut Key", 196, 107], ["Frostholm", 222, 36], ["Cinder Isle", 164, 30]])

func _sea() -> void:
	for p: String in Sea.PORTS:
		var q: Dictionary = Sea.PORTS[p]
		obj("mooring", q.moor[0], q.moor[1], 0, {"port": p}); obj("port_board", q.board[0], q.board[1], 0, {"port": p})
	for c: Array in Sea.CHARTS: obj("chart_spot", c[1], c[2], 0, {"chart": c[0]})
	for w: String in Sea.WRECKS: for p: Array in Sea.WRECKS[w].spots: obj("wreck_" + w, p[0], p[1], (p[0] + p[1]) % 4)
	for r: String in Sea.RACES: obj("race_start", Sea.RACES[r].start[0], Sea.RACES[r].start[1], 0, {"race": r})
	for r: String in Sea.RACES: for b: Array in Sea.RACES[r].buoys: put("buoy_red", b[0] + 0.5, b[1] + 0.5, 0, 1.1, 0.43); sea_rocks.append([b[0], b[1], 1])
	var fixed := sea_rocks.size()
	# Scenery at sea, kept clear of the places boats need to reach.
	for i in 260:
		var x := rng.randi_range(4, 251)
		var z := rng.randi_range(3, 123)
		if not open_water(x, z, 5): continue
		var cold := x >= 192 and z < 72
		sea_rocks.append([x, z, 2])
		put("iceberg" if cold else "sea_stack", x + 0.5, z + 0.5, rng.randf_range(0, 360), rng.randf_range(0.7, 1.2), 0.43)
		if sea_rocks.size() >= fixed + 34: break

func open_water(x: int, z: int, r: int) -> bool:
	for j in range(z - r, z + r + 1): for i in range(x - r, x + r + 1): if inside(i, j) and g(i, j) != T.WATER: return false
	for o in objects: if absi(o.x - x) < r + 3 and absi(o.z - z) < r + 3: return false
	for q in sea_rocks: if absi(q[0] - x) < 14 and absi(q[1] - z) < 14: return false
	for p: String in Sea.PORTS: if Vector2(x, z).distance_to(Vector2(Sea.PORTS[p].berth[0], Sea.PORTS[p].berth[1])) < 14: return false
	return z < 112 or x > 134

func used_water(x: int, z: int) -> bool:
	for o in objects: if absi(o.x - x) < 2 and absi(o.z - z) < 2: return true
	return false

func _near(x: int, z: int, t: int) -> bool:
	for j in range(-1, 2): for i in range(-1, 2): if g(x + i, z + j) == t: return true
	return false

## Crab beaches. Four crabs sit round each middle tile, so somebody who stands there is attacked from every side.
func _crabs() -> void:
	var p := plot("Pincer Beach", 5, 106, 38, 15)
	p.blob(19, 8.5, 16, 4.6, T.SAND, 0.12, T.WATER); p.blob(19, 8.5, 14, 3.6, T.SAND, 0.12, T.GRASS)
	for c: Array in [[11, 8], [17, 10], [29, 10], [38, 10]]: _ring_of("sand_crab", p.at(c[0], c[1]))
	p.dress(["boulder", "grass_tuft", "reeds"], 4, 3, 30, 11, 14, [T.SAND], false, 0.3, 0.7)
	p.label("Pincer Beach", 19, 9)
	p.area("Pincer Beach", 2, 4, 39, 11)
	for c: Array in [[114, 18], [117, 24], [143, 95], [144, 112]]: _ring_of("rock_crab", Vector2i(c[0], c[1]))

func _ring_of(id: String, c: Vector2i) -> void: for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: npc(id, c.x + d.x, c.y + d.y, 0)

func _dungeon() -> void:
	# Written for the old map, where the caves began at row 128, so everything is moved down by the same amount.
	const D := SURFACE_H - 128
	_add_zone({"rect": Rect2i(1, SURFACE_H + 1, 126, 50), "off": Vector3.ZERO, "kind": "cave", "base": Rect2i(), "level": 0, "name": "The Hollow Depths", "track": "depths", "climate": "cave"})
	# Rooms: x, z, w, h
	for r: Array in [[8, 148, 12, 12], [26, 134, 16, 12], [26, 154, 16, 14], [50, 134, 14, 12], [50, 156, 16, 14], [74, 136, 16, 14], [74, 156, 14, 14], [98, 134, 18, 18], [98, 158, 16, 14]]: rect(r[0], r[1] + D, r[2], r[3], T.CAVE)
	for p: Array in [[[19, 152], [22, 152], [22, 140], [27, 140]], [[22, 152], [22, 160], [27, 160]], [[41, 140], [51, 140]], [[41, 161], [51, 161]], [[63, 140], [75, 142]], [[65, 163], [75, 163]], [[56, 145], [56, 157]], [[89, 142], [99, 142]], [[87, 163], [99, 163]]]:
		for k in range(p.size() - 1):
			var a := Vector2(p[k][0], p[k][1])
			var b := Vector2(p[k + 1][0], p[k + 1][1])
			for s in 41:
				var q := a.lerp(b, s / 40.0)
				rect(int(q.x), int(q.y) + D, 2, 2, T.CAVE)
	obj("ladder_up", 10, 150 + D, 0, {"to": [62, 11], "say": "You climb back up to the graveyard."})
	for p: Array in [[30, 137], [35, 140], [38, 136], [32, 143]]: npc("spider", p[0], p[1] + D, 4)
	for p: Array in [[30, 158], [35, 162], [38, 157], [31, 165], [37, 165]]: npc("crawler", p[0], p[1] + D, 4)
	for p: Array in [[53, 137], [59, 139], [55, 142]]: npc("acolyte", p[0], p[1] + D, 3)
	for p: Array in [[54, 159], [60, 163], [55, 166], [62, 159]]: npc("shade", p[0], p[1] + D, 4)
	for p: Array in [[78, 139], [84, 145]]: npc("golem", p[0], p[1] + D, 3)
	for r: Array in [["coal", 75, 137], ["coal", 76, 148], ["cobalt", 88, 137], ["cobalt", 88, 147], ["verdite", 82, 137], ["verdite", 80, 148], ["sunsteel", 88, 149]]: obj("rock_" + r[0], r[1], r[2] + D, 0)
	npc("drake", 80, 156 + D, 1)
	obj("crypt_door", 97, 142 + D, 1, {"locked": true}); wall(97, 142 + D, E); wall(97, 143 + D, E)
	npc("hollow_king", 107, 141 + D, 2); put("throne", 113.0, 142.0 + D, -90, 1.2, 0, true)
	for p: Array in [[101, 136], [105, 136], [101, 149], [105, 149]]: put("coffin", p[0] + 0.5, p[1] + 0.5 + D, 0, 1, 0, true)
	for p: Array in [[104, 161], [109, 166]]: npc("acolyte", p[0], p[1] + D, 3)
	obj("treasure_chest", 111, 160 + D, 3)
	for p: Array in [[9, 149], [18, 158], [27, 135], [41, 145], [27, 167], [41, 155], [51, 135], [63, 145], [51, 169], [65, 157], [75, 141], [89, 141], [87, 157], [75, 169], [99, 135], [115, 135], [99, 151], [115, 151], [99, 159], [113, 171]]: put("torch", p[0] + 0.5, p[1] + 0.5 + D, 0, 1, 0, true)
	for i in 70:
		var x := rng.randi_range(8, 116)
		var z := rng.randi_range(134, 172) + D
		if g(x, z) == T.CAVE and not used(x, z, 2) and _near(x, z, T.VOID): put(["stalagmite", "cave_mushrooms", "cobweb"][i % 3], x + 0.5, z + 0.5, rng.randf_range(0, 360), 0.8, 0, i % 3 == 0)
	# Loose stones, bones and mushrooms on the cave floor, thickest along the walls.
	for z in range(SURFACE_H, SURFACE_H + 52): for x in 128:
		if g(x, z) != T.CAVE or blocked[idx(x, z)]: continue
		if rng.randf() < (0.30 if _near(x, z, T.VOID) else 0.07): put(LITTER[rng.randi() % LITTER.size()], x + rng.randf_range(0.2, 0.8), z + rng.randf_range(0.2, 0.8), rng.randf_range(0, 360), rng.randf_range(0.7, 1.2))
	for z in range(SURFACE_H, SURFACE_H + 52): for x in 128:
		if g(x, z) == T.VOID and _near(x, z, T.CAVE): put("cavewall", x + 0.5, z + 0.5, rng.randf_range(0, 360), rng.randf_range(1.0, 1.25))

## Raises a smooth hill. Buildings, squares and roads on it stay level.
func hill(x: float, z: float, rx: float, rz: float, by: float) -> void: hills.append([x, z, rx, rz, by])

## These stand on level ground, and the hill goes round them: what they are called, or the start of it.
const LEVELS := ["dl_in_", "old_door", "sold_door", "jk_gate", "haulage_door", "steam_gate", "glass_burrow", "snow_ho", "gap_gate", "glass_gate", "undertow", "cove_mouth", "ice_", "tube_mouth", "clinker_ladder", "shoal_ladder", "long_stair", "crypt_stairs", "em_stone", "mushroom_ring", "haze_gate", "punt_stop", "kiln", "tr_clamp", "cold_spring", "ag_"]
const LEVEL_DECOR := ["glass_statue_man", "glass_statue_goat", "glass_statue_sheep", "boat_brig", "boat_cutter", "lighthouse", "bench", "crate_stack", "crate", "barrel_group", "tent", "bed", "limestone_block", "table", "ab_window"]
func _level_out() -> void:
	for o in objects:
		if o.z >= SURFACE_H or not LEVELS.any(func(k: String) -> bool: return o.id.begins_with(k)): continue
		var f: Vector2i = WorldObject.footprint(o)[0]
		var e := 2 if WorldObject.row(o.id).get("model", "") == "gate_bar" else 1
		for j in range(-1, f.y + 1): for i in range(-e, f.x + e): if inside(o.x + i, o.z + j) and not g(o.x + i, o.z + j) in [T.WATER, T.DOCK]: flat[idx(o.x + i, o.z + j)] = 1
	for k: String in LEVEL_DECOR:
		for d: Array in decor.get(k, []):
			var e := {"boat_brig": 4, "lighthouse": 2, "tent": 2, "boat_cutter": 3}.get(k, 1) as int
			for j in range(-e, e + 1): for i in range(-e, e + 1): if inside(int(d[0]) + i, int(d[1]) + j) and not g(int(d[0]) + i, int(d[1]) + j) in [T.WATER, T.DOCK]: flat[idx(int(d[0]) + i, int(d[1]) + j)] = 1

## A tree on a slope goes down into it, and does not stand on tiptoe. Only what is tall is moved, and only by what its foot needs.
func _settle() -> void:
	var feet := {}
	var foot := func(id: String) -> Array:
		if feet.has(id): return feet[id]
		var mesh := Models.prop(id) if id != "" and ResourceLoader.exists("res://assets/models/%s.glb" % id) else null
		var r := 0.0
		if mesh != null and mesh.get_aabb().size.y > 1.4:
			var lo := mesh.get_aabb().position.y
			for s in mesh.get_surface_count(): for v: Vector3 in mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]: if v.y < lo + 0.25: r = maxf(r, Vector2(v.x, v.z).length())
			feet[id] = [r, mesh.get_aabb().size.y]
		else: feet[id] = [0.0, 0.0]
		return feet[id]
	var sink := func(id: String, x: float, z: float, k: float) -> float:
		var f: Array = foot.call(id)
		if f[0] <= 0.0 or z >= SURFACE_H or g(int(x), int(z)) in [T.WATER, T.DOCK] or flat[idx(int(x), int(z))]: return 0.0
		var here := height(x, z)
		var low := here
		for i in 8: low = minf(low, height(x + cos(i * PI / 4.0) * f[0] * k, z + sin(i * PI / 4.0) * f[0] * k))
		return 0.0 if here - low < 0.10 else -minf((here - low) * 0.9, f[1] * k * 0.22)
	# The long table is level, whatever the pond does under it.
	for d: Array in decor.get("fc_table", []): d[4] = -height(d[0], d[1])
	for id: String in decor: for d: Array in decor[id]: if d[4] == 0.0: d[4] = sink.call(id, d[0], d[1], d[3])
	for o in objects:
		if o.z >= SURFACE_H or o.has("sea"): continue
		var row := WorldObject.row(o.id)
		var dy: float = sink.call(o.get("model", row.get("model", "")), o.x + 0.5, o.z + 0.5, 1.0)
		if dy < 0.0: o["dy"] = dy

func _heights() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 7
	noise.frequency = 0.045
	var vw := W + 1
	heights.resize(vw * (H + 1))
	var level := PackedByteArray()
	level.resize(64)
	for t: int in LEVEL: level[t] = 1
	var dist := PackedInt32Array()
	dist.resize(vw * (H + 1))
	dist.fill(999)
	for z in H:
		for x in W:
			var k := z * W + x
			if flat[k] or level[ground[k]]:
				var i := z * vw + x
				dist[i] = 0; dist[i + 1] = 0; dist[i + vw] = 0; dist[i + vw + 1] = 0
	for pass_i in 8:
		for z in range(1, SURFACE_H):
			for x in range(1, W):
				var i := z * vw + x
				if dist[i] == 0: continue
				var m := mini(mini(dist[i - 1], dist[i + 1]), mini(dist[i - vw], dist[i + vw])) + 1
				if m < dist[i]: dist[i] = m
	var rise := _rise()
	for z in H + 1:
		for x in W + 1:
			var i := z * vw + x
			var f := clampf(dist[i] / 6.0, 0.0, 1.0)
			var y := 0.0
			if f > 0.0 and z < SURFACE_H: y = maxf(-0.1, (noise.get_noise_2d(x, z) + 0.25) * 2.4) * f
			heights[i] = y + (rise[i] if not rise.is_empty() else 0.0)
	var corners := [[0, 0], [1, 0], [0, 1], [1, 1]]
	# The shore slopes down over a few tiles, by how much of the ground around each corner is water. That rounds off the steps.
	for z in SURFACE_H + 1: for x in W + 1:
		var land := 0.0
		var all := 0.0
		for j in range(-2, 2): for i in range(-2, 2):
			var k := 1.0 if i in [-1, 0] and j in [-1, 0] else 0.45
			all += k
			if inside(x + i, z + j) and not ground[(z + j) * W + x + i] in [T.WATER, T.DOCK]: land += k
		if land < all and not firm.has(z * vw + x): heights[z * vw + x] = lerpf(-0.95, maxf(heights[z * vw + x], 0.0), smoothstep(0.18, 0.80, land / all))
	# Pools in caves have the same soft banks, except where somebody has laid a floor right up to the water.
	var soft := {}
	for z in range(SURFACE_H + 2, H - 2): for x in range(2, W - 2):
		if ground[z * W + x] != T.WATER and ground[z * W + x - 1] != T.WATER and ground[(z - 1) * W + x] != T.WATER and ground[(z - 1) * W + x - 1] != T.WATER and ground[(z + 1) * W + x] != T.WATER and ground[(z - 2) * W + x] != T.WATER and ground[z * W + x + 1] != T.WATER and ground[z * W + x - 2] != T.WATER: continue
		var land := 0.0
		var all := 0.0
		var laid := false
		for j in range(-2, 2): for i in range(-2, 2):
			var t := ground[(z + j) * W + x + i]
			if t == T.VOID: continue
			if t in HARD or t == T.DOCK: laid = true
			var k := 1.0 if i in [-1, 0] and j in [-1, 0] else 0.45
			all += k
			if t != T.WATER: land += k
		if laid or land >= all: continue
		soft[z * vw + x] = true
		heights[z * vw + x] = lerpf(-0.95, maxf(heights[z * vw + x], 0.0), smoothstep(0.18, 0.80, land / maxf(all, 0.1)))
	for z in H: for x in W:
		var t := ground[z * W + x]
		if t == T.LAVA:
			for c: Array in corners: heights[(z + c[1]) * vw + x + c[0]] = -0.18
		elif z >= SURFACE_H and t == T.WATER:
			for c: Array in corners: if not soft.has((z + c[1]) * vw + x + c[0]): heights[(z + c[1]) * vw + x + c[0]] = 0.0 if _paved(x + c[0], z + c[1]) else -0.75
	# Raise the bank where a bridge or dock meets the land.
	for z in H: for x in W:
		if g(x, z) == T.DOCK:
			for d: Array in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
				if not g(x + d[0], z + d[1]) in [T.WATER, T.DOCK, T.VOID]:
					for c: Array in corners:
						for e: Array in corners:
							if x + c[0] == x + d[0] + e[0] and z + c[1] == z + d[1] + e[1]: heights[(z + c[1]) * vw + x + c[0]] = 0.0

## Whether a laid floor comes right up to this corner. It stays level there, and has a kerb.
func _paved(x: int, z: int) -> bool:
	for k: Vector2i in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0)]:
		var t := g(x + k.x, z + k.y)
		if t in HARD and t != T.VOID: return true
	return false

## How much the hills lift each corner. Falls to nothing near water, and is even across every level piece of ground.
func _rise() -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if hills.is_empty(): return out
	var vw := W + 1
	out.resize(vw * (H + 1))
	for q: Array in hills:
		for z in range(maxi(0, int(q[1] - q[3])), mini(SURFACE_H, int(q[1] + q[3]) + 2)):
			for x in range(maxi(0, int(q[0] - q[2])), mini(W, int(q[0] + q[2]) + 2)):
				var d := sqrt(pow((x - q[0]) / q[2], 2) + pow((z - q[1]) / q[3], 2))
				if d < 1.0: out[z * vw + x] += q[4] * smoothstep(0.0, 1.0, 1.0 - d)
	# Down to the shore.
	const REACH := 14
	var wet := PackedInt32Array()
	wet.resize(out.size())
	wet.fill(REACH)
	for z in SURFACE_H: for x in W:
		var t := ground[z * W + x]
		if t == T.WATER or t == T.DOCK:
			var i := z * vw + x
			wet[i] = 0; wet[i + 1] = 0; wet[i + vw] = 0; wet[i + vw + 1] = 0
	for pass_i in REACH:
		for z in range(1, SURFACE_H):
			for x in range(1, W):
				var i := z * vw + x
				if out[i] == 0.0 or wet[i] == 0: continue
				wet[i] = mini(wet[i], mini(mini(wet[i - 1], wet[i + 1]), mini(wet[i - vw], wet[i + vw])) + 1)
	for i in out.size(): if out[i] != 0.0: out[i] *= smoothstep(0.0, 1.0, float(wet[i]) / REACH)
	# Every connected piece of level ground gets one height.
	var fixed := PackedByteArray()
	fixed.resize(out.size())
	var seen := PackedByteArray()
	seen.resize(W * SURFACE_H)
	for start in W * SURFACE_H:
		if flat[start] == 0 or seen[start] or out[(start / W) * vw + start % W] == 0.0: continue
		var piece := PackedInt32Array([start])
		seen[start] = 1
		var k := 0
		var sum := 0.0
		while k < piece.size():
			var c := piece[k]
			k += 1
			sum += out[(c / W) * vw + c % W]
			for n: int in [c + 1, c - 1, c + W, c - W]:
				if n >= 0 and n < seen.size() and flat[n] and not seen[n]: seen[n] = 1; piece.append(n)
		var y := sum / piece.size()
		for c in piece:
			var i := (c / W) * vw + c % W
			for v: int in [i, i + 1, i + vw, i + vw + 1]: out[v] = y; fixed[v] = 1
	# Smooth the slopes around those pieces.
	for pass_i in 10:
		for z in range(1, SURFACE_H):
			for x in range(1, W):
				var i := z * vw + x
				if fixed[i] or wet[i] == 0: continue
				if fixed[i - 1] + fixed[i + 1] + fixed[i - vw] + fixed[i + vw] > 0 or pass_i > 0 and absf(out[i] - out[i - 1]) + absf(out[i] - out[i + 1]) + absf(out[i] - out[i - vw]) + absf(out[i] - out[i + vw]) > 1.6:
					out[i] = (out[i] * 2.0 + out[i - 1] + out[i + 1] + out[i - vw] + out[i + vw]) / 6.0
	return out

# ---------------------------------------------------------------- finishing touches worked out once
## It is a moor, after all. The open ground turns to heath in long drifts, away from the town and the farm, with heather and gorse on it.
func _heath() -> void:
	var n := FastNoiseLite.new()
	n.seed = 77
	n.frequency = 0.045
	var r := RandomNumberGenerator.new()
	# Where people walk and plough, it is kept off: [x, z, how far].
	var kept := [[63.0, 62.0, 25.0], [52.0, 94.0, 20.0], [70.0, 110.0, 13.0]]
	for z in 130:
		for x in 130:
			if g(x, z) != T.GRASS: continue
			var need := -0.10
			for k: Array in kept: need += 0.75 * exp(-pow(Vector2(x - k[0], z - k[1]).length() / k[2], 2.0))
			if n.get_noise_2d(x, z) > need: ground[idx(x, z)] = T.HEATH
	for z in SURFACE_H:
		for x in W:
			if ground[idx(x, z)] != T.HEATH or blocked[idx(x, z)] == 1: continue
			# Each square has luck of its own, so that something new in one place changes nothing anywhere else.
			r.seed = hash(Vector2i(x, z))
			var q := r.randf()
			if q > 0.15 or used(x, z, 1): continue
			put(["heather_a", "heather_a", "heather_b"][r.randi() % 3] if q > 0.02 else "gorse", x + r.randf_range(0.2, 0.8), z + r.randf_range(0.2, 0.8), r.randf_range(0, 360), r.randf_range(0.85, 1.45))

## Every land was laid out as a rectangle. This gives each a coast: headlands and spits where the open sea is, wherever nothing is in the way.
## No land is taken away, so everything that could be reached still can be. Rivers and straits stay as they are.
const HEADLAND := 15.0
const BY_THE_SEA := [T.SAND, T.PATH, T.WOOD, T.DOCK]
func _coast() -> void:
	var broad := FastNoiseLite.new()
	broad.seed = 411
	broad.frequency = 0.024
	var fine := FastNoiseLite.new()
	fine.seed = 412
	fine.frequency = 0.110
	var n := W * SURFACE_H
	var dry := PackedByteArray(); dry.resize(n)
	for i in n: dry[i] = 0 if ground[i] in [T.WATER] else 1
	var from := PackedInt32Array()
	var shore := _spread(dry, from)
	# The open sea is well away from any land. Water with none of that nearby is a river, a lake or a strait.
	var open := PackedByteArray(); open.resize(n)
	for i in n: open[i] = 1 if shore[i] >= 11.0 else 0
	var sea := _spread(open)
	var keep := PackedByteArray(); keep.resize(n)
	var clear := func(x: float, z: float, r: int) -> void:
		for j in range(maxi(0, int(z) - r), mini(SURFACE_H, int(z) + r + 1)): for i in range(maxi(0, int(x) - r), mini(W, int(x) + r + 1)): keep[j * W + i] = 1
	for i in n: if ground[i] == T.DOCK: clear.call(i % W, i / W, 7)
	for o in objects: if o.z < SURFACE_H and (ground[idx(o.x, o.z)] == T.WATER or shore[idx(o.x, o.z)] < 1.0 and _near(o.x, o.z, T.WATER)): clear.call(o.x, o.z, 5 if shore[idx(o.x, o.z)] < 6.0 else 12)
	for o in npcs: if o.z < SURFACE_H and ground[idx(o.x, o.z)] == T.WATER: clear.call(o.x, o.z, 7)
	for k: String in decor: for d: Array in decor[k]: if d[1] < SURFACE_H and ground[idx(int(d[0]), int(d[1]))] == T.WATER: clear.call(d[0], d[1], 5)
	for q: Array in sea_rocks: clear.call(q[0], q[1], 5)
	for port: String in Sea.PORTS: clear.call(Sea.PORTS[port].berth[0], Sea.PORTS[port].berth[1], 9)
	# Each land has a name and a piece of music that go as far as its edges. The edges move out with the coast, unless somewhere else begins there.
	var lands: Array[Rect2i] = []
	for a in areas: if a.name != "" and not areas.any(func(b: Dictionary) -> bool: return b.name != "" and b.rect != a.rect and b.rect.encloses(a.rect)): lands.append(a.rect)
	var room: Array[Rect2i] = []
	for l in lands:
		var q := l
		for side in 4:
			var g_ := [0, 0, 0, 0]
			g_[side] = 14
			var wider := l.grow_individual(g_[0], g_[1], g_[2], g_[3]).intersection(Rect2i(2, 2, W - 4, SURFACE_H - 4))
			if not lands.any(func(b: Rect2i) -> bool: return b != l and b.intersects(wider) and not b.intersects(l)): q = q.merge(wider)
		room.append(q)
	var homes := {}
	var fresh := PackedByteArray(); fresh.resize(n)
	for z in range(3, SURFACE_H - 3): for x in range(3, W - 3):
		var i := z * W + x
		if dry[i] or keep[i] or shore[i] > HEADLAND or sea[i] > 14.0: continue
		var want := HEADLAND * smoothstep(-0.10, 0.50, broad.get_noise_2d(x, z)) + 2.6 * fine.get_noise_2d(x, z)
		if shore[i] > want or ground[from[i]] == T.DOCK: continue
		# There has to be sea beyond it, and enough for a boat.
		var land := Vector2i(from[i] % W, from[i] / W)
		var out := Vector2(x - land.x, z - land.y).normalized() * 11.0 + Vector2(x, z)
		if out.x < 1 or out.y < 1 or out.x >= W - 1 or out.y >= SURFACE_H - 1 or shore[int(out.y) * W + int(out.x)] < shore[i] + 8.0: continue
		if not homes.has(from[i]): homes[from[i]] = lands.find_custom(func(l: Rect2i) -> bool: return l.has_point(land))
		if homes[from[i]] < 0 or not room[homes[from[i]]].has_point(Vector2i(x, z)): continue
		fresh[i] = 1
	# A rock on its own in the sea is not a headland, and a hole in one is not a lake.
	for pass_i in 3: for z in range(3, SURFACE_H - 3): for x in range(3, W - 3):
		var i := z * W + x
		if dry[i]: continue
		var by := 0
		for j in [-W, W, -1, 1, -W - 1, -W + 1, W - 1, W + 1]: by += int(dry[i + j] == 1 or fresh[i + j] == 1)
		if fresh[i] and by < 3: fresh[i] = 0
		elif not fresh[i] and by >= 6 and keep[i] == 0 and shore[i] <= HEADLAND and homes.get(from[i], -1) >= 0 and room[homes[from[i]]].has_point(Vector2i(x, z)): fresh[i] = 1
	for k in lands.size():
		var edge := lands[k]
		for i in n: if fresh[i] and homes.get(from[i], -1) == k: edge = edge.merge(Rect2i(i % W - 1, i / W - 1, 3, 3))
		for a in areas: if a.rect == lands[k]: a.rect = edge
	for i in n: if fresh[i]: ground[i] = ground[from[i]] if not ground[from[i]] in [T.PATH, T.WOOD, T.COBBLE] else T.SAND
	# What used to be the beach is inland now, so it grows what grows there.
	var wet := PackedByteArray(); wet.resize(n)
	for i in n: wet[i] = 1 if ground[i] == T.WATER else 0
	var inland := _spread(wet)
	var by_new := _spread(fresh)
	var green := PackedByteArray(); green.resize(n)
	for i in n: green[i] = 1 if ground[i] in [T.GRASS, T.DARKGRASS, T.HEATH, T.ASH, T.MUD, T.BOG, T.SNOW, T.DESERT] and not fresh[i] else 0
	var grows := PackedInt32Array()
	var off := _spread(green, grows)
	for o in objects: if o.z < SURFACE_H: clear.call(o.x, o.z, 2)
	for o in npcs: if o.z < SURFACE_H: clear.call(o.x, o.z, 2)
	var r := RandomNumberGenerator.new()
	r.seed = 413
	for z in range(3, SURFACE_H - 3): for x in range(3, W - 3):
		var i := z * W + x
		if ground[i] != T.SAND or by_new[i] > 7.0: continue
		if inland[i] > 2.8 + 1.3 * fine.get_noise_2d(x * 2.0, z * 2.0) and off[i] < 14.0 and (fresh[i] or keep[i] == 0) and taken[i] == 0: ground[i] = ground[grows[i]]
	for z in range(3, SURFACE_H - 3): for x in range(3, W - 3):
		var i := z * W + x
		if not fresh[i]: continue
		var q := r.randf()
		var beach: bool = ground[i] == T.SAND
		var what := ""
		if beach: what = "shells" if q < 0.05 else ("pebbles" if q < 0.12 else ("twig" if q < 0.14 else ("boulder" if q < 0.155 else "")))
		elif ground[i] in [T.GRASS, T.DARKGRASS, T.HEATH]: what = "grass_tuft" if q < 0.10 else ("flowers" if q < 0.13 else ("bush" if q < 0.16 else ("boulder" if q < 0.172 else "")))
		if what == "": continue
		put(what, x + r.randf_range(0.2, 0.8), z + r.randf_range(0.2, 0.8), r.randf_range(0, 360), r.randf_range(0.8, 1.2))
		if what == "boulder": blocked[i] = 1

## How far each tile of the surface is from the nearest one that is marked, and which one that is.
func _spread(marked: PackedByteArray, from := PackedInt32Array()) -> PackedFloat32Array:
	var n := W * SURFACE_H
	var d := PackedFloat32Array(); d.resize(n); d.fill(999.0)
	from.resize(n)
	for i in n: if marked[i]: d[i] = 0.0; from[i] = i
	for back in 2:
		for zz in range(1, SURFACE_H - 1):
			var z := SURFACE_H - 1 - zz if back else zz
			for xx in range(1, W - 1):
				var i := z * W + (W - 1 - xx if back else xx)
				if d[i] == 0.0: continue
				var s := 1 if back else -1
				for k: Array in [[s, 1.0], [s * W, 1.0], [s * W + s, 1.41], [s * W - s, 1.41]]:
					var e: float = d[i + int(k[0])] + float(k[1])
					if e < d[i]: d[i] = e; from[i] = from[i + int(k[0])]
	return d

## Hills behind caves, and what is left of the walls beside doors, stand on ground that nobody can walk through: [x, z] from the thing itself.
const BEHIND := [[-1, 0], [1, 0], [-1, -1], [0, -1], [1, -1]]
const BESIDE := [[-1, 0], [1, 0]]
const SOLID := {"cove_mouth": BEHIND, "ice_mouth": BEHIND, "ice_exit": BEHIND, "tube_mouth": BEHIND, "clinker_ladder": BEHIND, "undertow": BEHIND, "shoal_ladder": BEHIND, "old_door": BESIDE, "jk_gate": BESIDE, "punt_stop": [[-1, 0], [1, 0], [0, -1]]}
## Things that can be picked up and put somewhere else do not stand inside things that cannot. A boulder does not lie in the middle of a woodpile.
const LOOSE := ["planter", "bollard", "bench", "barrel", "barrel_group", "crate", "crate_stack", "haybale", "sacks", "basket", "boulder", "boulder_snow", "bush", "stump_big", "stump_small", "basalt"]
const HEAPS := ["lumber_pile", "ore_heap", "woodpile", "plank_pile", "hay_cart", "wreck_small", "wreck_merchant"]
func _tidy() -> void:
	var there := {}
	var big := {}
	for o in objects:
		var f: Vector2i = WorldObject.footprint(o)[0]
		if o.id in ["tree", "fire"] or WorldObject.row(o.id).get("free", false): continue
		for j in f.y: for i in f.x: there[Vector2i(o.x + i, o.z + j)] = true; if f.x * f.y > 1: big[Vector2i(o.x + i, o.z + j)] = true
	for k: String in LOOSE:
		if not decor.has(k): continue
		decor[k] = decor[k].filter(func(d: Array) -> bool:
			var t := Vector2i(int(d[0]), int(d[1]))
			if there.has(t): blocked[idx(t.x, t.y)] = 0; return false
			for c: Vector2 in [Vector2(-0.4, -0.4), Vector2(0.4, -0.4), Vector2(-0.4, 0.4), Vector2(0.4, 0.4)]: if big.has(Vector2i(int(d[0] + c.x), int(d[1] + c.y))): blocked[idx(t.x, t.y)] = 0; return false
			if k in ["boulder", "boulder_snow", "bush", "stump_big", "stump_small"]:
				for h: String in HEAPS: for q: Array in decor.get(h, []):
					if Vector2(q[0] - d[0], q[1] - d[1]).length() < 1.3: blocked[idx(t.x, t.y)] = 0; return false
			return true)

## Whatever has a plain back stands with it to the wall, and not with its face.
const BACKS := ["bookshelf", "file_shelf", "drawers", "cupboard", "f_wardrobe_1", "painting", "fc_dresser", "jar_shelf", "votive_rack", "fc_sofa", "la_armchair", "f_clock_1", "sands_divan", "lockers", "tally_rack", "rm_goods", "rm_herbs", "rm_hides", "sands_potshelf", "sands_ledgers", "f_bookcase_1", "boot_case"]
func _face_the_room() -> void:
	const SIDES := {Vector2i(0, -1): N, Vector2i(0, 1): S, Vector2i(1, 0): E, Vector2i(-1, 0): WW}
	for model: String in BACKS: for d: Array in decor.get(model, []):
		var f := Vector3(0, 0, 1).rotated(Vector3.UP, deg_to_rad(d[2]))
		var way := Vector2i(roundi(f.x), roundi(f.z))
		if not SIDES.has(way) or not inside(int(d[0]), int(d[1])): continue
		var side := walls[idx(int(d[0]), int(d[1]))]
		if side & int(SIDES[way]) and not side & int(SIDES[-way]): d[2] = float(d[2]) + 180.0

func _solid() -> void:
	_tidy()
	_face_the_room()
	# Nothing grows inside the great hollow tree.
	for h in objects.filter(func(o: Dictionary) -> bool: return o.id == "elder_hollow"):
		objects = objects.filter(func(o: Dictionary) -> bool: return not (o.id in ["tree", "oak", "maple"] and Vector2(o.x - h.x - 1.0, o.z - h.z - 1.0).length() < 3.4))
	for o in objects:
		for d: Array in SOLID.get(o.id, []): if inside(o.x + d[0], o.z + d[1]): blocked[idx(o.x + d[0], o.z + d[1])] = 1

func _finish() -> void:
	_solid()
	_heath()
	# Upper floors go up with the hill that their house stands on.
	for q in zones:
		if q.kind != "up": continue
		var up := height(q.base.get_center().x + 0.5, q.base.get_center().y + 0.5)
		if up > 0.5: q.off.y += up
	for o in objects:
		var f := WorldObject.footprint(o)
		if f[1]: continue
		for j in range(f[0].y): for i in range(f[0].x): if inside(o.x + i, o.z + j): blocked[idx(o.x + i, o.z + j)] = 1
	Homes.fill(self)
	_sconces()
	_steps()
	area_ids = Paths.label(W, steps)
	_step_aside()
	_sea_steps()
	sea_areas = Paths.label(W, sea_steps)
	_sort_decor()
	_find_icons()
	dry.resize(W * H)
	for i in dry.size(): dry[i] = 0 if ground[i] == T.WATER or ground[i] == T.DOCK else 255
	shores = [Ground.coast(self, false), Ground.coast(self, true)]

## Nobody starts out inside a tree, a post box or a barrel: whoever would is moved to the nearest free tile. The band is meant to be on its bandstand.
func _step_aside() -> void:
	var there := {}
	for n in npcs: there[Vector2i(n.x, n.z)] = true
	for n in npcs:
		if not blocked[idx(n.x, n.z)] or String(n.id).begins_with("ha_"): continue
		var best := Vector2i(-1, -1)
		var far := 99.0
		for j in range(-4, 5): for i in range(-4, 5):
			var t := Vector2i(n.x + i, n.z + j)
			if not inside(t.x, t.y) or blocked[idx(t.x, t.y)] or area_ids[idx(t.x, t.y)] <= 0 or there.has(t): continue
			var d := Vector2(i, j - 0.1).length()
			if d < far: far = d; best = t
		if best.x < 0: continue
		n.x = best.x
		n.z = best.y
		there[best] = true

## Candles on the far wall of every house, between the windows, wherever nothing else is hanging.
const HUNG := ["tapestry", "painting", "wall_shelf", "weapon_rack", "rm_goods", "rm_herbs", "bookshelf", "cupboard", "jar_shelf"]
func _sconces() -> void:
	for r: Dictionary in roofs:
		if int(r.z) >= SURFACE_H or int(r.w) < 5 or r.kind == "none": continue
		var spots: Array = [r.x + 1.0, r.x + r.w - 1.0]
		if int(r.w) >= 11: spots.append(r.x + floorf(r.w / 2.0))
		for x: float in spots:
			var free := true
			for d: Array in r.doors: if int(d[2]) == N and absf(d[0] + 0.5 - x) < 1.1: free = false
			for m: String in HUNG:
				for q: Array in decor.get(m, []): if absf(q[0] - x) < 0.75 and absf(q[1] - r.z) < 0.9: free = false
			if free: put("rm_sconce", x, r.z + 0.10, 0)

## For every tile, one bit for each neighbour that can be walked to. The order matches Paths.STEPS.
func _steps() -> void:
	steps.resize(W * H)
	var shut := PackedByteArray()
	shut.resize(W * H)
	for i in W * H: shut[i] = 1 if blocked[i] or ground[i] in NO_WALK else 0
	for z in range(1, H - 1):
		for x in range(1, W - 1): steps[z * W + x] = _step_bits(z * W + x, shut)

func _step_bits(i: int, shut: PackedByteArray) -> int:
	if shut[i]: return 0
	var w := walls[i]
	var e := shut[i + 1] == 0 and w & E == 0
	var ww := shut[i - 1] == 0 and w & WW == 0
	var s := shut[i + W] == 0 and w & S == 0
	var n := shut[i - W] == 0 and w & N == 0
	var m := (1 if e else 0) | (2 if ww else 0) | (4 if s else 0) | (8 if n else 0)
	if e and s and shut[i + W + 1] == 0 and walls[i + 1] & S == 0 and walls[i + W] & E == 0: m |= 16
	if ww and s and shut[i + W - 1] == 0 and walls[i - 1] & S == 0 and walls[i + W] & WW == 0: m |= 32
	if e and n and shut[i - W + 1] == 0 and walls[i + 1] & N == 0 and walls[i - W] & E == 0: m |= 64
	if ww and n and shut[i - W - 1] == 0 and walls[i - 1] & N == 0 and walls[i - W] & WW == 0: m |= 128
	return m

## Works out the steps again around one tile, after something there has opened or closed.
func redo_steps(t: Vector2i) -> void:
	var shut := PackedByteArray()
	shut.resize(steps.size())
	for z in range(t.y - 2, t.y + 3): for x in range(t.x - 2, t.x + 3):
		if inside(x, z): shut[idx(x, z)] = 1 if blocked[idx(x, z)] or ground[idx(x, z)] in NO_WALK else 0
	for z in range(t.y - 1, t.y + 2): for x in range(t.x - 1, t.x + 2):
		if x > 0 and z > 0 and x < W - 1 and z < H - 1: steps[idx(x, z)] = _step_bits(idx(x, z), shut)

func _shore(x: int, z: int) -> bool: return g(x - 1, z) == T.WATER or g(x + 1, z) == T.WATER or g(x, z - 1) == T.WATER or g(x, z + 1) == T.WATER

## Where a boat fits: open water, clear of the shore, rocks, wrecks and buoys.
func _sea_steps() -> void:
	var shut := PackedByteArray()
	shut.resize(W * H)
	var mark := func(x: int, z: int, q: int) -> void:
		for j in range(maxi(0, z - q), mini(SURFACE_H, z + q + 1)): for i in range(maxi(0, x - q), mini(W, x + q + 1)): shut[j * W + i] = 1
	for z in H: for x in W:
		if z >= SURFACE_H - 2 or x < 2 or z < 2 or x > W - 3: shut[z * W + x] = 1
		elif ground[z * W + x] != T.WATER: mark.call(x, z, 2 if _shore(x, z) else 0)
	for q: Array in sea_rocks: mark.call(q[0], q[1], q[2])
	for o in objects:
		if o.z >= SURFACE_H: continue
		if o.id.begins_with("wreck_"): mark.call(o.x, o.z, 2)
		elif o.id == "race_start" or o.id.begins_with("fish_"): mark.call(o.x, o.z, 1)
	sea_steps.resize(W * H)
	for z in range(1, SURFACE_H - 1):
		for x in range(1, W - 1):
			var i := z * W + x
			if shut[i]: continue
			var e := shut[i + 1] == 0
			var ww := shut[i - 1] == 0
			var s := shut[i + W] == 0
			var n := shut[i - W] == 0
			sea_steps[i] = (1 if e else 0) | (2 if ww else 0) | (4 if s else 0) | (8 if n else 0) | (16 if e and s and shut[i + W + 1] == 0 else 0) | (32 if ww and s and shut[i + W - 1] == 0 else 0) | (64 if e and n and shut[i - W + 1] == 0 else 0) | (128 if ww and n and shut[i - W - 1] == 0 else 0)

## The chunk a tile is drawn with. Each cave has its own chunks, and each upper floor is one chunk.
func chunk_of(t: Vector2i) -> int:
	if t.y < SURFACE_H: return ((t.y / CHUNK) << 10) | (t.x / CHUNK)
	var id := zone_ids[idx(clampi(t.x, 0, W - 1), clampi(t.y, 0, H - 1))]
	if id > 0 and zones[id - 1].kind == "up": return id << 20
	return (id << 20) | ((t.y / CHUNK) << 10) | (t.x / CHUNK)

## Things that float, and how far above the water they sit. On land they are put down like anything else.
const FLOATS := {"j_lily": 0.0, "sands_lily": 0.03, "boat": -0.14, "boat_raft": -0.12, "punt": -0.06}
func _stands(model: String, d: Array) -> float:
	if model == "dock": return 0.0
	if FLOATS.has(model) and g(int(d[0]), int(d[1])) == T.WATER: return (-0.32 if d[1] < SURFACE_H else -0.22) + FLOATS[model] - float(d[4])
	return height(d[0], d[1])

## Nobody sits with their back to the table.
func _turn_chairs() -> void:
	var tables: Array[Vector2] = []
	for kind: String in decor: if kind.contains("table"): for d: Array in decor[kind]: tables.append(Vector2(d[0], d[1]))
	for kind: String in ["chair", "fc_chair", "named_chair"]:
		for d: Array in decor.get(kind, []):
			var at := Vector2(d[0], d[1])
			var near := Vector2.INF
			for t in tables: if at.distance_to(t) < minf(1.45, at.distance_to(near)): near = t
			if near != Vector2.INF and Vector2(sin(deg_to_rad(d[2])), cos(deg_to_rad(d[2]))).dot((near - at).normalized()) < -0.5: d[2] = float(d[2]) + 180.0

## Things of which there's more than one make. They're dealt out in turn, so that no two in a row are the same.
const MAKES := {"bed": ["", "_b", "_c", "_d"], "painting": ["", "_b", "_c", "_d", "_e", "_f"], "tapestry": ["", "_b", "_c"], "tombstone": ["", "_b", "_c", "_d"], "bookshelf": ["", "_b", "_c", "_d"], "rug": ["", "_b", "_c", "_d", "_e"]}
## Which house something is in, as a number. Anywhere else, every place has one of its own.
func _house_at(d: Array) -> int:
	for i in roofs.size(): if Rect2(roofs[i].x, roofs[i].z, roofs[i].w, roofs[i].h).has_point(Vector2(d[0], d[1])): return i
	return absi(hash(Vector2i(int(d[0]) / 12, int(d[1]) / 12)))

func _sort_decor() -> void:
	chunks.clear()
	_turn_chairs()
	for kind: String in decor:
		var makes: Array = MAKES.get(kind, [""])
		var dealt := 0
		for d: Array in decor[kind]:
			# Rugs in one house are a pair.
			var model: String = kind + makes[(_house_at(d) if kind == "rug" else dealt) % makes.size()]
			dealt += 1
			var key := chunk_of(Vector2i(clampi(int(d[0]), 0, W - 1), clampi(int(d[1]), 0, H - 1)))
			if not chunks.has(key): chunks[key] = {}
			if not chunks[key].has(model): chunks[key][model] = PackedFloat32Array()
			var y := _stands(model, d) + float(d[4])
			var rows: PackedFloat32Array = chunks[key][model]
			rows.append_array(PackedFloat32Array([d[0], y, d[1], deg_to_rad(d[2]), d[3]]))
			chunks[key][model] = rows

# ---------------------------------------------------------------- the saved copy
const KEEP := ["ground", "blocked", "walls", "flat", "heights", "roofs", "objects", "npcs", "labels", "icons", "areas", "zones", "zone_ids", "plots", "sea_rocks", "decks", "water_tints", "discs", "steps", "area_ids", "sea_steps", "sea_areas", "chunks", "dry", "shores"]

## A fingerprint of everything that shapes the map. Empty in an exported game, where the scripts are not readable as text.
## A number that changes when the caves and upper floors are laid out differently, as they are in most new versions.
func layout() -> int: return hash(zones.map(func(z: Dictionary) -> Array: return [z.name, z.rect]))

static func signature() -> String:
	var files := ["res://scripts/world/map_data.gd", "res://scripts/world/plot.gd", "res://scripts/world/building.gd", "res://scripts/world/homes.gd", "res://scripts/world/ground.gd", "res://scripts/world/world_object.gd", "res://scripts/core/house.gd", "res://scripts/core/sea.gd"]
	Packs.load_all()
	for p in Packs.all: files.append((p.get_script() as Script).resource_path)
	for d: String in (DirAccess.get_directories_at("res://scripts/content") if DirAccess.dir_exists_absolute("res://scripts/content") else PackedStringArray()):
		for f: String in DirAccess.get_files_at("res://scripts/content/" + d): if f.ends_with(".gd"): files.append("res://scripts/content/%s/%s" % [d, f])
	var out := ""
	for f: String in files:
		if not FileAccess.file_exists(f): return ""
		out += FileAccess.get_md5(f)
	return out.md5_text()

static func load_or_build() -> MapData:
	var m := MapData.new()
	var sign := signature()
	if FileAccess.file_exists(SAVED):
		var f := FileAccess.open_compressed(SAVED, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
		var d: Variant = f.get_var() if f else null
		if d is Dictionary and (sign == "" or d.get("sign", "") == sign):
			for k: String in KEEP:
				if m.get(k) is Array: (m.get(k) as Array).assign(d[k])
				else: m.set(k, d[k])
			return m
	m.build()
	if sign != "": m.store(sign)
	return m

## Which symbol an object or person gets on the map. Things of one kind that stand close together share a symbol.
const ICONS := {"bank_booth": "bank", "bank_chest": "bank", "exchange": "exchange", "furnace": "furnace", "anvil": "anvil", "range": "range", "altar": "altar", "rune_altar": "runes", "spinning_wheel": "wheel", "loom": "loom",
	"tanning_rack": "tanner", "sawmill": "sawmill", "millstone": "mill", "patch": "farming", "mooring": "boat", "ag_log": "agility", "crypt_stairs": "dungeon", "house_door": "house", "fish_net": "fishing", "fish_river": "fishing", "fish_deep": "fishing",
	"stall_bakery": "stalls", "stall_silk": "stalls", "stall_gem": "stalls", "well": "water", "fountain": "water", "trap_log": "hunter", "trap_net": "hunter", "port_board": "tasks"}

func _find_icons() -> void:
	var add := func(kind: String, x: int, z: int, apart: int) -> void:
		if z >= SURFACE_H: return
		for i: Array in icons: if i[0] == kind and absi(i[1] - x) < apart and absi(i[2] - z) < apart: return
		icons.append([kind, x, z])
	for o in objects:
		var kind: String = WorldObject.row(o.id).get("icon", ICONS.get(o.id, ""))
		if o.id.begins_with("rock_"): kind = "mining"
		if kind != "": add.call(kind, o.x, o.z, 14 if kind in ["mining", "fishing", "hunter"] else 7)
	for n in npcs:
		var d: Dictionary = DB.NPCS[n.id]
		if d.has("icon"): add.call(d.icon, n.x, n.z, 4)
		elif d.has("shop"): add.call("shop", n.x, n.z, 4)
	for q: String in DB.QUESTS: if DB.QUESTS[q].has("giver"):
		for n in npcs: if n.id == DB.QUESTS[q].giver: icons.append(["quest", n.x, n.z, q]); break

func store(sign: String) -> void:
	var d := {"sign": sign}
	for k: String in KEEP: d[k] = get(k)
	var f := FileAccess.open_compressed(SAVED, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if f: f.store_var(d)
	var pic := FileAccess.open(PICTURE, FileAccess.WRITE)
	if pic: pic.store_buffer(Minimap.paint(self, 4).save_png_to_buffer())

const FLAT := [0.05, 0.05]
func height(x: float, z: float) -> float:
	var ix := clampi(int(x), 0, W - 1)
	var iz := clampi(int(z), 0, H - 1)
	var fx := clampf(x - ix, 0.0, 1.0)
	if ground[iz * W + ix] == T.DOCK:
		var d: Array = decks.get(iz * W + ix, FLAT)
		return lerpf(d[0], d[1], fx)
	var fz := clampf(z - iz, 0.0, 1.0)
	var vw := W + 1
	var a := lerpf(heights[iz * vw + ix], heights[iz * vw + ix + 1], fx)
	var b := lerpf(heights[(iz + 1) * vw + ix], heights[(iz + 1) * vw + ix + 1], fx)
	return lerpf(a, b, fz)
